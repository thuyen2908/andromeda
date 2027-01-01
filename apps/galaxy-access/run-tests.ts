// Runs the tests of one platform and makes the report, also when a test fails.
// The tasks in mise.toml start it with the logins, such as `mise run test:web`, or `mise run test:web-ai` for the steps that AI does.
import { existsSync, globSync, readFileSync, renameSync, rmSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { execa } from "execa";

import { patternOf, wordsOf } from "./shared/cases.ts";
import { singleTags } from "./shared/switches.ts";

const app = import.meta.dirname;
const [platform, ...rest] = process.argv.slice(2);
if (!platform || !["web", "android", "web-ai", "android-ai"].includes(platform)) {
  throw new Error("Say which platform: web, android, web-ai or android-ai.");
}
if (platform.endsWith("-ai") && !process.env["OPENROUTER_API_KEY"]) {
  throw new Error(
    "AI tests need a key of OpenRouter in OPENROUTER_API_KEY. docs/onboarding.md#ai-tests says how to get one. Without it, GitHub runs the AI tests that your pull request adds or changes.",
  );
}
/** `--only APT,LOG-1` chooses cases by their tags. Everything else goes to Playwright as it is. */
const { only, options } = takeOnly(rest);
const reports = resolve(app, "../../reports", platform);
const run = (program: string, ...args: string[]) =>
  execa(program, args, {
    cwd: app,
    // The log of Midscene can hold the address of staging. This folder is never uploaded.
    // `_TESTING` keeps the adb of Midscene from printing every command.
    env: {
      PLATFORM: platform,
      MIDSCENE_RUN_DIR: join(reports, "midscene"),
      _TESTING: "1",
      // Only the tests, and `node` that gives a POS profile back, may get the portal login, which can switch to every store.
      ...(args[0] === "test" || program === "node"
        ? {}
        : { STAGING_PORTAL_USERNAME: undefined, STAGING_PORTAL_PASSWORD: undefined }),
    },
    preferLocal: true,
    reject: false,
    stdio: "inherit",
  });

// Keeps the run before this one, because running a failed test again must not delete what it showed.
const before = `${reports}-before`;
if (existsSync(reports)) {
  rmSync(before, { recursive: true, force: true });
  renameSync(reports, before);
}

// Everyone can read the log on GitHub. `fnox ci-redact` hides our values there, but not the address without https.
for (const address of [process.env["STAGING_WEB_URL"], process.env["STAGING_PORTAL_URL"]]) {
  if (process.env["GITHUB_ACTIONS"] && address) console.log(`::add-mask::${new URL(address).host}`);
}

const steps = [
  () => run("playwright", "install", "chromium", "--only-shell"),
  () => run("bddgen"),
  () => run("playwright", "test", ...options, ...(only.length > 0 ? ["--grep", patternOf(only)] : [])),
];
for (const step of steps) {
  // oxlint-disable-next-line no-await-in-loop -- each step needs the one before it
  const { failed } = await step();
  if (failed) {
    process.exitCode = 1;
    break;
  }
}

// It says so when it fails. That is no reason to fail a good test, because the profile is free again after 50 minutes.
if (platform.startsWith("android")) await run("node", "mobile/give-back.ts");

interface Result {
  fullName: string;
  status: string;
  labels: { name: string; value: string }[];
}
const results = join(reports, "results");
for (const name of globSync("*-result.json", { cwd: results })) {
  const file = join(results, name);
  const result: Result = JSON.parse(readFileSync(file, "utf8"));
  // The look-up before the cases is no case, so the report must not count it. When it failed, the report has to say why nothing ran.
  if (result.fullName.includes(".setup.ts") && result.status === "passed") rmSync(file);
  // A tag can hold several switches. The report gets one tag for each, so that it finds all cases of one switch.
  else if (result.labels.some(({ value }) => singleTags(value).length > 1)) {
    const labels = result.labels.flatMap((label) =>
      label.name === "tag" ? singleTags(label.value).map((value) => ({ name: "tag", value })) : label,
    );
    writeFileSync(file, JSON.stringify({ ...result, labels }));
  }
}
if (existsSync(results)) await makeReport();
// Playwright says it when no case fits. But one part of a run may have none, when there are more parts than cases.
else console.log("No case ran here, so there is no report.");

function takeOnly(all: string[]): { only: string[]; options: string[] } {
  const place = all.findIndex((option) => /^--only(=|$)/.test(option));
  if (place === -1) return { only: [], options: all };
  const [, written] = /^--only=(.*)$/s.exec(all[place] ?? "") ?? [];
  const value = written ?? all[place + 1];
  if (value === undefined) throw new Error("Say which cases, such as --only APT,LOG-1");
  return { only: wordsOf(value), options: all.toSpliced(place, written === undefined ? 2 : 1) };
}

async function makeReport(): Promise<void> {
  const report = join(reports, "report");
  const name = `Galaxy Access, ${platform}`;
  const { failed } = await run(
    "allure",
    "awesome",
    results,
    "--single-file",
    "--name",
    name,
    "--output",
    report,
  );
  if (failed) process.exitCode = 1;
  else console.log(`Report: ${join(report, "index.html")}`);
}
