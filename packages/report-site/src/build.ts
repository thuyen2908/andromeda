// Makes the report of every new full run, and the list of all runs, in reports/site/upload.
// It needs what `bucket.ts download` got from the bucket, for the list and for the history of each case. .github/workflows/publish-reports.yml starts it after every run of "Tests".
import {
  cpSync,
  existsSync,
  globSync,
  mkdirSync,
  readFileSync,
  renameSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { createRequire } from "node:module";
import { availableParallelism } from "node:os";
import { basename, dirname, join, resolve } from "node:path";

import { execa } from "execa";

import { dashboardPage, readCounts, readFeatures } from "./dashboard.ts";
import { firstPage, listPage, onlyOurs, reportPage } from "./page.ts";
import {
  addRun,
  type Artifact,
  countResults,
  currentResults,
  type History,
  isWorthARecord,
  type Job,
  readRun,
  reportsToKeep,
  type Run,
  runsToAdd,
  secretsIn,
  type WorkflowRun,
} from "./runs.ts";

const root = resolve(import.meta.dirname, "../../..");
const app = join(root, "apps/galaxy-access");
const repo = process.env["GITHUB_REPOSITORY"] ?? "thuyen2908/andromeda";
/** Where the bucket is online, such as https://andromeda-reports.name.workers.dev/ */
const address = process.env["REPORTS_ADDRESS"] ?? "http://localhost:8787/";

const folder = join(root, "reports/site");
/** What the bucket has already: all records, and the history of the reports that are there. */
const state = join(folder, "state");
const results = join(folder, "results");
/** What goes to the bucket, with the same paths. */
const upload = join(folder, "upload");

// The task in mise.toml passes them. No other program that starts here gets them.
const secretNames = [
  "STAGING_WEB_URL",
  "STAGING_WEB_USERNAME",
  "STAGING_WEB_PASSWORD",
  "STAGING_PORTAL_URL",
  "STAGING_PORTAL_USERNAME",
  "STAGING_PORTAL_PASSWORD",
];
const secrets = Object.fromEntries(
  secretNames.map((name) => {
    const value = process.env[name];
    if (!value)
      throw new Error(`${name} is missing, so nobody can search for it. Use mise run report:build.`);
    delete process.env[name];
    return [name, value];
  }),
);
const { GH_TOKEN: _token, FNOX_AGE_KEY: _key, ...safeEnv } = process.env;

const filesIn = (place: string): string[] =>
  globSync(join(place, "**/*"), { withFileTypes: true })
    .filter((file) => file.isFile())
    .map((file) => join(file.parentPath, file.name));

function findSecrets(place: string): string[] {
  const found = filesIn(place).flatMap((file) => secretsIn(readFileSync(file), secrets));
  return [...new Set(found)];
}

/** An error of GitHub stops everything, so that it never looks like "nothing there". */
async function github<Answer>(path: string): Promise<Answer[]> {
  const { stdout } = await execa("gh", ["api", "--paginate", "--slurp", `repos/${repo}/${path}`]);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- GitHub documents these fields
  return JSON.parse(stdout) as Answer[];
}

/** GitHub repeats no run that is older than 30 days, and keeps its results for 7 more. */
async function finishedRuns(): Promise<WorkflowRun[]> {
  const since = new Date(Date.now() - 37 * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
  const query = `branch=main&status=completed&created=>=${since}&per_page=100`;
  const pages = await github<{ workflow_runs: WorkflowRun[] }>(`actions/workflows/tests.yml/runs?${query}`);
  return pages.flatMap(({ workflow_runs }) => workflow_runs);
}

/** Playwright records WebM. As MP4, a video is about 8 times smaller, and the report plays it too. */
async function makeVideosSmaller(place: string): Promise<void> {
  const videos = filesIn(place).filter((file) => file.endsWith(".webm"));
  const smaller = new Map<string, string>();
  const next = async (): Promise<void> => {
    const video = videos.pop();
    if (!video) return;
    const mp4 = video.replace(/\.webm$/, ".mp4");
    const options = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "28", "-r", "12"];
    const { failed } = await execa(
      "ffmpeg",
      [
        "-loglevel",
        "error",
        "-y",
        "-i",
        video,
        ...options,
        "-pix_fmt",
        "yuv420p",
        "-movflags",
        "+faststart",
        "-an",
        mp4,
      ],
      { reject: false, extendEnv: false, env: safeEnv },
    );
    // A test that was stopped can leave a broken video. Then the report shows it as it is.
    if (!failed) {
      smaller.set(basename(video), basename(mp4));
      rmSync(video);
    }
    await next();
  };
  // Each one uses more than one processor.
  await Promise.all(Array.from({ length: Math.max(1, availableParallelism() / 2) }, () => next()));

  for (const file of filesIn(place).filter((name) => name.endsWith("-result.json"))) {
    const before = readFileSync(file, "utf8");
    const after = before.replaceAll(/"[^"]+\.webm"/g, (name) => {
      const mp4 = smaller.get(name.slice(1, -1));
      return mp4 ? `"${mp4}"` : name;
    });
    // A case has one video, so the type fits when its name has changed.
    if (after !== before) writeFileSync(file, after.replaceAll('"video/webm"', '"video/mp4"'));
  }
}

