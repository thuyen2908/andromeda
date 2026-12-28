// Builds the public page with the reports of "Tests" in reports/pages. It only reads from GitHub.
// .github/workflows/publish-reports.yml starts it after every run, and puts the result online.
import {
  cpSync,
  existsSync,
  globSync,
  mkdirSync,
  readFileSync,
  rmSync,
  statSync,
  writeFileSync,
} from "node:fs";
import { join, resolve } from "node:path";

import { execa } from "execa";

import { missingPage, startPage } from "./test-runs-page.ts";
import {
  addRun,
  type Artifact,
  countResults,
  currentResults,
  type History,
  isWorthARecord,
  type Job,
  platforms,
  readRuns,
  type Run,
  runsToAdd,
  runsWithReport,
  secretsIn,
  type WorkflowRun,
  writeRuns,
} from "./test-runs.ts";

const root = resolve(import.meta.dirname, "../../..");
const app = join(root, "apps/galaxy-access");
const repo = process.env["GITHUB_REPOSITORY"] ?? "thuyen2908/andromeda";
const [owner = "", project = ""] = repo.split("/");
const address = `https://${owner}.github.io/${project}/`;

/** The branch `test-runs`, which holds only this file. */
const records = join(root, "reports/records/runs.jsonl");
const folder = join(root, "reports/pages");
const results = join(folder, "results");
const kept = join(folder, "kept");
const added = join(folder, "new");
const site = join(folder, "site");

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
      throw new Error(`${name} is missing, so nobody can search for it. Use mise run report:pages.`);
    delete process.env[name];
    return [name, value];
  }),
);

async function github<Answer>(path: string): Promise<Answer> {
  const { stdout } = await execa("gh", ["api", `repos/${repo}/${path}`]);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- GitHub documents these fields
  return JSON.parse(stdout) as Answer;
}

async function filesOf(run: number): Promise<Artifact[]> {
  const path = `actions/runs/${run}/artifacts?per_page=100`;
  return (await github<{ artifacts: Artifact[] }>(path)).artifacts;
}

/** An error of GitHub stops everything, so that it never looks like "no file". */
async function download(run: number, files: Artifact[], to: string): Promise<void> {
  await Promise.all(
    files
      .filter(({ expired }) => !expired)
      .map(({ name }) =>
        execa("gh", ["run", "download", `${run}`, "-R", repo, "-n", name, "-D", join(to, name)]),
      ),
  );
}

/** The reports that are already public, for the page and for the history of each case. */
async function downloadKept(runs: Run[]): Promise<void> {
  const groups = Map.groupBy(runsWithReport(runs), ({ report }) => report?.from ?? 0);
  await Promise.all(
    [...groups].map(async ([from, group]) => {
      const to = join(folder, "download", `${from}`);
      const files = (await filesOf(from)).filter(({ name }) => name.startsWith("reports-"));
      await download(from, files, to);
      // Only these numbers, because a repeated run also has an older report in another place.
      for (const { number } of group) {
        for (const file of files.map(({ name }) => name).toSorted()) {
          const report = join(to, file, `${number}`);
          if (existsSync(report)) cpSync(report, join(kept, `${number}`), { recursive: true });
        }
      }
    }),
  );
}

const reportOf = (run: number) =>
  [added, kept].map((place) => join(place, `${run}`)).find((place) => existsSync(place));

function findSecrets(files: string[]): string[] {
  const found = files.flatMap((file) => secretsIn(readFileSync(file, "utf8"), secrets));
  return [...new Set(found)];
}

/** All of the last 30 days, because GitHub repeats no run that is older. */
async function finishedRuns(): Promise<WorkflowRun[]> {
  const since = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
  const path = `actions/workflows/tests.yml/runs?status=completed&created=>=${since}&per_page=100`;
  const { stdout } = await execa("gh", ["api", "--paginate", "--slurp", `repos/${repo}/${path}`]);
  const pages: { workflow_runs: WorkflowRun[] }[] = JSON.parse(stdout);
  return pages.flatMap(({ workflow_runs }) => workflow_runs);
}

/** By its branch, because GitHub forgets the commit when somebody overwrites the branch. */
async function pullRequestOf({ event, head_branch }: WorkflowRun): Promise<number | undefined> {
  if (event !== "pull_request") return undefined;
  const head = encodeURIComponent(`${owner}:${head_branch}`);
  const [newest] = await github<{ number: number }[]>(`pulls?state=all&head=${head}`);
  return newest?.number;
}

