import { expect, test } from "vitest";

import { type Employee, findPin } from "./employees.ts";

type Person = Pick<Employee, "role" | "isActive" | "pin">;
const owner = (changes: Partial<Person> = {}): Person => ({
  role: "Owner",
  isActive: true,
  pin: "0815",
  ...changes,
});

test("takes the first one with the role, and keeps a zero at the start of the PIN", () => {
  const employees = [owner({ role: "Manager", pin: "1111" }), owner(), owner({ pin: "2222" })];
  expect(findPin(employees, "Owner")).toBe("0815");
});

test.each([
  ["does not work there any more", { isActive: false }],
  ["has no PIN", { pin: "" }],
])("skips somebody who %s", (_name, changes) => {
  expect(findPin([owner({ ...changes }), owner({ pin: "2222" })], "Owner")).toBe("2222");
  expect(() => findPin([owner(changes)], "Owner")).toThrow('no active employee with the role "Owner"');
});
