import { execFileSync } from "node:child_process";
import { existsSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { beforeEach, expect, test } from "vitest";

import { installAutoSetup } from "./auto-setup.ts";

let repo: string;
const git = (...args: string[]) =>
  execFileSync("git", ["-c", "user.name=Test", "-c", "user.email=test@example.com", ...args], {
    cwd: repo,
    stdio: "pipe",
  });
const commit = (message: string) =>
  git("-c", "commit.gpgsign=false", "commit", "--quiet", "--allow-empty", "-m", message);
const setupRan = () => {
  const ran = existsSync(join(repo, "ran"));
  rmSync(join(repo, "ran"), { force: true });
  return ran;
};

beforeEach(() => {
  repo = mkdtempSync(join(tmpdir(), "auto-setup-"));
  git("init", "--quiet", "--initial-branch=main");
  writeFileSync(join(repo, "file"), "");
  git("add", "file");
  commit("in main");
  git("update-ref", "refs/remotes/origin/main", "HEAD");
  installAutoSetup(repo, `touch '${join(repo, "ran").replaceAll("\\", "/")}'`);
  installAutoSetup(repo, `touch '${join(repo, "ran").replaceAll("\\", "/")}'`); // setup runs many times
});

test("a new worktree from main is set up", () => {
  git("worktree", "add", "--quiet", "-b", "ticket", join(repo, "worktree"), "origin/main");
  expect(setupRan()).toBe(true);
});

test("a branch with code that is not in main is not set up", () => {
  git("switch", "--quiet", "-c", "stranger");
  setupRan();
  commit("not in main");
  git("worktree", "add", "--quiet", "--detach", join(repo, "worktree"), "stranger");
  expect(setupRan()).toBe(false);
  git("switch", "--quiet", "main");
  expect(setupRan()).toBe(true);
  git("switch", "--quiet", "stranger");
  expect(setupRan()).toBe(false);
});

test("a pull of main is set up, a merge of other code is not", () => {
  git("switch", "--quiet", "-c", "newer");
  commit("newer");
  git("switch", "--quiet", "main");
  setupRan();
  git("merge", "--quiet", "newer");
  expect(setupRan()).toBe(false);
  git("reset", "--quiet", "--hard", "HEAD~1");
  git("update-ref", "refs/remotes/origin/main", "newer");
  git("merge", "--quiet", "newer");
  expect(setupRan()).toBe(true);
});

test("restoring a file does not run setup", () => {
  git("checkout", "--quiet", "--", "file");
  expect(setupRan()).toBe(false);
});

test("a tag or a branch that is named origin/main does not count as main", () => {
  git("switch", "--quiet", "-c", "stranger");
  commit("not in main");
  // Without it, git waits for a message in an editor when the person signs all tags.
  git("tag", "--no-sign", "origin/main");
  git("branch", "origin/main");
  setupRan();
  git("worktree", "add", "--quiet", "--detach", join(repo, "worktree"), "stranger");
  expect(setupRan()).toBe(false);
});

test("files from other code do not run while the commit is still main", () => {
  git("switch", "--quiet", "-c", "stranger");
  writeFileSync(join(repo, "file"), "changed");
  git("commit", "--quiet", "--no-gpg-sign", "-a", "-m", "not in main");
  git("switch", "--quiet", "main");
  setupRan();
  git("merge", "--quiet", "--squash", "stranger");
  expect(setupRan()).toBe(false);
  git("switch", "--quiet", "-c", "mine");
  expect(setupRan()).toBe(false);
});
