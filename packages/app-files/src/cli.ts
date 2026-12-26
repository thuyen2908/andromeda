import { copyFileSync, existsSync, mkdirSync, renameSync, rmSync } from "node:fs";
import { writeFile } from "node:fs/promises";
import { basename, join, resolve } from "node:path";
import { createInterface } from "node:readline/promises";
import { parseArgs } from "node:util";

import { execa } from "execa";

import {
  addFile,
  type BuildFile,
  buildsForUpload,
  filesFolder,
  findBuild,
  type LocalFile,
  localFiles,
  appsWithFiles,
  platforms,
  readBuilds,
  sha256,
  writeBuilds,
} from "./builds.ts";
import { inspectFile } from "./inspect.ts";

const { positionals, values } = parseArgs({
  allowPositionals: true,
  options: {
    app: { type: "string" },
    version: { type: "string" },
    file: { type: "string", multiple: true },
    yes: { type: "boolean", default: false },
    manual: { type: "boolean", default: false },
  },
});

async function ask(question: string): Promise<string> {
  if (!process.stdin.isTTY) {
    throw new Error(`Cannot ask "${question}" here. Pass --app, --version, --file and --yes instead.`);
  }
  const prompt = createInterface({ input: process.stdin, output: process.stdout });
  try {
    return (await prompt.question(`${question} `)).trim();
  } finally {
    prompt.close();
  }
}

function chooseApp(): string {
  const apps = appsWithFiles();
  const app = values.app ?? (apps.length === 1 ? apps[0] : undefined);
  if (!app) throw new Error(`Pass --app with one of: ${apps.join(", ") || "none yet, so name the new app"}`);
  return app;
}

function describe(file: LocalFile): string {
  return `${file.name}  (added ${file.added.toLocaleString()})`;
}

/** One file per platform from the local folder. The newest one is the default. */
async function chooseFiles(app: string): Promise<string[]> {
  const chosen: string[] = [];
  for (const platform of platforms) {
    const files = localFiles(filesFolder(app)).filter((file) => file.platform === platform);
    if (files.length === 0) continue;
    console.log(`\n${platform}`);
    for (const [index, file] of files.entries()) console.log(`  ${index + 1}. ${describe(file)}`);
    // oxlint-disable-next-line no-await-in-loop -- questions must come one after another
    const answer = await ask("Number, Enter for 1, or n for none:");
    if (answer.toLowerCase() === "n") continue;
    const file = files[Number(answer || "1") - 1];
    if (!file) throw new Error(`There is no file number ${answer}.`);
    chosen.push(file.path);
  }
  if (chosen.length === 0) throw new Error(`No file chosen. Put app files into ${filesFolder(app)}`);
  return chosen;
}

function list(): void {
  for (const app of values.app ? [values.app] : appsWithFiles()) {
    const known = readBuilds(app);
    console.log(`${app}: versions we test`);
    for (const build of known.builds) {
      const parts = platforms.filter((platform) => build[platform]).join(" + ");
      console.log(`  ${build.version}  ${parts}${build.version === known.default ? "  (default)" : ""}`);
    }
    console.log(`${app}: files on this machine, newest first`);
    const files = localFiles(filesFolder(app));
    for (const file of files) console.log(`  ${describe(file)}`);
    if (files.length === 0) console.log(`  none, the folder is ${filesFolder(app)}`);
  }
}

async function fetchFile(source: BuildFile, target: string): Promise<void> {
  const partial = `${target}.partial`;
  // Without `gh`, so that nobody has to sign in for it, for example on the computer of Devin.
  const address =
    "url" in source
      ? source.url
      : `${await repoAddress()}/releases/download/${source.release}/${source.file}`;
  const response = await fetch(address);
  if (!response.ok || !response.body) throw new Error(`${address} answered ${response.status}.`);
  await writeFile(partial, response.body);
  const actual = await sha256(partial);
  if (actual !== source.sha256) {
    rmSync(partial);
    throw new Error(`${source.file} is not the file in builds.json (checksum ${actual}). Do not test it.`);
  }
  renameSync(partial, target);
}

async function download(): Promise<void> {
  const app = chooseApp();
  const known = readBuilds(app);
  const build = findBuild(known, values.version ?? known.default);
  mkdirSync(filesFolder(app), { recursive: true });
  await Promise.all(
    platforms.map(async (platform) => {
      const source = build[platform];
      if (!source) return;
      const target = join(filesFolder(app), source.file);
      if (existsSync(target) && (await sha256(target)) === source.sha256) {
        console.log(`${source.file}: already here`);
        return;
      }
      await fetchFile(source, target);
      console.log(`${source.file}: downloaded`);
    }),
  );
}

