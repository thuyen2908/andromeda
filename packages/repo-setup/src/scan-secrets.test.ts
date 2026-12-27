import { execFileSync, spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { afterAll, beforeAll, expect, test } from "vitest";

const script = resolve(import.meta.dirname, "scan-secrets.ts");
const secret = "made-up-user@example.test";
const webSecret = "made-up-merchant@example.test";
let folder: string;

/** Uses only the key of this test, never the one of the developer. Without a name, there is no key at all. */
function run(command: string, args: string[], keyFile?: string, input?: string) {
  const { FNOX_AGE_KEY: _key, FNOX_AGE_KEY_FILE: _file, ...env } = process.env;
  return spawnSync(command, args, {
    cwd: join(folder, "repo"),
    encoding: "utf8",
    env: {
      ...env,
      FNOX_CONFIG_DIR: join(folder, "config"),
      ...(keyFile ? { FNOX_AGE_KEY_FILE: join(folder, keyFile) } : {}),
    },
    ...(input ? { input } : {}),
  });
}

function commitWith(text: string, keyFile?: string) {
  writeFileSync(join(folder, "repo", "note.md"), text);
  execFileSync("git", ["add", "."], { cwd: join(folder, "repo") });
  const { status, stdout, stderr } = run(process.execPath, [script], keyFile);
  return { status, output: stdout + stderr };
}

beforeAll(() => {
  folder = mkdtempSync(join(tmpdir(), "scan-secrets-"));
  mkdirSync(join(folder, "repo"));
  mkdirSync(join(folder, "config"));
  execFileSync("git", ["init", "--quiet", join(folder, "repo")]);
  for (const name of ["key", "other-key", "web-key"]) {
    execFileSync("ssh-keygen", ["-q", "-t", "ed25519", "-N", "", "-C", "test", "-f", join(folder, name)]);
  }
  writeFileSync(join(folder, "broken-key"), "this is not a key");

  const publicKey = readFileSync(join(folder, "key.pub"), "utf8").trim();
  const webKey = readFileSync(join(folder, "web-key.pub"), "utf8").trim();
  writeFileSync(
    join(folder, "repo", "fnox.toml"),
    `default_provider = "age"\nif_missing = "error"\n\n[providers.age]\ntype = "age"\nrecipients = ["${publicKey}"]\n
[providers.web]\ntype = "age"\nrecipients = ["${publicKey}", "${webKey}"]\n`,
  );
  for (const saved of [
    run("fnox", ["set", "TEST_USERNAME"], "key", secret),
    run("fnox", ["set", "WEB_USERNAME", "--provider", "web"], "key", webSecret),
  ]) {
    if (saved.status !== 0) throw new Error(saved.stderr || String(saved.error));
  }
});

afterAll(() => rmSync(folder, { recursive: true, force: true }));

test("stops a commit with a readable secret", () => {
  const result = commitWith(`Sign in as ${secret}`, "key");
  expect(result.status).toBe(1);
  expect(result.output).toContain("TEST_USERNAME");
  expect(result.output).not.toContain(secret);
});

test("lets a clean commit through", () => {
  expect(commitWith("Sign in as the merchant", "key").status).toBe(0);
});

test.each([undefined, "other-key"])("does not block a developer without access, key: %s", (keyFile) => {
  const result = commitWith(`Sign in as ${secret}`, keyFile);
  expect(result.status).toBe(0);
  expect(result.output).toContain("You have no key");
});

test("stops a commit with a value that a key opens, when it cannot open all", () => {
  const leak = commitWith(`Sign in as ${webSecret}`, "web-key");
  expect(leak.status).toBe(1);
  expect(leak.output).toContain("WEB_USERNAME");
  expect(leak.output).not.toContain(webSecret);
});

test("lets a clean commit through and names the values that a key cannot open", () => {
  const clean = commitWith("Sign in as the merchant", "web-key");
  expect(clean.status).toBe(0);
  expect(clean.output).toContain("TEST_USERNAME");
});

test("stops the commit when the key cannot be read", () => {
  expect(commitWith("Sign in as the merchant", "broken-key").status).toBe(1);
});
