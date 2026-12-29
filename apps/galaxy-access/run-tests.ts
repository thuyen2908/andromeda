// Runs the tests of one platform and makes the report, also when a test fails.
// The tasks in mise.toml start it with the logins, such as `mise run test:web`, or `mise run test:web-ai` for the steps that AI does.
import { existsSync, renameSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";

import { execa } from "execa";

import { patternOf, wordsOf } from "./shared/cases.ts";
import { handOverTraces } from "./traces.ts";

const app = import.meta.dirname;
const [platform, ...rest] = process.argv.slice(2);
if (!platform || !["web", "android", "web-ai", "android-ai"].includes(platform)) {
  throw new Error("Say which platform: web, android, web-ai or android-ai.");
}
/** `--only APT,LOG-3` chooses cases by their tags. Everything else goes to Playwright as it is. */
const { only, options } = takeOnly(rest);
const reports = resolve(app, "../../reports", platform);
const run = (program: string, ...args: string[]) =>
  execa(program, args, {
    cwd: app,
    // The log of Midscene can hold the address of staging. This folder is never uploaded.
    // `_TESTING` keeps the adb of Midscene from printing every command.
    env: { PLATFORM: platform, MIDSCENE_RUN_DIR: join(reports, "midscene"), _TESTING: "1" },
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
  setTimeZone,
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

// It says so when it fails. That is no reason to fail a good test, because the profile is free again after 30 minutes.
if (platform.startsWith("android")) await run("node", "mobile/give-back.ts");

// Before the report, because that takes everything that it finds.
if (process.env["TRACES"]) {
  const secrets = Object.entries(process.env).filter(([name, value]) => name.startsWith("STAGING_") && value);
  handOverTraces(
    reports,
    secrets.map(([, value = ""]) => value),
  );
}

const results = join(reports, "results");
if (existsSync(results)) await makeReport();
// Playwright says it when no case fits. But one part of a run may have none, when there are more parts than cases.
else console.log("No case ran here, so there is no report.");

/** For every program that starts after this one. Without it, each test would fail at the sign-in when somebody changes the store. */
async function setTimeZone(): Promise<{ failed: boolean }> {
  if (process.env["STORE_TIME_ZONE"]) return { failed: false };
  // It gets the admin login by itself, so that the program with the web tests never has it.
  const login = ["STAGING_PORTAL_URL", "STAGING_PORTAL_USERNAME", "STAGING_PORTAL_PASSWORD"];
  const { stdout, stderr, failed } = await execa(
    "fnox",
    ["exec", ...login.flatMap((name) => ["--only", name]), "--", "node", "shared/time-zone.ts"],
    { cwd: app, reject: false },
  );
  if (failed)
    console.error(
      `Could not read the time zone of the test store in the portal. ${stderr}
To go on without the look-up, set the variable STORE_TIME_ZONE, such as to America/Phoenix. A person finds the right one in the portal: apps/galaxy-access/overview.md#settings-of-a-store`,
    );
  else {
    console.log(`The test store has the time zone ${stdout}.`);
    process.env["STORE_TIME_ZONE"] = stdout;
  }
  return { failed };
}

function takeOnly(all: string[]): { only: string[]; options: string[] } {
  const place = all.findIndex((option) => /^--only(=|$)/.test(option));
  if (place === -1) return { only: [], options: all };
  const [, written] = /^--only=(.*)$/s.exec(all[place] ?? "") ?? [];
  const value = written ?? all[place + 1];
  if (value === undefined) throw new Error("Say which cases, such as --only APT,LOG-3");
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
