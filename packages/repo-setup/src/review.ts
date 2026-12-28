// Asks one of our review tools to look at a pull request, waits for the answer, and closes what is fixed or wrong.
// Why tools review, and which ones: docs/decisions/code-review.md
import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { setTimeout as wait } from "node:timers/promises";

import { execa } from "execa";

interface Tool {
  name: string;
  login: string;
  request: string;
  /** The name of its check on GitHub. */
  check: string;
  /** What its check says when it skips a push by itself, because nobody has asked yet. */
  skipsPush: RegExp;
}

// The only place in the code that knows the tools. To change one, change this and docs/pull-requests.md.
export const tools = {
  coderabbit: {
    name: "CodeRabbit",
    login: "coderabbitai",
    request: "@coderabbitai review",
    check: "CodeRabbit",
    skipsPush: /manual review required|not eligible|disabled for this base branch/,
  },
  kodus: {
    name: "Kodus",
    login: "kody-ai",
    request: "@kody review",
    check: "Kody Code Review",
    skipsPush: /Manual mode|Automated Review is disabled/,
  },
} satisfies Record<string, Tool>;

const isTool = (name: string): name is keyof typeof tools => Object.hasOwn(tools, name);

const mostReviews = 3;
const minutesToAnswer = 40;

/** How long the tool wants us to wait, from a text such as "Next included review available in 1 hour and 5 minutes". */
export function minutesToWait(text: string): number | undefined {
  const [, time] = /review available in ([^.*\n]+)/i.exec(text) ?? [];
  if (!time) return undefined;
  const hours = Number(/(\d+) hour/.exec(time)?.[1] ?? 0);
  const minutes = Number(/(\d+) minute/.exec(time)?.[1] ?? 0);
  return hours * 60 + minutes + 1;
}

/** GitHub also calls it a review when the tool only answers in a thread. That one has no text and no result. */
export function isReview({ state, body_text }: { state: string; body_text: string }): boolean {
  return state !== "COMMENTED" || body_text.trim() !== "";
}

interface Check {
  name: string;
  state: string;
  completedAt: string;
}

/**
 * Whether a tool finished a review of the newest version, after the time when we asked.
 * Kodus writes only threads, and CodeRabbit writes nothing when it finds nothing new, so only their check tells it.
 */
export function hasFinished(checks: Check[], check: string, asked = ""): boolean {
  return checks.some(
    ({ name, state, completedAt }) => name === check && state === "SUCCESS" && completedAt > asked,
  );
}

/** A check as GitHub gives it, with the text that says why it was skipped. */
interface CheckRun {
  /** Newer runs have higher ones. */
  id: number;
  name: string;
  status: string;
  conclusion: string | null;
  completed_at: string | null;
  output: { summary: string | null };
}

/**
 * Why a tool skipped the review that we asked for, in its own words. Undefined when it did not skip it.
 * The time alone is not enough: the check that a tool skips after a push can end after we asked, while our review still comes.
 */
export function whySkipped(
  runs: CheckRun[],
  tool: Pick<Tool, "check" | "skipsPush">,
  asked: string,
): string | undefined {
  return (
    runs
      .filter(
        ({ name, conclusion, completed_at }) =>
          name === tool.check && conclusion === "skipped" && (completed_at ?? "") > asked,
      )
      .map(({ output }) => output.summary?.trim())
      // Without a text, nobody can tell what it means, so the wait goes on.
      .find((reason) => reason && !tool.skipsPush.test(reason))
      ?.split("\n")[0]
  );
}

const passed = ["SUCCESS", "SKIPPED", "NEUTRAL"];
const running = ["PENDING", "QUEUED", "IN_PROGRESS", "WAITING", "REQUESTED"];

/** Our own checks that did not pass. A review tool that fails must not stop us from asking the other one. */
export function failedChecks(checks: Check[]): string[] {
  const ofTools = new Set(Object.values(tools).map(({ check }) => check));
  return checks
    .filter(({ name, state }) => !ofTools.has(name) && !passed.includes(state))
    .map(({ name, state }) => `${name}: ${state}`);
}

