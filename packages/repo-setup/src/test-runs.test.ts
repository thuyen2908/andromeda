import { expect, test } from "vitest";

import { missingPage, startPage } from "./test-runs-page.ts";
import {
  addRun,
  type Conclusion,
  countResults,
  currentResults,
  isWorthARecord,
  type Job,
  readRuns,
  type Result,
  type Run,
  runsToAdd,
  runsWithReport,
  secretsIn,
  type WorkflowRun,
  writeRuns,
} from "./test-runs.ts";

const repo = "o/r";
const fine: Result = { job: "success", passed: 2, failed: 0, skipped: 0, seconds: 60 };
const run = (number: number, changes: Partial<Run> = {}): Run => ({
  number,
  id: number * 1000,
  attempt: 1,
  date: "2026-12-28T11:05:03Z",
  event: "pull_request",
  title: "appointments: test a past date",
  branch: "past-date",
  commit: "96edff9c3d956f9eb64edf0403fbafcbd9d6bf78",
  pullRequest: 7,
  platforms: { web: fine, android: fine },
  report: { from: 1, bytes: 9_000_000 },
  ...changes,
});
const numbers = (runs: { number: number }[]) => runs.map(({ number }) => number);

test("both runs are kept when two finish together, whichever comes first", () => {
  const oneWay = addRun(addRun([run(60)], run(61)), run(62));
  const otherWay = addRun(addRun([run(60)], run(62)), run(61));
  expect(numbers(oneWay)).toEqual([60, 61, 62]);
  expect(otherWay).toEqual(oneWay);
});

test("a repeated run replaces its older record", () => {
  expect(addRun([run(60), run(61)], run(60, { attempt: 2 }))).toEqual([run(60, { attempt: 2 }), run(61)]);
});

test("the newest 30 runs keep their report", () => {
  const runs = Array.from({ length: 35 }, (_, index) => run(index + 1));
  const kept = numbers(runsWithReport(runs));
  expect(kept).toHaveLength(30);
  expect(kept).toContain(35);
  expect(kept).not.toContain(5);
});

test("fewer runs keep their report when the site gets too large", () => {
  const runs = [1, 2, 3].map((number) => run(number, { report: { from: 1, bytes: 300_000_000 } }));
  expect(numbers(runsWithReport(runs))).toEqual([3, 2]);
});

test("a run without a report takes no place of another one", () => {
  const { report: _none, ...without } = run(3);
  expect(numbers(runsWithReport([run(1), run(2), without], { reports: 2, bytes: 1e9 }))).toEqual([2, 1]);
});

const finished = (run_number: number, changes: Partial<WorkflowRun> = {}): WorkflowRun => ({
  id: run_number * 1000,
  run_number,
  run_attempt: 1,
  event: "pull_request",
  head_branch: "past-date",
  head_sha: "96edff9",
  display_title: "",
  run_started_at: "",
  head_repository: { full_name: repo },
  ...changes,
});

test("adds every finished run without a record, the oldest first", () => {
  const all = [finished(63), finished(62), finished(61), finished(60, { run_attempt: 2 })];
  const added = runsToAdd(all, [run(60), run(61)], repo);
  expect(added.map(({ run_number }) => run_number)).toEqual([60, 62, 63]);
});

test("never adds a run from a copy of this repo", () => {
  expect(runsToAdd([finished(63, { head_repository: { full_name: "x/r" } })], [], repo)).toEqual([]);
  expect(runsToAdd([finished(63, { head_repository: null })], [], repo)).toEqual([]);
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

test("never takes the file of an older attempt when the newest one left none", () => {
  expect(currentResults([file("web", "2026-12-28T10:59:00Z")], [job("web", "failure")])).toEqual([]);
});

test.each<[Conclusion, boolean]>([
  ["success", true],
  ["failure", true],
  ["cancelled", false],
  ["skipped", false],
])("a run whose last job ended with %s", (conclusion, isAdded) => {
  expect(isWorthARecord([job("web", "success"), job("report", conclusion)])).toBe(isAdded);
});

const onWeb = (status: string) => ({ status, labels: [{ name: "platform", value: "web" }] });

test("counts the cases of each platform, and says how the job of a missing one ended", () => {
  const testResults = { a: onWeb("passed"), b: onWeb("failed"), c: onWeb("broken"), d: onWeb("skipped") };
  expect(countResults([job("web", "failure"), job("android", "skipped")], { testResults })).toEqual({
    web: { job: "failure", passed: 1, failed: 2, skipped: 1, seconds: 90 },
    android: { job: "skipped", passed: 0, failed: 0, skipped: 0, seconds: 90 },
  });
});

test("reads what it wrote", () => {
  expect(readRuns(writeRuns([run(60), run(61)]))).toEqual([run(60), run(61)]);
});

test("refuses a list with a broken line", () => {
  expect(() => readRuns(`${writeRuns([run(60)])}{"number":61}\n`)).toThrow("Line 2");
});

test.each([
  ["an address without its https", "https://staging.example.com/", "could not reach staging.example.com"],
  ["an address in capital letters", "https://staging.example.com/", "HTTPS://STAGING.example.com"],
  ["a name", "salon:owner", "typed salon:owner"],
  ["a name in JSON", 'a"b@c', JSON.stringify({ typed: 'a"b@c' })],
  ["a name in a link", "a@b", "/search?name=a%40b"],
])("finds %s", (_name, NAME, written) => {
  expect(secretsIn(written, { NAME })).toEqual(["NAME"]);
});

test("finds nothing in a text without a secret", () => {
  expect(secretsIn("nothing here", { NAME: "salon:owner" })).toEqual([]);
});

test("shows the title and the branch of a pull request as text", () => {
  const evil = `<img src=x onerror="alert('1')">&`;
  const { pullRequest: _none, ...byHand } = run(61, { branch: evil });
  const html = startPage([run(60, { title: evil }), byHand], repo, new Set());
  expect(html).not.toContain("<img");
  expect(html).toContain("&#60;img src=x onerror=&#34;alert(&#39;1&#39;)&#34;&#62;&#38;");
});

test("links only to reports that are there", () => {
  const html = startPage([run(60), run(61)], repo, new Set([61]));
  expect(html).toContain('href="runs/61/"');
  expect(html).not.toContain('href="runs/60/"');
});

test("asks search engines not to list the pages", () => {
  expect(startPage([run(60)], repo, new Set())).toContain('<meta name="robots" content="noindex">');
  expect(missingPage("/r/")).toContain('<meta name="robots" content="noindex">');
});

test.each<[string, Result, string]>([
  ["a platform that could not start", { ...fine, job: "skipped", passed: 0 }, "Did not run"],
  ["a job that left nothing", { ...fine, job: "failure", passed: 0 }, "No results"],
  ["a job that stopped halfway", { ...fine, job: "failure" }, "Stopped early, 2 passed"],
  ["a failed case", { ...fine, job: "failure", failed: 1 }, "1 failed, 2 passed"],
])("says what is wrong with %s", (_name, android, says) => {
  const html = startPage([run(60, { platforms: { web: fine, android } })], repo, new Set());
  expect(html).toContain(`<span class="bad">✕</span> ${says}`);
});
