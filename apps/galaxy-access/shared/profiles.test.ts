import { expect, test } from "vitest";

import { inOrder, leftBehind, pool } from "./profiles.ts";

const now = new Date("2026-12-28T12:00:00Z");
const taken = (profile: string, minutes: number) => ({
  profile,
  takenAt: new Date(now.getTime() - minutes * 60_000),
});

test("takes the oldest profile that was left behind", () => {
  expect(leftBehind([taken("POS-6", 46), taken("POS-7", 60), taken("POS-8", 2)], now)).toBe("POS-7");
});

test("never takes one that a run can still use", () => {
  expect(leftBehind([taken("POS-6", 5), taken("POS-7", 44)], now)).toBeUndefined();
});

test("phones that start together begin at different places", () => {
  expect(inOrder(3).slice(0, 2)).toEqual(["POS-4", "POS-5"]);
  expect(inOrder(18).slice(0, 2)).toEqual(["POS-19", "POS-1"]);
  expect(inOrder(23)[0]).toBe("POS-5");
});

test("a phone looks at every profile, wherever it begins", () => {
  expect(inOrder().toSorted()).toEqual(pool.toSorted());
});