/** Whether our own checks and a review by this tool have ended. The other tool may take its time. */
export function haveEnded(checks: Check[], tool: string): boolean {
  const ofTools = new Set(Object.values(tools).map(({ check }) => check));
  const ours = checks.filter(({ name }) => !ofTools.has(name));
  const ofThisTool = checks.filter(({ name }) => name === tool);
  return ours.length > 0 && ![...ours, ...ofThisTool].some(({ state }) => running.includes(state));
}

interface Entry {
  user: { login: string } | null;
}

interface Review extends Entry {
  submitted_at: string;
  state: string;
  body_text: string;
  commit_id: string | null;
}

interface Thread {
  /** Passed to `close`. On a computer the id of the thread, in Claude's cloud the one of its first comment. */
  id: string;
  isResolved: boolean;
  path: string;
  line: number | null;
  author: string | undefined;
  text: string;
}

interface PullRequest {
  isDraft: boolean;
  head: string;
  reviews: Review[];
  comments: (Entry & { updated_at: string; body: string })[];
  threads: Thread[];
}

/** The proxy there blocks GraphQL, so `gh pr` too, and has two paths of its own for threads. See docs/setup/cloud.md. */
const inClaudesCloud = process.env.CLAUDE_CODE_REMOTE === "true";

async function gh(...args: string[]): Promise<string> {
  const { stdout } = await execa("gh", args);
  return stdout;
}

/** The login of thylia-bot, which only the computer of the owner has. See docs/thylia-bot.md. */
const loginOfBot = join(homedir(), ".config", "gh-thylia-bot");

/** Writes a comment as thylia-bot where it is signed in, so that everyone sees what came from an agent. Elsewhere with the account of `gh`. */
async function ghAsBot(...args: string[]): Promise<string> {
  if (!existsSync(join(loginOfBot, "hosts.yml"))) return gh(...args);
  // A token in one of these would win over the login.
  const env = { GH_CONFIG_DIR: loginOfBot, GH_TOKEN: undefined, GITHUB_TOKEN: undefined };
  const { stdout } = await execa("gh", args, { env });
  return stdout;
}

/** All entries of a list, without `--paginate`, because that can stop after the first page in Claude's cloud. */
async function list<T>(path: string): Promise<T[]> {
  const entries: T[] = [];
  for (let page = 1; ; page += 1) {
    const url = `repos/{owner}/{repo}/${path}?per_page=100&page=${page}`;
    // oxlint-disable-next-line no-await-in-loop -- only an answer tells whether there is a next page
    const answer = await gh("api", "-H", "Accept: application/vnd.github.full+json", url);
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- GitHub documents these fields
    const found = JSON.parse(answer) as T[];
    entries.push(...found);
    if (found.length < 100) return entries;
  }
}

async function read(number: string): Promise<PullRequest> {
  const [pullRequest, reviews, comments, threads] = await Promise.all([
    gh("api", `repos/{owner}/{repo}/pulls/${number}`, "--jq", "{isDraft: .draft, head: .head.sha}"),
    list<Review>(`pulls/${number}/reviews`),
    list<PullRequest["comments"][number]>(`issues/${number}/comments`),
    inClaudesCloud ? readThreadsInClaudesCloud(number) : readThreads(number),
  ]);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the filter above makes exactly this shape
  const { isDraft, head } = JSON.parse(pullRequest) as Pick<PullRequest, "isDraft" | "head">;
  return { isDraft, head, reviews, comments, threads };
}

async function readThreads(number: string): Promise<Thread[]> {
  const query = `query($owner: String!, $repo: String!, $number: Int!, $endCursor: String) {
    repository(owner: $owner, name: $repo) { pullRequest(number: $number) {
      reviewThreads(first: 100, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes { id isResolved path line comments(first: 1) { nodes { author { login } bodyText } } }
      }
    } } }`;
  const filter = `.data.repository.pullRequest.reviewThreads.nodes[]
    | {id, isResolved, path, line, author: (.comments.nodes[0].author.login // "somebody"), text: .comments.nodes[0].bodyText}`;
  const names = ["-F", "owner={owner}", "-F", "repo={repo}", "-F", `number=${number}`];
  const lines = await gh("api", "graphql", "--paginate", ...names, "-f", `query=${query}`, "--jq", filter);
  return (
    lines
      .split("\n")
      .filter(Boolean)
      // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the filter above makes exactly this shape
      .map((line) => JSON.parse(line) as Thread)
  );
}

