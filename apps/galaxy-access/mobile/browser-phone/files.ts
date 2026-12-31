// The files of wasmdroid, an Android that runs inside a browser tab. MIT, https://github.com/Aditya1404Sal/wasmdroid
import { createHash } from "node:crypto";
import {
  createReadStream,
  createWriteStream,
  existsSync,
  mkdirSync,
  readFileSync,
  renameSync,
  rmSync,
} from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { Transform } from "node:stream";
import { pipeline } from "node:stream/promises";

import { unzipSync } from "fflate";

/**
 * Only this release: it is the version for the own computer. The website of wasmdroid asks for a captcha before it gives
 * out newer ones, and an agent must not pass one.
 */
const release = "https://github.com/Aditya1404Sal/wasmdroid/releases/download/v0.0.1/";
/** From `local/release.json` of wasmdroid. `path` is where its page asks for the file. */
const files = [
  {
    name: "wasmdroid-page.zip",
    path: "",
    sha256: "6daa8e78ab22555c44db313e0c12d55e1583e4ff0b9abcc0e6a0c3dc9d743460",
  },
  {
    name: "android-25b3694716302df8.erofs",
    path: "/files/distros/android-25b3694716302df8.erofs",
    sha256: "25b3694716302df89192b2b07dece3faf82a100e4ef8aae6566af6a4d2309847",
  },
  {
    name: "set-1080-4cpus-home.kwsnap.gz",
    path: "/lineage/v6/1080/light/home.kwsnap.gz",
    sha256: "eb1409b302f4ab9e2d26272f77e966f9b54f9d68add52155355760f7b57efd75",
  },
  {
    name: "set-1080-4cpus-data.kwsparse.gz",
    path: "/lineage/v6/1080/light/data.kwsparse.gz",
    sha256: "e69b43ec7cd46cc08014bd95b0d4f56591ec884717bd6e17eaaccc54fcea2578",
  },
];

export interface Phone {
  /** The page and its scripts, by their path. */
  page: Record<string, Uint8Array>;
  /** The big files on this computer, by the path that the page asks for. */
  big: Map<string, string>;
}

/** Downloads 1.3 GB the first time, and nothing after that. All worktrees share the files. */
export async function phoneFiles(): Promise<Phone> {
  const folder = join(homedir(), ".cache", "andromeda", "wasmdroid-v0.0.1");
  mkdirSync(folder, { recursive: true });
  await Promise.all(files.map(({ name, sha256 }) => download(join(folder, name), name, sha256)));
  return {
    page: unzipSync(readFileSync(join(folder, "wasmdroid-page.zip"))),
    big: new Map(files.filter(({ path }) => path).map(({ name, path }) => [path, join(folder, name)])),
  };
}

/** A file only gets its name after its checksum was right, so one that is there is good. */
async function download(file: string, name: string, sha256: string): Promise<void> {
  if (existsSync(file)) return;
  console.log(`Downloading ${name}.`);
  const answer = await fetch(release + name);
  if (!answer.ok || !answer.body) throw new Error(`${release}${name} answered ${answer.status}.`);
  const hash = createHash("sha256");
  const part = `${file}.${process.pid}.part`;
  const check = new Transform({
    transform(chunk: Buffer, _encoding, next) {
      hash.update(chunk);
      next(null, chunk);
    },
  });
  try {
    await pipeline(answer.body, check, createWriteStream(part));
    if (hash.digest("hex") !== sha256) throw new Error(`${name} has another checksum than the one we know.`);
    renameSync(part, file);
  } catch (error) {
    rmSync(part, { force: true });
    throw error;
  }
}

export const readPart = (file: string, start: number, end: number) => createReadStream(file, { start, end });
