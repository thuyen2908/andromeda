import { existsSync, mkdirSync, mkdtempSync, readFileSync, renameSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { beforeEach, expect, test } from "vitest";

import { syncSkills } from "./sync-skills.ts";

let root: string;
const shared = (name: string) => join(root, ".agents", "skills", name);
const copied = (name: string) => join(root, ".claude", "skills", name);
const addSkill = (folder: string, text: string) => {
  mkdirSync(folder, { recursive: true });
  writeFileSync(join(folder, "SKILL.md"), text);
};

beforeEach(() => {
  root = mkdtempSync(join(tmpdir(), "sync-skills-"));
  addSkill(shared("one"), "v1");
});

test("copies skills and updates them on the next run", () => {
  syncSkills(root);
  addSkill(shared("one"), "v2");
  syncSkills(root);
  expect(readFileSync(join(copied("one"), "SKILL.md"), "utf8")).toBe("v2");
});

test("removes a renamed skill but keeps the developer's own skill", () => {
  syncSkills(root);
  addSkill(copied("mine"), "personal");
  renameSync(shared("one"), shared("two"));
  syncSkills(root);
  expect(existsSync(copied("one"))).toBe(false);
  expect(existsSync(copied("two"))).toBe(true);
  expect(existsSync(copied("mine"))).toBe(true);
});

test("refuses to overwrite a skill it did not copy", () => {
  addSkill(copied("one"), "personal");
  expect(() => syncSkills(root)).toThrow("not ours");
  expect(readFileSync(join(copied("one"), "SKILL.md"), "utf8")).toBe("personal");
});
