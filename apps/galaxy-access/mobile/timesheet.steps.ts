import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";
import { waitForText } from "./menu.ts";

const { Before, When, Then } = createBdd(test);

Before("@TIME-1", () => {
  test.setTimeout(240_000);
});

When("I open Timesheet for {string}", async ({ timesheet, people, pinOf }, person: string) => {
  await timesheet.open(people.name(person), pinOf("Owner"));
});

When("I remember their timesheet entries", async ({ timesheet }) => {
  await timesheet.rememberEntries();
});

When("I delete the new timesheet entry", async ({ timesheet }) => {
  await timesheet.deleteNewEntry();
});

When("I add the timesheet entry again at a regular rate of {int}", async ({ timesheet }, rate: number) => {
  await timesheet.addEntry(rate);
});

Then("the app confirms that it saved the attendance", async ({ app }) => {
  await waitForText(app, "Attendance has been saved successfully");
});

When("I remember their open timesheet entry", async ({ timesheet }) => {
  await timesheet.rememberOpenEntry();
});

When("I open Close Out", async ({ timesheet, pinOf }) => {
  await timesheet.openCloseOut(pinOf("Owner"));
});

When("I clock out {string} from Close Out", async ({ timesheet, people }, person: string) => {
  await timesheet.clockOut(people.name(person));
});

Then("Close Out shows their clock-out time and lets them clock back in", async ({ timesheet }) => {
  await timesheet.rememberCloseOutTime();
});

Then("Timesheet shows the same clock-out time", async ({ timesheet }) => {
  await timesheet.checkCloseOutTime();
});
