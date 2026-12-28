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
  if (Number(process.env["GITHUB_RUN_ATTEMPT"] ?? 1) > 1) {
    // Its files are from the first attempt, and a newer run may have changed the bucket since then.
    throw new Error('This cannot be repeated. Start a new "Publish reports" by hand instead.');
  }
  if (!existsSync(join(upload, "index.html"))) throw new Error("First build it: mise run report:build");
  for (const run of globSync("runs/*/", { cwd: upload })) {
    // Unlike `copy`, it also removes the files of an older attempt of the same run.
    rclone("sync", join(upload, run), `${bucket}/runs/${basename(run)}`, "--transfers", "32");
  }
  const added = globSync("records/*.json", { cwd: upload }).map((record) => basename(record, ".json"));
  for (const run of added) {
    rclone("copyto", join(upload, `records/${run}.json`), `${bucket}/records/${run}.json`);
  }
  rclone("copyto", join(upload, "runs/index.html"), `${bucket}/runs/index.html`);
  rclone("copyto", join(upload, "icon.png"), `${bucket}/icon.png`);
  rclone("copyto", join(upload, "index.html"), `${bucket}/index.html`);

  const names = rclone("lsf", bucket, "--recursive", "--max-depth", "2").split("\n");
  const find = (name: RegExp) => names.flatMap((path) => name.exec(path)?.[1] ?? []);
  const recorded = new Set(find(/^records\/(\d+)\.json$/));
  const reports = find(/^runs\/(\d+)\/$/);
  // A report without a record is from an upload that stopped halfway, so it takes no place of a good one.
  // And when a repeated run left no report, the one of its older attempt does not fit the new numbers.
  const fits = (run: string) =>
    recorded.has(run) && (!added.includes(run) || existsSync(join(upload, `runs/${run}`)));
  const kept = keepNewest(reports.filter((run) => fits(run)).map(Number));
  for (const run of reports.filter((name) => !kept.includes(Number(name)))) {
    rclone("purge", `${bucket}/runs/${run}`);
    console.log(`Deleted the report of run ${run}.`);
  }
}

const [command] = process.argv.slice(2);
if (command === "download") download();
else if (command === "upload") publish();
else throw new Error("Use one of: download, upload.");
