import { describe, expect, it } from "vitest";

import { closeOutTimes } from "./timesheet-times.ts";

describe("Close Out times", () => {
  it("reads both timestamps from Android's combined attendance cell", () => {
    expect(closeOutTimes(["Employee", "01/02/2027 01:25 AM | 01/02/2027 02:10 AM", "Clock Back In"])).toEqual(
      ["01:25 AM", "02:10 AM"],
    );
  });

  it("returns no timestamps when the row is absent", () => {
    expect(closeOutTimes([])).toEqual([]);
  });

  it("does not report a complete pair when the clock-out value is missing or invalid", () => {
    expect(closeOutTimes(["01/02/2027 01:25 AM | Invalid date", "Clock Back In"])).toEqual(["01:25 AM"]);
  });
});
