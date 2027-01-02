import { randomUUID } from "node:crypto";

import { expect, type Locator, type Page } from "@playwright/test";

import type { Notes } from "../shared/notes.ts";
import { clockIn, clockInOther, clockOut, inQueue } from "./clock.ts";
import { openProtectedPage } from "./protected-page.ts";

export async function openEmployees(page: Page, ownerPin: string): Promise<void> {
  // Both the list and the edit form display passwords as text.
  await page.addStyleTag({
    content:
      'input[name="password"], [role="gridcell"][data-field="password"] { visibility: hidden !important }',
  });
  await openProtectedPage(page, "Back Office", "Employees", ownerPin);
  await expect(page.getByRole("columnheader", { name: "Nickname", exact: true })).toBeVisible();
}

export class NewEmployee {
  readonly #page: Page;
  readonly #name: string;
  #pin = "";
  #needsDeletion = false;

  constructor(page: Page) {
    this.#page = page;
    this.#name = `AutoTestNick${Date.now()}${randomUUID().slice(0, 8)}`;
  }

  async create(notes: Notes): Promise<void> {
    const page = this.#page;
    await page.getByRole("button", { name: "Add New", exact: true }).click();
    await expect(page.getByRole("banner").getByText("Create Employee", { exact: true })).toBeVisible();
    await page
      .getByRole("textbox", { name: "First Name", exact: true })
      .fill(this.#name.replace("Nick", "First"));
    await page.getByRole("textbox", { name: "Nick Name", exact: true }).fill(this.#name);
    await this.#choose(/^Job Title/, "Nail Tech");
    await this.#choose(/^Role/, "Employee");
    // oxlint-disable-next-line playwright/no-raw-locators -- the password is deliberately invisible to Playwright's role locators
    const pinInput = page.locator('input[name="password"]');
    await expect(pinInput).toHaveCSS("visibility", "hidden");
    await page.getByRole("button", { name: "Get New Password", exact: true }).click();
    await expect
      .poll(async () => /^\d+$/.test(await pinInput.inputValue()), {
        message: "The app should generate an employee PIN.",
      })
      .toBe(true);
    this.#pin = await pinInput.inputValue();
    notes.keepPrivate(this.#pin);
    await page.getByRole("button", { name: "Same as Business Hours", exact: true }).click();

    const compensation = await this.#tab("Compensation Info");
    await this.#choose(/^Payroll Type/, "Commission");
    // oxlint-disable-next-line playwright/no-raw-locators -- the visible spinbutton has no accessible field name
    await compensation.locator('input[id="employeeSalon.nonCashTipPct"]').fill("100");
    await this.#choose(/^Non-Cash Tip Option/, "Add To Check");
    const rates = { Massage: 60, Facial: 50, Hair: 40, Nails: 30, Waxing: 20, Eyelash: 10 };
    for (const [service, rate] of Object.entries(rates)) {
      // oxlint-disable-next-line no-await-in-loop -- enter each rate in the same form
      await this.#commission(compensation, service).fill(String(rate));
    }
    await (await this.#tab("Service/Product")).getByRole("checkbox", { name: "", exact: true }).check();
    const advanced = await this.#tab("Advanced");
    await advanced.getByRole("checkbox", { name: "Appointment Book", exact: true }).uncheck();
    await advanced.getByRole("checkbox", { name: "Online Appointment", exact: true }).uncheck();
    await (await this.#tab("Queue Group")).getByRole("checkbox", { name: "", exact: true }).check();
    await this.#choose(/^Default Queue Group For Appt/, "Nails");
    this.#needsDeletion = true;
    await this.#save();
  }

  async editCommission(rate: number): Promise<void> {
    const row = await this.#find(this.#page);
    await row.getByRole("menuitem", { name: "Edit", exact: true }).click();
    await expect(
      this.#page.getByRole("banner").getByText(`Edit Employee: ${this.#name}`, { exact: true }),
    ).toBeVisible();
    const compensation = await this.#tab("Compensation Info");
    await this.#commission(compensation, "Nails").fill(String(rate));
    await this.#save();
  }

  async checkListed(): Promise<void> {
    const row = await this.#find(this.#page);
    await expect(row.getByRole("gridcell", { name: "Employee", exact: true })).toBeVisible();
  }

  async checkNotListed(): Promise<void> {
    await expect(this.#page.getByText("No results found.", { exact: true })).toBeVisible();
  }

  async delete(): Promise<void> {
    await this.#deleteFrom(this.#page);
  }

  async clockIn(): Promise<void> {
    await clockIn(this.#page, this.#name, () => this.#pin);
  }

  async clockInFromOthers(): Promise<void> {
    await clockInOther(this.#page, this.#name);
  }

  async clockOut(): Promise<void> {
    await clockOut(this.#page, this.#name, () => this.#pin);
  }

  async checkQueue(): Promise<void> {
    await expect(inQueue(this.#page, this.#name)).toBeVisible();
  }

  async cleanUp(newPage: () => Promise<Page>, ownerPin: string): Promise<void> {
    if (!this.#needsDeletion) return;
    const page = await newPage();
    try {
      await page.goto("/", { waitUntil: "domcontentloaded" });
      // oxlint-disable-next-line playwright/no-nth-methods -- any loaded queue item signals that Home is ready
      await expect(page.getByRole("listitem").filter({ hasText: "#1" }).first()).toBeVisible();
      if (await inQueue(page, this.#name).isVisible()) {
        await clockOut(page, this.#name, () => this.#pin);
      }
      await openEmployees(page, ownerPin);
      // oxlint-disable-next-line playwright/no-nth-methods -- an action on any row signals that the list has loaded
      await expect(page.getByRole("menuitem", { name: "Edit", exact: true }).first()).toBeVisible();
      const row = await this.#find(page);
      await expect(row.or(page.getByText("No results found.", { exact: true }))).toBeVisible();
      if (await row.isVisible()) await this.#deleteFrom(page);
    } finally {
      await page.context().close();
    }
  }

  async #deleteFrom(page: Page): Promise<void> {
    const row = await this.#find(page);
    await row.getByRole("menuitem", { name: "Delete", exact: true }).click();
    const dialog = page.getByRole("dialog", { name: "Delete Confirmation", exact: true });
    await dialog.getByRole("button", { name: "Delete", exact: true }).click();
    await expect(dialog).toBeHidden();
    await page.getByRole("button", { name: "Refresh", exact: true }).click();
    await this.#find(page);
    await expect(
      page.getByText("No results found.", { exact: true }),
      "The employee must be gone from the refreshed list after deletion.",
    ).toBeVisible();
    this.#needsDeletion = false;
  }

  async #find(page: Page): Promise<Locator> {
    await page.getByRole("searchbox").fill(this.#name);
    return page.getByRole("row").filter({
      has: page.getByRole("gridcell", { name: this.#name, exact: true }),
    });
  }

  async #tab(name: string): Promise<Locator> {
    await this.#page.getByRole("tab", { name, exact: true }).click();
    return this.#page.getByRole("tabpanel", { name, exact: true });
  }

  async #choose(name: RegExp, option: string): Promise<void> {
    await this.#page.getByRole("combobox", { name }).click();
    await this.#page.getByRole("option", { name: option, exact: true }).click();
  }

  #commission(panel: Locator, service: string): Locator {
    const label = panel.getByText(service, { exact: true });
    // oxlint-disable-next-line playwright/no-raw-locators -- the closest container pairs the service text with its unlabeled input
    const group = label.locator("xpath=ancestor::*[.//input[@role='spinbutton']][1]");
    return group.getByRole("spinbutton");
  }

  async #save(): Promise<void> {
    await this.#page.getByRole("button", { name: "Save", exact: true }).click();
    await expect(this.#page.getByRole("banner").getByText("Employees", { exact: true })).toBeVisible();
  }
}
