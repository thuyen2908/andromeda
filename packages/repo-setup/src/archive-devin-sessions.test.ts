import { expect, test } from "vitest";

import { finishedSessions, readSessions, type Session } from "./archive-devin-sessions.ts";

const merged = "https://github.com/o/r/pull/29";
const other = "https://github.com/o/r/pull/30";
const session = (changes: Partial<Session>): Session => ({
  session_id: "a",
  // Right after the merge, Devin can still call it open.
  pull_requests: [{ pr_url: merged, pr_state: "open" }],
  ...changes,
});

test.each([
  ["the session of the merged pull request", session({}), ["a"]],
  ["one without a pull request", session({ pull_requests: [] }), []],
  ["one of another pull request", session({ pull_requests: [{ pr_url: other, pr_state: "merged" }] }), []],
])("%s", (_name, given, archived) => {
  expect(finishedSessions([given], merged)).toEqual(archived);
});

test.each([
  ["open", []],
  [null, []],
  ["closed", ["a"]],
  ["merged", ["a"]],
])("a second pull request that is %s", (pr_state, archived) => {
  const both = session({
    pull_requests: [
      { pr_url: merged, pr_state: "merged" },
      { pr_url: other, pr_state },
    ],
  });
  expect(finishedSessions([both], merged)).toEqual(archived);
});

test("reads the sessions from an answer of Devin", () => {
  const sessions = [session({}), session({ pull_requests: [] })];
  expect(readSessions({ items: sessions, has_next_page: false })).toEqual(sessions);
});

test.each([
  ["no list", {}],
  ["a session without an ID", { items: [{ pull_requests: [] }] }],
  ["a pull request without a state", { items: [{ session_id: "a", pull_requests: [{ pr_url: merged }] }] }],
])("refuses an answer with %s", (_name, answer) => {
  expect(() => readSessions(answer)).toThrow("looks different");
});
