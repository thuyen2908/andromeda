import { createBdd } from "playwright-bdd";

import { around } from "./cover.ts";
import { test } from "./fixtures.ts";
import { openFromMenu } from "./menu.ts";
import { find, type Phone } from "./phone.ts";
import { enterPin } from "./pin.ts";

const { When, Then } = createBdd(test);

/** Columns with the login of the store, or with messages to customers. Everyone can see our videos. */
const privateColumns: Record<string, { from: string; until?: string }> = {
  "Activity Log": { from: "User", until: "Ticket#" },
  "Appointment Log": { from: "Account" },
  "Run Log": { from: "Email / Phone", until: "Error Message" },
};

When(
  "I open the log {string} with the PIN of the role {string}",
  async ({ app, pinOf }, log: string, role: string) => {
    // The page of the log before is closed, so its columns need no cover any more.
    for (const cover of app.covers) cover.to ??= Date.now();
    await openFromMenu(app, ["Logging", log]);
    const columns = privateColumns[log];
    if (columns) await hideColumns(app, pinOf(role), columns);
    else await enterPin(app, pinOf(role));
  },
);

Then("I see the page {string}", async ({ app }, title: string) => {
  // The menu can have the same text, so it has to be closed.
  await app.run({ assertVisible: title }, { assertNotVisible: "Logging" });
});

async function hideColumns(
  app: Phone,
  pin: string,
  { from, until }: { from: string; until?: string },
): Promise<void> {
  const everything = around(await app.screen());
  const start = Date.now();
  // Covers all of it first, so that the values stay hidden when a column is not found.
  const showAgain = app.cover(everything);
  await enterPin(app, pin);
  await app.run({ extendedWaitUntil: { visible: from, timeout: 30_000 } });
  const screen = await app.screen();
  const { left, bottom: top } = find(screen, from);
  const right = until === undefined ? everything.right : find(screen, until).left;
  // A little wider, because a value can start some pixels before its title.
  app.cover({ left: left - 20, top, right, bottom: everything.bottom }, start);
  showAgain();
}
