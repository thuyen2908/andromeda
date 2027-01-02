import { expect, type Page } from "@playwright/test";

import { openFromMenu } from "./menu.ts";

/** The theme that the test store always has, apart from the seconds in which a case changes it. */
export const usualTheme = "Pink";

/** Chooses a theme on the page "Customize". The app saves it for everyone in the store. */
export async function applyTheme(page: Page, name: string): Promise<void> {
  const tile = page.getByRole("term").filter({ hasText: new RegExp(`^${name}$`) });
  // Only its class says which tile is chosen.
  // oxlint-disable-next-line playwright/no-raw-locators
  const chosen = page.locator("dl.active").filter({ has: tile });
  // oxlint-disable-next-line playwright/no-raw-locators
  await page.locator("dl").filter({ has: tile }).click();
  await expect(chosen).toBeVisible();
  const [answer] = await Promise.all([
    page.waitForResponse((response) => new URL(response.url()).pathname.endsWith("/save-theme-salon")),
    page.getByRole("button", { name: "Apply change" }).click(),
  ]);
  expect(answer.ok(), `The server saved the theme ${name}`).toBe(true);
}

export async function putThemeBack(page: Page): Promise<void> {
  await openFromMenu(page, ["Customize"]);
  // After a reload, a tab can show the usual theme although the store has another one. Then the app finds nothing to save.
  await applyTheme(page, "Burgundy");
  await applyTheme(page, usualTheme);
}
