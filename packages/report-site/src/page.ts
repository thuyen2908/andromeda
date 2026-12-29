// Draws the list of all runs. It is one file without scripts, so nothing on it can run.
import { platforms, type Result, type Run } from "./runs.ts";

/** Everything that is not ours goes through here, so that it can never become HTML. */
const text = (value: string | number): string =>
  String(value).replaceAll(/[&<>"']/g, (character) => `&#${character.codePointAt(0)};`);

const day = (date: string) =>
  new Date(date).toLocaleDateString("en-GB", {
    day: "numeric",
    month: "short",
    year: "numeric",
    timeZone: "UTC",
  });
const minutes = (seconds: number) => `${(seconds / 60).toFixed(1)} min`;

/** `good` counts only when the job was fine too, because a job that stopped halfway has cases that passed. */
function describe({ job, passed, failed, skipped }: Result): { good: boolean; says: string } {
  const cases = [
    failed > 0 ? `${failed} failed` : "",
    passed > 0 ? `${passed} passed` : "",
    skipped > 0 ? `${skipped} skipped` : "",
  ]
    .filter(Boolean)
    .join(", ");
  // A job that ran can also leave nothing, for example when the search found a secret in its files.
  if (!cases)
    return { good: false, says: job === "skipped" || job === "missing" ? "Did not run" : "No results" };
  if (failed > 0 || job === "success") return { good: failed === 0, says: cases };
  return { good: false, says: `Stopped early, ${cases}` };
}

function badge(result: Result): string {
  const { good, says } = describe(result);
  const time = result.seconds > 0 ? `<small>${minutes(result.seconds)}</small>` : "";
  return `<span class="${good ? "good" : "bad"}">${good ? "✓" : "✕"}</span> ${text(says)}${time}`;
}

const origin = (run: Run, repo: string) =>
  `${run.event === "schedule" ? "Every night" : "Started by hand"}, commit <a href="https://github.com/${repo}/commit/${text(run.commit)}">${text(run.commit.slice(0, 7))}</a>`;

const when = ({ date }: Run) =>
  `<time datetime="${text(date)}">${day(date)}, ${text(date.slice(11, 16))} UTC</time>`;

const byMonth = ({ date }: Run) => date.slice(0, 7);

/** One bar for each run. When there are too many, one for each day, and later one for each month. */
function groups(runs: Run[]): [string, Run[]][] {
  const ways = [({ number }: Run) => `Run ${number}`, ({ date }: Run) => day(date), byMonth];
  const way = ways.find((key) => new Set(runs.map((run) => key(run))).size <= 60) ?? byMonth;
  return [...Map.groupBy(runs, (run) => way(run))];
}

interface Bar {
  label: string;
  says: string;
  value: number;
  /** The part of the bar on top, in red. It shows a little also for 0, or a run that could not start would look like no run. */
  bad?: number | undefined;
}

function chart(title: string, bars: Bar[], unit: string): string {
  const top = Math.max(1, Math.ceil(Math.max(...bars.map(({ value, bad = 0 }) => value + bad))));
  const piece = (kind: string, value: number) =>
    `<i class="${kind}" style="height:${((value / top) * 100).toFixed(2)}%"></i>`;
  const columns = bars.map(({ label, says, value, bad }) => {
    const pieces = (bad === undefined ? "" : piece("bad", bad)) + (value > 0 ? piece("normal", value) : "");
    return `<li title="${text(`${label}: ${says}`)}">${pieces}</li>`;
  });
  return `<figure>
<figcaption>${text(title)}</figcaption>
<div class="plot"><span>${top} ${text(unit)}</span><ol>${columns.join("")}</ol></div>
<div class="ends"><span>${text(bars[0]?.label ?? "")}</span><span>${text(bars.at(-1)?.label ?? "")}</span></div>
</figure>`;
}

const average = (values: number[]) => values.reduce((sum, value) => sum + value, 0) / values.length;

function charts(runs: Run[]): string {
  const grouped = groups(runs);
  return platforms
    .map(({ id, name }) => {
      const each = grouped.map(([label, group]) => ({
        label,
        results: group.map((run) => run.platforms[id]),
      }));
      const cases = each.map(({ label, results }): Bar => {
        const [only] = results;
        const good = results.filter((result) => describe(result).good).length;
        const failed = average(results.map((result) => result.failed));
        return {
          label,
          says:
            only && results.length === 1
              ? describe(only).says
              : `${good} of ${results.length} runs were fine`,
          value: average(results.map(({ passed }) => passed)),
          bad: good < results.length ? failed : undefined,
        };
      });
      const times = each.map(({ label, results }): Bar => {
        const value = average(results.map(({ seconds }) => seconds)) / 60;
        return { label, says: `${value.toFixed(1)} minutes`, value };
      });
      return `<section class="card"><h3>${name}</h3>
${chart("Cases in a run", cases, "cases")}
${chart("Time of a run", times, "min")}
</section>`;
    })
    .join("\n");
}

function numbers(runs: Run[]): string {
  const rows = platforms.map(({ id, name }) => {
    const results = runs.map((run) => run.platforms[id]);
    const sum = (key: "passed" | "failed" | "seconds") =>
      results.reduce((total, result) => total + result[key], 0);
    const good = results.filter((result) => describe(result).good).length;
    return `<tr><th scope="row">${name}</th><td>${good} of ${runs.length}</td><td>${sum("passed").toLocaleString("en")}</td><td>${sum("failed").toLocaleString("en")}</td><td>${minutes(sum("seconds") / runs.length)}</td></tr>`;
  });
  return `<div class="scroll"><table class="numbers">
<thead><tr><th scope="col">Platform</th><th scope="col">Runs without a problem</th><th scope="col">Cases passed</th><th scope="col">Cases failed</th><th scope="col">Average time</th></tr></thead>
<tbody>${rows.join("")}</tbody></table></div>`;
}

function row(run: Run, repo: string, reports: Set<number>): string {
  const cells = platforms.map(({ id }) => `<td>${badge(run.platforms[id])}</td>`);
  const report = reports.has(run.number) ? `<a href="${run.number}/">Allure report</a>` : "";
  return `<tr><th scope="row"><a href="https://github.com/${repo}/actions/runs/${run.id}">${run.number}</a></th>
<td>${when(run)}<small>${origin(run, repo)}</small></td>${cells.join("")}<td>${report}</td></tr>`;
}

const style = `
:root { color-scheme: light dark; --page: light-dark(#f9f9f9, #0b0b0b); --card: light-dark(#fff, #191919);
  --ink: light-dark(#191919, #efefef); --quiet: light-dark(#666, #9c9c9c); --line: light-dark(#e7e7e7, #303030);
  --normal: light-dark(#257de0, #338ced); --bad: #dc3c3d; --link: light-dark(#1b64be, #6aabf1);
  --good-ink: light-dark(#006c10, #53c556); --bad-ink: light-dark(#b32425, #f08a8a); }
* { box-sizing: border-box; }
body { margin: 0 auto; max-width: 68rem; padding: 2rem 1rem 4rem; background: var(--page); color: var(--ink);
  font: 1rem/1.5 system-ui, -apple-system, "Segoe UI", sans-serif; }
h1 { font-size: 1.75rem; margin: 0; } h2 { font-size: 1.25rem; margin: 2.5rem 0 .75rem; } h3 { font-size: 1rem; margin: 0; }
a { color: var(--link); } p { margin: .25rem 0 1rem; }
small { display: block; color: var(--quiet); font-size: .8125rem; }
.quiet { color: var(--quiet); }
.card { background: var(--card); border: 1px solid var(--line); border-radius: .75rem; padding: 1.25rem; }
.good { color: var(--good-ink); } .bad { color: var(--bad-ink); } .good, .bad { font-weight: 700; }
.charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 22rem), 1fr)); gap: 1rem; margin-top: 1rem; }
figure { margin: 1rem 0 0; } figcaption { font-size: .875rem; }
.plot { position: relative; border-bottom: 1px solid var(--quiet); padding-top: 1.25rem; } .plot span { position: absolute; top: 0; left: 0; }
.plot span, .ends, .legend { color: var(--quiet); font-size: .75rem; } .ends { display: flex; justify-content: space-between; }
.plot ol { display: flex; justify-content: space-between; gap: 2px; height: 6rem; margin: 0; padding: 0; list-style: none; border-top: 1px solid var(--line); }
.plot li { flex: 1 1 0; max-width: 24px; display: flex; flex-direction: column; justify-content: flex-end; gap: 2px; }
.plot li:hover { background: var(--line); }
.plot i { min-height: 3px; } .plot i:first-child { border-radius: 4px 4px 0 0; } i.normal, .legend i { background: var(--normal); } i.bad, .legend i.bad { background: var(--bad); }
.legend i { display: inline-block; width: .625rem; height: .625rem; border-radius: 2px; margin: 0 .25rem 0 .75rem; }
.scroll { overflow-x: auto; background: var(--card); border: 1px solid var(--line); border-radius: .75rem; }
table { border-collapse: collapse; width: 100%; font-size: .9375rem; }
th, td { text-align: left; vertical-align: top; padding: .625rem 1rem; border-top: 1px solid var(--line); font-variant-numeric: tabular-nums; }
thead th { border-top: 0; color: var(--quiet); font-weight: 400; font-size: .8125rem; } tbody th { font-weight: 600; }
.runs td { white-space: nowrap; }`;

const page = (title: string, body: string) => `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src 'self'; style-src 'unsafe-inline'">
<link rel="icon" href="../icon.png">
<title>${title}</title>
<style>${style}</style>
</head>
<body>
${body}
</body>
</html>
`;

/** `reports` has the numbers of the runs whose report is still there. */
export function listPage(runs: Run[], repo: string, reports: Set<number>): string {
  const title = "Andromeda Report, all runs";
  const heading = "<h1>Galaxy Access, all test runs</h1>";
  if (runs.length === 0) return page(title, `${heading}<p>No run yet.</p>`);
  // shortcut: every run is one row. Split it by year when the page gets over 2 MB, after about 10 years.
  const rows = runs.toReversed().map((run) => row(run, repo, reports));
  const heads = ["Run", "Started", ...platforms.map(({ name }) => name), "Report"];
  return page(
    title,
    `${heading}
<p class="quiet">All cases on <code>main</code>, on a test store with made-up customers. <a href="https://github.com/${repo}">The tests are on GitHub.</a></p>
<h2>All ${runs.length} runs in numbers</h2>
${numbers(runs)}
<div class="charts">${charts(runs)}</div>
<p class="legend"><i style="margin-left:0"></i>Passed, or the time <i class="bad"></i>Failed, or no results. The mouse shows the numbers of a bar.</p>
<h2>Every run, newest first</h2>
<p class="quiet">The newest ${reports.size} still have their <a href="https://allurereport.org">Allure report</a>, with every step and the videos. An old report goes away, but its numbers stay.</p>
<div class="scroll"><table class="runs"><thead><tr>${heads.map((head) => `<th scope="col">${head}</th>`).join("")}</tr></thead>
<tbody>${rows.join("\n")}</tbody></table></div>`,
  );
}

/** Lets a page load only from our own address. */
export function onlyOurs(html: string): string {
  const start = /<head>|<meta charset="utf-8">/i;
  if (!start.test(html)) throw new Error("This page has no <head>. Look at onlyOurs in page.ts.");
  const policy = `<meta http-equiv="Content-Security-Policy" content="default-src 'self' 'unsafe-inline' 'unsafe-eval' data: blob:">`;
  return html.replace(start, (found) => `${found}\n${policy}`);
}

/** Makes a page of Allure ours: the title, the icon, a link to the list of all runs, and nothing from another website. */
export function makeOurs(html: string, run: number): string {
  // A report is the newest one only until the next run. So it looks where the first page goes, instead of knowing it.
  const title = `<title>Andromeda Report, run ${run}</title>
<script>fetch("../../").then((page) => page.text()).then((page) => { if (page.includes("url=runs/${run}/")) document.title = "Andromeda Report"; })</script>`;
  const allRuns = `<a href="../" style="position:fixed;left:36%;bottom:10px;font:14px system-ui">All runs</a>`;
  const changes: [RegExp, string][] = [
    [/<title>[^<]*<\/title>/, title],
    [/<link rel="icon"[^>]*>/, '<link rel="icon" href="../../icon.png">'],
    // Google Analytics of Allure, which has no option to switch it off. It would tell Google the address of our report.
    [/<script async src="https:\/\/www\.googletagmanager\.com[^]*?<\/script>\s*<script>[^]*?<\/script>/, ""],
    [/<\/body>/, `${allRuns}</body>`],
  ];
  return changes.reduce((result, [from, to]) => {
    if (!from.test(result)) {
      throw new Error(`The page of Allure has no ${from.source} any more. Look at makeOurs in page.ts.`);
    }
    return result.replace(from, () => to);
  }, onlyOurs(html));
}

/** The first page of the site. It opens the report of the newest run, or the list, which says why that run has none. */
export function openNewest(newest: number | undefined, reports: number[]): string {
  const place = newest !== undefined && reports.includes(newest) ? `runs/${newest}/` : "runs/";
  return `<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<meta http-equiv="refresh" content="0; url=${place}">
<link rel="icon" href="icon.png">
<title>Andromeda Report</title>
<a href="${place}">Open the newest report</a>
</html>
`;
}
