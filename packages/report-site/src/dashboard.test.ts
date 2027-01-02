import { runInNewContext } from "node:vm";

import { expect, test } from "vitest";

import { dashboardPage, readFeatures } from "./dashboard.ts";
import type { Run } from "./runs.ts";

/** The parts of a page of Allure 3.34 that we change. */
const allure = `<head>
<meta charset="utf-8">
<title> Galaxy Access, run 61 </title>
<link rel="icon" href="favicon.ico">
<script>window.allureReportOptions = {"overviewHref":"../index.html"}</script>
</head><body>
<div id="app"></div>
<script async src="https://www.googletagmanager.com/gtag/js?id=G-1"></script>
<script>
  gtag('config', 'G-1');
</script>
<script>ours()</script>
</body>`;
const table = "| `gift-cards` | `GC` | 15 | Sell one |\n| `logs` | `LOG` | 8 | The pages |";
const numbersOf = (prefix: string, count: number) =>
  Array.from({ length: count }, (_, index) => `@${prefix}-${index + 1} @todo`).join("\n");
const specs = `${numbersOf("GC", 14)}\n${numbersOf("LOG", 7)}`;
const newestTime = Date.parse("2027-01-04T09:40:00Z");

const result = (passed: number, failed: number) => ({
  job: failed > 0 ? ("failure" as const) : ("success" as const),
  passed,
  failed,
  skipped: 0,
  seconds: 90,
});
const run = (number: number, failed = 0): Run => ({
  number,
  id: number,
  attempt: 1,
  date: "2027-01-04T09:40:00Z",
  event: "schedule",
  commit: "96edff9c3d956f9eb64edf0403fbafcbd9d6bf78",
  hasReport: true,
  platforms: { web: result(2, 0), android: result(2, failed) },
});
interface Case {
  tag: string;
  name?: string;
  status?: string;
  seconds?: number;
  message?: string;
}
const line = (number: number, cases: Case[]) =>
  JSON.stringify({
    name: `Galaxy Access, run ${number}`,
    timestamp: number,
    testResults: Object.fromEntries(
      cases.map(({ tag, name = `Case ${tag}`, status = "passed", seconds = 5, message }) => [
        tag,
        {
          name,
          status,
          message,

          duration: seconds * 1000,
          labels: [
            { name: "tag", value: tag },
            { name: "platform", value: "android" },
          ],
        },
      ]),
    ),
  });
const draw = (history: string[], runs = history.map((_, index) => run(61 + index))) =>
  dashboardPage(allure, { runs, history, features: readFeatures(table, specs), repo: "o/r", newestTime });

test("counts what is automated, also a case that the list does not have yet", () => {
  const html = draw([
    line(61, [
      { tag: "LOG-1" },
      { tag: "LOG-3" },
      ...Array.from({ length: 15 }, (_, i) => ({ tag: `GC-${i + 1}` })),
    ]),
  ]);
  expect(html).toContain("Logs: 2 of 7 cases, 29%");
  expect(html).toContain("Gift cards: 15 of 15 cases, 100%");
  expect(html).toContain("<b>17</b> of 22 cases");
});

test("a journey with open parts is not done, and the page says so", () => {
  const open = `@GC-1 @web
  Scenario: Life of a gift card
    When I sell one

    # Not automated yet:
    #
    # Part GC-3: Pay with it

@GC-2 @web
  Scenario: Another one
    When I sell two`;
  const features = readFeatures(table, open);
  const history = [line(61, [{ tag: "GC-1" }, { tag: "GC-2" }])];
  const html = dashboardPage(allure, { runs: [run(61)], history, features, repo: "o/r", newestTime });
  expect(html).toContain("<b>1</b> of 2 cases");
  expect(html).toContain("1 more in part");
  expect(html).toContain("Gift cards: 1 of 2 cases, 50%, and 1 in part");
  // It did not run, so it is just as open as a placeholder.
  const without = [line(61, [{ tag: "GC-2" }])];
  const other = dashboardPage(allure, {
    runs: [run(61)],
    history: without,
    features,
    repo: "o/r",
    newestTime,
  });
  expect(other).toContain("<b>1</b> of 2 cases");
  expect(other).not.toContain("in part");
});

test("says since when a case fails, and names the oldest first", () => {
  const bad = { status: "failed", message: "Error: There is no button PAY" };
  const html = draw([
    line(61, [{ tag: "GC-1" }]),
    line(62, [{ tag: "GC-1", ...bad }, { tag: "LOG-1" }]),
    line(63, [
      { tag: "LOG-1", ...bad },
      { tag: "GC-1", ...bad, status: "broken" },
    ]),
  ]);
  const rows = [...html.matchAll(/<tr data-tip="([^"]+)"><td><b>(\S+)<\/b>.*?<td>([^<]+)<\/td><\/tr>/g)];
  expect(rows.map(([, says, tag, since]) => [says, tag, since])).toEqual([
    ["Error: There is no button PAY", "GC-1", "Run 62"],
    ["Error: There is no button PAY", "LOG-1", "New"],
  ]);
  expect(html).toContain(
    'Something is missing on the screen</span><span class="bar"><i style="width:100.0%"></i><em>3</em>',
  );
});

