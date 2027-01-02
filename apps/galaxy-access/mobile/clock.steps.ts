import { createBdd } from "playwright-bdd";

import { clockIn, clockInOther, openClockInOthers, submitClockOut, verifyQueue } from "./clock.ts";
import { test } from "./fixtures.ts";

const { When, Then } = createBdd(test);

When("I clock in as {string}", async ({ app, people, pinOf }, person: string) => {
  const name = people.name(person);
  await clockIn(app, name, pinOf(name, "name"));
});

When("I clock out as {string}", async ({ app, people, pinOf }, person: string) => {
  const name = people.name(person);
  await submitClockOut(app, pinOf(name, "name"));
});

When("I open Clock In Others", async ({ app, pinOf }) => {
  await openClockInOthers(app, pinOf("Owner"));
});

When("I clock in {string} from Clock In Others", async ({ app, people }, person: string) => {
  await clockInOther(app, people.name(person));
});

Then("{string} is in the queue", async ({ app, people }, person: string) => {
  await verifyQueue(app, people.name(person), true);
});

Then("{string} is not in the queue", async ({ app, people }, person: string) => {
  await verifyQueue(app, people.name(person), false);
});
