import { join } from "node:path";

import { type BrowserContextOptions, expect, type Page } from "@playwright/test";
import { createBdd, test as base } from "playwright-bdd";

import { lookUpPins, type PinOf } from "../shared/employees.ts";
import { Notes } from "../shared/notes.ts";
import { type People, withPeople } from "../shared/people.ts";
import { type Store, testStore } from "../shared/store.ts";
import { changesOf, profilePath, sayDifferences } from "../shared/switches.ts";
import { AppointmentBook } from "./appointment-book.ts";
import { Records } from "./records.ts";
import { setSwitches } from "./switches.ts";
import { putThemeBack, usualTheme } from "./theme.ts";
import { watch } from "./watch.ts";

type SignIn = Exclude<BrowserContextOptions["storageState"], string | undefined>;

/**
 * The menu appears about two seconds before the data. A click in between only gives an error message,
 * such as "Default appointment list technician not found". The technicians come last.
 */
export async function waitForHome(page: Page): Promise<void> {
  // oxlint-disable-next-line playwright/no-nth-methods -- a ticket can have the number 1 too, and one of them is enough
  await expect(page.getByRole("listitem").filter({ hasText: "#1" }).first()).toBeVisible();
}

export const test = base.extend<
  {
    notes: Notes;
    book: AppointmentBook;
    people: People;
    records: Records;
    theme: { now: string };
    switches: void;
  },
  { store: Store; signIn: SignIn; pinOf: PinOf }
>({
  store: [
    // oxlint-disable-next-line eslint/no-empty-pattern -- Playwright reads the names from this pattern
    async ({}, use) => {
      if (process.env["STAGING_PORTAL_PASSWORD"])
        throw new Error("Web cases must not have the login of the portal. See shared/store.setup.ts.");
      await use(testStore());
    },
    { scope: "worker" },
  ],

  /** Signs in once per worker, and every test starts with a copy of it. */
  signIn: [
    async ({ browser, store }, use, workerInfo) => {
      const context = await browser.newContext({ baseURL: store.address, timezoneId: store.timeZone });
      const page = await context.newPage();
      page.setDefaultTimeout(30_000); // Shorter than the time of this fixture, so that a problem still gets notes.
      const notes = new Notes(store.secrets);
      await watch(page, notes);
      let signIn: SignIn;
      try {
        await page.goto("/");
        await page.getByRole("textbox", { name: "Email Address" }).fill(store.username);
        await page.getByRole("textbox", { name: "Password" }).fill(store.password);
        const [profile] = await Promise.all([
          page.waitForResponse((response) => new URL(response.url()).pathname === profilePath),
          page.getByRole("button", { name: "SIGN IN" }).click(),
        ]);
        await waitForHome(page);
        const { data }: { data: unknown } = await profile.json();
        sayDifferences(data);
        signIn = await context.storageState({ indexedDB: true });
      } catch (error) {
        // Playwright's own screenshot would show the login, so this one covers it.
        const folder = join(workerInfo.project.outputDir, "sign-in");
        if (error instanceof Error) notes.explain(error);
        notes.save(join(folder, "what-happened.txt"), "The sign-in failed", String(error));
        // oxlint-disable-next-line playwright/no-raw-locators -- it has to cover every field, also one that we do not know
        await page.screenshot({ path: join(folder, "covered.png"), mask: [page.locator("input")] });
        throw error;
      } finally {
        await context.close();
      }
      await use(signIn);
    },
    { scope: "worker", timeout: 90_000 },
  ],

  /** Only a run with a step that needs a PIN looks them up. */
  // oxlint-disable-next-line eslint/no-empty-pattern -- Playwright reads the names from this pattern
  pinOf: [async ({}, use) => use(await lookUpPins()), { scope: "worker", timeout: 90_000 }],

  /** Who a case has borrowed. The time to wait for somebody does not count as time of the case. */
  people: [
    ({ $bddTestData }, use, testInfo) => withPeople($bddTestData?.steps ?? [], testInfo, use),
    { timeout: 12 * 60_000 },
  ],

  /** The switches in the tags of the case. They are ready before the first step opens the page. */
  switches: [
    async ({ page, $tags }, use) => {
      const changes = changesOf($tags);
      const check = changes.length > 0 ? await setSwitches(page, changes) : undefined;
      await use();
      check?.();
    },
    { auto: true },
  ],

  book: ({ page }, use) => use(new AppointmentBook(page)),

  /** Its time is its own, so that it also cleans up when the time of the case is over. */
  records: [
    async ({ page }, use) => {
      const records = new Records(page);
      await use(records);
      await records.cleanUp(async () => {
        await page.goto("/");
        await waitForHome(page);
      });
    },
    { timeout: 90_000 },
  ],

  /** The theme that the case has chosen. It is the one of the whole store, so it goes back also after a failure. */
  theme: [
    async ({ page }, use) => {
      const theme = { now: usualTheme };
      await use(theme);
      if (theme.now === usualTheme) return;
      await page.goto("/");
      await waitForHome(page);
      await putThemeBack(page);
    },
    { timeout: 90_000 },
  ],

  baseURL: ({ store }, use) => use(store.address),
  timezoneId: ({ store }, use) => use(store.timeZone),
  // oxlint-disable-next-line eslint/no-unused-vars -- naming `people` here borrows them before the page opens, so the video does not show the waiting
  storageState: ({ signIn, people }, use) => use(signIn),

  notes: [
    async ({ page, store }, use, testInfo) => {
      const notes = new Notes(store.secrets);
      await watch(page, notes);
      await use(notes);
      // oxlint-disable-next-line playwright/no-wait-for-timeout -- the test is over, and a person wants to read the last screen in the video
      await page.waitForTimeout(1500);
      if (testInfo.status === testInfo.expectedStatus) return;
      notes.explain(testInfo.error);
      const file = testInfo.outputPath("what-happened.txt");
      notes.save(file, testInfo.titlePath.slice(1).join(", "), testInfo.error?.message ?? "");
      await testInfo.attach("What happened", { path: file });
    },
    { auto: true },
  ],
});

createBdd(test).BeforeStep(({ notes, $step }) => notes.add("step", $step.title));
