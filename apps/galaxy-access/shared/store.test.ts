import { expect, test } from "vitest";

import { storeDay } from "./store.ts";

// 3 in the morning of 26 December in London is still the evening of 25 December in Arizona.
const now = new Date("2026-12-26T03:00:00Z");

test("today is the day in the store, not on this computer", () => {
  expect(storeDay(0, now)).toBe("Friday, December 25, 2026");
});

test("yesterday is one day before", () => {
  expect(storeDay(-1, now)).toBe("Thursday, December 24, 2026");
});