/** Joins the results of all platforms, with the history of the runs before. Returns the line of this run in that history. */
async function makeReport(run: WorkflowRun, runs: Run[], pullRequest?: number): Promise<History> {
  const number = run.run_number;
  const from = join(results, `${number}`);
  const to = join(added, `${number}`);
  const history = join(from, "history.jsonl");
  const before = runsWithReport(runs)
    .filter((other) => other.number < number)
    .toReversed()
    .flatMap((other) => reportOf(other.number) ?? [])
    .map((place) => `${readFileSync(join(place, "history.json"), "utf8").trim()}\n`);
  writeFileSync(history, before.join(""));

  const { GH_TOKEN: _token, FNOX_AGE_KEY: _key, ...env } = process.env;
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
      `${address}runs/${number}/`,
      ...platforms.map(({ id }) => `${id}/results`),
    ],
    {
      cwd: app,
      preferLocal: true,
      localDir: app,
      extendEnv: false,
      // Allure shows the commit and the links that it reads from here. They have to be those of the tests, not of this run.
      env: {
        ...env,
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
        GITHUB_HEAD_REF: run.head_branch,
        GITHUB_BASE_REF: "main",
        GITHUB_REF: pullRequest ? `refs/pull/${pullRequest}/merge` : `refs/heads/${run.head_branch}`,
        GITHUB_REF_NAME: "",
        GITHUB_EVENT_PATH: "",
      },
    },
  );

  const line = readFileSync(history, "utf8").trim().split("\n").at(-1) ?? "";
  const html = readFileSync(join(from, "report/index.html"), "utf8");
  // A robots.txt counts only at the top of a domain, and that one is not ours.
  const hidden = html.replace("<head>", '<head>\n<meta name="robots" content="noindex">');
  if (hidden === html) throw new Error("The report of Allure has no <head>.");
  mkdirSync(to, { recursive: true });
  writeFileSync(join(to, "history.json"), line);
  writeFileSync(join(to, "index.html"), hidden);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the pinned Allure version
  return JSON.parse(line) as History;
}

async function describeRun(run: WorkflowRun, runs: Run[]): Promise<Run | undefined> {
  const number = run.run_number;
  const { jobs } = await github<{ jobs: Job[] }>(`actions/runs/${run.id}/jobs?per_page=100`);
  if (!isWorthARecord(jobs)) return undefined;

  const files = currentResults(await filesOf(run.id), jobs);
  if (files.some(({ expired }) => expired)) {
    // Without its results it would look like a run where nothing passed.
    console.log(`Run ${number} is left out, because GitHub has already removed its results.`);
    return undefined;
  }

  const pullRequest = await pullRequestOf(run);
  const from = join(results, `${number}`);
  await download(run.id, files, from);
  const found = findSecrets(
    globSync(join(from, "**/*"), { withFileTypes: true }).flatMap((file) =>
      file.isFile() ? join(file.parentPath, file.name) : [],
    ),
  );
  let history: History | undefined;
  if (found.length > 0) {
    console.log(`::error::The report of run ${number} stays private, because it holds ${found.join(", ")}.`);
  } else if (files.length > 0) {
    // The results come from a pull request. When they are broken, only this report is missing, and not all newer ones too.
    history = await makeReport(run, runs, pullRequest).catch((error: unknown) => {
      console.log(`::warning::Allure could not read the results of run ${number}. ${String(error)}`);
      return undefined;
    });
  }
  return {
    number,
    id: run.id,
    attempt: run.run_attempt,
    date: run.run_started_at,
    event: run.event,
    title: run.display_title,
    branch: run.head_branch,
    commit: run.head_sha,
    ...(pullRequest ? { pullRequest } : {}),
    platforms: countResults(jobs, history),
    ...(history
      ? {
          report: {
            from: Number(process.env["GITHUB_RUN_ID"] ?? 0),
            bytes: statSync(join(added, `${number}/index.html`)).size,
          },
        }
      : {}),
  };
}

rmSync(folder, { recursive: true, force: true });
for (const place of [results, kept, added, site]) mkdirSync(place, { recursive: true });

let runs = readRuns(readFileSync(records, "utf8"));
const finished = await finishedRuns();
await downloadKept(runs);
let news = 0;
for (const run of runsToAdd(finished, runs, repo)) {
  // oxlint-disable-next-line no-await-in-loop -- the history of each report needs the one before it
  const record = await describeRun(run, runs);
  if (!record) continue;
  runs = addRun(runs, record);
  news++;
  console.log(`Added run ${record.number}${record.report ? "" : ", without a report"}.`);
}

const online = runsWithReport(runs).filter(({ number }) => reportOf(number));
for (const { number } of online) {
  cpSync(join(reportOf(number) ?? "", "index.html"), join(site, `runs/${number}/index.html`), {
    recursive: true,
  });
}
writeFileSync(join(site, "index.html"), startPage(runs, repo, new Set(online.map(({ number }) => number))));
writeFileSync(join(site, "404.html"), missingPage(new URL(address).pathname));
writeFileSync(join(folder, "runs.jsonl"), writeRuns(runs));

// The title of a pull request could hold one too.
const found = findSecrets([join(site, "index.html"), join(folder, "runs.jsonl")]);
if (found.length > 0) throw new Error(`The start page holds ${found.join(", ")}, so nothing goes online.`);

console.log(`${news} new, ${runs.length} runs, ${online.length} reports: ${join(site, "index.html")}`);
