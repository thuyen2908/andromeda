import { readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { patternOf, wordsOf } from "./cases.ts";
import { applyChanges, changesOf, differences, singleTags, switches } from "./switches.ts";

const past = "appointments.isAllowAppointmentPriorToCurrentDate";
const reopen = "appointments.isBackToCurrentDate";

/** A store with every switch as the list has it. */
function defaultStore() {
  const store: Record<string, unknown> = {};
  for (const { name, on, opposite } of switches.values()) {
    const [group = "", key] = name.split(".");
    const value = on !== (opposite ?? false);
    store[group] = key ? { ...Object(store[group]), [key]: value } : value;
  }
  return store;
}

test("every switch of the list has a name of its own", () => {
  const list: Record<string, object[]> = JSON.parse(
    readFileSync(join(import.meta.dirname, "../default-switches.json"), "utf8"),
  );
  const all = Object.values(list).flat();
  for (const one of all)
    expect(one).toMatchObject({
      label: expect.any(String),
      name: expect.any(String),
      on: expect.any(Boolean),
    });
  expect(switches.size).toBe(all.length);
  for (const name of switches.keys()) expect(name).toMatch(/^[a-z\d]+(-[a-z\d]+)*$/);
});

test.each([
  ["add-edit-past-appts", past],
  ["online-appointment-check-perform-unassign-tech", "appointments.isCheckPerformUnassignTechOnline"],
  ["business-hours-monday", "businessHours.isMon"],
  ["online-hours-monday", "onlineHours.isMon"],
])("%s is %s in the app", (tag, name) => {
  expect(switches.get(tag)?.name).toBe(name);
});

test("one tag can hold several switches", () => {
  const tags = ["@APT-1", "@web", "@toggle-on:add-edit-past-appts,auto-reset", "@toggle-off:show-customer"];
  expect(changesOf(tags).map(({ name, value }) => [name, value])).toEqual([
    [past, true],
    ["isAutoReset", true],
    [switches.get("show-customer")?.name, false],
  ]);
  expect(tags.flatMap(singleTags)).toContain("@toggle-on:auto-reset");
});

test("a switch whose name inside says the opposite is turned around", () => {
  const [change] = changesOf(["@toggle-on:require-deposit-to-link-appointment"]);
  expect(change).toMatchObject({ name: "miscellaneous.isNotRequireDeposit", value: false });
});

test.each([
  ["@toggle-on:add-edit-past-appt", 'no switch has the name "add-edit-past-appt"'],
  ["@toggle-on:add-edit-past-appts,", 'no switch has the name ""'],
  ["@toggle-on:", 'no switch has the name ""'],
  ["@toggle-on:monday", "Did you mean business-hours-monday or online-hours-monday?"],
])("%s is refused", (tag, message) => {
  expect(() => changesOf([tag])).toThrow(message);
});

test("a switch cannot be on and off in one case", () => {
  const tags = ["@toggle-on:auto-reset,add-edit-past-appts", "@toggle-off:add-edit-past-appts"];
  expect(() => changesOf(tags)).toThrow('"add-edit-past-appts" cannot be on and off');
});

test("only the switches of the case change, and a run names what somebody has moved", () => {
  const store = defaultStore();
  expect(differences(store)).toEqual([]);
  applyChanges(store, changesOf(["@toggle-on:add-edit-past-appts", "@toggle-off:go-back-to-current-date"]));
  expect(store["appointments"]).toMatchObject({
    [past.split(".")[1] ?? ""]: true,
    [reopen.split(".")[1] ?? ""]: false,
  });
  expect(differences(store)).toEqual(["add-edit-past-appts is on", "go-back-to-current-date is off"]);
});

test("a switch that the app no longer has is an error, because the case would pass with the wrong store", () => {
  expect(() => applyChanges({ appointments: {} }, changesOf(["@toggle-on:add-edit-past-appts"]))).toThrow(
    'no longer gets the switch "Add / Edit Past Appts"',
  );
});

test.each([
  ["@APT-1 @toggle-on:a", true],
  ["@APT-1 @toggle-on:b,a", true],
  ["@APT-1 @toggle-on:a,b", true],
  ["@APT-1 @toggle-on:b,a,c", true],
  ["@APT-1 @toggle-on:a-2", false],
  ["@APT-1 @toggle-on:b-a", false],
  ["@APT-1 @toggle-off:a", false],
])("--only toggle-on:a and the tags %s", (tags, fits) => {
  expect(new RegExp(patternOf(wordsOf("LOG, toggle-on:a"))).test(tags)).toBe(fits);
});

test("--only still takes nothing else with a colon", () => {
  expect(() => wordsOf("web:a")).toThrow('"web:a" is no tag');
});
