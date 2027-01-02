import { createBdd } from "playwright-bdd";

import { openEmployees } from "./employees.ts";
import { test } from "./fixtures.ts";

const { Before, When, Then } = createBdd(test);

Before("@EMP-1 or @EMP-2", () => {
  test.setTimeout(240_000);
});

When("I open Employees", async ({ app, pinOf }) => {
  await openEmployees(app, pinOf("Owner"));
});

When("I create an employee with commission", async ({ newEmployee }) => {
  await newEmployee.create();
});

Then("the new employee is listed with the Employee role", async ({ newEmployee }) => {
  await newEmployee.checkListed();
});

When("I delete the new employee", async ({ newEmployee }) => {
  await newEmployee.delete();
});

Then("the new employee is not listed", async ({ newEmployee }) => {
  await newEmployee.checkNotListed();
});

When("I change the new employee's Nails commission to {int}", async ({ newEmployee }, rate: number) => {
  await newEmployee.editCommission(rate);
});

When("I clock in as the new employee", async ({ newEmployee }) => {
  await newEmployee.clockIn();
});

When("I clock out as the new employee", async ({ newEmployee }) => {
  await newEmployee.clockOut();
});

When("I clock in the new employee from Clock In Others", async ({ newEmployee }) => {
  await newEmployee.clockInFromOthers();
});

Then("the new employee is in the queue", async ({ newEmployee }) => {
  await newEmployee.checkQueue();
});