const failed = (tag: string, message: string) => ({ tag, status: "failed", message });

test("groups the errors, and shows the most frequent ones under the mouse", () => {
  const html = draw([
    line(61, [
      failed("GC-1", "Error: The app says: No technician 12\nexpect(locator).toBeVisible() failed"),
      failed("GC-2", "Error: The app says: No technician 7\nexpect(locator).toBeVisible() failed"),
      failed("GC-3", "Error: The app says: Nobody is free"),
      failed("GC-4", "Error: something new"),
    ]),
  ]);
  expect(html).toContain(
    'data-tip="2 x Error: The app says: No technician 12\n1 x Error: The app says: Nobody is free"><span>The app showed an error</span>',
  );
  expect(html).toContain('data-tip="1 x Error: something new"><span>Another reason</span>');
});

test("a run without the case does not make an old failure new", () => {
  const bad = [{ tag: "GC-1", status: "failed" }];
  expect(draw([line(61, bad), line(62, []), line(63, bad)])).toContain("<td>Run 61</td>");
});

test("shows the slowest first, with its usual time", () => {
  const html = draw([
    line(61, [{ tag: "LOG-1", seconds: 60 }]),
    line(62, [
      { tag: "GC-1", seconds: 9 },
      { tag: "LOG-1", seconds: 83.9 },
    ]),
  ]);
  expect(html).toContain("Android: 1m 23s\nUsual time: 1m 0s");
  expect(html.indexOf("<b>LOG-1</b>")).toBeLessThan(html.indexOf("<b>GC-1</b>"));
});

test("links only to reports that are still there, and joins many runs to months", () => {
  const runs = Array.from({ length: 12 }, (_, index) => run(50 + index));
  expect(draw([line(61, [{ tag: "LOG-1" }])], runs)).toContain('href="../runs/61/" aria-label');
  expect(draw([line(61, [{ tag: "LOG-1" }])], runs)).not.toContain('href="../runs/60/"');
  const many = Array.from({ length: 130 }, (_, index) => run(index));
  expect(draw([line(61, [{ tag: "LOG-1" }])], many)).toContain("2027-01, 130 runs");
});

test("a platform that stopped halfway is not fine", () => {
  const stopped = run(61);
  stopped.platforms.web.job = "cancelled";
  expect(draw([line(61, [{ tag: "LOG-1" }])], [stopped])).toContain("✕ Web<small>not finished");
});

test("a name of a case never becomes HTML", () => {
  expect(draw([line(61, [{ tag: "LOG-1", name: '"><img src=x>', status: "failed" }])])).not.toContain(
    "<img src=x>",
  );
});

test("says the number of a run, and leaves every other date alone", () => {
  const [, script = ""] = /<script>(\{[^]*?)<\/script>/.exec(draw([line(61, [])])) ?? [];
  const day = { timeZone: "UTC", day: "numeric", month: "numeric", year: "numeric" };
  const write = `[new Intl.DateTimeFormat("en-GB", ${JSON.stringify(day)}).format(time),
    new Intl.DateTimeFormat("en-GB", ${JSON.stringify({ ...day, hour: "numeric", minute: "numeric" })}).format(time),
    new Intl.DateTimeFormat("en-GB", ${JSON.stringify(day)}).format(time + 1)]`;
  // In a world of its own, because the script changes how dates are written.
  expect(runInNewContext(`${script}; ${write}`, { time: newestTime })).toEqual([
    "Run 61",
    "Run 61, 04/01/2027, 09:40",
    "04/01/2027",
  ]);
});

test("tells nobody else that somebody opened it", () => {
  const html = draw([line(61, [])]);
  expect(html).not.toMatch(/googletagmanager|gtag/);
  expect(html).toContain("ours()");
});

test("counts each number in the specs once, also with @todo, but not with @blocked or @skip", () => {
  const tags = ["@GC-1 @web", "@GC-1 @android", "@GC-20 @todo", "@GCX-3 @todo", "@GC-3 @blocked"];
  // GC-4 is broken on one platform only, so it still counts.
  const broken = ["@LOG-2 @web @android @skip", "@GC-4 @web @skip", "@GC-4 @android"];
  const features = readFeatures(table, `  ${[...tags, ...broken].join("\n  ")}`);
  expect(features.map(({ name, total }) => [name, total])).toEqual([
    ["Gift cards", 3],
    ["Logs", 0],
  ]);
});
