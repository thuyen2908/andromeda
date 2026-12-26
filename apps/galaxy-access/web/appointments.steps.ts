import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { storeDay } from "../shared/store.ts";
import { test } from "./fixtures.ts";

const { Given, When, Then } = createBdd(test);

Given("the merchant is signed in", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByText("APPT BOOK")).toBeVisible();
});

When("I open the appointment book", async ({ page }) => {
  await page.getByText("APPT BOOK").click();
});

Then("the book shows today, with a column for {string}", async ({ page }, column: string) => {
  const book = page.getByRole("application", { name: `Day of ${storeDay(0)}` });
  await expect(book).toBeVisible();
  await expect(book.getByRole("cell", { name: column, exact: true })).toBeVisible();
});

When("I go to the day before", async ({ page }) => {
  // The button has no name for screen readers, only its icon tells what it does.
  await page
    .getByRole("button")
    .filter({ has: page.getByTestId("ArrowLeftIconIcon") })
    .first()
    .click();
});

Then("the book shows yesterday", async ({ page }) => {
  await expect(page.getByRole("application", { name: `Day of ${storeDay(-1)}` })).toBeVisible();
});

When("I try to book {string} at {string}", async ({ page }, column: string, time: string) => {
  // The times, the names and the slots are three tables, so a slot is found by its row and column.
  const names = await page.locator(".e-date-header-wrap .e-resource-cells").allInnerTexts();
  const times = await page.locator(".e-time-cells-wrap tr").allInnerTexts();
  const slot = page
    .locator(".e-content-wrap tr")
    .nth(position(times, time))
    .getByRole("gridcell")
    .nth(position(names, column));
  await slot.dblclick();
});

function position(texts: string[], wanted: string): number {
  const index = texts.findIndex((text) => text.trim() === wanted);
  if (index === -1) throw new Error(`The book has no "${wanted}". It has: ${texts.join(", ")}`);
  return index;
}

Then("I see the message {string}", async ({ page }, message: string) => {
  await expect(page.getByRole("alert").filter({ hasText: message })).toBeVisible();
});
