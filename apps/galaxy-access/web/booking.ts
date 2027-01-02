import { randomInt, randomUUID } from "node:crypto";

import { expect, type Locator, type Page } from "@playwright/test";

import { deleteBookingCustomer } from "../shared/customers.ts";
import type { AppointmentBook } from "./appointment-book.ts";

export type Confirmation = "None" | "Phone" | "Email" | "SMS";

export class Booking {
  readonly #page: Page;
  readonly #book: AppointmentBook;
  readonly #cleanup: (() => Promise<void>)[] = [];
  #customer = "";

  constructor(page: Page, book: AppointmentBook) {
    this.#page = page;
    this.#book = book;
  }

  async prepareTomorrow(column: string): Promise<void> {
    await this.#book.refreshDay(1);
    await this.#book.clearColumn(column);
    this.#cleanup.push(async () => {
      await this.#restoreTomorrow();
      await this.#book.clearColumn(column);
    });
  }

  async #restoreTomorrow(): Promise<void> {
    const block = this.#page.getByRole("dialog", { name: /Create Blocked Time/ });
    if (await block.isVisible()) await block.getByRole("button", { name: "close", exact: true }).click();
    if (await this.#page.getByText(/^(Create|Edit) Appointment$/).isVisible())
      await this.#page.getByRole("button", { name: "CANCEL", exact: true }).click();
    if (!(await this.#book.day(1).isVisible())) {
      await this.#home();
      await this.#book.open();
      if (!(await this.#book.day(1).isVisible())) await this.#book.nextDay();
    }
    await this.#book.refreshDay(1);
  }

  async create(
    column: string,
    time: string,
    services: string[],
    note: string,
    status: Confirmation,
  ): Promise<void> {
    if (column === "Any Technician") {
      this.#cleanup.push(async () => {
        if (!this.#customer) return;
        await this.#restoreTomorrow();
        await this.#book.clearEvents(this.events());
      });
    } else {
      await this.prepareTomorrow(column);
    }
    await this.#book.book(column, time);
    await expect(this.#page.getByText("Create Appointment", { exact: true })).toBeVisible();
    await this.#addCustomer(note);
    // oxlint-disable-next-line eslint/no-await-in-loop -- the book adds services to the appointment in click order
    for (const service of services) await this.addService(service);
    await this.setConfirmation("None", status);
    await expect(this.#page.getByText(`Time: ${time}`, { exact: true })).toBeVisible();
    await this.save();
  }

  async addService(service: string): Promise<void> {
    await this.#page.getByText(service, { exact: true }).click();
  }

  async block(column: string, start: string, end: string, reason: string): Promise<void> {
    await this.prepareTomorrow(column);
    await this.#page.getByRole("button", { name: /^Block\b/i }).click();
    const dialog = this.#page.getByRole("dialog", { name: /Create Blocked Time/ });
    await dialog.getByRole("combobox", { name: "Technician" }).fill(column);
    await this.#page.getByRole("option", { name: column, exact: true }).click();
    await dialog.getByRole("combobox", { name: "Technician" }).press("Escape");
    const startTime = dialog.getByRole("textbox", { name: "Start Time" });
    const endTime = dialog.getByRole("textbox", { name: "End Time" });
    await startTime.fill(start);
    await endTime.fill(end);
    await dialog.getByRole("textbox", { name: "Reason block" }).fill(reason);
    await expect(startTime).toHaveValue(start);
    await expect(endTime).toHaveValue(end);
    await dialog.getByRole("button", { name: "Save", exact: true }).click();
    await expect(dialog).toBeHidden();
  }

  events(): Locator {
    return this.#book.events().filter({ hasText: this.#customer });
  }

  tooltip(): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- the scheduler renders a separate, hidden dialog heading
    return this.#page.getByRole("dialog").filter({ hasText: this.#customer }).locator(".e-popup-content");
  }

  confirmation(status: Confirmation): Locator {
    return this.#page.getByRole("combobox").filter({ hasText: status });
  }

  async setConfirmation(from: Confirmation, to: Confirmation): Promise<void> {
    await this.confirmation(from).click();
    await this.#page.getByRole("option", { name: to, exact: true }).click();
    await expect(this.confirmation(to)).toBeVisible();
  }

  async save(): Promise<void> {
    await this.#page.getByRole("button", { name: "SAVE", exact: true }).click();
  }

  async cleanup(): Promise<void> {
    const errors: unknown[] = [];
    for (const remove of this.#cleanup) {
      try {
        // oxlint-disable-next-line eslint/no-await-in-loop -- remove appointments first, then their customer
        await remove();
      } catch (error) {
        errors.push(error);
      }
    }
    if (errors.length) throw new AggregateError(errors, errors.map(String).join("\n"));
  }

  async #addCustomer(note: string): Promise<void> {
    const name = `Appt${randomUUID().replaceAll("-", "").slice(0, 12)}`;
    this.#customer = name;
    const phone = `000${randomInt(10_000_000).toString().padStart(7, "0")}`;
    await this.#page.getByText("Select customer", { exact: true }).click();
    await this.#page.getByRole("button", { name: "Click Here To Add Customers" }).click();
    const dialog = this.#page.getByRole("dialog").filter({ hasText: "CREATE NEW CUSTOMER" });
    // oxlint-disable playwright/no-raw-locators -- the labels in this dialog are not associated with their fields
    await dialog.locator('[name="firstName"]').fill(name);
    await dialog.locator('[name="cellPhone"]').fill(phone);
    await dialog.locator('textarea[name="notes"]').fill(note);
    // oxlint-enable playwright/no-raw-locators
    this.#cleanup.push(() => deleteBookingCustomer(name, phone));
    await dialog.getByRole("button", { name: "Save", exact: true }).click();
    await expect(dialog).toBeHidden();
  }

  async #home(): Promise<void> {
    await this.#page.goto("/");
    // oxlint-disable-next-line playwright/no-nth-methods -- the first technician card is enough to tell that the data has loaded
    await expect(this.#page.getByRole("listitem").filter({ hasText: "#1" }).first()).toBeVisible();
  }
}
