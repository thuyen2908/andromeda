import { createBdd, type DataTable } from "playwright-bdd";

import { storeDayOnAndroid as day } from "../shared/store.ts";
import { changeDay, tapSlot } from "./appointment-book.ts";
import { test, waitForHome } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When("I open the appointment book", async ({ app }) => {
  await app.tapText("APPT BOOK");
});

Then("the book shows today, with a column for {string}", async ({ app }, column: string) => {
  await app.run({ assertVisible: day(0) }, { assertVisible: column });
});

When("I go to the day before", async ({ app }) => {
  await changeDay(app, "left");
});

When("I go to the next day", async ({ app }) => {
  await changeDay(app, "right");
});

Then("the book shows yesterday", async ({ app }) => {
  await app.run({ assertVisible: day(-1) });
});

Then("the book shows tomorrow", async ({ app }) => {
  await app.run({ assertVisible: day(1) });
});

When("I go back to the home page", async ({ app }) => {
  await app.run({ pressKey: "Back" });
});

Then("the home page shows the technicians", async ({ app }) => {
  await waitForHome(app);
});

Then("the book shows today", async ({ app }) => {
  await app.run({ assertVisible: day(0) });
});

When("I try to book {string} at {string}", async ({ app }, column: string, time: string) => {
  await tapSlot(app, column, time);
});

Then("I see the message {string}", async ({ app }, message: string) => {
  await app.run({ assertVisible: message });
});

Then("I see the screen {string}", async ({ app }, title: string) => {
  await app.run({ assertVisible: title });
});

When(
  "I book {string} at {string} with a new customer, note {string}, and Phone confirmation",
  async ({ booking, people }, employee: string, time: string, note: string, services: DataTable) => {
    const column = employee === "Any Technician" ? employee : people.name(employee);
    await booking.create(column, time, services.rows().flat(), note);
  },
);

Then("the new appointment is in view on the timeline", async ({ booking }) => {
  await booking.select(true);
});

When("I select the new appointment", async ({ booking }) => {
  await booking.select();
});

Then(
  "its tooltip shows note {string}, {string} with {string}, {int} services, and Phone confirmation",
  async ({ app, booking, people }, note: string, service: string, employee: string, count: number) => {
    await app.run(
      { assertVisible: booking.tooltipName(count) },
      { assertVisible: note },
      { assertVisible: `${RegExp.escape(service)} \\(.*\\)` },
      { assertVisible: `${RegExp.escape(people.name(employee))} \\(.*\\)[\\s\\S]*` },
      { assertVisible: "CONFIRMED" },
    );
  },
);

When("I edit the new appointment", async ({ app }) => {
  await app.tapText("Edit");
  await app.run({ assertVisible: "Edit Appointment" }, { assertVisible: "Phone" });
});

Then("I can change its confirmation from Phone to Email and SMS", async ({ app, booking }) => {
  await booking.confirmation("Phone", "Email");
  await booking.confirmation("Email", "SMS");
  await app.tapText("CANCEL");
});

When("I delete the new appointment and confirm {string}", async ({ booking }, title: string) => {
  await booking.delete(title);
});

Then("the new appointment is gone from the book", async ({ booking }) => {
  await booking.expectGone();
});

When("I add {string} to the appointment and save it", async ({ booking }, service: string) => {
  await booking.addService(service);
});

Then(
  "the new appointment for {string} shows {string}",
  async ({ booking, people }, employee: string, service: string) => {
    await booking.expectService(employee === "Any Technician" ? employee : people.name(employee), service);
  },
);

When(
  "I move the selected appointment to {string} at {string}",
  async ({ booking, people }, employee: string, time: string) => {
    await booking.move(people.name(employee), time);
  },
);

When("I clear tomorrow for {string}", async ({ app, people }, employee: string) => {
  await app.run({ assertVisible: day(1) });
  await tapSlot(app, people.name(employee), "11:00 AM");
  await app.run({ assertVisible: "Create Appointment" }, { pressKey: "Back" }, { assertVisible: day(1) });
});

When(
  "I block {string} from {string} to {string} for {string}",
  async ({ booking, people }, employee: string, start: string, end: string, reason: string) => {
    await booking.block(people.name(employee), start, end, reason);
  },
);

Then("the block for {string} is in view", async ({ booking, people }, employee: string) => {
  await booking.selectBlock(people.name(employee));
});

When("I copy and delete the block for {string}", async ({ booking, people }, employee: string) => {
  await booking.copyAndDeleteBlock(people.name(employee));
});
