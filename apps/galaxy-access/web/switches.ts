import type { Page } from "@playwright/test";

import { applyChanges, type Change, profilePath } from "../shared/switches.ts";

/**
 * Gives the app other switches: only these values change in the answer of the server, on its way to the browser.
 * Returns the check whether the app got them, because otherwise a case could pass with the wrong store.
 */
export async function setSwitches(page: Page, changes: Change[]): Promise<() => void> {
  let isChanged = false;
  await page.route(
    (url) => url.pathname === profilePath,
    async (route) => {
      const response = await route.fetch();
      const body: { data: unknown } = await response.json();
      applyChanges(body.data, changes);
      await route.fulfill({ response, json: body });
      isChanged = true;
    },
  );
  return () => {
    if (!isChanged) throw new Error(`The app never asked for its switches at ${profilePath}.`);
  };
}
