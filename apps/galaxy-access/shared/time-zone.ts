// Prints the time zone of the test store. `run-tests.ts` starts it before the tests, because the app refuses a sign-in from another zone.
import { chromium } from "@playwright/test";

import { testStore } from "./store.ts";

/** Reads "Invalid time zone. Please adjust current POS timezone from UTC to America/Phoenix". */
export const zoneIn = (message: string): string | undefined =>
  /timezone from \S+ to ([\w/+-]+)/.exec(message)?.[1];

if (import.meta.main) {
  const { address, username, password } = testStore();
  const browser = await chromium.launch();
  try {
    // No salon has this zone, so the app refuses it and names the right one.
    // In the portal, only the admin login sees the zone, and that one can change every store, so web tests do not have it.
    const context = await browser.newContext({ baseURL: address, timezoneId: "UTC" });
    const page = await context.newPage();
    page.setDefaultTimeout(45_000);
    await page.goto("/");
    await page.getByRole("textbox", { name: "Email Address" }).fill(username);
    await page.getByRole("textbox", { name: "Password" }).fill(password);
    await page.getByRole("button", { name: "SIGN IN" }).click();
    const message = await page.getByText("Invalid time zone").first().innerText();
    const zone = zoneIn(message);
    if (!zone) throw new Error(`This message names no time zone: ${message}`);
    console.log(zone);
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in.
    console.error(String(error).split("\n")[0]);
    process.exitCode = 1;
  } finally {
    await browser.close();
  }
}
