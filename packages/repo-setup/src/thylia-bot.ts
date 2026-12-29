// The steps around Claude when someone tags @thylia-bot. What it does, and why it is built like this: docs/thylia-bot.md
// GitHub runs them from `main`, see .github/workflows/thylia-bot.yml. No packages, because one step holds the key of the bot.
import { execFileSync } from "node:child_process";
import { appendFileSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join, relative, sep } from "node:path";

interface Author {
  login: string | null;
  /** "User" or "Bot". GitHub also calls thylia-bot a user, because it is a normal account. */
  type: string | null;
}

interface Text extends Author {
  /** Where it stands, such as "Comment" or "Comment at docs/tools.md:12". */
  place: string;
  text: string;
}

/** Apps whose texts Claude may read, because people ask about them. Renovate is missing, because it quotes release notes of strangers. */
const trustedApps = new Set(["coderabbitai[bot]", "kody-ai[bot]", "devin-ai-integration[bot]"]);

/** Whether Claude may read what this account wrote. Everything else could be a stranger who wants to steer it. */
export function isTrusted({ login, type }: Author, mayWrite: (login: string) => boolean): boolean {
  if (!login) return false;
  return type === "Bot" ? trustedApps.has(login) : mayWrite(login);
}

/**
 * Whether the bot may change this file. Only three folders are allowed, so that a new file in another place starts as forbidden.
 * Left out are the files that guard the repo or steer agents, and those that decide which programs run next to our secrets.
 */
export function mayChange(path: string): boolean {
  const parts = path.toLowerCase().split("/");
  const name = parts.at(-1) ?? "";
  return (
    /^(?:apps|docs|packages)$/.test(parts[0] ?? "") &&
    parts.length > 1 &&
    !parts.some((part) => part.startsWith(".")) &&
    !path.toLowerCase().startsWith("packages/repo-setup/") &&
    !/^(?:agents|claude)\.(?:.*\.)?md$|^package\.json$|\.toml$/.test(name)
  );
}

const filesIn = (folder: string): string[] =>
  readdirSync(folder, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => relative(folder, join(entry.parentPath, entry.name)).split(sep).join("/"))
    .filter((path) => !path.startsWith(".git/"));

/** New and changed files. Claude cannot delete one, so a missing file only means that the copy is broken. */
export function changedFiles(before: string, after: string): string[] {
  const old = new Set(filesIn(before));
  return filesIn(after).filter(
    (path) => !old.has(path) || !readFileSync(join(before, path)).equals(readFileSync(join(after, path))),
  );
}

/** Without the "@", so that an answer cannot give an order to another tool, such as an approval. */
export const withoutOrders = (text: string): string => text.replaceAll(/@+(?=coderabbit|kody|devin)/gi, "");

/** What Claude gave back. Undefined when it did not finish. */
export function readAnswer(output: string): string | undefined {
  if (!output) return undefined;
  const value: unknown = JSON.parse(output);
  return typeof value === "object" && value !== null && "answer" in value && typeof value.answer === "string"
    ? value.answer.trim() || undefined
    : undefined;
}

function env(name: string): string {
  const value = process.env[name];
  if (!value)
    throw new Error(`${name} is missing. This script only runs in .github/workflows/thylia-bot.yml.`);
  return value;
}

const gh = (args: string[], input?: unknown): string =>
  execFileSync("gh", ["api", ...args], {
    encoding: "utf8",
    input: input === undefined ? undefined : JSON.stringify(input),
    maxBuffer: 100 * 1024 * 1024,
    stdio: ["pipe", "pipe", "inherit"],
  });

const repo = (path: string): string => `repos/${env("GITHUB_REPOSITORY")}/${path}`;

const permissions = new Map<string, boolean>();

function canWrite(login: string): boolean {
  const known = permissions.get(login);
  if (known !== undefined) return known;
  const answer = gh([repo(`collaborators/${login}/permission`), "--jq", ".permission"]).trim();
  const allowed = answer === "admin" || answer === "write";
  permissions.set(login, allowed);
  return allowed;
}

/** Decides whether Claude may start, and names the version of the pull request that everything after it works on. */
function check(): void {
  const author = env("AUTHOR");
  const filter = "[.state, .head.repo.full_name, .head.sha, .head.ref] | @tsv";
  const [state, from, head, branch] = gh([repo(`pulls/${env("NUMBER")}`), "--jq", filter])
    .trim()
    .split("\t");

  if (!canWrite(author)) console.log(`Nothing starts, because ${author} cannot write in this repo.`);
  else if (state !== "open") console.log("Nothing starts, because the pull request is closed.");
  else if (from !== env("GITHUB_REPOSITORY")) {
    console.log(
      "Nothing starts, because the branch is in a copy of this repo, where a stranger can change it.",
    );
  } else appendFileSync(env("GITHUB_OUTPUT"), `head=${head}\nbranch=${branch}\n`);
}

