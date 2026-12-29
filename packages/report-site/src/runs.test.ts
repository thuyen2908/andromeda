import { runInNewContext } from "node:vm";

import { expect, test } from "vitest";

import { dashboardPage, firstPage, listPage, reportPage } from "./page.ts";
import {
  addRun,
  type Conclusion,
  countResults,
  currentResults,
  isWorthARecord,
  type Job,
  readRun,
  reportsToKeep,
  type Result,
  type Run,
  runsToAdd,
  secretsIn,
  type WorkflowRun,
} from "./runs.ts";

const repo = "o/r";
const fine: Result = { job: "success", passed: 2, failed: 0, skipped: 0, seconds: 60 };
const run = (number: number, changes: Partial<Run> = {}): Run => ({
  number,
  id: number * 1000,
  attempt: 1,
  date: "2026-12-28T11:05:03Z",
  event: "schedule",
  commit: "96edff9c3d956f9eb64edf0403fbafcbd9d6bf78",
  hasReport: true,
  platforms: { web: fine, android: fine },
  ...changes,
});

test("both runs are kept when two finish together, whichever comes first", () => {
  const oneWay = addRun(addRun([run(60)], run(61)), run(62));
  const otherWay = addRun(addRun([run(60)], run(62)), run(61));
  expect(oneWay.map(({ number }) => number)).toEqual([60, 61, 62]);
  expect(otherWay).toEqual(oneWay);
});

test("a repeated run replaces its older record", () => {
  expect(addRun([run(60), run(61)], run(60, { attempt: 2 }))).toEqual([run(60, { attempt: 2 }), run(61)]);
});