/** The viewer of Playwright, in a folder of its version, because a browser keeps its files for a year. */
const viewer = findViewer();

function findViewer(): { folder: string; version: string } {
  // Playwright's parts bring each other, so each one knows where the next one is.
  const packages = ["@playwright/test", "playwright", "playwright-core"];
  const file = packages.reduce(
    (from, name) => createRequire(from).resolve(`${name}/package.json`),
    join(app, "package.json"),
  );
  const { version }: { version: string } = JSON.parse(readFileSync(file, "utf8"));
  return { folder: join(dirname(file), "lib/vite/traceViewer"), version };
}

/** Puts a link to its trace on every failed case. It opens on our own site, so the trace goes to nobody else. */
async function linkTraces(from: string, parts: string[], number: number): Promise<void> {
  for (const part of parts) {
    const traces = join(from, part, "traces");
    if (!existsSync(`${traces}.tar.age`)) continue;
    // oxlint-disable-next-line no-await-in-loop -- there are only a few parts
    await execa("node", [join(import.meta.dirname, "seal.ts"), "open", traces]);
    rmSync(`${traces}.tar.age`);
    for (const file of globSync("*.zip", { cwd: traces })) {
      const place = join(from, part, "results", `${basename(file, ".zip")}-result.json`);
      if (!existsSync(place)) continue;
      const result: { links?: object[] } = JSON.parse(readFileSync(place, "utf8"));
      const url = new URL(`trace/${viewer.version}/index.html`, address);
      url.searchParams.set("trace", new URL(`runs/${number}/traces/${file}`, address).href);
      result.links = [...(result.links ?? []), { name: "Open the trace", type: "link", url: url.href }];
      writeFileSync(place, JSON.stringify(result));
      mkdirSync(join(from, "traces"), { recursive: true });
      cpSync(join(traces, file), join(from, "traces", file));
    }
  }
}

