// App files are large, so on macOS all worktrees use the `builds` folders of the main checkout, through a link.
// `mise run setup` runs this, also in every new worktree.
import { execFileSync } from "node:child_process";
import {
  existsSync,
  lstatSync,
  mkdirSync,
  readdirSync,
  realpathSync,
  rmdirSync,
  symlinkSync,
  unlinkSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";

export function shareFolders(checkout: string): void {
  const args = ["rev-parse", "--path-format=absolute", "--git-common-dir"];
  const gitFolder = execFileSync("git", args, { cwd: checkout, encoding: "utf8" }).trim();
  const main = realpathSync.native(dirname(gitFolder));
  const isMain = main === realpathSync.native(checkout);

  for (const app of readdirSync(join(checkout, "apps"))) {
    if (!existsSync(join(checkout, "apps", app, "builds.json"))) continue;
    const folder = join(checkout, "apps", app, "builds");
    const shared = join(main, "apps", app, "builds");
    mkdirSync(shared, { recursive: true });
    if (isMain) continue;
    // On Windows, `git worktree remove` cannot handle a link to a folder, and may empty the shared one.
    if (process.platform === "win32") mkdirSync(folder, { recursive: true });
    else link(shared, folder);
  }
}

function link(shared: string, folder: string): void {
  const current = lstatSync(folder, { throwIfNoEntry: false });
  if (current?.isSymbolicLink()) unlinkSync(folder);
  else if (current && readdirSync(folder).length > 0) {
    throw new Error(`${folder} has files of its own. Move them to ${shared}, then run again.`);
  } else if (current) rmdirSync(folder);
  symlinkSync(shared, folder);
}

if (import.meta.main) shareFolders(resolve(import.meta.dirname, "../../.."));
