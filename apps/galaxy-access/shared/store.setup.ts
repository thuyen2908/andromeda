// Playwright runs this before all cases, in this order. When something is wrong with the store, no case starts.
import { test } from "@playwright/test";

import { lookUpEmployees } from "./employees.ts";
import { choosePeople, sharedList } from "./people.ts";
import { lookUpTimeZone } from "./time-zone.ts";

// The app refuses a sign-in from another time zone than the one of the store.
test("Read the time zone of the test store in the portal", async ({ browser }) => {
  // Without it, Playwright writes the text of the open page into `error-context.md` when the time is over, and everyone can download that on GitHub.
  // The portal shows data of all stores here, and activation codes in the Android cases, so there it stays switched off.
  process.env["PLAYWRIGHT_NO_COPY_PROMPT"] = "1";
  try {
    // Playwright hands changed variables on to the cases. Whoever cannot open the admin login, such as Claude's cloud, sets this one before.
    process.env["STORE_TIME_ZONE"] ||= await lookUpTimeZone(browser);
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in. And no address, because everyone can read the log on GitHub.
    const reason = String(error)
      .split("\n")[0]
      ?.replace(/https?:\/\/\S+/g, "the portal");
    // oxlint-disable-next-line preserve-caught-error -- it would bring back what was just taken out
    throw new Error(`Could not read the time zone of the test store in the portal. ${reason}
To go on without the look-up, set the variable STORE_TIME_ZONE, such as to America/Phoenix. A person finds the right one in the portal: apps/galaxy-access/overview.md#settings-of-a-store`);
  }
  console.log(`The test store has the time zone ${process.env["STORE_TIME_ZONE"]}.`);
  // This login can change every store. Android needs it for its POS profile, and web cases must never have it.
  if (!process.env["PLATFORM"]?.startsWith("android")) {
    delete process.env["STAGING_PORTAL_USERNAME"];
    delete process.env["STAGING_PORTAL_PASSWORD"];
    delete process.env["PLAYWRIGHT_NO_COPY_PROMPT"];
  }
});

// The portal decides who exists, and the shared list only who is taken. When they differ, the list is corrected.
test("Compare the people in the shared list with the portal", async () => {
  await sharedList().refresh(choosePeople(await lookUpEmployees()));
});
