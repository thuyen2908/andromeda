import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";
import { enterPin, openFromMenu } from "./menu.ts";

const { When, Then } = createBdd(test);

When(
  "I open the log {string} with the PIN of the role {string}",
  async ({ page, pinOf }, log: string, role: string) => {
    // Both columns can show the login of the store, and everyone can see our videos.
    await page.addStyleTag({
      content: `[role="gridcell"]:is([data-field="userInfo"], [data-field="account"]) { visibility: hidden }`,
    });
    await openFromMenu(page, ["Logging", log]);
    await enterPin(page, pinOf(role));
  },
);

Then("I see the page {string}", async ({ page }, title: string) => {
  // The menu can have the same text, so this looks only at the title in the header.
  await expect(page.getByRole("banner").getByText(title, { exact: true })).toBeVisible();
  await expect(page.getByRole("grid")).toBeVisible();
});
