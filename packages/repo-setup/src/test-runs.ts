// The records of all runs of "Tests", and which of them keep their report on the public page.
// How it works: docs/decisions/evidence-and-reports.md

/** The jobs of "Tests" that test an app. A new platform comes here. */
export const platforms = [
  { id: "web", name: "Web" },
  { id: "android", name: "Android" },
] as const;
export type Platform = (typeof platforms)[number]["id"];

/** GitHub allows 1 GB for the whole site. */
const most = { reports: 30, bytes: 800_000_000 };

/** How a job ended, in the words of GitHub. */
export type Conclusion =
  | "success"
  | "failure"
  | "cancelled"
  | "skipped"
  | "timed_out"
  | "neutral"
  | "action_required";

export interface Result {
  /** It can fail although no case failed, for example when it stopped halfway. */
  job: Conclusion | "missing";
  passed: number;
  failed: number;
  skipped: number;
  seconds: number;
}

/** One line in `runs.jsonl`. It stays forever, so keep it small, and only add fields that old lines may miss. */
export interface Run {
  number: number;
  /** The number in its address on GitHub. */
  id: number;
  attempt: number;
  date: string;
  event: WorkflowRun["event"];
  title: string;
  branch: string;
  commit: string;
  pullRequest?: number;
  platforms: Record<Platform, Result>;
  /** Missing when the run left nothing to show. `from` is the run of "Publish reports" that keeps the file. */
  report?: { from: number; bytes: number };
}

export function readRuns(lines: string): Run[] {
  return lines
    .split("\n")
    .filter((line) => line.trim() !== "")
    .map((line, index) => {
      // Only our own script writes this file, so a short look finds a line that somebody broke by hand.
      const run: Run = JSON.parse(line);
      if (!run.number || !run.id || !run.date || !platforms.every(({ id }) => run.platforms?.[id])) {
        throw new Error(`Line ${index + 1} of runs.jsonl is no record of a run. Repair it in the branch.`);
      }
      return run;
    });
}

export const writeRuns = (runs: Run[]): string => runs.map((run) => `${JSON.stringify(run)}\n`).join("");

/** In the order of their numbers, whichever finished first. A repeated run replaces its older record. */
export function addRun(runs: Run[], run: Run): Run[] {
  return [...runs.filter(({ number }) => number !== run.number), run].toSorted((a, b) => a.number - b.number);
}

/** The newest runs that keep their report. Older ones keep only their record. */
export function runsWithReport(runs: Run[], limit = most): Run[] {
  const kept: Run[] = [];
  let bytes = 0;
  for (const run of runs.toReversed()) {
    if (!run.report) continue;
    bytes += run.report.bytes;
    if (kept.length === limit.reports || bytes > limit.bytes) break;
    kept.push(run);
  }
  return kept;
}

/** What GitHub says about a run of a workflow. */
export interface WorkflowRun {
  id: number;
  run_number: number;
  run_attempt: number;
  /** The ways to start "Tests". */
  event: "pull_request" | "workflow_dispatch";
  head_branch: string;
  head_sha: string;
  display_title: string;
  run_started_at: string;
  head_repository: { full_name: string } | null;
}

/**
 * The finished runs that have no record yet, the oldest first. Every publish looks for all of them,
 * so none is lost when two finish together or when a publish fails.
 */
export function runsToAdd(finished: WorkflowRun[], runs: Run[], repo: string): WorkflowRun[] {
  // Before run 45 the way of filming still changed, and nobody checked those videos for a public page.
  const first = 45;
  const attempts = new Map(runs.map(({ number, attempt }) => [number, attempt]));
  return finished
    .filter(
      ({ run_number, run_attempt, head_repository }) =>
        run_number >= first &&
        run_attempt > (attempts.get(run_number) ?? 0) &&
        // A pull request from a copy of this repo can change "Tests" and leave any file there.
        head_repository?.full_name === repo,
    )
    .toSorted((a, b) => a.run_number - b.run_number);
}

/** A file that a run left on GitHub. */
export interface Artifact {
  name: string;
  created_at: string;
  /** GitHub has removed it, because it was too old. */
  expired: boolean;
}

/**
 * The results of the newest attempt. A repeated run still lists the files of the attempts before.
 * A job that was not repeated keeps the time of its start, so its file still counts.
 */
export const currentResults = (files: Artifact[], jobs: Job[]): Artifact[] =>
  platforms.flatMap(({ id }) => {
    const start = jobs.find(({ name }) => name === id)?.started_at;
    const ofJob = files.filter(({ name, created_at }) => name === id && start && created_at >= start);
    return ofJob.toSorted((one, other) => one.created_at.localeCompare(other.created_at)).slice(-1);
  });

export interface Job {
  name: string;
  conclusion: Conclusion | null;
  started_at: string;
  completed_at: string;
}

/** The part of a line in Allure's history that we count. */
export interface History {
  testResults: Record<string, { status: string; labels?: { name: string; value?: string }[] }>;
}

export function countResults(jobs: Job[], history?: History): Record<Platform, Result> {
  const count = (platform: Platform): Result => {
    const job = jobs.find(({ name }) => name === platform);
    const statuses = Object.values(history?.testResults ?? {})
      .filter(({ labels }) => labels?.some(({ name, value }) => name === "platform" && value === platform))
      .map(({ status }) => status);
    const passed = statuses.filter((status) => status === "passed").length;
    const failed = statuses.filter((status) => status === "failed" || status === "broken").length;
    const time = job ? Date.parse(job.completed_at) - Date.parse(job.started_at) : 0;
    return {
      job: job?.conclusion ?? "missing",
      passed,
      failed,
      skipped: statuses.length - passed - failed,
      seconds: Math.max(0, Math.round(time / 1000)),
    };
  };
  return { web: count("web"), android: count("android") };
}

/** "Tests" joins the results also when a platform failed, but not when a newer push cancelled the run. */
export const isWorthARecord = (jobs: Job[]): boolean =>
  jobs.some(
    ({ name, conclusion }) => name === "report" && (conclusion === "success" || conclusion === "failure"),
  );

/** The names of the secrets that a text holds, also an address without its https, or a value as JSON or a link writes it. */
export function secretsIn(text: string, secrets: Record<string, string>): string[] {
  const searched = text.toLowerCase();
  return Object.entries(secrets)
    .filter(([, value]) => {
      const plain = URL.canParse(value) ? new URL(value).host || value : value;
      const forms = [plain, JSON.stringify(plain).slice(1, -1), encodeURIComponent(plain)];
      return forms.some((form) => searched.includes(form.toLowerCase()));
    })
    .map(([name]) => name);
}
