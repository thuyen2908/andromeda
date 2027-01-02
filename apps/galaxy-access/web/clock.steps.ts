import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { clockIn, clockInOther, clockOut, dailyTask, enterPin, inQueue } from "./clock.ts";
import { test, waitForHome } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When("I clock in as {string}", async ({ page, people, pinOf }, person: string) => {
  const name = people.name(person);
  await waitForHome(page);
  await clockIn(page, name, () => pinOf(name, "name"));
});

When("I clock out as {string}", async ({ page, people, pinOf }, person: string) => {
  const name = people.name(person);
  await clockOut(page, name, () => pinOf(name, "name"));
});

When("I open Clock In Others", async ({ page, pinOf }) => {
  await dailyTask(page, "Clock In Others");
  await enterPin(page, pinOf("Owner"));
  await expect(page.getByRole("banner").getByText("Clock In Others", { exact: true })).toBeVisible();
});

When("I clock in {string} from Clock In Others", async ({ page, people }, person: string) => {
  await clockInOther(page, people.name(person));
});

Then("{string} is in the queue", async ({ page, people }, person: string) => {
  await expect(inQueue(page, people.name(person))).toBeVisible();
});

Then("{string} is not in the queue", async ({ page, people }, person: string) => {
  await expect(inQueue(page, people.name(person))).toHaveCount(0);
});
