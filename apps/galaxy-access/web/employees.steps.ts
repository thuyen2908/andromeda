import { createBdd } from "playwright-bdd";

import { openEmployees } from "./employee.ts";
import { test as base } from "./fixtures.ts";

// CSS hides PINs in pictures, but cannot hide them from a local Playwright trace.
export const test = base.extend({ trace: "off" });
const { When, Then } = createBdd(test);

When("I open Employees", async ({ page, pinOf }) => {
  await openEmployees(page, pinOf("Owner"));
});

When("I create an employee with commission", async ({ newEmployee, notes }) => {
  await newEmployee.create(notes);
});

Then("the new employee is listed with the Employee role", async ({ newEmployee }) => {
  await newEmployee.checkListed();
});

When("I change the new employee's Nails commission to {int}", async ({ newEmployee }, rate: number) => {
  await newEmployee.editCommission(rate);
});

When("I clock in as the new employee", async ({ newEmployee }) => {
  await newEmployee.clockIn();
});

When("I clock in the new employee from Clock In Others", async ({ newEmployee }) => {
  await newEmployee.clockInFromOthers();
});

Then("the new employee is in the queue", async ({ newEmployee }) => {
  await newEmployee.checkQueue();
});

When("I clock out as the new employee", async ({ newEmployee }) => {
  await newEmployee.clockOut();
});

When("I delete the new employee", async ({ newEmployee }) => {
  await newEmployee.delete();
});

Then("the new employee is not listed", async ({ newEmployee }) => {
  await newEmployee.checkNotListed();
});
