import { expect, test } from "vitest";

import { storeName } from "./store.ts";
import { zoneOf } from "./time-zone.ts";

const other = { dbaName: "A REAL SALON", timeZone: "America/Chicago" };

test("reads the time zone of our store, and of no other one", () => {
  expect(zoneOf([other, { dbaName: storeName, timeZone: "America/Phoenix" }])).toBe("America/Phoenix");
});

test("says what is wrong when our store is missing, there twice, or has no time zone", () => {
  const ours = { dbaName: storeName, timeZone: "America/Phoenix" };
  expect(() => zoneOf([other])).toThrow("0 stores");
  expect(() => zoneOf([ours, ours])).toThrow("2 stores");
  expect(() => zoneOf([{ dbaName: storeName, timeZone: null }])).toThrow("has no time zone");
  const label = { dbaName: storeName, timeZone: "Eastern Standard Time (EST)" };
  expect(() => zoneOf([label])).toThrow("Invalid time zone");
});
