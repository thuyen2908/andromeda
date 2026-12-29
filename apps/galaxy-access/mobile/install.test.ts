import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { sha256 } from "@repo/app-files/builds";
import { expect, test } from "vitest";

import { copyChecked } from "./install.ts";

test("refuses a file with the right name that another worktree has replaced", async () => {
  const folder = mkdtempSync(join(tmpdir(), "install-"));
  const file = join(folder, "app.apk");
  const copy = join(folder, "copy.apk");
  writeFileSync(file, "the version that we test");
  const checksum = await sha256(file);
  await copyChecked(file, copy, checksum);

  writeFileSync(file, "another version");
  expect(await sha256(copy)).toBe(checksum);
  await expect(copyChecked(file, copy, checksum)).rejects.toThrow("mise run app:download");
});
