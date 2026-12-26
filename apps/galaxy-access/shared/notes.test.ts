import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import { Notes } from "./notes.ts";

test("keeps the messages, and hides addresses and logins", () => {
  const notes = new Notes(["staging.example.com", "owner@example.com", "made up"]);
  notes.add("step", "I open the appointment book");
  notes.add("message of the app", "Technician not found");
  notes.add("browser error", "GET wss://other.example.com/live?token=abc failed for owner@example.com");
  const file = join(mkdtempSync(join(tmpdir(), "notes-")), "what-happened.txt");
  notes.save(file, "A case", "Cannot reach staging.example.com with made up");

  const text = readFileSync(file, "utf8");
  expect(text).toMatch(
    /^A case\n\n.*step: I open the appointment book\n.*message of the app: Technician not found/,
  );
  expect(text).toContain("GET <address> failed for <secret>");
  expect(text).not.toMatch(/example\.com|token|made up/);
});
