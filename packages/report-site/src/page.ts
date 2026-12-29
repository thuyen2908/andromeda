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

function row(run: Run, repo: string, reports: Set<number>): string {
  const cells = platforms.map(({ id }) => `<td>${badge(run.platforms[id])}</td>`);
  const report = reports.has(run.number) ? `<a href="${run.number}/">Allure report</a>` : "";
  return `<tr><th scope="row"><a href="https://github.com/${repo}/actions/runs/${run.id}">${run.number}</a></th>
<td>${when(run)}<small>${origin(run, repo)}</small></td>${cells.join("")}<td>${report}</td></tr>`;
}

const style = `
:root { color-scheme: light dark; --page: light-dark(#f9f9f9, #0b0b0b); --card: light-dark(#fff, #191919);
  --ink: light-dark(#191919, #efefef); --quiet: light-dark(#666, #9c9c9c); --line: light-dark(#e7e7e7, #303030);
  --link: light-dark(#1b64be, #6aabf1);
  --good-ink: light-dark(#006c10, #53c556); --bad-ink: light-dark(#b32425, #f08a8a); }
* { box-sizing: border-box; }
body { margin: 0 auto; max-width: 68rem; padding: 2rem 1rem 4rem; background: var(--page); color: var(--ink);
  font: 1rem/1.5 system-ui, -apple-system, "Segoe UI", sans-serif; }
h1 { font-size: 1.75rem; margin: 0; }
a { color: var(--link); } p { margin: .25rem 0 1rem; }
small { display: block; color: var(--quiet); font-size: .8125rem; }
.quiet { color: var(--quiet); }
.good { color: var(--good-ink); } .bad { color: var(--bad-ink); } .good, .bad { font-weight: 700; }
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
<p class="quiet"><a href="../dashboard/">The dashboard</a> has the charts. The newest runs have a report, with every step and the videos. An old report goes away, but its numbers stay here.</p>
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

/** Makes a page of Allure ours: the title, the icon, our own links, and nothing from another website. */
function makeOurs(html: string, title: string, changes: [RegExp, string][]): string {
  const all: [RegExp, string][] = [
    [/<title>[^<]*<\/title>/, `<title>${title}</title>`],
    // Google Analytics of Allure, which has no option to switch it off. It would tell Google the address of our report.
    [/<script async src="https:\/\/www\.googletagmanager\.com[^]*?<\/script>\s*<script>[^]*?<\/script>/, ""],
    ...changes,
  ];
  return all.reduce((result, [from, to]) => {
    if (!from.test(result)) {
      throw new Error(`The page of Allure has no ${from.source} any more. Look at makeOurs in page.ts.`);
    }
    return result.replace(from, () => to);
  }, onlyOurs(html));
}

const icon = /<link rel="icon"[^>]*>/;
/** Where the link "Back to overview" of Allure leads. */
const overview = /"overviewHref":"[^"]*"/;

export const reportPage = (html: string, run: number): string =>
  makeOurs(html, `Andromeda Report, run ${run}`, [
    [icon, '<link rel="icon" href="../../icon.png">'],
    [overview, '"overviewHref":"../../"'],
  ]);

/** `times` says when each run was, because Allure names a run only by its date, and a day has several. */
export function dashboardPage(html: string, newest: number, times: Map<number, number>): string {
  // When a new version of Allure writes the date in another way, the date comes back, and nothing breaks.
  const names = `<script>{
  const runs = ${JSON.stringify(Object.fromEntries(times))};
  const { get } = Object.getOwnPropertyDescriptor(Intl.DateTimeFormat.prototype, "format");
  Object.defineProperty(Intl.DateTimeFormat.prototype, "format", { get() {
    const format = get.call(this);
    return (time) => runs[time] ? "Run " + runs[time] + (this.resolvedOptions().hour ? ", " + format(time) : "") : format(time);
  } });
}</script>`;
  // The colors of Allure, so that it follows its switch for light and dark.
  const link = 'style="color:var(--color-link-text)"';
  const links = `<nav style="display:flex;flex-wrap:wrap;gap:.25rem 1.5rem;padding:.75rem 2rem 0;font:1rem/1.5 system-ui;color:var(--color-text-primary)">
<b style="font-weight:600">Andromeda Report</b> <a ${link} href="../runs/${newest}/">Report of run ${newest}, with videos</a> <a ${link} href="../runs/">All runs</a></nav>`;
  return makeOurs(html, "Andromeda Report", [
    [icon, `<link rel="icon" href="../icon.png">\n${names}`],
    [overview, '"overviewHref":""'],
    [/<div id="app">/, `${links}\n<div id="app">`],
  ]);
}

/** The first page of the site. It opens the dashboard, or the list, when the newest run has no report. The list says why. */
export function firstPage(newest: number | undefined, reports: number[]): string {
  const place = newest !== undefined && reports.includes(newest) ? "dashboard/" : "runs/";
  return `<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<meta http-equiv="refresh" content="0; url=${place}">
<link rel="icon" href="icon.png">
<title>Andromeda Report</title>
<a href="${place}">Open the reports</a>
</html>
`;
}
