import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When("I open Timesheet for {string}", async ({ timesheet, people, pinOf }, person: string) => {
  await timesheet.open(people.name(person), pinOf("Owner"));
});

When("I remember their timesheet entries", ({ timesheet }) => {
  timesheet.rememberEntries();
});

When("I delete the new timesheet entry", async ({ timesheet }) => {
  await timesheet.deleteNewEntry();
});

When("I add the timesheet entry again at a regular rate of {int}", async ({ timesheet }, rate: number) => {
  await timesheet.addEntry(rate);
});

Then("the app confirms that it saved the attendance", async ({ page }) => {
  await expect(page.getByText("Attendance has been saved successfully", { exact: true })).toBeVisible();
});

When("I remember their open timesheet entry", ({ timesheet }) => {
  timesheet.rememberOpenEntry();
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
