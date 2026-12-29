import { expect, test } from "vitest";

import { type Employee, findPin } from "./employees.ts";

const employee = (nickName: string, changes: Partial<Employee> = {}): Employee => ({
  nickName,
  isActive: true,
  password: "0815",
  ...changes,
});

test("finds the PIN by the whole name, and keeps a zero at its start", () => {
  const employees = [employee("Anna Lee", { password: "1111" }), employee("Anna")];
  expect(findPin(employees, "Anna")).toBe("0815");
});

test("skips somebody who does not work there any more", () => {
  const employees = [employee("Anna", { isActive: false, password: "1111" }), employee("Anna")];
  expect(findPin(employees, "Anna")).toBe("0815");
});

test.each([
  ["nobody has the name", [employee("Freya")], 'no active employee "Anna"'],
  ["two people have the name", [employee("Anna"), employee("Anna")], 'more than one active employee "Anna"'],
  ["the employee has no PIN", [employee("Anna", { password: "" })], '"Anna" has no PIN'],
])("says what is wrong in the portal when %s", (_name, employees, message) => {
  expect(() => findPin(employees, "Anna")).toThrow(message);
});
