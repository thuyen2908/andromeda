// Runs the web tests and makes the report, also when a test fails. `mise run test:web` starts it with the logins.
// It is not in web/, because the runner loads files from there and would start itself again and again.
import { existsSync, renameSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";

import { execa } from "execa";

const app = import.meta.dirname;
const reports = resolve(app, "../../reports/web");
const run = (program: string, ...args: string[]) =>
  execa(program, args, { cwd: app, preferLocal: true, reject: false, stdio: "inherit" });

// Keeps the run before this one, because running a failed test again must not delete what it showed.
const before = `${reports}-before`;
if (existsSync(reports)) {
  rmSync(before, { recursive: true, force: true });
  renameSync(reports, before);
}

// Everyone can read the log on GitHub. `fnox ci-redact` hides our values there, but not the address without https.
const address = process.env["STAGING_WEB_URL"];
if (process.env["GITHUB_ACTIONS"] && address) console.log(`::add-mask::${new URL(address).host}`);

const steps = [
  () => run("playwright", "install", "chromium", "--only-shell"),
  () => run("bddgen"),
  () => run("playwright", "test", ...process.argv.slice(2)),
];
for (const step of steps) {
  // oxlint-disable-next-line no-await-in-loop -- each step needs the one before it
  const { failed } = await step();
  if (failed) {
    process.exitCode = 1;
    break;
  }
}

const report = join(reports, "report");
const made = await run(
  "allure",
  "awesome",
  join(reports, "results"),
  "--single-file",
  "--name",
  "Galaxy Access, web",
  "--output",
  report,
);
if (made.failed) process.exitCode = 1;
else console.log(`Report: ${join(report, "index.html")}`);
