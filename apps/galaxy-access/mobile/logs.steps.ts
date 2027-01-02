import { createBdd } from "playwright-bdd";

import { around } from "./cover.ts";
import { test } from "./fixtures.ts";
import { find, middle, type Phone } from "./phone.ts";
import { enterPin } from "./pin.ts";

const { When, Then } = createBdd(test);

When(
  "I open the log {string} with the PIN of the role {string}",
  async ({ app, pinOf }, log: string, role: string) => {
    await openMenu(app);
    await app.run({ extendedWaitUntil: { visible: "Logging", timeout: 30_000 } });
    // The menu can stay unfolded from the log before, and another tap would close it.
    if (!(await app.screen()).some(({ text }) => text === log)) await app.tapText("Logging");
    await app.tapText(log);
    if (log === "Activity Log") await hideLogins(app, pinOf(role));
    else await enterPin(app, pinOf(role));
  },
);

Then("I see the page {string}", async ({ app }, title: string) => {
  // The menu can have the same text, so it has to be closed.
  await app.run({ assertVisible: title }, { assertNotVisible: "Logging" });
});

async function openMenu(app: Phone): Promise<void> {
  // The button has no name. It is the first one on the left, in the row of "BALANCE".
  let screen = await app.screen();
  if (screen.some(({ text }) => text === "SEARCH") && screen.some(({ text }) => text === "BLOCK")) {
    await app.run({ pressKey: "Back" }, { assertVisible: "BALANCE" });
    screen = await app.screen();
  }
  const balance = find(screen, "BALANCE");
  const [, y] = middle(balance);
  const [menu] = screen
    .filter(({ clickable, top, bottom, right }) => clickable && top < y && bottom > y && right < balance.left)
    .toSorted((a, b) => a.left - b.left);
  if (!menu) throw new Error("There is no button for the menu at the top left.");
  await app.tap(...middle(menu));
}

/** The Activity Log shows the login of the store in its column "User", and everyone can see our videos. */
async function hideLogins(app: Phone, pin: string): Promise<void> {
  const everything = around(await app.screen());
  const start = Date.now();
  // Covers all of it first, so that the logins stay hidden when the column is not found.
  const showAgain = app.cover(everything);
  await enterPin(app, pin);
  await app.run({ extendedWaitUntil: { visible: "User", timeout: 30_000 } });
  const screen = await app.screen();
  const { left, bottom: top } = find(screen, "User");
  const { left: right } = find(screen, "Ticket#");
  // A little wider, because a value can start some pixels before its title.
  app.cover({ left: left - 20, top, right, bottom: everything.bottom }, start);
  showAgain();
}
