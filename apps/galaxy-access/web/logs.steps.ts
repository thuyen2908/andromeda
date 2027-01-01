import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When(
  "I open the log {string} with the PIN of the role {string}",
  async ({ page, pinOf }, log: string, role: string) => {
    // The Activity Log shows the login of the store in its column "User", and everyone can see our videos.
    await page.addStyleTag({ content: `[role="gridcell"][data-field="userInfo"] { visibility: hidden }` });
    // The button has no name for screen readers, only its icon tells what it does.
    await page
      .getByRole("button")
      .filter({ has: page.getByTestId("MenuHeaderIconIcon") })
      .click();
    const group = page.getByText("Logging", { exact: true });
    const entry = page.getByText(log, { exact: true });
    await expect(group).toBeVisible();
    // The menu stays unfolded from the log before, and another click would close it.
    if (!(await entry.isVisible())) await group.click();
    await entry.click();
    const dialog = page.getByRole("dialog", { name: "Enter password" });
    await expect(dialog).toBeVisible();
    // With the keyboard, because the video marks every click, and that would show the PIN.
    await page.keyboard.type(pinOf(role));
    await dialog.getByRole("button", { name: "CONFIRM" }).click();
  },
);

Then("I see the page {string}", async ({ page }, title: string) => {
  // The menu can have the same text, so this looks only at the title in the header.
  await expect(page.getByRole("banner").getByText(title, { exact: true })).toBeVisible();
  await expect(page.getByRole("grid")).toBeVisible();
});
