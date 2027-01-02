import { expect, test } from "vitest";

import { earliestSearchDate } from "./appointment-range.ts";

test("allows 31 days across the December boundary", () => {
  expect(earliestSearchDate(Date.UTC(2027, 0, 1))).toBe(Date.UTC(2026, 11, 1));
});

test("clamps a day that does not exist in the previous month", () => {
  expect(earliestSearchDate(Date.UTC(2027, 2, 31))).toBe(Date.UTC(2027, 1, 28));
  expect(earliestSearchDate(Date.UTC(2028, 2, 31))).toBe(Date.UTC(2028, 1, 29));
});
