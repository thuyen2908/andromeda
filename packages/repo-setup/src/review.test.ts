import { expect, test } from "vitest";

import {
  failedChecks,
  hasFinished,
  haveEnded,
  isCommit,
  isReason,
  isReview,
  joinThreads,
  minutesToWait,
  newestChecks,
  tools,
  whySkipped,
} from "./review.ts";

test("waits as long as the tool says, and one minute more", () => {
  expect(minutesToWait("> **Next included review available in 40 minutes.**")).toBe(41);
  expect(minutesToWait("Next included review available in 1 hour and 5 minutes.")).toBe(66);
});

test("does not wait when there is no limit", () => {
  expect(minutesToWait("No actionable comments were generated in the recent review.")).toBeUndefined();
});

test("does not take an answer in a thread for a review", () => {
  expect(isReview({ state: "COMMENTED", body_text: "" })).toBe(false);
  expect(isReview({ state: "COMMENTED", body_text: "Review comments" })).toBe(true);
  expect(isReview({ state: "APPROVED", body_text: "" })).toBe(true);
});

const check = { name: "CodeRabbit", state: "SUCCESS", completedAt: "2026-12-26T16:05:14Z" };
const kodus = { ...check, name: "Kody Code Review" };
const web = { ...check, name: "web" };
const pending = { state: "PENDING" };

test("sees in the check of a tool that it has finished", () => {
  const asked = "2026-12-26T15:59:15Z";
  expect(hasFinished([check], "CodeRabbit", asked)).toBe(true);
  expect(hasFinished([check], "CodeRabbit")).toBe(true);
  expect(hasFinished([check], "Kody Code Review", asked)).toBe(false);
  expect(hasFinished([kodus], "Kody Code Review", asked)).toBe(true);
  expect(hasFinished([{ ...check, state: "SKIPPED" }], "CodeRabbit", asked)).toBe(false);
  expect(hasFinished([check], "CodeRabbit", "2026-12-26T16:10:00Z")).toBe(false);
});

// The texts are from pull request 28.
const nothingNew = "No changed files in this pull request.";
const skipped = (tool: { check: string }, summary: string) => ({
  id: 1,
  name: tool.check,
  status: "completed",
  conclusion: "skipped",
  completed_at: "2026-12-27T00:42:15Z",
  output: { summary },
});

test("sees that a tool skipped the review after we asked, and why", () => {
  const asked = "2026-12-27T00:40:21Z";
  for (const tool of [tools.kodus, tools.coderabbit]) {
    expect(whySkipped([skipped(tool, `${nothingNew}\nMore`)], tool, asked)).toBe(nothingNew);
  }
  expect(whySkipped([skipped(tools.kodus, nothingNew)], tools.coderabbit, asked)).toBeUndefined();
  expect(
    whySkipped([{ ...skipped(tools.kodus, nothingNew), conclusion: "success" }], tools.kodus, asked),
  ).toBeUndefined();
});

test("does not take a check that was skipped before we asked for the answer", () => {
  const asked = "2026-12-27T00:45:00Z";
  expect(whySkipped([skipped(tools.kodus, nothingNew)], tools.kodus, asked)).toBeUndefined();
});

test("does not take the skipped check of a push for the answer, also when it comes after we asked", () => {
  const asked = "2026-12-27T00:42:14Z";
  const ofKodus = skipped(tools.kodus, "Manual mode requires @kody start-review.");
  const ofCodeRabbit = skipped(
    tools.coderabbit,
    "Result: Skipped\nReview skipped: manual review required for this OSS repository",
  );
  expect(whySkipped([ofKodus], tools.kodus, asked)).toBeUndefined();
  expect(whySkipped([ofCodeRabbit], tools.coderabbit, asked)).toBeUndefined();
  expect(whySkipped([ofKodus, skipped(tools.kodus, nothingNew)], tools.kodus, asked)).toBe(nothingNew);
});

test("goes on waiting when a skipped check gives no reason", () => {
  expect(whySkipped([skipped(tools.kodus, "")], tools.kodus, "2026-12-27T00:40:21Z")).toBeUndefined();
});

test("lets a failing test stop a review, but not a failing review tool", () => {
  expect(failedChecks([web, { ...web, state: "FAILURE" }])).toEqual(["web: FAILURE"]);
  const failure = { state: "FAILURE" };
  expect(failedChecks([{ ...check, ...failure }, { ...kodus, ...failure }, web])).toEqual([]);
});

test("waits for our own checks", () => {
  expect(haveEnded([web, check], "CodeRabbit")).toBe(true);
  expect(haveEnded([{ ...web, ...pending }], "CodeRabbit")).toBe(false);
});

test("waits for a review by the same tool that is running", () => {
  expect(haveEnded([web, { ...kodus, ...pending }], "Kody Code Review")).toBe(false);
});

test("does not wait for the other tool", () => {
  expect(haveEnded([web, { ...kodus, ...pending }], "CodeRabbit")).toBe(true);
});

test("does not take a list without our own checks for finished", () => {
  expect(haveEnded([], "CodeRabbit")).toBe(false);
  expect(haveEnded([{ ...kodus, state: "SKIPPED" }], "CodeRabbit")).toBe(false);
});

test("knows a commit from other words", () => {
  expect(isCommit("c7728a1")).toBe(true);
  expect(isCommit("wrong")).toBe(false);
});

test("does not take a single word as the reason to close a finding", () => {
  expect(isReason("The app moves the slots, so the check has to wait.")).toBe(true);
  expect(isReason("wrong")).toBe(false);
});

test("takes the newest run of a check that ran twice", () => {
  const run = { ...skipped(tools.kodus, ""), name: "web" };
  const failed = { ...run, id: 7, conclusion: "failure" };
  const again = { ...run, id: 9, status: "in_progress", conclusion: null, completed_at: null };
  expect(newestChecks([again, failed])).toEqual([{ name: "web", state: "IN_PROGRESS", completedAt: "" }]);
});

// The shape is from pull request 44, read in Claude's cloud.
test("gives a thread of Claude's cloud the author and the text of its first comment", () => {
  const thread = { resolved: false, path: "a.ts", line: 3, comment_ids: [12, 15] };
  const comments = [
    { id: 15, user: { login: "thuyen2908" }, body_text: "Fixed in c7728a1." },
    { id: 12, user: { login: "kody-ai[bot]" }, body_text: "Wrong" },
  ];
  expect(joinThreads([thread], comments)).toEqual([
    { id: "12", isResolved: false, path: "a.ts", line: 3, author: "kody-ai[bot]", text: "Wrong" },
  ]);
});
