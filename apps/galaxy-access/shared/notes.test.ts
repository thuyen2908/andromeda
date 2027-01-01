import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { afterAll, expect, test } from "vitest";

import { Notes } from "./notes.ts";

const folder = mkdtempSync(join(tmpdir(), "notes-"));
afterAll(() => rmSync(folder, { recursive: true }));

test("hides a secret that starts with another one", () => {
  const notes = new Notes(["owner", "owner and more"]);
  const file = join(folder, "what-happened.txt");
  notes.save(file, "A case", "Typed: owner and more");
  expect(readFileSync(file, "utf8")).toContain("Typed: <secret>\n");
});

test("keeps the messages, and hides addresses and logins", () => {
  const notes = new Notes(["staging.example.com", "owner@example.com", "made up"]);
  notes.add("step", "I open the appointment book");
  notes.add("message of the app", "Technician not found");
  notes.add("browser error", "GET wss://other.example.com/live?token=abc failed for owner@example.com");
  const file = join(folder, "what-happened.txt");
  notes.save(file, "A case", "Cannot reach staging.example.com with made up");

  const text = readFileSync(file, "utf8");
  expect(text).toMatch(
    /^A case\n\n.*step: I open the appointment book\n.*message of the app: Technician not found/,
  );
  expect(text).toContain("GET <address> failed for <secret>");
  expect(text).not.toMatch(/example\.com|token|made up/);
});

test("puts the last message of the app in front of an error, but not one from long ago", () => {
  const notes = new Notes(["secret"]);
  const explained = () => {
    const error = { message: "not visible", stack: "Error: not visible\n    at a.ts:1" };
    notes.explain(error);
    return error;
  };
  notes.add("step", "I book");
  expect(explained().message).toBe("not visible");
  notes.addMessage("No secret here");
  notes.add("step", "I see the page");
  expect(explained()).toEqual({
    message: "The app says: No <secret> here\nnot visible",
    stack: "Error: The app says: No <secret> here\nnot visible\n    at a.ts:1",
  });
  notes.add("step", "I go back");
  expect(explained().message).toBe("not visible");
});
