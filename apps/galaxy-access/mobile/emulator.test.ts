import { expect, test } from "vitest";

import { findEmulator } from "./emulator.ts";

test("finds the emulator next to a real phone", () => {
  expect(findEmulator("List of devices attached\nR5CT10ABCDE\tdevice\nemulator-5554\tdevice")).toBe(
    "emulator-5554",
  );
});

test("never uses a real phone", () => {
  expect(findEmulator("List of devices attached\nR5CT10ABCDE\tdevice")).toBeUndefined();
});

test("waits for an emulator that is still starting", () => {
  expect(findEmulator("List of devices attached\nemulator-5554\toffline")).toBeUndefined();
});
