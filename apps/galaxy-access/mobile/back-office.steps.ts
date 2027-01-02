import { createBdd } from "playwright-bdd";

import { test } from "./fixtures.ts";
import { openFromMenu } from "./menu.ts";
import { enterPin } from "./pin.ts";

const { When } = createBdd(test);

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
