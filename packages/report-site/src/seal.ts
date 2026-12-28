// Packs a folder of reports/site into one encrypted file, and opens it again in the next job.
// Everyone who is signed in to GitHub can download what a job of a public repo leaves, but the report is behind a login.
import { execFileSync } from "node:child_process";
import { readFileSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";

const root = resolve(import.meta.dirname, "../../..");
const site = join(root, "reports/site");

/** The public key of GitHub. Only its private key opens the file. */
function publicKey(): string {
  const list = readFileSync(join(root, "fnox.toml"), "utf8").split("[providers.github.recipients]")[1];
  const key = /^github-actions = "(age1\w+)"/m.exec(list ?? "")?.[1];
  if (!key) throw new Error("fnox.toml has no key named github-actions in [providers.github.recipients].");
  return key;
}

const [command, folder] = process.argv.slice(2);
if (folder !== "state" && folder !== "upload") throw new Error("Name the folder: state or upload.");
const packed = join(site, `${folder}.tar`);
const sealed = `${packed}.age`;

if (command === "seal") {
  execFileSync("tar", ["-cf", packed, folder], { cwd: site });
  execFileSync("age", ["--encrypt", "--recipient", publicKey(), "--output", sealed, packed]);
} else if (command === "open") {
  const key = process.env["FNOX_AGE_KEY"];
  if (!key) throw new Error("FNOX_AGE_KEY is missing. Only GitHub has it.");
  execFileSync("age", ["--decrypt", "--identity", "-", "--output", packed, sealed], { input: key });
  rmSync(join(site, folder), { recursive: true, force: true });
  execFileSync("tar", ["-xf", packed], { cwd: site });
} else {
  throw new Error("Use one of: seal, open.");
}
rmSync(packed);