async function repoAddress(): Promise<string> {
  const { stdout } = await execa("git", ["remote", "get-url", "origin"]);
  const name = /github\.com[:/](.+?)(?:\.git)?$/.exec(stdout)?.[1];
  if (!name) throw new Error(`The remote "origin" is not on GitHub: ${stdout}`);
  return `https://github.com/${name}`;
}

type Repo = { nameWithOwner: string; viewerPermission: string; visibility: string };

async function repoForUpload(): Promise<Repo> {
  const result = await execa("gh", ["repo", "view", "--json", "nameWithOwner,viewerPermission,visibility"], {
    reject: false,
  });
  const repo: Repo | undefined = result.failed ? undefined : JSON.parse(result.stdout);
  if (!repo || !["ADMIN", "MAINTAIN", "WRITE"].includes(repo.viewerPermission)) {
    throw new Error(
      "GitHub's command line tool cannot write to this repo. Run `gh auth status` to see which account it uses, then `gh auth login` or `gh auth switch`. Or add --manual to upload in your browser.",
    );
  }
  return repo;
}

/** GitHub replaces spaces in file names, so we do it first. The name in the list must match. */
function releaseName(path: string): string {
  return basename(path)
    .replaceAll(/[^\w.-]/g, ".")
    .replace(/^\W+/, "");
}

async function upload(): Promise<void> {
  const app = chooseApp();
  const paths = values.file?.map((file) => resolve(file)) ?? (await chooseFiles(app));
  const version = values.version ?? (await ask("Version, such as 2.3.0:"));
  if (!/^\d+(\.\d+)+(-[\w.]+)?$/.test(version)) throw new Error(`"${version}" is not a version like 2.3.0.`);
  const release = `${app}-${version}`;

  let updated = buildsForUpload(app, version);
  for (const path of paths) {
    const platform = inspectFile(path, version);
    const file = releaseName(path);
    // oxlint-disable-next-line no-await-in-loop -- each file is checked against the ones before it
    updated = addFile(updated, version, platform, { file, sha256: await sha256(path), release });
    console.log(`checked  ${platform}  ${file}`);
  }

  if (values.manual) {
    const repo = await repoAddress();
    const query = new URLSearchParams({ tag: release, title: `${app} ${version}` });
    writeBuilds(app, updated);
    console.log(`\nAdded ${version} to apps/${app}/builds.json. Now create the release in your browser:`);
    console.log(`1. Open ${repo}/releases/new?${query}`);
    console.log(`2. Drop in these files:\n${paths.map((path) => `   ${path}`).join("\n")}`);
    console.log("3. Untick 'Set as the latest release', then publish.");
    return;
  }

  const repo = await repoForUpload();
  const open = repo.visibility === "PUBLIC";
  console.log(`\nRelease ${release} in ${repo.nameWithOwner}, which is ${repo.visibility.toLowerCase()}.`);
  if (open) console.log("Anyone on the internet can download these files.");
  if (!values.yes && (await ask("Upload? (y/n)")).toLowerCase() !== "y") {
    console.log("Nothing uploaded.");
    return;
  }

  const folder = filesFolder(app);
  mkdirSync(folder, { recursive: true });
  const sent = paths.map((path) => {
    const target = join(folder, releaseName(path));
    if (path !== target) copyFileSync(path, target);
    return target;
  });
  const exists = !(await execa("gh", ["release", "view", release], { reject: false })).failed;
  await (exists
    ? execa("gh", ["release", "upload", release, ...sent], { stdio: "inherit" })
    : execa(
        "gh",
        [
          "release",
          "create",
          release,
          ...sent,
          "--latest=false",
          "--title",
          `${app} ${version}`,
          "--notes",
          "App files for tests.",
        ],
        { stdio: "inherit" },
      ));
  writeBuilds(app, updated);
  console.log(`\nAdded ${version} to apps/${app}/builds.json. Open a pull request with that change.`);
}

const commands: Record<string, () => void | Promise<void>> = { list, download, upload };

try {
  const command = commands[positionals[0] ?? ""];
  if (!command) throw new Error(`Use one of: ${Object.keys(commands).join(", ")}`);
  await command();
} catch (error) {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
}