interface CloudThread {
  resolved: boolean;
  path: string;
  line: number | null;
  comment_ids: number[];
}

type ThreadComment = Entry & { id: number; body_text: string };

/** The proxy gives no author and no text, so they come from the first comment of each thread. */
export function joinThreads(threads: CloudThread[], comments: ThreadComment[]): Thread[] {
  return threads.map(({ resolved, path, line, comment_ids: [first] }) => {
    const comment = comments.find(({ id }) => id === first);
    return {
      id: String(first),
      isResolved: resolved,
      path,
      line,
      author: comment?.user?.login,
      text: comment?.body_text ?? "",
    };
  });
}

async function readThreadsInClaudesCloud(number: string): Promise<Thread[]> {
  const [threads, comments] = await Promise.all([
    gh("api", `repos/{owner}/{repo}/pulls/${number}/ccr/review_threads`),
    list<ThreadComment>(`pulls/${number}/comments`),
  ]);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- a session in the cloud showed these fields
  return joinThreads(JSON.parse(threads) as CloudThread[], comments);
}

/** GitHub writes "[bot]" behind the name of an app in one of its two interfaces, and not in the other. */
const nameOf = (login = "somebody"): string => login.replace(/\[bot\]$/, "");

const by = <T extends Entry>(tool: Tool, entries: T[]): T[] =>
  entries.filter(({ user }) => nameOf(user?.login) === tool.login);

/** Kodus writes one comment for each review, and changes "Started" into "Completed" in it. */
const countReviews = (tool: Tool, { reviews, comments }: PullRequest): number =>
  by(tool, reviews).filter(isReview).length +
  by(tool, comments).filter(({ body }) => /Code Review (?:Started|Completed)/.test(body)).length;

/** Posts the request, and returns when GitHub has it. So a request that never arrived cannot look like a slow review. */
async function post(tool: Tool, number: string): Promise<string> {
  const path = `repos/{owner}/{repo}/issues/${number}/comments`;
  const time = await ghAsBot("api", path, "-f", `body=${tool.request}`, "--jq", ".created_at");
  console.log(`Asked ${tool.name} at ${new Date(time).toLocaleTimeString()}.`);
  return time.trim();
}

async function checksAreGreen(tool: Tool, number: string): Promise<void> {
  const end = Date.now() + minutesToAnswer * 60_000;
  let checks: Check[] = [];
  // After a push, GitHub adds the checks one after another. So they have to be finished twice in a row.
  for (let finished = 0; finished < 2;) {
    if (Date.now() > end) {
      throw new Error("Not asked, because the checks did not finish. Look at the pull request on GitHub.");
    }
    // oxlint-disable-next-line no-await-in-loop -- looks again and again until the checks have ended
    checks = await readChecks(number);
    finished = haveEnded(checks, tool.check) ? finished + 1 : 0;
    // oxlint-disable-next-line no-await-in-loop
    if (finished < 2) await wait(15_000);
  }
  const failed = failedChecks(checks);
  if (failed.length > 0)
    throw new Error(`Not asked, because a check fails. Fix it first:\n${failed.join("\n")}`);
}

/** The newest run of each check. The same check can run twice for one commit, for its branch and for the pull request. */
export function newestChecks(runs: CheckRun[]): Check[] {
  const newest = new Map(
    runs
      .toSorted((a, b) => a.id - b.id)
      .map(({ name, status, conclusion, completed_at }) => [
        name,
        { name, state: (conclusion ?? status).toUpperCase(), completedAt: completed_at ?? "" },
      ]),
  );
  return [...newest.values()];
}

const readChecks = async (number: string): Promise<Check[]> =>
  newestChecks(await readCheckRuns(`pull/${number}/head`));

