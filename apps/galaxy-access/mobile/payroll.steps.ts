import { createBdd } from "playwright-bdd";

import { timeZone } from "../shared/store.ts";
import { test, waitForHome } from "./fixtures.ts";
import { Payroll } from "./payroll.ts";

const { When, Then } = createBdd(test);

When("I open Payroll", async ({ app, pinOf }) => {
  await new Payroll(app).open(pinOf("Owner"));
});

Then("the single payroll defaults to today with Print available", async ({ app }) => {
  const today = new Intl.DateTimeFormat("en-US", {
    timeZone,
    month: "2-digit",
    day: "2-digit",
    year: "numeric",
  }).format();
  await new Payroll(app).check(today, "SINGLE PAYROLL", "Print");
});

When("I select {string} in Payroll", async ({ app, people }, person: string) => {
  await new Payroll(app).select(people.name(person));
});

Then("Owner View shows their Commission payroll with the formulas", async ({ app }) => {
  await new Payroll(app).checkOwnerView();
});

const tabs = [
  [
    "I open the Summary Payroll tab",
    "SUMMARY PAYROLL",
    "the summary payroll table and Print are shown",
    ["Technician Name", "Payroll Type", "Total Sales", "Print"],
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

for (const [openStep, tab, checkStep, labels] of tabs) {
  When(openStep, async ({ app }) => {
    await new Payroll(app).choose(tab);
  });
  Then(checkStep, async ({ app }) => {
    await new Payroll(app).check(...labels);
  });
}

When("I open Quick Payroll", async ({ app, pinOf }) => {
  await app.run({ launchApp: { stopApp: true } });
  await waitForHome(app);
  await new Payroll(app).open(pinOf("Owner"), true);
});

Then("Quick Payroll defaults to Today and shows its actions", async ({ app }) => {
  await new Payroll(app).check("Today", "SEND EMAIL", "PREVIEW SUMMARY", "PRINT SUMMARY", "PRINT PAYROLL");
});

When("I preview the Quick Payroll summary", async ({ app }) => {
  await new Payroll(app).preview();
});

When("I open the Quick Payroll Send Email dialog", async ({ app }) => {
  await app.tapText("SEND EMAIL");
});

Then("Send Email offers to exclude employees with a zero total", async ({ app }) => {
  await new Payroll(app).check("Send Email", "Exclude employees with total = $0.00");
});
