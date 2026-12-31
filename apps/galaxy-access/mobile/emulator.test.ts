import { expect, test } from "vitest";

import { emulators, findOurs, readId } from "./emulator.ts";

test("finds the emulator next to a real phone", () => {
  expect(emulators("List of devices attached\nR5CT10ABCDE\tdevice\nemulator-5554\tdevice")).toEqual([
    "emulator-5554",
  ]);
});

test("never uses a real phone", () => {
  expect(emulators("List of devices attached\nR5CT10ABCDE\tdevice")).toEqual([]);
});

test("waits for an emulator that is still starting", () => {
  expect(emulators("List of devices attached\nemulator-5554\toffline")).toEqual([]);
});

const others = "List of devices attached\nemulator-5554\tdevice\nemulator-5556\tdevice";

/** Pretends to be `adb`. The emulator of somebody else has the name of its phone as its ID, or does not answer. */
const pretend = (ids: Record<string, string>) => async (device: string) => {
  const id = ids[device];
  if (id === undefined) throw new Error("no answer");
  return id;
};

test("leaves the emulator of somebody else alone, also when it comes first or does not answer", async () => {
  const ids = { "emulator-5554": "Medium_Phone", "emulator-5556": "ours" };
  expect(await findOurs(others, "ours", pretend(ids))).toBe("emulator-5556");
  expect(await findOurs(others, "ours", pretend({ "emulator-5556": "ours" }))).toBe("emulator-5556");
});

test("goes on waiting when only the emulator of somebody else is there", async () => {
  expect(await findOurs(others, "ours", pretend({ "emulator-5554": "Medium_Phone" }))).toBeUndefined();
});

test("reads the ID of an emulator on every system", () => {
  expect(readId("ours\nOK")).toBe("ours");
  expect(readId("ours\r\r\nOK")).toBe("ours"); // Windows
});
