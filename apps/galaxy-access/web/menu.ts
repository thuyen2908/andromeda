import { expect, type Page } from "@playwright/test";

/** Opens an entry of the menu at the top left, such as `["Back Office", "Appointment", "Appointment Types"]`. */
export async function openFromMenu(page: Page, path: string[]): Promise<void> {
  // The button has no name for screen readers, only its icon tells what it does.
  await page
    .getByRole("button")
    .filter({ has: page.getByTestId("MenuHeaderIconIcon") })
    .click();
  for (const [index, name] of path.entries()) {
    const entry = page.getByText(name, { exact: true });
    const next = path[index + 1];
    // oxlint-disable no-await-in-loop -- each entry appears only after the one before it
    await expect(entry).toBeVisible();
    // The menu stays unfolded from the page before, and another click would close it.
    if (next === undefined || !(await page.getByText(next, { exact: true }).isVisible())) await entry.click();
    // oxlint-enable no-await-in-loop
  }
}

export async function enterPin(page: Page, pin: string): Promise<void> {
  const dialog = page.getByRole("dialog", { name: "Enter password" });
  await expect(dialog).toBeVisible();
  // With the keyboard, because the video marks every click, and that would show the PIN.
  await page.keyboard.type(pin);
  await dialog.getByRole("button", { name: "CONFIRM" }).click();
}
