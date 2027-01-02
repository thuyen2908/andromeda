import { describe, expect, it } from "vitest";

import { changedAttendance } from "./timesheet-entries.ts";

describe("changed Timesheet attendance", () => {
  const before = new Map<string, string | null>([["older", "2027-01-02T12:00:00Z"]]);
  const updated = { id: "older", clockOutDt: "2027-01-02T13:00:00Z" };
  const added = { id: "new", clockOutDt: updated.clockOutDt };

  it("prefers an unseen ID even if an older row also changed", () => {
    expect(changedAttendance(before, [updated, added])).toBe(added);
  });

  it("finds a single changed clock-out when an attendance ID is reused", () => {
    expect(changedAttendance(before, [updated])).toBe(updated);
  });

  it("refuses to select a row when the result is empty or unchanged", () => {
    expect(() => changedAttendance(before, [])).toThrow(
      "Expected exactly one new or updated timesheet entry.",
    );
    expect(() => changedAttendance(before, [{ id: "older", clockOutDt: "2027-01-02T12:00:00Z" }])).toThrow(
      "Expected exactly one new or updated timesheet entry.",
    );
  });

  it("refuses ambiguous or missing IDs", () => {
    expect(() => changedAttendance(before, [added, { ...added, id: "another" }])).toThrow(
      "Expected exactly one new or updated timesheet entry.",
    );
    const twoOlder = new Map(before).set("another", null);
    expect(() => changedAttendance(twoOlder, [updated, { ...updated, id: "another" }])).toThrow(
      "Expected exactly one new or updated timesheet entry.",
    );
    expect(() => changedAttendance(before, [{ ...added, id: "" }])).toThrow(
      "Expected exactly one new or updated timesheet entry.",
    );
  });
});
