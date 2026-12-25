// Finds a wrong file before it is uploaded.
import { readFileSync, statSync } from "node:fs";
import { basename } from "node:path";

import { unzipSync } from "fflate";

import { platformOf, type Platform } from "./builds.ts";

const maxReleaseFile = 2 * 1024 ** 3;

/** Throws when the file cannot be the given version of an app that our tests can run. */
export function inspectFile(path: string, version: string): Platform {
  const name = basename(path);
  const platform = platformOf(name);
  if (!platform) throw new Error(`${name}: expected an .apk, an .exe, or a .zip with an iOS simulator app.`);
  if (/\.ipa$/i.test(name)) {
    throw new Error(
      `${name}: an .ipa is for real iPhones. Ask for a simulator build: the .app folder, as a .zip.`,
    );
  }
  if (statSync(path).size >= maxReleaseFile) {
    throw new Error(`${name}: GitHub releases take files of up to 2 GB.`);
  }
  // A release candidate such as 2.2.0-rc2 still says 2.2.0 inside.
  const inside = version.split("-")[0] ?? version;
  if (platform === "windows") {
    inspectExe(name, readFileSync(path), inside);
    return platform;
  }

  const wanted = platform === "android" ? /^AndroidManifest\.xml$/ : /^(?:[^/]+\/)*[^/]+\.app\/Info\.plist$/;
  let info: Uint8Array | undefined;
  try {
    info = Object.values(unzipSync(readFileSync(path), { filter: (entry) => wanted.test(entry.name) }))[0];
  } catch (cause) {
    throw new Error(`${name}: the file is damaged or not a zip.`, { cause });
  }
  if (!info) {
    throw new Error(`${name}: ${platform === "android" ? "not an Android app" : "no .app folder inside"}.`);
  }

  if (platform === "ios" && !mentions(info, "iphonesimulator")) {
    throw new Error(`${name}: this app is built for real iPhones, not for the simulator.`);
  }
  if (!mentions(info, inside)) {
    throw new Error(`${name}: the app does not say that it is version ${inside}. Check the version number.`);
  }
  return platform;
}

function inspectExe(name: string, data: Buffer, version: string): void {
  if (data.toString("latin1", 0, 2) !== "MZ") throw new Error(`${name}: damaged, or not a Windows program.`);
  // Windows keeps the version as UTF-16 text behind this name. Not every installer has one, and then we cannot check it.
  const key = Buffer.from("ProductVersion", "utf16le");
  const found: string[] = [];
  for (let at = data.indexOf(key); at !== -1; at = data.indexOf(key, at + key.length)) {
    const value = data.subarray(at + key.length, at + key.length + 64).toString("utf16le");
    const match = /^\0+(\d+(?:\.\d+)+)/.exec(value)?.[1];
    if (match) found.push(match);
  }
  // Windows often writes 2.2.0 as 2.2.0.0.
  if (
    found.length > 0 &&
    !found.some((value) => value.replace(/(\.0)+$/, "") === version.replace(/(\.0)+$/, ""))
  ) {
    throw new Error(
      `${name}: the app says that it is version ${found.join(", ")}, not ${version}. Check the version number.`,
    );
  }
}

// Both files are binary. Searching their text is enough to check a value we already expect.
// shortcut: a short version such as 1.0 can also match by chance. Read the real field if that ever happens.
function mentions(data: Uint8Array, text: string): boolean {
  const buffer = Buffer.from(data);
  // 2.2.0 must not match inside 12.2.0 or 2.2.0.1.
  const whole = new RegExp(`(?<![\\d.])${text.replaceAll(".", String.raw`\.`)}(?![\\d.])`, "i");
  // UTF-16 text can start at an even or an odd byte.
  return [buffer.toString("latin1"), buffer.toString("utf16le"), buffer.subarray(1).toString("utf16le")].some(
    (content) => whole.test(content),
  );
}
