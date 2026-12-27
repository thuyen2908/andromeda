import { createBdd } from "playwright-bdd";

import { test, waitForHome } from "./fixtures.ts";

const { Given } = createBdd(test);

Given("the merchant is signed in", async ({ page }) => {
  await page.goto("/");
  await waitForHome(page);
});
