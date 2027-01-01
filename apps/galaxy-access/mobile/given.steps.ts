import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";

const { Given } = createBdd(test);

Given("the merchant is signed in", async ({ app }) => {
  // The activation signs in, and `app` waits for the home page.
  await app.run({ assertVisible: "APPT BOOK" });
});

// The people are borrowed before the first step, so this only writes down who they are.
Given(/^I work with (".+")$/, ({ people, notes }, wanted: string) => {
  notes.add("people", people.fill(wanted));
});
