import { expect } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { phoneOfNobody } from "../shared/record-names.ts";
import { fieldOf, fill, tick } from "./fields.ts";
import { test } from "./fixtures.ts";
import { openFromMenu } from "./menu.ts";
import { middle, type Phone } from "./phone.ts";
import { enterPin } from "./pin.ts";

const { When, Then } = createBdd(test);

When(
  "I open {string} in the menu with the PIN of the role {string}",
  async ({ app, pinOf }, path: string, role: string) => {
    await openFromMenu(app, path.split(" > "));
    await enterPin(app, pinOf(role));
  },
);

When("I open {string} in the menu", async ({ app }, path: string) => {
  await openFromMenu(app, path.split(" > "));
});

When(
  "I open the function {string} with the PIN of the role {string}",
  async ({ app, pinOf }, name: string, role: string) => {
    await openFunction(app, name, pinOf(role));
  },
);

Then("I see the page {string} with {string}", async ({ app }, title: string, content: string) => {
  await app.run({ assertVisible: title }, { assertVisible: content }, { assertNotVisible: "Logging" });
});

Then("I see the window {string} with the button {string}", async ({ app }, title: string, button: string) => {
  await app.run({ assertVisible: title.toUpperCase() }, { assertVisible: button.toUpperCase() });
});

When("I add the customer {string}", async ({ app, pinOf, records }, name: string) => {
  await app.tapText("Add New Customer");
  await fill(app, "First Name *", records.nameOf(name));
  await fill(app, "Cell Phone *", phoneOfNobody());
  records.willMake(name, () => openFunction(app, "Customers", pinOf("Owner")));
  await app.tapText("Save");
});

When("I open the customer {string}", async ({ records }, name: string) => {
  await records.edit(name);
});

Then("I see the details of the customer {string}", async ({ app, records }, name: string) => {
  await app.run({ assertVisible: `Customer: ${records.nameOf(name)}` });
  expect(fieldOf(await app.screen(), "First Name *").text).toBe(records.nameOf(name));
});

When("I go back to the list", async ({ app }) => {
  await app.tapText("Back");
});

When("I open the tab {string}", async ({ app }, tab: string) => {
  await app.tapText(tab.toUpperCase());
});

When("I change the note of the customer to {string}", async ({ app }, note: string) => {
  await app.tapText("Edit");
  await app.run({ assertVisible: "Save" });
  await fill(app, "Notes", note);
  await app.tapText("Save");
});

// Android shows no message here, unlike the web. It only goes back to the list.
Then("the changed customer is saved", async ({ app }) => {
  await app.run({ assertVisible: "Customers" });
});

Then("the note of the customer is {string}", async ({ app }, note: string) => {
  await app.run({ assertVisible: note });
  expect(fieldOf(await app.screen(), "Notes").text).toBe(note);
});

When("I add the position {string}", async ({ app, pinOf, records }, name: string) => {
  await app.tapText("Add New");
  await fill(app, "Position Name *", records.nameOf(name));
  records.willMake(name, () => openPage(app, "Positions", pinOf("Owner")));
  await app.tapText("Save");
});

When("I add the menu category {string}", async ({ app, pinOf, records }, name: string) => {
  await app.tapText("New Category");
  await fill(app, "Category Name *", records.nameOf(name));
  await fill(app, "Check In Name *", records.nameOf(name));
  records.willMake(name, () => openPage(app, "Menu Categories", pinOf("Owner")));
  await app.tapText("Save");
});

When(
  "I add the hidden menu item {string} to the department {string} and the category {string}",
  async ({ app, pinOf, records }, name: string, department: string, category: string) => {
    await app.tapText("New Service");
    await fill(app, "Item Name *", records.nameOf(name));
    await fill(app, "Online Appt Book Item Name *", records.nameOf(name));
    await fill(app, "Price", "888");
    await fill(app, "Service Duration *", "30");
    await choose(app, 0, department);
    await choose(app, 1, category);
    await app.tapText("ADVANCE");
    await app.run({ assertVisible: "Taxable" });
    await tick(app, "Taxable");
    // So nobody can sell it while the case runs.
    await tick(app, "Hide");
    records.willMake(name, () => openPage(app, "Menu Items", pinOf("Owner")));
    await app.tapText("Save");
  },
);

When("I search for {string}", async ({ records }, name: string) => {
  await records.search(name);
});

Then("the list shows {string} with {string}", async ({ records }, name: string, value: string) => {
  expect(await records.textOf(name)).toContain(value);
});

When("I delete {string}", async ({ records }, name: string) => {
  await records.delete(name);
});

Then("the list does not show {string}", async ({ records }, name: string) => {
  await records.isGone(name);
});

Then("the app says {string}", async ({ app, records }, message: string) => {
  await app.run({ assertVisible: records.fill(message) });
});

/** The boxes for the department and the category have no names. They are the first two below the names of the item. */
async function choose(app: Phone, place: 0 | 1, option: string): Promise<void> {
  const screen = await app.screen();
  const { bottom } = fieldOf(screen, "Item Name *");
  const boxes = screen
    .filter(
      ({ clickable, kind, top }) =>
        clickable && !kind.endsWith("EditText") && top > bottom && top < bottom + 50,
    )
    .toSorted((a, b) => a.left - b.left);
  const box = boxes[place];
  if (!box) throw new Error(`There is no box to choose "${option}".`);
  await app.tap(...middle(box));
  await app.tapText(option);
}

async function openPage(app: Phone, name: string, pin: string): Promise<void> {
  await openFromMenu(app, ["Back Office", name]);
  await enterPin(app, pin);
}

async function openFunction(app: Phone, name: string, pin: string): Promise<void> {
  await app.tapText("FUNCTIONS");
  await app.tapText(name);
  await enterPin(app, pin);
}