test("the newest 10 runs keep their report", () => {
  const runs = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11].map((number) => run(number));
  expect(reportsToKeep(runs, () => true)).toEqual([11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
});

test("a repeated run without a report does not keep the one of its older attempt", () => {
  const runs = addRun([run(60), run(61)], run(61, { attempt: 2, hasReport: false }));
  expect(reportsToKeep(runs, () => true)).toEqual([60]);
});

const finished = (run_number: number, changes: Partial<WorkflowRun> = {}): WorkflowRun => ({
  id: run_number * 1000,
  run_number,
  run_attempt: 1,
  event: "schedule",
  head_branch: "main",
  display_title: "Full run",
  head_sha: "96edff9",
  run_started_at: "",
  head_repository: { full_name: repo },
  ...changes,
});

test("adds every finished run without a record, the oldest first", () => {
  const all = [finished(63), finished(62), finished(61), finished(60, { run_attempt: 2 })];
  const added = runsToAdd(all, [run(60), run(61)], repo);
  expect(added.map(({ run_number }) => run_number)).toEqual([60, 62, 63]);
});

test.each<[string, Partial<WorkflowRun>]>([
  ["a run of a pull request", { event: "pull_request" }],
  ["a run on another branch", { head_branch: "past-date" }],
  ["a run with only some cases", { display_title: "Only logs (LOG), platform all" }],
  ["a run of a copy of this repo", { head_repository: { full_name: "x/r" } }],
  ["a run of a copy that is gone", { head_repository: null }],
])("never adds %s", (_name, changes) => {
  expect(runsToAdd([finished(63, changes)], [], repo)).toEqual([]);
});

const job = (name: string, conclusion: Conclusion): Job => ({
  name,
  conclusion,
  started_at: "2026-12-28T11:00:00Z",
  completed_at: "2026-12-28T11:01:30Z",
});

const file = (name: string, created_at: string) => ({ name, created_at, expired: false });

test("takes the newest file of each platform", () => {
  const jobs = [job("web", "success"), job("android", "success")];
  const older = file("web", "2026-12-28T11:01:00Z");
  const newer = file("web", "2026-12-28T11:01:20Z");
  const android = file("android", "2026-12-28T11:01:10Z");
  expect(currentResults([newer, older, android], jobs)).toEqual([newer, android]);
});

test("takes the file of each part", () => {
  const parts = [file("web-1", "2026-12-28T11:01:00Z"), file("web-2", "2026-12-28T11:01:10Z")];
  expect(currentResults(parts, [job("web 1", "success"), job("web 2", "failure")])).toEqual(parts);
});

test("takes the file of a run from before there were parts", () => {
  const whole = file("web", "2026-12-28T11:01:00Z");
  expect(currentResults([whole], [job("web", "success")])).toEqual([whole]);
});

test("never takes the file of an older attempt when the newest one left none", () => {
  expect(currentResults([file("web", "2026-12-28T10:59:00Z")], [job("web", "failure")])).toEqual([]);
});

test.each<[Conclusion, Conclusion, boolean]>([
  ["success", "success", true],
  ["cancelled", "success", true], // Android took too long
  ["failure", "failure", true],
  ["cancelled", "cancelled", false], // Somebody cancelled the run
  ["skipped", "skipped", false],
])("with Android %s and the last job %s, the run counts: %s", (android, report, counts) => {
  expect(isWorthARecord([job("android", android), job("report", report)])).toBe(counts);
});

const onWeb = (status: string) => ({ status, labels: [{ name: "platform", value: "web" }] });

test("one part that failed makes the platform fail", () => {
  expect(countResults([job("web 1", "success"), job("web 2", "failure")]).web.job).toBe("failure");
});

test("the time of a platform is from the start of its first part to the end of its last", () => {
  const second = { ...job("web 2", "success"), completed_at: "2026-12-28T11:04:00Z" };
  expect(countResults([job("web 1", "success"), second]).web.seconds).toBe(240);
});

test("counts the cases of each platform, and says how the job of a missing one ended", () => {
  const testResults = { a: onWeb("passed"), b: onWeb("failed"), c: onWeb("broken"), d: onWeb("skipped") };
  expect(countResults([job("web", "failure"), job("android", "skipped")], { testResults })).toEqual({
    web: { job: "failure", passed: 1, failed: 2, skipped: 1, seconds: 90 },
    android: { job: "skipped", passed: 0, failed: 0, skipped: 0, seconds: 90 },
  });
});

test("reads what it wrote", () => {
  expect(readRun(JSON.stringify(run(60)))).toEqual(run(60));
});

test("refuses a record that somebody broke", () => {
  expect(() => readRun('{"number":61}')).toThrow("no record of a run");
});

test.each([
  ["an address without its https", "https://staging.example.com/", "could not reach staging.example.com"],
  ["an address in capital letters", "https://staging.example.com/", "HTTPS://STAGING.example.com"],
  ["a name", "salon:owner", "typed salon:owner"],
  ["a name in JSON", 'a"b@c', JSON.stringify({ typed: 'a"b@c' })],
  ["a name with an accent", "Hồng Đào", "typed Hồng Đào"],
  ["a name in a link", "a@b", "/search?name=a%40b"],
])("finds %s", (_name, NAME, written) => {
  expect(secretsIn(Buffer.from(written), { NAME })).toEqual(["NAME"]);
});

test("finds nothing in a text without a secret", () => {
  expect(secretsIn(Buffer.from("nothing here"), { NAME: "salon:owner" })).toEqual([]);
});

test("shows a commit as text", () => {
  expect(listPage([run(60, { commit: `<img src=x>` })], repo, new Set())).not.toContain("<img");
});

test("links only to reports that are there", () => {
  const html = listPage([run(60), run(61)], repo, new Set([61]));
  expect(html).toContain('href="61/"');
  expect(html).not.toContain('href="60/"');
});

/** The parts of a page of Allure 3.34 that we change. */
const allure = `<head>
<meta charset="utf-8">
<title> Galaxy Access, run 61 </title>
<link rel="icon" href="data:image/svg+xml,%3Csvg%3E">
<script>window.allureReportOptions = {"overviewHref":"../index.html"}</script>
</head><body>
<div id="app"></div>
<script async src="https://www.googletagmanager.com/gtag/js?id=G-1"></script>
<script>
  gtag('config', 'G-1');
</script>
<script>ours()</script>
</body>`;

test("a report has our title and our icon, and leads back to the first page", () => {
  const html = reportPage(allure, 61);
  expect(html).toContain("<title>Andromeda Report, run 61</title>");
  expect(html).toContain('<link rel="icon" href="../../icon.png">');
  expect(html).toContain('"overviewHref":"../../"');
});

test("the dashboard links to the newest report and to all runs", () => {
  const html = dashboardPage(allure, 61, new Map());
  expect(html).toContain("<title>Andromeda Report</title>");
  expect(html).toContain('href="../runs/61/"');
  expect(html).toContain('href="../runs/"');
});

test("the dashboard says the number of a run, and leaves every other date alone", () => {
  const time = Date.parse("2027-01-04T09:40:00Z");
  const [, script = ""] =
    /<script>(\{[^]*?)<\/script>/.exec(dashboardPage(allure, 61, new Map([[time, 61]]))) ?? [];
  const day = { timeZone: "UTC", day: "numeric", month: "numeric", year: "numeric" };
  const write = `[new Intl.DateTimeFormat("en-GB", ${JSON.stringify(day)}).format(time),
    new Intl.DateTimeFormat("en-GB", ${JSON.stringify({ ...day, hour: "numeric", minute: "numeric" })}).format(time),
    new Intl.DateTimeFormat("en-GB", ${JSON.stringify(day)}).format(time + 1)]`;
  // In a world of its own, because the script changes how dates are written.
  expect(runInNewContext(`${script}; ${write}`, { time })).toEqual([
    "Run 61",
    "Run 61, 04/01/2027, 09:40",
    "04/01/2027",
  ]);
});

test.each([
  ["a report", () => reportPage(allure, 61)],
  ["the dashboard", () => dashboardPage(allure, 61, new Map())],
])("%s tells nobody else that somebody opened it", (_name, make) => {
  const html = make();
  expect(html).not.toMatch(/googletagmanager|gtag/);
  expect(html).not.toContain("https://");
  expect(html).toContain("ours()");
});

test("stops when a new version of Allure has another page", () => {
  expect(() => reportPage("<head></head><body></body>", 61)).toThrow("Look at makeOurs");
});

test("the first page opens the dashboard", () => {
  expect(firstPage(61, [61, 60])).toContain("url=dashboard/");
});

test.each([
  ["the newest run has no report", 62],
  ["there is no run yet", undefined],
])("the first page opens the list when %s", (_name, newest) => {
  expect(firstPage(newest, [61, 60])).toContain('url=runs/"');
});

test.each<[string, Result, string]>([
  ["a platform that could not start", { ...fine, job: "skipped", passed: 0 }, "Did not run"],
  ["a job that left nothing", { ...fine, job: "failure", passed: 0 }, "No results"],
  ["a job that stopped halfway", { ...fine, job: "failure" }, "Stopped early, 2 passed"],
  ["a failed case", { ...fine, job: "failure", failed: 1 }, "1 failed, 2 passed"],
])("says what is wrong with %s", (_name, android, says) => {
  const html = listPage([run(60, { platforms: { web: fine, android } })], repo, new Set());
  expect(html).toContain(`<span class="bad">✕</span> ${says}`);
});
