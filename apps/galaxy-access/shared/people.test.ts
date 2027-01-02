import { expect, test } from "vitest";

import type { Employee } from "./employees.ts";
import { choosePeople, kinds, People, wantedBy } from "./people.ts";

const person = (kind: string, name: string, changes: object = {}): Employee =>
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- only what `kinds` names counts here
  ({
    name,
    role: "Employee",
    isActive: true,
    pin: "1234",
    settings: { ...kinds[kind]?.settings, ...changes },
  }) as Employee;
const store = (changes: object = {}): Employee[] => [
  ...Array.from({ length: 20 }, (_, index) => person("Employee", `E${index + 10}`)),
  person("Employee", "Extra", changes),
  ...Array.from({ length: 8 }, (_, index) => person("Employee", `B${index + 1}`, { isAddToApptBook: true })),
  person("Hourly employee", "H1"),
  person("Hourly employee", "H2"),
  person("Default technician", "D"),
];

test("takes as many as we need, and not everybody who fits", () => {
  const pool = choosePeople(store());
  expect(pool["Employee"]).toHaveLength(20);
  expect(pool["Hourly employee"]).toEqual(["H1", "H2"]);
});

test("lends appointment book employees separately", () => {
  const pool = choosePeople(store());
  expect(pool["Bookable employee"]).toEqual(Array.from({ length: 8 }, (_, index) => `B${index + 1}`));
  expect(pool["Employee"]).not.toContain("B1");
  expect(wantedBy(['Given I work with "Bookable employee 1"'])).toEqual(["Bookable employee 1"]);
});

test.each([0, 7])("stops when only %s bookable employees fit", (count) => {
  const all = store().filter(({ name }) => !name.startsWith("B") || Number(name.slice(1)) <= count);
  expect(() => choosePeople(all)).toThrow(`only ${count} people for "Bookable employee", and 8 are needed`);
});

test("does not take somebody whose settings were changed, and takes another one", () => {
  const all = [person("Employee", "A", { cashPct: 40 }), ...store()];
  expect(choosePeople(all)["Employee"]).not.toContain("A");
});

test("never lends somebody whose name another one has too", () => {
  const all = [person("Employee", "A"), person("Employee", "A"), ...store()];
  expect(choosePeople(all)["Employee"]).not.toContain("A");
});

test("says who was changed when too few are left", () => {
  const all = store({ cashPct: 40 }).slice(1);
  expect(() => choosePeople(all)).toThrow(/only 19 people for "Employee".*Extra: cashPct is 40 and not 50/);
});

test("finds everybody in the step, and the last word is free", () => {
  expect(wantedBy(['Given I work with "Employee 1" and "Hourly employee B"', "When I open it"])).toEqual([
    "Employee 1",
    "Hourly employee B",
  ]);
  expect(wantedBy(["Given the merchant is signed in"])).toEqual([]);
});

test.each([
  ["two steps", ['Given I work with "Employee 1"', 'And I work with "Employee 2"'], "in one step"],
  ["a name of a person", ['Given I work with "Dylan"'], "Nobody can be borrowed"],
  ["the same twice", ['Given I work with "Employee 1" and "Employee 1"'], "the same name"],
])("refuses %s", (_what, steps, message) => {
  expect(() => wantedBy(steps)).toThrow(message);
});

test("puts the real name into a step for the AI", () => {
  const people = new People(new Map([["Employee 1", "Avery"]]));
  expect(people.fill('I clock in as "Employee 1"')).toBe('I clock in as "Avery"');
  expect(() => people.name("Employee 2")).toThrow('Given I work with "Employee 2"');
});