async function readCheckRuns(commit: string, filter = "per_page=100"): Promise<CheckRun[]> {
  const path = `repos/{owner}/{repo}/commits/${commit}/check-runs?${filter}`;
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- GitHub documents these fields
  return JSON.parse(await gh("api", path, "--jq", ".check_runs")) as CheckRun[];
}

/** Stops when a review would be wasted. It runs before every request, because much can change while we wait for the limit. */
async function mayAsk(tool: Tool, number: string): Promise<void> {
  const before = await read(number);
  if (before.isDraft)
    throw new Error(`Not asked, because it is a draft. When it is ready: gh pr ready ${number}`);
  if (countReviews(tool, before) >= mostReviews) {
    throw new Error(
      `Not asked, because it had ${mostReviews} reviews by ${tool.name}. Call a person, see docs/pull-requests.md.`,
    );
  }
  await checksAreGreen(tool, number);
}

async function ask(tool: Tool, number: string): Promise<void> {
  await mayAsk(tool, number);
  if (hasFinished(await readChecks(number), tool.check)) {
    console.log(`${tool.name} already looked at this version, so nobody has to ask.`);
    show(await read(number));
    return;
  }
  let asked = await post(tool, number);
  let end = Date.now() + minutesToAnswer * 60_000;
  while (Date.now() < end) {
    // oxlint-disable-next-line no-await-in-loop -- looks again and again until the review is there
    await wait(30_000);
    // Before the reviews, because the tool finishes its check after it has written its review.
    // oxlint-disable-next-line no-await-in-loop
    const checks = await readChecks(number);
    const finished = hasFinished(checks, tool.check, asked);
    const broken = checks.find(
      ({ name, state, completedAt }) =>
        name === tool.check && completedAt > asked && ![...passed, ...running].includes(state),
    );
    if (broken) {
      throw new Error(`The review by ${tool.name} failed. Its website says why. Tell the owner of the repo.`);
    }
    // oxlint-disable-next-line no-await-in-loop
    const now = await read(number);
    const review = by(tool, now.reviews)
      .filter(isReview)
      .find(({ submitted_at }) => submitted_at > asked);
    if (review) {
      console.log(`${tool.name} answered: ${review.state}.`);
      if (review.commit_id !== now.head) {
        console.log("It looked at an older version, so the newest commits have no review yet.");
      }
      show(now);
      return;
    }
    if (finished) {
      console.log(`${tool.name} has finished. What it found new, if anything, is in the threads.`);
      show(now);
      return;
    }
    const minutes = by(tool, now.comments)
      .filter(({ updated_at }) => updated_at > asked)
      .map(({ body }) => minutesToWait(body))
      .find(Boolean);
    if (minutes) {
      console.log(`The free limit is used up. Asking again in ${minutes} minutes.`);
      // oxlint-disable-next-line no-await-in-loop
      await wait(minutes * 60_000);
      // oxlint-disable-next-line no-await-in-loop
      await mayAsk(tool, number);
      // oxlint-disable-next-line no-await-in-loop
      asked = await post(tool, number);
      end = Date.now() + minutesToAnswer * 60_000;
      continue;
    }
    const all = `check_name=${encodeURIComponent(tool.check)}&filter=all&per_page=100`;
    // oxlint-disable-next-line no-await-in-loop -- looks again and again until the tool answers
    const reason = whySkipped(await readCheckRuns(now.head, all), tool, asked);
    if (reason) {
      console.log(
        `${tool.name} skipped the review and says: ${reason}\nThis is no review. See "When to call a person" in docs/pull-requests.md.`,
      );
      show(now);
      return;
    }
  }
  throw new Error(
    `${tool.name} did not answer within ${minutesToAnswer} minutes. Call a person, see docs/pull-requests.md.`,
  );
}

