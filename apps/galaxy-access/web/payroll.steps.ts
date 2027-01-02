import { expect, type Page } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";
import { openProtectedPage } from "./protected-page.ts";

const { When, Then } = createBdd(test);

const panel = (page: Page, name: string) => page.getByRole("tabpanel", { name, exact: true });
const button = (page: Page, name: string) => page.getByRole("button", { name, exact: true });

When("I open Payroll", async ({ page, pinOf }) => {
  await openProtectedPage(page, "Manager", "Payroll", pinOf("Owner"));
});

Then("the single payroll defaults to today with Print available", async ({ page }) => {
  const today = await page.evaluate(() =>
    new Intl.DateTimeFormat("en-US", { month: "2-digit", day: "2-digit", year: "numeric" }).format(
      new Date(),
    ),
  );
  await expect(button(page, today)).toHaveCount(2);
  await expect(page.getByRole("tab", { name: "SINGLE PAYROLL", exact: true })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(button(page, "Recalculation")).toBeVisible();
  await expect(button(page, "Save")).toBeDisabled();
  await expect(button(page, "Print").and(outsidePanels(page))).toBeVisible();
});

When("I select {string} in Payroll", async ({ page, people }, person: string) => {
  const name = people.name(person);
  await page.getByRole("searchbox").and(outsidePanels(page)).fill(name);
  await page.getByRole("gridcell", { name, exact: true }).and(outsidePanels(page)).click();
  await expect(
    panel(page, "SINGLE PAYROLL").getByRole("cell", { name: "Payroll Date:", exact: true }),
  ).toBeVisible();
});

Then("Owner View shows their Commission payroll with the formulas", async ({ page, people }) => {
  const ownerView = panel(page, "SINGLE PAYROLL");
  await expect(page.getByRole("combobox").filter({ hasText: "Owner View" })).toBeVisible();
  await expect(ownerView.getByRole("cell", { name: people.name("Employee 1"), exact: true })).toBeVisible();
  await expect(ownerView.getByRole("cell", { name: "Commission", exact: true })).toBeVisible();
  const formulas = [
    ["Total:", "Product Sale + Service Sale"],
    ["Tax Withheld on Cash:", "Cash X Tax Withheld on Cash %"],
    ["Net Total Sale:", "Total Sales - Service Deductions"],
    ["Net Commission:", "(Product Commission + Service Commission) - Daily Maintenance Fee"],
    ["Pay 1:", "Net Non-Cash Tip + Check (50.00%)"],
    ["Pay 2:", "Cash (50.00%) - Tax Withheld on Cash"],
    ["Gross Profit:", "Total Sales W Tip - Total Discount - Total Payout"],
  ] as const;
  await Promise.all(
    formulas.map(async ([label, formula]) => {
      const row = ownerView
        .getByRole("row")
        .filter({ has: page.getByRole("cell", { name: label, exact: true }) });
      await expect(row.getByRole("cell", { name: formula, exact: true })).toBeVisible();
    }),
  );
});

const tabs = [
  [
    "I open the Summary Payroll tab",
    "SUMMARY PAYROLL",
    "the summary payroll table and Print are shown",
    ["Technician Name", "Payroll Type", "Total Sales"],
  ],
  [
    "I open the Payroll Details tab",
    "PAYROLL DETAILS",
    "the payroll details table is shown",
    ["Date", "Ticket#", "Item Name"],
  ],
  [
    "I open the Timesheet tab in Payroll",
    "TIMESHEET",
    "the payroll timesheet table is shown",
    ["Date", "Hours", "Maintenance Fee"],
  ],
] as const;

for (const [openStep, tab, checkStep, headers] of tabs) {
  When(openStep, async ({ page }) => {
    await page.getByRole("tab", { name: tab, exact: true }).click();
  });
  Then(checkStep, async ({ page }) => {
    const active = panel(page, tab);
    await Promise.all(
      headers.map(async (name) => {
        await expect(active.getByRole("columnheader", { name, exact: true })).toBeVisible();
      }),
    );
    if (tab === "SUMMARY PAYROLL") {
      await expect(active.getByRole("button", { name: "Print", exact: true })).toBeVisible();
    }
  });
}

When("I open Quick Payroll", async ({ page, pinOf }) => {
  await openProtectedPage(page, "Manager", "Quick Payroll", pinOf("Owner"));
});

Then("Quick Payroll defaults to Today and shows its actions", async ({ page }) => {
  await expect(button(page, "Today")).toHaveAttribute("aria-pressed", "true");
  await Promise.all(
    ["SEND EMAIL", "PREVIEW SUMMARY", "PRINT SUMMARY", "PRINT PAYROLL"].map(async (name) => {
      await expect(button(page, name)).toBeVisible();
    }),
  );
});

When("I preview the Quick Payroll summary", async ({ page }) => {
  await button(page, "PREVIEW SUMMARY").click();
  await expect(page.getByRole("img", { name: "Payroll summary", exact: true })).toBeVisible();
});

When("I open the Quick Payroll Send Email dialog", async ({ page }) => {
  await button(page, "SEND EMAIL").click();
});

Then("Send Email offers to exclude employees with a zero total", async ({ page }) => {
  const dialog = page.getByRole("dialog");
  await expect(dialog.getByRole("heading", { name: "Send Email", exact: true })).toBeVisible();
  await expect(
    dialog.getByRole("checkbox", { name: "Exclude employees with total = $0.00", exact: true }),
  ).toBeVisible();
});

function outsidePanels(page: Page) {
  // oxlint-disable-next-line playwright/no-raw-locators -- the mounted, inactive panels have controls with the same names
  return page.locator(':not([role="tabpanel"] *)');
}
