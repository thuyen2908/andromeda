// Gives back the POS profile of a run. `run-tests.ts` starts this after the tests, also when they failed.
// Not inside the tests, because a run with AI forgets the login of the portal before the first step.
import { chromium } from "@playwright/test";

import { withPortal } from "../shared/portal.ts";
import { giveBackProfile, hasProfile } from "./activate.ts";

if (hasProfile()) {
  const browser = await chromium.launch();
  try {
    await withPortal(browser, giveBackProfile);
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in.
    const [reason] = String(error).split("\n");
    console.error(
      `Could not give back the POS profile. The next runs can take it after 50 minutes. ${reason}`,
    );
  } finally {
    await browser.close();
  }
}
