import { expect } from "@playwright/test";
import { createBdd, type DataTable } from "playwright-bdd";

import { test, waitForHome } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When("I open the appointment book", async ({ book }) => {
  await book.open();
});

Then("the book shows today, with a column for {string}", async ({ book }, column: string) => {
  await expect(book.day(0)).toBeVisible();
  await expect(book.column(column)).toBeVisible();
});

When("I go to the day before", async ({ book }) => {
  await book.previousDay();
});

When("I go to the next day", async ({ book }) => {
  await book.nextDay();
});

Then("the book shows yesterday", async ({ book }) => {
  await expect(book.day(-1)).toBeVisible();
});

Then("the book shows tomorrow", async ({ book }) => {
  await expect(book.day(1)).toBeVisible();
});

When("I go back to the home page", async ({ page }) => {
  await page.getByTestId("LogoSVGIcon").click();
});

Then("the home page shows the technicians", async ({ page }) => {
  await waitForHome(page);
});

Then("the book shows today", async ({ book }) => {
  await expect(book.day(0)).toBeVisible();
});

When("I try to book {string} at {string}", async ({ book }, column: string, time: string) => {
  await book.book(column, time);
});

Then("I see the message {string}", async ({ page }, message: string) => {
  await expect(page.getByRole("alert").filter({ hasText: message })).toBeVisible();
});

Then("I see the screen {string}", async ({ page }, title: string) => {
  await expect(page.getByText(title, { exact: true })).toBeVisible();
});

When(
  "I book {string} at {string} with a new customer, note {string}, and Phone confirmation",
  async ({ booking, people }, employee: string, time: string, note: string, services: DataTable) => {
    const names = services.hashes().map(({ Service }) => {
      if (!Service) throw new Error('Every booking row needs a "Service"');
      return Service;
    });
    await booking.create(
      employee === "Any Technician" ? employee : people.name(employee),
      time,
      names,
      note,
      "Phone",
    );
  },
);

Then("the new appointment is in view on the timeline", async ({ booking }) => {
  // oxlint-disable-next-line playwright/no-nth-methods -- the first service starts the appointment
  await expect(booking.events().first()).toBeInViewport();
});

When("I clear tomorrow for {string}", async ({ booking, people }, employee: string) => {
  await booking.prepareTomorrow(people.name(employee));
});

When("I add {string} to the appointment and save it", async ({ booking }, service: string) => {
  await booking.addService(service);
  await booking.save();
});

Then(
  "the new appointment for {string} shows {string}",
  async ({ book, booking, people }, employee: string, service: string) => {
    const column = employee === "Any Technician" ? employee : people.name(employee);
    await expect(
      (await book.columnEvents(column)).and(booking.events()).filter({ hasText: service }),
    ).toBeVisible();
  },
);

When(
  "I move the selected appointment to {string} at {string}",
  async ({ book, people }, employee: string, time: string) => {
    await book.moveSelected(people.name(employee), time);
  },
);

When(
  "I block {string} from {string} to {string} for {string}",
  async ({ booking, people }, employee: string, start: string, end: string, reason: string) => {
    await booking.block(people.name(employee), start, end, reason);
  },
);

Then("the block for {string} is in view", async ({ book, people }, employee: string) => {
  const block = (await book.columnEvents(people.name(employee))).filter({ hasText: "Blocked Time" });
  await block.scrollIntoViewIfNeeded();
  await expect(block).toBeInViewport();
});

When("I copy and delete the block for {string}", async ({ book, people }, employee: string) => {
  const block = (await book.columnEvents(people.name(employee))).filter({ hasText: "Blocked Time" });
  await block.click();
  await book.copySelected();
  await block.click();
  await book.deleteSelected("Confirm Delete", true);
  await expect(block).toHaveCount(0);
});

When("I select the new appointment", async ({ booking }) => {
  // oxlint-disable-next-line playwright/no-nth-methods -- the first service starts the appointment
  await booking.events().first().click();
});

Then(
  "its tooltip shows note {string}, {string} with {string}, {int} services, and Phone confirmation",
  async ({ booking, people }, note: string, service: string, employee: string, count: number) => {
    const tooltip = booking.tooltip();
    await expect(tooltip.getByText(note, { exact: true })).toBeVisible();
    await expect(tooltip.getByText(new RegExp(`^${RegExp.escape(service)} \\(`))).toBeVisible();
    // oxlint-disable-next-line playwright/no-nth-methods -- the tooltip lists the same technician for multiple services
    await expect(tooltip.getByText(people.name(employee), { exact: false }).first()).toBeVisible();
    await expect(tooltip.getByText(new RegExp(`^${count}\\) `))).toBeVisible();
    await expect(tooltip.getByTestId("PhoneApptIconIcon")).toBeVisible();
  },
);

When("I edit the new appointment", async ({ book }) => {
  await book.editSelected();
});

Then("I can change its confirmation from Phone to Email and SMS", async ({ booking }) => {
  await booking.setConfirmation("Phone", "Email");
  await booking.setConfirmation("Email", "SMS");
  await booking.save();
});

When("I delete the new appointment and confirm {string}", async ({ book, booking }, title: string) => {
  // oxlint-disable-next-line playwright/no-nth-methods -- selecting any service selects the appointment
  await booking.events().first().click();
  await book.deleteSelected(title);
});

Then("the new appointment is gone from the book", async ({ booking }) => {
  await expect(booking.events()).toHaveCount(0);
});