/** Joins the results of all parts, with the history of the runs before. Returns the line of this run in that history. */
async function makeReport(run: WorkflowRun, parts: string[]): Promise<History> {
  const number = run.run_number;
  const from = join(results, `${number}`);
  const history = join(from, "history.jsonl");
  const before = reports()
    .filter((other) => other < number)
    .toReversed()
    .map((other) => `${readFileSync(historyOf(other), "utf8").trim()}\n`);
  writeFileSync(history, before.join(""));

  for (const part of parts) nameFeatures(join(from, part, "results"));
  await execa(
    "allure",
    [
      "generate",
      "--config",
      join(app, "allurerc.mjs"),
      "--cwd",
      from,
      "--output",
      join(from, "report"),
      "--name",
      `Galaxy Access, run ${number}`,
      "--history-base-url",
      new URL(`runs/${number}/`, address).href,
      ...parts.map((part) => `${part}/results`),
    ],
    {
      cwd: app,
      preferLocal: true,
      localDir: app,
      extendEnv: false,
      // Allure shows the commit and the links that it reads from here. They have to be those of the tests, not of this run.
      env: {
        ...safeEnv,
        ALLURE_HISTORY: history,
        // Otherwise it asks git, and shows the newest commit of `main`.
        GIT_DIR: join(from, "no-git"),
        GITHUB_ACTIONS: "true",
        GITHUB_SERVER_URL: "https://github.com",
        GITHUB_REPOSITORY: repo,
        GITHUB_WORKFLOW: "Tests",
        GITHUB_JOB: "report",
        GITHUB_RUN_ID: `${run.id}`,
        GITHUB_RUN_NUMBER: `${number}`,
        GITHUB_SHA: run.head_sha,
        GITHUB_HEAD_REF: "",
        GITHUB_BASE_REF: "",
        GITHUB_REF: "refs/heads/main",
        GITHUB_REF_NAME: "main",
        GITHUB_EVENT_PATH: "",
      },
    },
  );

  const report = join(from, "report/awesome");
  const start = join(report, "index.html");
  writeFileSync(start, reportPage(readFileSync(start, "utf8"), number));

  const lines = readFileSync(history, "utf8").trim().split("\n");
  const line = lines.at(-1) ?? "";
  writeFileSync(join(report, "history.json"), line);
  if (existsSync(join(from, "traces")))
    cpSync(join(from, "traces"), join(report, "traces"), { recursive: true });
  mkdirSync(join(upload, "runs"), { recursive: true });
  renameSync(report, join(upload, `runs/${number}`));

  // A run can also be older than the newest one, when it took longer or was repeated.
  if (runs.every((other) => other.number <= number)) {
    rmSync(join(upload, "dashboard"), { recursive: true, force: true });
    renameSync(join(from, "report/dashboard"), join(upload, "dashboard"));
    newestHistory = lines;
  }
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the pinned Allure version
  return JSON.parse(line) as History;
}

/** Adds the label that the charts of Allure group by. Playwright writes "Feature: Logs" of a spec only into `subSuite`. */
function nameFeatures(place: string): void {
  for (const file of globSync(join(place, "*-result.json"))) {
    const result: { labels: { name: string; value: string }[] } = JSON.parse(readFileSync(file, "utf8"));
    const value = result.labels.find(({ name }) => name === "subSuite")?.value;
    if (!value) continue;
    result.labels.push({ name: "feature", value });
    writeFileSync(file, JSON.stringify(result));
  }
}

/** How many cases each feature should have. The owner adds cases in a sheet, and one tab of it gives out only these numbers. */
async function countsOfSheet(): Promise<Map<string, number>> {
  const sheet = process.env["CASE_COUNTS_ADDRESS"];
  if (!sheet) return new Map();
  try {
    const answer = await fetch(sheet, { signal: AbortSignal.timeout(20_000) });
    if (!answer.ok) throw new Error(`It answered ${answer.status}.`);
    return readCounts(await answer.text());
  } catch (error) {
    // Only the totals of "Progress" depend on it, so the reports go online anyway.
    console.log(
      `::warning::The sheet with the cases gave no counts, so the table in overview.md counts. ${String(error)}`,
    );
    return new Map();
  }
}

/** Comes after all runs are added, because it shows the numbers of every run. */
async function makeDashboard(): Promise<void> {
  const place = join(upload, "dashboard");
  if (!existsSync(place)) return;
  const page = join(place, "index.html");
  const charts = readFileSync(join(place, "widgets/charts.json"), "utf8");
  const [, newestTime] =
    /"timestamp":([\d.]+),"name":"current"|"id":"current","timestamp":([\d.]+)/
      .exec(charts)
      ?.filter(Boolean) ?? [];
  const features = readFeatures(readFileSync(join(app, "overview.md"), "utf8"), await countsOfSheet());
  const data = { runs, history: newestHistory, features, repo, newestTime: Number(newestTime) };
  writeFileSync(page, dashboardPage(readFileSync(page, "utf8"), data));
}

const historyOf = (number: number) =>
  [upload, state]
    .map((place) => join(place, `runs/${number}/history.json`))
    .find((file) => existsSync(file)) ?? "";