function show({ reviews, threads }: PullRequest): void {
  // Some findings are only in the text of the review and have no thread, so nobody can close them.
  for (const tool of Object.values(tools)) {
    const text = by(tool, reviews).findLast(isReview)?.body_text.trim();
    if (text) console.log(`\n=== The last review of ${tool.name} says:\n${text}`);
  }

  const open = threads.filter(({ isResolved }) => !isResolved);
  for (const { id, path, line, author, text } of open) {
    console.log(`\n=== ${id}  ${path}${line ? `:${line}` : ""}  by ${nameOf(author)}\n${text}`);
  }
  console.log(open.length === 0 ? "\nNo thread is open." : `\n${open.length} threads are open.`);
}

export const isCommit = (text: string): boolean => /^[0-9a-f]{7,40}$/.test(text);

/** A person wants to see later why nothing was changed. */
export const isReason = (text: string): boolean => text.trim().split(/\s+/).length >= 5;

async function close(number: string, why = "", ids: string[] = []): Promise<void> {
  if ((!isCommit(why) && !isReason(why)) || ids.length === 0) {
    throw new Error(
      "Pass the pull request, then the commit with the fix or at least five words in quotes that say why it is wrong, and then the threads.",
    );
  }
  const { threads } = await read(number);
  if (isCommit(why)) {
    const commits = await list<{ sha: string }>(`pulls/${number}/commits`);
    if (!commits.some(({ sha }) => sha.startsWith(why))) {
      throw new Error(
        `Nothing was closed, because pull request ${number} has no commit ${why}. Is it pushed?`,
      );
    }
  }
  const body = isCommit(why) ? `Fixed in ${why}.` : `Not changed: ${why}`;
  const unknown = ids.filter((thread) => !threads.some(({ id }) => id === thread));
  if (unknown.length > 0) {
    throw new Error(
      `Nothing was closed, because these are not in pull request ${number}: ${unknown.join(", ")}`,
    );
  }
  await (inClaudesCloud ? answerInClaudesCloud(number, ids, body) : answerAndClose(ids, body));
}

async function answerAndClose(ids: string[], body: string): Promise<void> {
  const query = `mutation($id: ID!, $body: String!) {
    addPullRequestReviewThreadReply(input: { pullRequestReviewThreadId: $id, body: $body }) { comment { author { login } } }
    resolveReviewThread(input: { threadId: $id }) { thread { path isResolved } } }`;
  for (const id of ids) {
    const values = ["-f", `id=${id}`, "-f", `body=${body}`, "-f", `query=${query}`];
    const filter = `"\\(.data.resolveReviewThread.thread.path), as \\(.data.addPullRequestReviewThreadReply.comment.author.login)"`;
    // oxlint-disable-next-line no-await-in-loop -- one after another, because GitHub slows down many writes at once
    console.log(`Closed: ${await ghAsBot("api", "graphql", ...values, "--jq", filter)}`);
  }
}

/**
 * Answers, and prints the commands that close the threads.
 * Claude's cloud tells its agent to write each of them out in full, so a script does not hide them.
 */
async function answerInClaudesCloud(number: string, ids: string[], body: string): Promise<void> {
  const repo = await gh("api", "repos/{owner}/{repo}", "--jq", ".full_name");
  console.log("Each thread gets its answer now, but stays open until you run its command:");
  for (const id of ids) {
    // oxlint-disable-next-line no-await-in-loop -- one after another, because GitHub slows down many writes at once
    await gh("api", `repos/{owner}/{repo}/pulls/${number}/comments/${id}/replies`, "-f", `body=${body}`);
    console.log(`gh api -X POST repos/${repo}/pulls/${number}/ccr/comments/${id}/resolve`);
  }
}

if (import.meta.main) {
  const [command, first = "", ...rest] = process.argv.slice(2);
  try {
    if (!/^\d+$/.test(first)) throw new Error("Pass the number of the pull request.");
    else if (command === "ask") {
      const [name = ""] = rest;
      if (!isTool(name)) throw new Error(`Say which tool: ${Object.keys(tools).join(" or ")}.`);
      await ask(tools[name], first);
    } else if (command === "show") show(await read(first));
    else if (command === "close") await close(first, rest[0], rest.slice(1));
    else throw new Error("Use one of: ask, show, close.");
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  }
}
