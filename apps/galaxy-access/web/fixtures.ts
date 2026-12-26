import { type BrowserContextOptions, expect, type Page } from "@playwright/test";
import { test as base } from "playwright-bdd";

import { type Store, testStore } from "../shared/store.ts";

type SignIn = Exclude<BrowserContextOptions["storageState"], string | undefined>;

/**
 * The menu appears about two seconds before the data. A click in between only gives an error message,
 * such as "Default appointment list technician not found". The technicians come last.
 */
export async function waitForHome(page: Page): Promise<void> {
  await expect(page.getByRole("listitem").filter({ hasText: "#1" }).first()).toBeVisible();
}

export const test = base.extend<object, { store: Store; signIn: SignIn }>({
  // oxlint-disable-next-line eslint/no-empty-pattern -- Playwright reads the names from this pattern
  store: [async ({}, use) => use(testStore()), { scope: "worker" }],

  /** Signs in once per worker, and every test starts with a copy of it. */
  signIn: [
    async ({ browser, store }, use) => {
      const context = await browser.newContext({ baseURL: store.address, timezoneId: store.timeZone });
      const page = await context.newPage();
      await page.goto("/");
      await page.getByRole("textbox", { name: "Email Address" }).fill(store.username);
      await page.getByRole("textbox", { name: "Password" }).fill(store.password);
      await page.getByRole("button", { name: "SIGN IN" }).click();
      await waitForHome(page);
      const signIn = await context.storageState({ indexedDB: true });
      await context.close();
      await use(signIn);
    },
    { scope: "worker", timeout: 90_000 },
  ],

  baseURL: ({ store }, use) => use(store.address),
  timezoneId: ({ store }, use) => use(store.timeZone),
  storageState: ({ signIn }, use) => use(signIn),
});
