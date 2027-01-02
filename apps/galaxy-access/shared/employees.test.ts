import { expect, test } from "vitest";

import { type Employee, findPin, findPinByName } from "./employees.ts";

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

test("finds an active person's PIN by their exact nickname", () => {
  expect(
    findPinByName(
      [
        { ...owner(), name: "Avery A" },
        { ...owner({ isActive: false }), name: "Avery" },
        { ...owner({ pin: "0210" }), name: "Avery" },
      ],
      "Avery",
    ),
  ).toBe("0210");
});

test.each(
  [
    [],
    [{ ...owner({ pin: "" }), name: "Avery" }],
    [
      { ...owner(), name: "Avery" },
      { ...owner(), name: "Avery" },
    ],
  ].map((employees) => ({ employees })),
)("requires one unambiguous active nickname with a PIN", ({ employees }) => {
  expect(() => findPinByName(employees, "Avery")).toThrow('exactly one active employee named "Avery"');
});
