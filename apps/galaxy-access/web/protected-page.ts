import { expect, type Page } from "@playwright/test";

import { enterPin } from "./clock.ts";

export async function openProtectedPage(
  page: Page,
  group: "Back Office" | "Manager",
  title: string,
  ownerPin: string,
): Promise<void> {
  await page
    .getByRole("button")
    .filter({ has: page.getByTestId("MenuHeaderIconIcon") })
    .click();
  const items = page.getByRole("listitem");
  const entry = items.getByText(title, { exact: true });
  if (!(await entry.isVisible())) await items.getByText(group, { exact: true }).click();
  await entry.click();
  await enterPin(page, ownerPin);
  await expect(page.getByRole("banner").getByText(title, { exact: true })).toBeVisible();
}
