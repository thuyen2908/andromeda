import { expect, type Page } from "@playwright/test";

export const inQueue = (page: Page, name: string) =>
  page.getByRole("listitem").filter({ has: page.getByText(name, { exact: true }) });

export async function dailyTask(page: Page, task: string): Promise<void> {
  await page.getByText("FUNCTIONS", { exact: true }).click();
  await page.getByText(task, { exact: true }).click();
}

export async function enterPin(page: Page, pin: string): Promise<void> {
  const confirm = page.getByRole("dialog").getByRole("button", { name: "CONFIRM", exact: true });
  await expect(confirm).toBeVisible();
  // The video marks clicks, so type instead of clicking the number pad.
  await page.keyboard.type(pin);
  await confirm.click();
  await expect(confirm).toBeHidden();
}

export async function clockOut(page: Page, name: string, pin: () => string | Promise<string>): Promise<void> {
  await dailyTask(page, "Clock Out");
  await enterPin(page, await pin());
  await expect(inQueue(page, name)).toHaveCount(0);
}

export async function clockIn(page: Page, name: string, pin: () => string): Promise<void> {
  if (await inQueue(page, name).isVisible()) await clockOut(page, name, pin);
  await dailyTask(page, "Clock In");
  await enterPin(page, pin());
  await expect(inQueue(page, name)).toBeVisible();
}

export async function clockInOther(page: Page, name: string): Promise<void> {
  await page.getByRole("searchbox").fill(name);
  const field = await page.getByRole("columnheader", { name: /^Nick Name/ }).getAttribute("data-field");
  if (!field) throw new Error("Clock In Others has no nickname column.");
  const nickname = page
    .getByRole("gridcell", { name, exact: true })
    // oxlint-disable-next-line playwright/no-raw-locators -- the same text could be another person's full name
    .and(page.locator(`[data-field=${JSON.stringify(field)}]`));
  await page
    .getByRole("row")
    .filter({ has: nickname })
    .getByRole("button", { name: "CLOCK IN", exact: true })
    .click();
}