/** The history up to the run that the dashboard shows. */
let newestHistory: string[] = [];

/** All full runs so far, with those that this publish adds. */
let runs: Run[] = [];

const reports = (): number[] => reportsToKeep(runs, (number) => historyOf(number) !== "");

async function describeRun(run: WorkflowRun): Promise<Run | undefined> {
  const number = run.run_number;
  const jobs = (await github<{ jobs: Job[] }>(`actions/runs/${run.id}/jobs?per_page=100`)).flatMap(
    (page) => page.jobs,
  );
  if (!isWorthARecord(jobs)) return undefined;
  const all = (
    await github<{ artifacts: Artifact[] }>(`actions/runs/${run.id}/artifacts?per_page=100`)
  ).flatMap(({ artifacts }) => artifacts);
  const files = currentResults(all, jobs);
  if (files.some(({ expired }) => expired)) {
    // Without its results it would look like a run where nothing passed.
    console.log(`Run ${number} is left out, because GitHub has already removed its results.`);
    return undefined;
  }

  const from = join(results, `${number}`);
  // When a run has two files with the same name, `gh` takes the newest.
  await Promise.all(
    files.map(({ name }) =>
      execa("gh", ["run", "download", `${run.id}`, "-R", repo, "-n", name, "-D", join(from, name)]),
    ),
  );
  const found = findSecrets(from);
  let history: History | undefined;
  if (found.length > 0) {
    console.log(`::error::The report of run ${number} stays private, because it holds ${found.join(", ")}.`);
  } else if (files.length > 0) {
    await makeVideosSmaller(from);
    // A part without a case leaves no results.
    const parts = files.map(({ name }) => name).filter((name) => existsSync(join(from, name, "results")));
    await linkTraces(from, parts, number);
    history = await makeReport(run, parts);
  }
  return {
    number,
    id: run.id,
    attempt: run.run_attempt,
    date: run.run_started_at,
    event: run.event,
    commit: run.head_sha,
    hasReport: history !== undefined,
    platforms: countResults(jobs, history),
  };
}

if (!existsSync(join(state, "downloaded")))
  throw new Error("First get what the bucket has: mise run report:download");
for (const place of [results, upload]) {
  rmSync(place, { recursive: true, force: true });
  mkdirSync(place, { recursive: true });
}

for (const file of globSync("records/*.json", { cwd: state })) {
  runs = addRun(runs, readRun(readFileSync(join(state, file), "utf8")));
}
for (const run of runsToAdd(await finishedRuns(), runs, repo)) {
  // oxlint-disable-next-line no-await-in-loop -- the history of each report needs the one before it
  const record = await describeRun(run);
  if (!record) continue;
  runs = addRun(runs, record);
  mkdirSync(join(upload, "records"), { recursive: true });
  writeFileSync(join(upload, `records/${record.number}.json`), JSON.stringify(record));
  console.log(`Added run ${record.number}.`);
}

mkdirSync(join(upload, "runs"), { recursive: true });
writeFileSync(join(upload, "runs/index.html"), listPage(runs, repo, new Set(reports())));
await makeDashboard();
for (const picture of ["icon.png", "xsofts.webp", "andromeda.webp"]) {
  cpSync(join(import.meta.dirname, picture), join(upload, picture));
}
const place = join(upload, "trace", viewer.version);
cpSync(viewer.folder, place, { recursive: true });
writeFileSync(join(place, "index.html"), onlyOurs(readFileSync(join(place, "index.html"), "utf8")));
// Not for the bucket. It tells `bucket.ts` which reports to leave there.
writeFileSync(join(upload, "keep.json"), JSON.stringify(reports()));
writeFileSync(join(upload, "index.html"), firstPage(runs.at(-1)?.number, reports()));

// Everybody can open these files, so the last look is at exactly what goes online.
const found = findSecrets(upload);
if (found.length > 0) throw new Error(`The files hold ${found.join(", ")}, so nothing goes online.`);
console.log(`${runs.length} runs, ${reports().length} reports. They are in ${upload}`);
