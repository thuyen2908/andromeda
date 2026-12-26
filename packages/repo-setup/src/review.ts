// Asks our review tool to look at a pull request, waits for the answer, and closes what is fixed.
// Why a tool reviews, and which one: docs/decisions/code-review.md
import { setTimeout as wait } from "node:timers/promises";

import { execa } from "execa";

// The only place in the code that knows the tool. To change it, change this and docs/pull-requests.md.
const tool = { name: "CodeRabbit", login: "coderabbitai", request: "@coderabbitai review" };
const mostReviews = 3;

/** How long the tool wants us to wait, from a text such as "Next included review available in 1 hour and 5 minutes". */
export function minutesToWait(text: string): number | undefined {
  const [, time] = /review available in ([^.*\n]+)/i.exec(text) ?? [];
  if (!time) return undefined;
  const hours = Number(/(\d+) hour/.exec(time)?.[1] ?? 0);
  const minutes = Number(/(\d+) minute/.exec(time)?.[1] ?? 0);
  return hours * 60 + minutes + 1;
}

/** The finding as a person reads it, without the pictures, folded parts and notes for other programs. */
export function plainText(comment: string): string {
  return comment
    .replaceAll(/<!--[\s\S]*?-->/g, "")
    .replaceAll(/<details>[\s\S]*<\/details>/g, "")
    .replaceAll(/<[^>]+>/g, "")
    .replaceAll(/\n{3,}/g, "\n\n")
    .trim();
}

interface PullRequest {
  isDraft: boolean;
  reviews: { nodes: { author: { login: string } | null; submittedAt: string; state: string }[] };
  comments: { nodes: { author: { login: string } | null; updatedAt: string; body: string }[] };
  reviewThreads: {
    nodes: {
      id: string;
      isResolved: boolean;
      path: string;
      line: number | null;
      comments: { nodes: { body: string }[] };
    }[];
  };
}

async function gh(...args: string[]): Promise<string> {
  const { stdout } = await execa("gh", args);
  return stdout;
}

async function read(number: string): Promise<PullRequest> {
  const query = `query($owner: String!, $repo: String!, $number: Int!) {
    repository(owner: $owner, name: $repo) { pullRequest(number: $number) {
      isDraft
      reviews(last: 50) { nodes { author { login } submittedAt state } }
      comments(last: 50) { nodes { author { login } updatedAt body } }
      reviewThreads(last: 100) { nodes { id isResolved path line comments(first: 1) { nodes { body } } } }
    } } }`;
  const names = ["-F", "owner={owner}", "-F", "repo={repo}", "-F", `number=${number}`];
  const pullRequest = await gh(
    "api",
    "graphql",
    ...names,
    "-f",
    `query=${query}`,
    "--jq",
    ".data.repository.pullRequest",
  );
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the query above has exactly this shape
  return JSON.parse(pullRequest) as PullRequest;
}

const byTool = <T extends { author: { login: string } | null }>(entries: T[]): T[] =>
  entries.filter(({ author }) => author?.login === tool.login);

/** Posts the request, and returns when GitHub has it. So a request that never arrived cannot look like a slow review. */
async function post(number: string): Promise<string> {
  const path = `repos/{owner}/{repo}/issues/${number}/comments`;
  const time = await gh("api", path, "-f", `body=${tool.request}`, "--jq", ".created_at");
  console.log(`Asked ${tool.name} at ${new Date(time).toLocaleTimeString()}.`);
  return time.trim();
}

async function checksAreGreen(number: string): Promise<void> {
  const { stdout, failed } = await execa("gh", ["pr", "checks", number, "--watch", "--fail-fast"], {
    reject: false,
  });
  if (failed) throw new Error(`Not asked, because a check fails. Fix it first:\n${stdout}`);
}

async function ask(number: string): Promise<void> {
  const before = await read(number);
  if (before.isDraft)
    throw new Error(`Not asked, because it is a draft. When it is ready: gh pr ready ${number}`);
  if (byTool(before.reviews.nodes).length >= mostReviews) {
    throw new Error(
      `Not asked, because it had ${mostReviews} reviews. Call a person, see docs/pull-requests.md.`,
    );
  }
  await checksAreGreen(number);

  let asked = await post(number);
  let end = Date.now() + 25 * 60_000;
  while (Date.now() < end) {
    // oxlint-disable-next-line no-await-in-loop -- looks again and again until the review is there
    await wait(30_000);
    // oxlint-disable-next-line no-await-in-loop
    const now = await read(number);
    const review = byTool(now.reviews.nodes).find(({ submittedAt }) => submittedAt > asked);
    if (review) {
      console.log(`${tool.name} answered: ${review.state}.`);
      show(now);
      return;
    }
    const minutes = byTool(now.comments.nodes)
      .filter(({ updatedAt }) => updatedAt > asked)
      .map(({ body }) => minutesToWait(body))
      .find(Boolean);
    if (minutes) {
      console.log(`The free limit is used up. Asking again in ${minutes} minutes.`);
      // oxlint-disable-next-line no-await-in-loop
      await wait(minutes * 60_000);
      // oxlint-disable-next-line no-await-in-loop
      asked = await post(number);
      end = Date.now() + 25 * 60_000;
    }
  }
  throw new Error(`${tool.name} did not answer within 25 minutes. Call a person, see docs/pull-requests.md.`);
}

function show({ reviewThreads }: PullRequest): void {
  const open = reviewThreads.nodes.filter(({ isResolved }) => !isResolved);
  for (const { id, path, line, comments } of open) {
    console.log(`\n=== ${id}  ${path}${line ? `:${line}` : ""}\n${plainText(comments.nodes[0]?.body ?? "")}`);
  }
  console.log(open.length === 0 ? "Nothing is open." : `\n${open.length} open.`);
}

async function close(commit: string, threads: string[]): Promise<void> {
  if (!commit || threads.length === 0) throw new Error("Pass the commit with the fix, then the threads.");
  // Fails for a commit that GitHub does not have, because then nobody could look at the fix.
  await gh("api", `repos/{owner}/{repo}/commits/${commit}`, "--silent");
  const query = `mutation($id: ID!, $body: String!) {
    addPullRequestReviewThreadReply(input: { pullRequestReviewThreadId: $id, body: $body }) { clientMutationId }
    resolveReviewThread(input: { threadId: $id }) { thread { path isResolved } } }`;
  for (const thread of threads) {
    const values = ["-f", `id=${thread}`, "-f", `body=Fixed in ${commit}.`, "-f", `query=${query}`];
    // oxlint-disable-next-line no-await-in-loop -- one after another, because GitHub slows down many writes at once
    const path = await gh("api", "graphql", ...values, "--jq", ".data.resolveReviewThread.thread.path");
    console.log(`Closed: ${path}`);
  }
}

if (import.meta.main) {
  const [command, first = "", ...rest] = process.argv.slice(2);
  try {
    if (command === "close") await close(first, rest);
    else if (!/^\d+$/.test(first)) throw new Error("Pass the number of the pull request.");
    else if (command === "ask") await ask(first);
    else if (command === "show") show(await read(first));
    else throw new Error("Use one of: ask, show, close.");
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  }
}
