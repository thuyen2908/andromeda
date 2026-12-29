// Gets what the bucket has, and puts the new reports there. It needs no packages, because it runs next to the key.
// `mise run report:download` and `mise run report:upload` start it.
import { execFileSync } from "node:child_process";
import { existsSync, globSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { basename, join, resolve } from "node:path";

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
  // The reports link to it, so it comes before them. An older version stays, because older reports use it.
  rclone("copy", join(upload, "trace"), `${bucket}/trace`);
  for (const run of globSync("runs/*/", { cwd: upload })) {
    // Unlike `copy`, it also removes the files of an older attempt of the same run.
    rclone("sync", join(upload, run), `${bucket}/runs/${basename(run)}`, "--transfers", "32");
  }
  // Only a new report brings a new one. It comes after the report, because it links to it.
  if (existsSync(join(upload, "dashboard"))) rclone("sync", join(upload, "dashboard"), `${bucket}/dashboard`);
  for (const record of globSync("records/*.json", { cwd: upload })) {
    rclone("copyto", join(upload, record), `${bucket}/records/${basename(record)}`);
  }
  rclone("copyto", join(upload, "runs/index.html"), `${bucket}/runs/index.html`);
  for (const picture of globSync("*.{png,webp}", { cwd: upload })) {
    rclone("copyto", join(upload, picture), `${bucket}/${picture}`);
  }
  rclone("copyto", join(upload, "index.html"), `${bucket}/index.html`);

  // The other ones are too old, from an upload that stopped halfway, or from an older attempt of a run.
  const keep: number[] = JSON.parse(readFileSync(join(upload, "keep.json"), "utf8"));
  const there = rclone("lsf", `${bucket}/runs`, "--dirs-only", "--dir-slash=false").split("\n");
  for (const run of there.filter((name) => /^\d+$/.test(name) && !keep.includes(Number(name)))) {
    rclone("purge", `${bucket}/runs/${run}`);
    console.log(`Deleted the report of run ${run}.`);
  }
}

const [command] = process.argv.slice(2);
if (command === "download") download();
else if (command === "upload") publish();
else throw new Error("Use one of: download, upload.");
