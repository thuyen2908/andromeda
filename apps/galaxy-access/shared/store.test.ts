import { expect, test } from "vitest";

import { storeDay, storeDayOnAndroid } from "./store.ts";

// 3 in the morning of 26 December in London is still the evening of 25 December in Arizona.
const now = new Date("2026-12-26T03:00:00Z");

test("today is the day in the store, not on this computer", () => {
  expect(storeDay(0, now)).toBe("Friday, December 25, 2026");
});

test("yesterday is one day before", () => {
  expect(storeDay(-1, now)).toBe("Thursday, December 24, 2026");
});

test("the Android app writes the day with a short month and always two digits", () => {
  const newYearsEve = new Date("2026-12-31T20:00:00Z");
  expect(storeDayOnAndroid(0, newYearsEve)).toBe("Thursday Dec 31, 2026");
  expect(storeDayOnAndroid(1, newYearsEve)).toBe("Friday Jan 01, 2027");
});
