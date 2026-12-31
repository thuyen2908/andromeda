import type { Browser } from "@playwright/test";

import { signIn } from "./portal.ts";
import { env, storeName } from "./store.ts";

interface StoreRow {
  dbaName: string;
  timeZone?: string | null;
}

/** Reads the list of stores in the portal, which the login of the merchant does not see. */
export async function lookUpTimeZone(browser: Browser): Promise<string> {
  const page = await browser.newPage({ baseURL: env("STAGING_PORTAL_URL") });
  try {
    page.setDefaultTimeout(45_000);
    await signIn(page, env("STAGING_PORTAL_USERNAME"), env("STAGING_PORTAL_PASSWORD"));
    const [answer] = await Promise.all([
      page.waitForResponse((one) => new URL(one.url()).pathname.endsWith("/merchant/get-all")),
      page.goto("/manage/stores"),
    ]);
    const { dataSource }: { dataSource?: StoreRow[] } = await answer.json();
    if (!Array.isArray(dataSource))
      throw new Error("The portal sent no list of stores, so its format may have changed.");
    return zoneOf(dataSource);
  } finally {
    await page.close();
  }
}

/** Finds our store in the list of all stores, and returns a zone such as "America/Phoenix". */
export function zoneOf(stores: StoreRow[]): string {
  const ours = stores.filter(({ dbaName }) => dbaName === storeName);
  const zone = ours[0]?.timeZone;
  if (ours.length === 1 && zone) {
    // Fails with "Invalid time zone" on another text, such as "Eastern Standard Time (EST)".
    new Date().toLocaleString("en-US", { timeZone: zone });
    return zone;
  }
  throw new Error(
    ours.length === 1
      ? `${storeName} has no time zone.`
      : `The portal has ${ours.length} stores with the name ${storeName}, and there must be one.`,
  );
}
