// The list of app versions we test: apps/<app>/builds.json, newest first.
import { createHash } from "node:crypto";
import { createReadStream, existsSync, readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { pipeline } from "node:stream/promises";

export type Platform = "android" | "ios" | "windows";
export const platforms: Platform[] = ["android", "ios", "windows"];

/** Where a file can be downloaded: a release of this repo, or a public address. */
export type BuildFile = { file: string; sha256: string } & ({ release: string } | { url: string });
export type Build = { version: string } & Partial<Record<Platform, BuildFile>>;
export type Builds = { default: string; builds: Build[] };

const root = resolve(import.meta.dirname, "../../..");
const supportedVersions = 10;
const listPath = (app: string) => join(root, "apps", app, "builds.json");

export const filesFolder = (app: string) => join(root, "apps", app, "builds");

export function appsWithFiles(): string[] {
  return readdirSync(join(root, "apps")).filter((app) => existsSync(listPath(app)));
}

export function readBuilds(app: string): Builds {
  if (!existsSync(listPath(app))) {
    throw new Error(`"${app}" has no builds.json. Apps with files: ${appsWithFiles().join(", ") || "none"}`);
  }
  return checkBuilds(JSON.parse(readFileSync(listPath(app), "utf8")));
}

/** The first upload of an app starts its list, and its version is the default. */
export function buildsForUpload(app: string, version: string): Builds {
  if (existsSync(listPath(app))) return readBuilds(app);
  if (!existsSync(join(root, "apps", app))) {
    throw new Error(`There is no folder apps/${app}. Create it with an overview.md first.`);
  }
  return { default: version, builds: [] };
}

/** People edit this file by hand, so a mistake is likely. Names the entry that is wrong. */
export function checkBuilds(list: Builds): Builds {
  if (!Array.isArray(list.builds)) throw new Error('builds.json: "builds" must be a list.');
  for (const build of list.builds) {
    for (const platform of platforms) {
      const file = build[platform];
      if (!file) continue;
      const complete = file.file && file.sha256 && ("release" in file || "url" in file);
      if (!complete) {
        throw new Error(
          `builds.json: ${build.version} ${platform} needs "file", "sha256", and "release" or "url".`,
        );
      }
      // The list can come from a stranger's branch, and a name such as ../../x would write outside the folder.
      const source = "url" in file ? file.url.startsWith("https://") : /^\w[\w.-]*$/.test(file.release);
      if (!/^\w[\w.-]*\.(apk|zip|exe)$/i.test(file.file) || !source) {
        throw new Error(
          `builds.json: ${build.version} ${platform} needs a plain file name that ends in .apk, .zip or .exe, and an https address or a plain release name.`,
        );
      }
    }
  }
  findBuild(list, list.default);
  return list;
}

export function writeBuilds(app: string, list: Builds): void {
  writeFileSync(listPath(app), `${JSON.stringify(list, null, 2)}\n`);
}

export function findBuild(list: Builds, version: string): Build {
  const build = list.builds.find((entry) => entry.version === version);
  if (!build) {
    throw new Error(
      `Version ${version} is not in builds.json. Known: ${list.builds.map((b) => b.version).join(", ")}`,
    );
  }
  return build;
}

/**
 * Adds one file to the list, which keeps the newest versions only.
 * Refuses what would make a version mean two different things.
 */
export function addFile(list: Builds, version: string, platform: Platform, file: BuildFile): Builds {
  for (const build of list.builds) {
    for (const p of platforms) {
      if (build[p]?.sha256 === file.sha256) {
        throw new Error(`This exact file is already there: ${build.version} for ${p}. Nothing to upload.`);
      }
    }
  }
  const existing = list.builds.find((build) => build.version === version);
  if (existing?.[platform]) {
    throw new Error(
      `${version} already has a different ${platform} file. Use a new version name, such as ${version}-rc2.`,
    );
  }
  const updated: Build = { version, ...existing, [platform]: file };
  const builds = existing
    ? list.builds.map((build) => (build === existing ? updated : build))
    : [updated, ...list.builds].slice(0, supportedVersions);
  if (!builds.some((build) => build.version === list.default)) {
    throw new Error(
      `The default version ${list.default} would fall out of the newest ${supportedVersions}. Set a newer "default" in builds.json first.`,
    );
  }
  return { ...list, builds };
}

export async function sha256(path: string): Promise<string> {
  const hash = createHash("sha256");
  await pipeline(createReadStream(path), hash);
  return hash.digest("hex");
}

export type LocalFile = { name: string; path: string; platform: Platform; added: Date };

/** App files a person put into the folder, newest first. */
export function localFiles(folder: string): LocalFile[] {
  if (!existsSync(folder)) return [];
  return readdirSync(folder)
    .flatMap((name) => {
      const platform = platformOf(name);
      const path = join(folder, name);
      return platform ? [{ name, path, platform, added: statSync(path).birthtime }] : [];
    })
    .toSorted((a, b) => b.added.getTime() - a.added.getTime());
}

export function platformOf(name: string): Platform | undefined {
  if (/\.apk$/i.test(name)) return "android";
  if (/\.(zip|ipa)$/i.test(name)) return "ios";
  if (/\.exe$/i.test(name)) return "windows";
  return undefined;
}