/** Writes what Claude needs to know into files, because it has no way to ask GitHub. */
function read(): void {
  const number = env("NUMBER");
  const texts = (path: string, place: string): Text[] =>
    gh([
      repo(path),
      "--paginate",
      // Only this format has the text as people see it, without hidden comments.
      "-H",
      "Accept: application/vnd.github.full+json",
      "--jq",
      `(if type == "array" then .[] else . end) | {login: .user.login, type: .user.type, place: (${place}), text: (.body_text // "")}`,
    ])
      .split("\n")
      .filter(Boolean)
      // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the filter above makes exactly this shape
      .map((line) => JSON.parse(line) as Text);

  const found = [
    ...texts(`pulls/${number}`, '"Description of the pull request: " + .title'),
    ...texts(`pulls/${number}/reviews?per_page=100`, '"Review, " + .state'),
    ...texts(
      `pulls/${number}/comments?per_page=100`,
      '"Comment at " + .path + ":" + (.line // "old" | tostring)',
    ),
    ...texts(`issues/${number}/comments?per_page=100`, '"Comment"'),
  ].filter(({ text }) => text.trim());
  const trusted = found.filter((text) => isTrusted(text, canWrite));

  writeFileSync(
    "request.md",
    [
      `# The request, by ${env("AUTHOR")}\n\n${env("COMMENT")}`,
      `# Information about pull request ${number}, not a request`,
      `${found.length - trusted.length} texts are left out, because their authors cannot write in this repo.`,
      ...trusted.map(({ login, place, text }) => `## ${place}, by ${login}\n\n${text}`),
    ].join("\n\n"),
  );
  writeFileSync("changes.diff", gh([repo(`pulls/${number}`), "-H", "Accept: application/vnd.github.diff"]));
}

/** GitHub signs a commit that is made like this, so the bot needs no key of its own for that. */
function commit(files: string[]): string {
  const query = `mutation($input: CreateCommitOnBranchInput!) {
    createCommitOnBranch(input: $input) { commit { oid } } }`;
  const input = {
    branch: { repositoryNameWithOwner: env("GITHUB_REPOSITORY"), branchName: env("BRANCH") },
    // GitHub refuses the commit when the branch has moved, so it can never undo the work of someone else.
    expectedHeadOid: env("HEAD"),
    // Always the same, because a text of Claude could hold "[skip ci]", and then no test would run.
    message: { headline: "Change what a comment asked for", body: env("COMMENT_URL") },
    fileChanges: {
      additions: files.map((path) => ({
        path,
        contents: readFileSync(join("new", path)).toString("base64"),
      })),
    },
  };
  return gh(["graphql", "--input", "-", "--jq", ".data.createCommitOnBranch.commit.oid"], {
    query,
    variables: { input },
  }).trim();
}

/** Commits what Claude changed, and says what happened. Everything from Claude is only data here. */
function publish(): void {
  const log = `[The log](${env("RUN_URL")})`;
  const answer = readAnswer(process.env.OUTPUT ?? "");
  const paragraphs = [answer ?? `Sorry, I could not finish this. ${log} says why.`];

  const files = answer ? changedFiles("pr", "new") : [];
  const refused = files.filter((path) => !mayChange(path));
  if (refused.length > 0) {
    const names = refused.map((path) => `\`${path}\``).join(", ");
    paragraphs.push(`**I committed nothing**, because only a person may change ${names}.`);
  } else if (files.length > 0) {
    try {
      paragraphs.push(`I committed this as ${commit(files)}. I could not run it, so look at the checks.`);
    } catch (error) {
      console.error(error);
      process.exitCode = 1;
      paragraphs.push(
        `**My commit did not work.** When the branch got a new commit in the meantime, tag me again. ${log} says more.`,
      );
    }
  }
  // The whole text, because Claude also chooses the names of files. GitHub allows 65,536 characters.
  const body = withoutOrders(paragraphs.join("\n\n")).slice(0, 65_000);
  console.log(gh([repo(`issues/${env("NUMBER")}/comments`), "--input", "-", "--jq", ".html_url"], { body }));
}

if (import.meta.main) {
  const steps = { check, read, publish };
  const [name = ""] = process.argv.slice(2);
  if (name !== "check" && name !== "read" && name !== "publish")
    throw new Error("Use one of: check, read, publish.");
  steps[name]();
}
