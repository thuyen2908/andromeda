// Writes down the time zone of our test store for `run-tests.ts`, because the app refuses a sign-in from another zone.
// Only the admin login of the portal sees it, and that one can change every store. So this only reads, and is a task of its own:
// the program with the web tests never gets that login.
import { mkdirSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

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

// Whoever cannot open the admin login, such as Claude's cloud, sets the variable instead.
if (import.meta.main && !process.env["STORE_TIME_ZONE"]) {
  try {
    const zone = zoneOf(await readStores());
    const reports = resolve(import.meta.dirname, "../../../reports");
    mkdirSync(reports, { recursive: true });
    writeFileSync(resolve(reports, "time-zone.txt"), zone);
    console.log(`The test store has the time zone ${zone}.`);
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in. And no address, because everyone can read the log on GitHub.
    const reason = String(error)
      .split("\n")[0]
      ?.replace(/https?:\/\/\S+/g, "the portal");
    console.error(`Could not read the time zone of the test store in the portal. ${reason}
To go on without the look-up, set the variable STORE_TIME_ZONE, such as to America/Phoenix. A person finds the right one in the portal: apps/galaxy-access/overview.md#settings-of-a-store`);
    process.exitCode = 1;
  }
}
