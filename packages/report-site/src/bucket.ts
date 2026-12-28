// Gets what the bucket has, and puts the new reports there. It needs no packages, because it runs next to the key.
// `mise run report:download` and `mise run report:upload` start it.
import { execFileSync } from "node:child_process";
import { existsSync, globSync, mkdirSync, rmSync, writeFileSync } from "node:fs";
import { basename, join, resolve } from "node:path";

import { keepNewest } from "./runs.ts";

const folder = resolve(import.meta.dirname, "../../../reports/site");
const state = join(folder, "state");
const upload = join(folder, "upload");
const bucket = "r2:andromeda-reports";

function setting(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`${name} is missing. Only "Publish reports" on GitHub has it.`);
  return value;
}

const env = {
  ...process.env,
  RCLONE_CONFIG_R2_TYPE: "s3",
  RCLONE_CONFIG_R2_PROVIDER: "Cloudflare",
  RCLONE_CONFIG_R2_ACCESS_KEY_ID: setting("R2_ACCESS_KEY_ID"),
  RCLONE_CONFIG_R2_SECRET_ACCESS_KEY: setting("R2_SECRET_ACCESS_KEY"),
  RCLONE_CONFIG_R2_ENDPOINT: setting("R2_ENDPOINT"),
  // The key may only read and write files, so rclone must not try to make the bucket.
  RCLONE_CONFIG_R2_NO_CHECK_BUCKET: "true",
};
const rclone = (...args: string[]): string =>
  execFileSync("rclone", args, { env, encoding: "utf8", stdio: ["ignore", "pipe", "inherit"] });

function download(): void {
  rmSync(state, { recursive: true, force: true });
  mkdirSync(state, { recursive: true });
  rclone("copy", bucket, state, "--include", "/records/*.json", "--include", "/runs/*/history.json");
  // The first time, the bucket is empty. This file says that nothing went wrong.
  writeFileSync(join(state, "downloaded"), "");
}

/** The pages come last. When it stops before, they still show only what is there. */
function publish(): void {
  if (!existsSync(join(upload, "index.html"))) throw new Error("First build it: mise run report:build");
  for (const run of globSync("runs/*/", { cwd: upload })) {
    // Unlike `copy`, it also removes the files of an older attempt of the same run.
    rclone("sync", join(upload, run), `${bucket}/runs/${basename(run)}`, "--transfers", "32");
  }
  for (const record of globSync("records/*.json", { cwd: upload })) {
    const run = basename(record, ".json");
    // This attempt left no report, so the one of an older attempt has to go.
    if (!existsSync(join(upload, `runs/${run}`))) remove(run);
    rclone("copyto", join(upload, record), `${bucket}/records/${basename(record)}`);
  }
  rclone("copyto", join(upload, "runs/index.html"), `${bucket}/runs/index.html`);
  rclone("copyto", join(upload, "index.html"), `${bucket}/index.html`);

  const online = reportsOnline().map(Number);
  const kept = keepNewest(online);
  for (const old of online.filter((number) => !kept.includes(number))) remove(`${old}`);
}

const reportsOnline = (): string[] =>
  rclone("lsf", "--dirs-only", bucket, "--recursive", "--max-depth", "2")
    .split("\n")
    .flatMap((name) => /^runs\/(\d+)\/$/.exec(name)?.[1] ?? []);

function remove(run: string): void {
  if (!reportsOnline().includes(run)) return;
  rclone("purge", `${bucket}/runs/${run}`);
  console.log(`Deleted the report of run ${run}. Its numbers stay.`);
}

const [command] = process.argv.slice(2);
if (command === "download") download();
else if (command === "upload") publish();
else throw new Error("Use one of: download, upload.");
