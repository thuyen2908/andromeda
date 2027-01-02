import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { test, waitForHome } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When("I open the appointment book", async ({ book }) => {
  await book.open();
});

Then("the book shows today, with a column for {string}", async ({ book }, column: string) => {
  await expect(book.day(0)).toBeVisible();
  await expect(book.column(column)).toBeVisible();
});

When("I go to the day before", async ({ book }) => {
  await book.previousDay();
});

When("I go to the next day", async ({ book }) => {
  await book.nextDay();
});

Then("the book shows yesterday", async ({ book }) => {
  await expect(book.day(-1)).toBeVisible();
});

Then("the book shows tomorrow", async ({ book }) => {
  await expect(book.day(1)).toBeVisible();
});

When("I go back to the home page", async ({ page }) => {
  // In the header, because the page "Customize" shows a second one in its preview.
  await page.getByRole("banner").getByTestId("LogoSVGIcon").click();
});

Then("the home page shows the technicians", async ({ page }) => {
  await waitForHome(page);
});

Then("the book shows today", async ({ book }) => {
  await expect(book.day(0)).toBeVisible();
});

When("I try to book {string} at {string}", async ({ book }, column: string, time: string) => {
  await book.book(column, time);
});

Then("I see the message {string}", async ({ page }, message: string) => {
  await expect(page.getByRole("alert").filter({ hasText: message })).toBeVisible();
});

Then("I see the screen {string}", async ({ page }, title: string) => {
  await expect(page.getByText(title, { exact: true })).toBeVisible();
});
