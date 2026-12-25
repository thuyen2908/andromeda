import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, readdirSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { strToU8, zipSync } from "fflate";
import { describe, expect, test } from "vitest";

import { addFile, type Builds, checkBuilds, localFiles } from "./builds.ts";
import { inspectFile } from "./inspect.ts";
import { shareFolders } from "./share-folder.ts";

const newFolder = () => mkdtempSync(join(tmpdir(), "app-files-"));
const save = (name: string, content: Record<string, Uint8Array>) => {
  const path = join(newFolder(), name);
  writeFileSync(path, zipSync(content));
  return path;
};
// Android stores the text of its manifest as UTF-16.
const apk = (version: string) => ({
  "AndroidManifest.xml": new Uint8Array(Buffer.from(`versionName ${version}`, "utf16le")),
});
const exe = (version?: string) => {
  const path = join(newFolder(), "setup.exe");
  const info = version ? Buffer.from(`ProductVersion\0\0${version}\0`, "utf16le") : Buffer.alloc(0);
  writeFileSync(path, Buffer.concat([Buffer.from("MZ\x90"), info]));
  return path;
};
const iosApp = (text: string) => ({ "Demo.app/Info.plist": strToU8(text) });

describe("inspectFile", () => {
  test("accepts an Android app of the right version", () => {
    expect(inspectFile(save("a.apk", apk("2.2.0")), "2.2.0")).toBe("android");
  });

  test("accepts an iOS simulator app, also as a release candidate", () => {
    expect(inspectFile(save("a.zip", iosApp("iphonesimulator 2.2.0")), "2.2.0-rc2")).toBe("ios");
  });

  test("accepts a Windows program of the right version, or one that does not say its version", () => {
    expect(inspectFile(exe("2.2.0.0"), "2.2.0-rc2")).toBe("windows");
    expect(inspectFile(exe(), "2.2.0")).toBe("windows");
  });

  test("refuses a Windows program of another version", () => {
    expect(() => inspectFile(exe("2.2.0.1"), "2.2.0")).toThrow("version 2.2.0.1, not 2.2.0");
  });

  test("refuses a file that only has the name of a Windows program", () => {
    const path = join(newFolder(), "a.exe");
    writeFileSync(path, "hello");
    expect(() => inspectFile(path, "2.2.0")).toThrow("not a Windows program");
  });

  test.each([
    ["another version", "a.apk", apk("2.1.0"), "does not say that it is version 2.2.0"],
    ["a longer version that contains ours", "a.apk", apk("12.2.0"), "does not say"],
    ["an iOS app for real iPhones", "a.zip", iosApp("iphoneos 2.2.0"), "real iPhones"],
    ["an .ipa file", "a.ipa", iosApp("iphoneos 2.2.0"), "simulator build"],
    ["a zip without an app", "a.zip", { "a.txt": strToU8("2.2.0") }, "no .app"],
    ["an unknown file type", "a.txt", {}, "expected an .apk"],
  ])("refuses %s", (_, name, content, message) => {
    expect(() => inspectFile(save(name, content), "2.2.0")).toThrow(message);
  });

  test("refuses a damaged file", () => {
    const path = join(newFolder(), "a.apk");
    writeFileSync(path, "not a zip");
    expect(() => inspectFile(path, "2.2.0")).toThrow("damaged");
  });
});

const file = (sha256: string) => ({ file: "b.apk", sha256, release: "demo" });
const known: Builds = { default: "2.1.0", builds: [{ version: "2.1.0", android: file("aaa") }] };
const versions = (list: Builds) => list.builds.map((build) => build.version);

describe("addFile", () => {
  test("puts a new version on top", () => {
    expect(versions(addFile(known, "2.2.0", "android", file("bbb")))).toEqual(["2.2.0", "2.1.0"]);
  });

  test("starts the list of a new app", () => {
    const list = addFile({ default: "1.0.0", builds: [] }, "1.0.0", "android", file("aaa"));
    expect(checkBuilds(list)).toEqual({
      default: "1.0.0",
      builds: [{ version: "1.0.0", android: file("aaa") }],
    });
  });

  test("adds the missing platform to an existing version", () => {
    expect(addFile(known, "2.1.0", "ios", file("ccc")).builds).toEqual([
      { ...known.builds[0], ios: file("ccc") },
    ]);
  });

  test("refuses a file that is already there", () => {
    expect(() => addFile(known, "2.2.0", "android", file("aaa"))).toThrow("already there: 2.1.0");
  });

  test("refuses a second file for the same version", () => {
    expect(() => addFile(known, "2.1.0", "android", file("ddd"))).toThrow("different android file");
  });

  const ten: Builds = {
    default: "1.9.0",
    builds: Array.from({ length: 10 }, (_, i) => ({ version: `1.${9 - i}.0` })),
  };

  test("keeps the last ten versions", () => {
    const after = versions(addFile(ten, "2.0.0", "android", file("new")));
    expect([after.length, after[0], after.at(-1)]).toEqual([10, "2.0.0", "1.1.0"]);
  });

  test("refuses to drop the default version", () => {
    const oldDefault = { ...ten, default: "1.0.0" };
    expect(() => addFile(oldDefault, "2.0.0", "android", file("new"))).toThrow("default");
  });
});

