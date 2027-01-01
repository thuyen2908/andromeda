import { createBdd } from "playwright-bdd";

import { test, waitForHome } from "./fixtures.ts";

const { Given } = createBdd(test);

Given("the merchant is signed in", async ({ page }) => {
  await page.goto("/");
  await waitForHome(page);
});

// The people are borrowed before the first step, so this only writes down who they are.
Given(/^I work with (".+")$/, ({ people, notes }, wanted: string) => {
  notes.add("people", people.fill(wanted));
});
