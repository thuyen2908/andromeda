// The records of all full runs, and the rules for them. How it works: docs/decisions/evidence-and-reports.md

/** The jobs of "Tests" that test an app. A new platform comes here. */
export const platforms = [
  { id: "web", name: "Web" },
  { id: "android", name: "Android" },
] as const;
export type Platform = (typeof platforms)[number]["id"];

/** How many runs keep their report with the videos. */
const most = 10;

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

/** One file in `records/`. It stays forever, so keep it small, and only add fields that old ones may miss. */
export interface Run {
  number: number;
  /** The number in its address on GitHub. */
  id: number;
  attempt: number;
  date: string;
  event: WorkflowRun["event"];
  commit: string;
  /** Whether this attempt made one. When not, a report in the bucket is from an older attempt, with other numbers. */
  hasReport: boolean;
  platforms: Record<Platform, Result>;
}

export function readRun(text: string): Run {
  // Only our own script writes these files, so a short look finds one that somebody broke by hand.
  const run: Run = JSON.parse(text);
  if (!run.number || !run.id || !run.date || !platforms.every(({ id }) => run.platforms?.[id])) {
    throw new Error(`This is no record of a run. Repair it in records/ of the bucket: ${text.slice(0, 200)}`);
  }
  return run;
}

/** In the order of their numbers. A repeated run replaces its older record. */
export function addRun(runs: Run[], run: Run): Run[] {
  return [...runs.filter(({ number }) => number !== run.number), run].toSorted((a, b) => a.number - b.number);
}

/** The numbers of the runs that keep their report, newest first. `isThere` says whether its files are there. */
export const reportsToKeep = (runs: Run[], isThere: (number: number) => boolean): number[] =>
  runs
    .filter(({ number, hasReport }) => hasReport && isThere(number))
    .map(({ number }) => number)
    .toSorted((a, b) => b - a)
    .slice(0, most);

/** What GitHub says about a run of a workflow. */
export interface WorkflowRun {
  id: number;
  run_number: number;
  run_attempt: number;
  event: "schedule" | "workflow_dispatch" | "pull_request";
  /** `run-name` in tests.yml writes it. */
  display_title: string;
  head_branch: string;
  head_sha: string;
  run_started_at: string;
  head_repository: { full_name: string } | null;
}

/**
 * The finished full runs that have no record yet, the oldest first. Every publish looks for all of them,
 * so none is lost when two finish together or when a publish fails.
 */
export function runsToAdd(finished: WorkflowRun[], runs: Run[], repo: string): WorkflowRun[] {
  const attempts = new Map(runs.map(({ number, attempt }) => [number, attempt]));
  return finished
    .filter(
      (run) =>
        // Runs of pull requests test only a change, so they would hide how the app is doing.
        run.head_branch === "main" &&
        run.event !== "pull_request" &&
        // Somebody chose a part of the cases. In the charts, it would look as if the others were gone.
        !run.display_title.startsWith("Only ") &&
        run.run_attempt > (attempts.get(run.run_number) ?? 0) &&
        // A copy of this repo can have a branch `main` too.
        run.head_repository?.full_name === repo,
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

/** Whether a case ran there. The label is "web", or "web-ai" when AI did the steps, and both count for the web. */
export const isOn = (platform: Platform, labels: { name: string; value?: string }[] = []): boolean =>
  labels.some(({ name, value }) => name === "platform" && (value === platform || value === `${platform}-ai`));

/** The jobs of a platform, one for each part of the run, such as "web 1" and "web 2". Before 2026-12-29 it was only "web". */
const jobsOf = (platform: Platform, jobs: Job[]): Job[] =>
  jobs.filter(({ name }) => name === platform || name.startsWith(`${platform} `));

/**
 * The results of the newest attempt. A repeated run still lists the files of the attempts before.
 * A job that was not repeated keeps the time of its start, so its file still counts.
 */
export const currentResults = (files: Artifact[], jobs: Job[]): Artifact[] =>
  platforms
    .flatMap(({ id }) => jobsOf(id, jobs))
    .flatMap((job) => {
      const file = job.name.replace(" ", "-");
      const ofJob = files.filter(({ name, created_at }) => name === file && created_at >= job.started_at);
      return ofJob.toSorted((one, other) => one.created_at.localeCompare(other.created_at)).slice(-1);
    });

export interface Job {
  name: string;
  conclusion: Conclusion | null;
  started_at: string;
  completed_at: string;
}

/**
 * The last job of "Tests" joins the results also when a platform failed or took too long, but not when somebody cancelled the run.
 * The run itself does not tell the two apart.
 */
export const isWorthARecord = (jobs: Job[]): boolean =>
  jobs.some(
    ({ name, conclusion }) => name === "report" && (conclusion === "success" || conclusion === "failure"),
  );

/** The part of a line in Allure's history that we count. */
export interface History {
  name: string;
  timestamp: number;
  testResults: Record<string, HistoryResult>;
}
interface HistoryResult {
  name: string;
  status: string;
  duration?: number;
  message?: string;
  labels?: { name: string; value?: string }[];
}

/** The worst comes first, because one part that failed makes the whole platform fail. */
const worst: Conclusion[] = [
  "failure",
  "timed_out",
  "cancelled",
  "action_required",
  "skipped",
  "neutral",
  "success",
];

export function countResults(
  jobs: Job[],
  history?: { testResults: Record<string, Pick<HistoryResult, "status" | "labels">> },
): Record<Platform, Result> {
  const count = (platform: Platform): Result => {
    const parts = jobsOf(platform, jobs);
    const statuses = Object.values(history?.testResults ?? {})
      .filter(({ labels }) => isOn(platform, labels))
      .map(({ status }) => status);
    const passed = statuses.filter((status) => status === "passed").length;
    const failed = statuses.filter((status) => status === "failed" || status === "broken").length;
    // The parts run at the same time, so this is how long a person waited.
    const start = Math.min(...parts.map(({ started_at }) => Date.parse(started_at)));
    const end = Math.max(...parts.map(({ completed_at }) => Date.parse(completed_at)));
    return {
      job: worst.find((conclusion) => parts.some((part) => part.conclusion === conclusion)) ?? "missing",
      passed,
      failed,
      skipped: statuses.length - passed - failed,
      seconds: parts.length > 0 ? Math.max(0, Math.round((end - start) / 1000)) : 0,
    };
  };
  return { web: count("web"), android: count("android") };
}

export const sum = ({ platforms: { web, android } }: Run, what: "passed" | "failed"): number =>
  web[what] + android[what];

/** One letter for each byte. A run has over 1 GB of videos, and as normal text the search takes minutes. */
const searchable = (content: Buffer) => content.toString("latin1").toLowerCase();

/**
 * The names of the secrets that a file holds. It also finds another server under the same domain, because the app asks several,
 * and a value as JSON or a link writes it.
 */
export function secretsIn(content: Buffer, secrets: Record<string, string>): string[] {
  const searched = searchable(content);
  return Object.entries(secrets)
    .filter(([, value]) => {
      const domain = URL.canParse(value) && new URL(value).hostname.split(".").slice(-2).join(".");
      const plain = domain || value;
      const forms = new Set([plain, JSON.stringify(plain).slice(1, -1), encodeURIComponent(plain)]);
      return [...forms].some((form) => searched.includes(searchable(Buffer.from(form))));
    })
    .map(([name]) => name);
}
