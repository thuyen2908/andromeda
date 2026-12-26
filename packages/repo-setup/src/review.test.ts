import { expect, test } from "vitest";

import { isReview, minutesToWait } from "./review.ts";

test("waits as long as the tool says, and one minute more", () => {
  expect(minutesToWait("> **Next included review available in 40 minutes.**")).toBe(41);
  expect(minutesToWait("Next included review available in 1 hour and 5 minutes.")).toBe(66);
});

test("does not wait when there is no limit", () => {
  expect(minutesToWait("No actionable comments were generated in the recent review.")).toBeUndefined();
});

test("does not take an answer in a thread for a review", () => {
  expect(isReview({ state: "COMMENTED", bodyText: "" })).toBe(false);
  expect(isReview({ state: "COMMENTED", bodyText: "Review comments" })).toBe(true);
  expect(isReview({ state: "APPROVED", bodyText: "" })).toBe(true);
});
