// Gives back the POS profile of a run. `run-tests.ts` starts this after the tests, also when they failed.
// Not inside the tests, because a run with AI forgets the login of the portal before the first step.
import { existsSync, readFileSync, rmSync } from "node:fs";

import { chromium } from "@playwright/test";

import { withPortal } from "../shared/portal.ts";
import { deviceFile } from "./activate.ts";

if (existsSync(deviceFile)) {
  const browser = await chromium.launch();
  try {
    await withPortal(browser, (portal) => portal.giveBack(readFileSync(deviceFile, "utf8")));
    rmSync(deviceFile);
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in.
    const [reason] = String(error).split("\n");
    console.error(
      `Could not give back the POS profile. The next runs can take it after 30 minutes. ${reason}`,
    );
  } finally {
    await browser.close();
  }
}
