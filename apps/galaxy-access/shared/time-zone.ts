// Prints the time zone of our test store. `run-tests.ts` starts it before the tests, because the app refuses a sign-in from another zone.
// Only the admin login of the portal sees it, and that one can change every store. So this is a program of its own, and only reads.
import { chromium } from "@playwright/test";

import { signIn } from "./portal.ts";
import { env, storeName } from "./store.ts";

/** Finds our store in the list of all stores, and returns a zone such as "America/Phoenix". */
export function zoneOf(stores: { dbaName: string; timeZone?: string | null }[]): string {
  const ours = stores.filter(({ dbaName }) => dbaName === storeName);
  const zone = ours[0]?.timeZone;
  if (ours.length === 1 && zone) return zone;
  throw new Error(
    ours.length === 1
      ? `${storeName} has no time zone.`
      : `The portal has ${ours.length} stores with the name ${storeName}, and there must be one.`,
  );
}

async function readStores(): Promise<Parameters<typeof zoneOf>[0]> {
  const browser = await chromium.launch();
  try {
    const page = await browser.newPage({ baseURL: env("STAGING_PORTAL_URL") });
    page.setDefaultTimeout(45_000);
    await signIn(page, env("STAGING_PORTAL_USERNAME"), env("STAGING_PORTAL_PASSWORD"));
    const [answer] = await Promise.all([
      page.waitForResponse((one) => new URL(one.url()).pathname.endsWith("/merchant/get-all")),
      page.goto("/manage/stores"),
    ]);
    const { dataSource }: { dataSource?: Parameters<typeof zoneOf>[0] } = await answer.json();
    if (!Array.isArray(dataSource))
      throw new Error("The portal sent no list of stores, so its format may have changed.");
    return dataSource;
  } finally {
    await browser.close();
  }
}

if (import.meta.main) {
  try {
    console.log(zoneOf(await readStores()));
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in.
    console.error(String(error).split("\n")[0]);
    process.exitCode = 1;
  }
}
