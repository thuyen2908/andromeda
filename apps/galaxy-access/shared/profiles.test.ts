import { expect, test } from "vitest";

import { leftBehind } from "./profiles.ts";

const now = new Date("2026-12-28T12:00:00Z");
const taken = (profile: string, minutes: number) => ({
  profile,
  takenAt: new Date(now.getTime() - minutes * 60_000),
});

test("takes the oldest profile", () => {
  expect(leftBehind([taken("POS-6", 31), taken("POS-7", 45), taken("POS-8", 2)], now)).toBe("POS-7");
});

test("never takes one that a run can still use, and says how long to wait", () => {
  expect(() => leftBehind([taken("POS-6", 5), taken("POS-7", 18)], now)).toThrow("Try again in 12 minutes");
});

test("says when the store has none of the profiles", () => {
  expect(() => leftBehind([], now)).toThrow("none of the POS profiles");
});
