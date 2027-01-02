import { expect, type Page } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { phoneOfNobody } from "../shared/record-names.ts";
import { test } from "./fixtures.ts";
import { enterPin, openFromMenu } from "./menu.ts";
import { applyTheme, usualTheme } from "./theme.ts";

const { When, Then } = createBdd(test);

When(
  "I open {string} in the menu with the PIN of the role {string}",
  async ({ page, pinOf }, path: string, role: string) => {
    await openFromMenu(page, path.split(" > "));
    await enterPin(page, pinOf(role));
  },
);

When("I open {string} in the menu", async ({ page }, path: string) => {
  await openFromMenu(page, path.split(" > "));
});

When(
  "I open the function {string} with the PIN of the role {string}",
  async ({ page, pinOf }, name: string, role: string) => {
    await openFunction(page, name, pinOf(role));
  },
);

Then("I see the page {string} with {string}", async ({ page }, title: string, content: string) => {
  await expect(page.getByRole("banner").getByText(title, { exact: true })).toBeVisible();
  await expect(page.getByRole("main").getByText(content, { exact: true })).toBeVisible();
});

Then(
  "I see the window {string} with the button {string}",
  async ({ page }, title: string, button: string) => {
    const window = page.getByRole("dialog", { name: title });
    await expect(window.getByText(title, { exact: true })).toBeVisible();
    await expect(window.getByRole("button", { name: button, exact: true })).toBeVisible();
  },
);

When("I apply the theme {string}", async ({ page, theme }, name: string) => {
  // Before the click, because the store can have the new theme although the step fails.
  if (name !== usualTheme) theme.now = name;
  await applyTheme(page, name);
  theme.now = name;
});

Then("the app has the theme {string}", async ({ page }, name: string) => {
  const colors: Record<string, string> = { Pink: "rgba(0, 0, 0, 0.2)", Glow: "rgba(255, 255, 255, 0.3)" };
  const color = colors[name];
  if (!color) throw new Error(`Add the color of the header in the theme "${name}" to this step.`);
  await expect(page.getByRole("banner")).toHaveCSS("background-color", color);
});

When("I add the customer {string}", async ({ page, pinOf, records }, name: string) => {
  await page.getByRole("button", { name: "Add New Customer" }).click();
  const dialog = page.getByRole("dialog", { name: "Create New Customer" });
  await dialog.getByRole("textbox", { name: "First Name" }).fill(records.nameOf(name));
  await dialog.getByRole("textbox", { name: "Cell Phone" }).fill(phoneOfNobody());
  records.willMake(name, () => openFunction(page, "Customers", pinOf("Owner")));
  await dialog.getByRole("button", { name: "Save" }).click();
});

When("I open the customer {string}", async ({ page, records }, name: string) => {
  // The last line says which login made and changed the customer, and everyone can see our videos.
  await page.addStyleTag({ content: ".xChangesetLine { visibility: hidden }" });
  await records.row(name).getByRole("menuitem", { name: "Edit" }).click();
});

Then("I see the details of the customer {string}", async ({ page, records }, name: string) => {
  await expect(page.getByRole("textbox", { name: "First Name" })).toHaveValue(records.nameOf(name));
});

When("I go back to the list", async ({ page }) => {
  await page.getByRole("button", { name: "Back" }).click();
});

When("I open the tab {string}", async ({ page }, tab: string) => {
  await page.getByRole("tab", { name: tab, exact: true }).click();
});

When("I change the note of the customer to {string}", async ({ page }, note: string) => {
  await page.getByRole("button", { name: "Edit", exact: true }).click();
  await page.getByRole("textbox", { name: "Notes" }).fill(note);
  await page.getByRole("button", { name: "Save", exact: true }).click();
});

Then("the changed customer is saved", async ({ page }) => {
  await expect(
    page.getByRole("alert").filter({ hasText: "The data item has been saved successfully!" }),
  ).toBeVisible();
});

Then("the note of the customer is {string}", async ({ page }, note: string) => {
  await expect(page.getByRole("textbox", { name: "Notes" })).toHaveValue(note);
});

When("I add the position {string}", async ({ page, pinOf, records }, name: string) => {
  await page.getByRole("button", { name: "Add New" }).click();
  const dialog = page.getByRole("dialog", { name: "Create New Position Type" });
  await dialog.getByRole("textbox", { name: "Position Name" }).fill(records.nameOf(name));
  records.willMake(name, () => openPage(page, "Positions", pinOf("Owner")));
  await dialog.getByRole("button", { name: "Save" }).click();
});

When("I add the menu category {string}", async ({ page, pinOf, records }, name: string) => {
  await page.getByRole("button", { name: "New Category" }).click();
  await page.getByRole("textbox", { name: "Category Name" }).fill(records.nameOf(name));
  await page.getByRole("textbox", { name: "Check In Name" }).fill(records.nameOf(name));
  records.willMake(name, () => openPage(page, "Menu Categories", pinOf("Owner")));
  await page.getByRole("button", { name: "Save" }).click();
});

When(
  "I add the hidden menu item {string} to the department {string} and the category {string}",
  async ({ page, pinOf, records }, name: string, department: string, category: string) => {
    await page.getByRole("button", { name: "New Service" }).click();
    await page.getByRole("textbox", { name: "Item Name", exact: true }).fill(records.nameOf(name));
    await page.getByRole("textbox", { name: "Online Appt Book Item Name" }).fill(records.nameOf(name));
    // The number fields have no names for screen readers.
    // oxlint-disable-next-line playwright/no-raw-locators
    await page.locator("#regularPrice").fill("888");
    // oxlint-disable-next-line playwright/no-raw-locators
    await page.locator('[id="productSalon.serviceDuration"]').fill("30");
    await page.getByRole("combobox", { name: "Department" }).click();
    await page.getByRole("option", { name: department, exact: true }).click();
    await page.getByRole("combobox", { name: "Category" }).click();
    await page.getByRole("option", { name: category, exact: true }).click();
    await page.getByRole("tab", { name: "Advance" }).click();
    await page.getByRole("checkbox", { name: "Taxable", exact: true }).check();
    // So nobody can sell it while the case runs.
    await page.getByRole("checkbox", { name: "Hide", exact: true }).check();
    records.willMake(name, () => openPage(page, "Menu Items", pinOf("Owner")));
    await page.getByRole("button", { name: "Save" }).click();
  },
);

When("I search for {string}", async ({ records }, name: string) => {
  await records.search(name);
});

Then("the list shows {string} with {string}", async ({ records }, name: string, value: string) => {
  await expect(records.row(name)).toContainText(value);
});

When("I delete {string}", async ({ records }, name: string) => {
  await records.delete(name);
});

Then("the list does not show {string}", async ({ records }, name: string) => {
  await expect(records.emptyList).toBeVisible();
  await expect(records.row(name)).toBeHidden();
});

Then("the app says {string}", async ({ page, records }, message: string) => {
  await expect(page.getByRole("alert").filter({ hasText: records.fill(message) })).toBeVisible();
});

async function openPage(page: Page, name: string, pin: string): Promise<void> {
  await openFromMenu(page, ["Back Office", name]);
  await enterPin(page, pin);
}

async function openFunction(page: Page, name: string, pin: string): Promise<void> {
  await page.getByText("FUNCTIONS", { exact: true }).click();
  await page.getByText(name, { exact: true }).click();
  await enterPin(page, pin);
}
