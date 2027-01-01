import type { Page } from "@playwright/test";

import { applyChanges, type Change, profilePath } from "../shared/switches.ts";

/**
 * Gives the app other switches: only these values change in the answer of the server, on its way to the browser.
 * Returns the check whether the app got them, because otherwise a case could pass with the wrong store.
 */
export async function setSwitches(page: Page, changes: Change[]): Promise<() => void> {
  let problem: string | undefined = `The app never asked for its switches at ${profilePath}.`;
  await page.route(
    (url) => url.pathname === profilePath,
    async (route) => {
      // Never the error of Playwright: it lists the headers with the session, and everyone can read the log on GitHub.
      const response = await route.fetch().catch(() => undefined);
      const body: { data: unknown } | undefined = await response?.json().catch(() => undefined);
      if (!response || !body) {
        problem = `The server gave no switches at ${profilePath}.`;
        await route.abort();
        return;
      }
      applyChanges(body.data, changes);
      await route.fulfill({ response, json: body });
      problem = undefined;
    },
  );
  return () => {
    if (problem) throw new Error(problem);
  };
}