describe("checkBuilds", () => {
  test("names an entry without a checksum", () => {
    const list = { default: "2.1.0", builds: [{ version: "2.1.0", ios: file("") }] };
    expect(() => checkBuilds(list)).toThrow("2.1.0 ios needs");
  });

  test.each([
    ["a name that leaves the folder", { ...file("aaa"), file: "../../evil.apk" }],
    ["a Windows path", { ...file("aaa"), file: "..\\evil.apk" }],
    ["a file that is not an app", { ...file("aaa"), file: "package.json" }],
    ["an address without https", { file: "a.apk", sha256: "aaa", url: "http://example.com/a.apk" }],
    ["a release that looks like an option", { ...file("aaa"), release: "--repo=evil" }],
  ])("refuses %s", (_, android) => {
    const list = { default: "2.1.0", builds: [{ version: "2.1.0", android }] };
    expect(() => checkBuilds(list)).toThrow("plain file name");
  });

  test("refuses a default that is not in the list", () => {
    expect(() => checkBuilds({ ...known, default: "9.9" })).toThrow("Version 9.9 is not");
  });
});

test("localFiles lists only app files", () => {
  const folder = newFolder();
  for (const name of ["a.apk", "b.zip", "c.exe", "README.md", "d.zip.partial"])
    writeFileSync(join(folder, name), "");
  expect(
    localFiles(folder)
      .map((entry) => entry.name)
      .toSorted(),
  ).toEqual(["a.apk", "b.zip", "c.exe"]);
});

function repoWithWorktree() {
  const main = newFolder();
  const worktree = join(newFolder(), "worktree");
  const git = (...args: string[]) =>
    execFileSync("git", ["-c", "user.name=Test", "-c", "user.email=test@example.com", ...args], {
      cwd: main,
    });
  mkdirSync(join(main, "apps/demo"), { recursive: true });
  writeFileSync(join(main, "apps/demo/builds.json"), "{}");
  writeFileSync(join(main, ".gitignore"), "apps/*/builds\n");
  git("init", "--quiet");
  git("add", ".");
  git("-c", "commit.gpgsign=false", "commit", "--quiet", "--no-verify", "-m", "first");
  git("worktree", "add", "--quiet", worktree);
  return { main, worktree, git };
}

describe.skipIf(process.platform === "win32")("shareFolders", () => {
  test("a file added in a worktree is in the main checkout, and stays when the worktree is removed", () => {
    const { main, worktree, git } = repoWithWorktree();
    shareFolders(main);
    shareFolders(worktree);
    shareFolders(worktree); // setup runs again on every branch switch
    writeFileSync(join(worktree, "apps/demo/builds/a.apk"), "");
    git("worktree", "remove", "--force", worktree); // as tools do
    expect(existsSync(worktree)).toBe(false);
    expect(readdirSync(join(main, "apps/demo/builds"))).toEqual(["a.apk"]);
  });

  test("never replaces a folder that has files", () => {
    const { worktree } = repoWithWorktree();
    mkdirSync(join(worktree, "apps/demo/builds"));
    writeFileSync(join(worktree, "apps/demo/builds/a.apk"), "");
    expect(() => shareFolders(worktree)).toThrow("has files of its own");
  });
});

test.runIf(process.platform === "win32")(
  "on Windows a worktree has its own folder, and can be removed",
  () => {
    const { main, worktree, git } = repoWithWorktree();
    shareFolders(main);
    shareFolders(worktree);
    writeFileSync(join(main, "apps/demo/builds/a.apk"), "");
    expect(readdirSync(join(worktree, "apps/demo/builds"))).toEqual([]);
    git("worktree", "remove", "--force", worktree);
    expect(existsSync(worktree)).toBe(false);
    expect(readdirSync(join(main, "apps/demo/builds"))).toEqual(["a.apk"]);
  },
);
