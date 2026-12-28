import { createBdd } from "playwright-bdd";

import { ownerPin } from "../shared/store.ts";
import { around } from "./cover.ts";
import { test } from "./fixtures.ts";
import { find, middle, type Phone } from "./phone.ts";
import { enterPin } from "./pin.ts";

const { When, Then } = createBdd(test);

When("I open the log {string} with the PIN of the owner", async ({ app }, log: string) => {
  await openMenu(app);
  await app.tapText("Logging");
  await app.tapText(log);
  if (log === "Activity Log") await hideLogins(app);
  else await enterPin(app, ownerPin());
});

Then("I see the page {string}", async ({ app }, title: string) => {
  // The menu can have the same text, so it has to be closed.
  await app.run({ assertVisible: title }, { assertNotVisible: "Logging" });
});

async function openMenu(app: Phone): Promise<void> {
  // The button has no name. It is the first one on the left, in the row of "BALANCE".
  const screen = await app.screen();
  const balance = find(screen, "BALANCE");
  const [, y] = middle(balance);
  const [menu] = screen
    .filter(({ clickable, top, bottom, right }) => clickable && top < y && bottom > y && right < balance.left)
    .toSorted((a, b) => a.left - b.left);
  if (!menu) throw new Error("There is no button for the menu at the top left.");
  await app.tap(...middle(menu));
}

/** The Activity Log shows the login of the store in its column "User", and everyone can see our videos. */
async function hideLogins(app: Phone): Promise<void> {
  const everything = around(await app.screen());
  const start = Date.now();
  // Covers all of it first, so that the logins stay hidden when the column is not found.
  const showAgain = app.cover(everything);
  await enterPin(app, ownerPin());
  await app.run({ extendedWaitUntil: { visible: "User", timeout: 30_000 } });
  const screen = await app.screen();
  const title = find(screen, "User");
  app.cover(
    { left: title.left, top: title.bottom, right: find(screen, "Ticket#").left, bottom: everything.bottom },
    start,
  );
  showAgain();
}
