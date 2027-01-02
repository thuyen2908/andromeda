import { join } from "node:path";

import { type BrowserContext, type BrowserContextOptions, expect, type Page } from "@playwright/test";
import { createBdd, test as base } from "playwright-bdd";

import { lookUpPins, type PinOf } from "../shared/employees.ts";
import { Notes } from "../shared/notes.ts";
import { type People, withPeople } from "../shared/people.ts";
import { type Store, testStore } from "../shared/store.ts";
import { changesOf, profilePath, sayDifferences } from "../shared/switches.ts";
import { AppointmentBook } from "./appointment-book.ts";
import { clockOut, inQueue } from "./clock.ts";
import { NewEmployee } from "./employee.ts";
import { setSwitches } from "./switches.ts";
import { Timesheet } from "./timesheet.ts";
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

async function clockOutBorrowed(
  context: BrowserContext,
  names: string[],
  loadPins: () => Promise<PinOf>,
): Promise<void> {
  const errors: unknown[] = [];
  const clockOutFromHome = async (name: string) => {
    const page = await context.newPage();
    try {
      await page.goto("/", { waitUntil: "domcontentloaded" });
      await waitForHome(page);
      if (await inQueue(page, name).isVisible()) {
        await clockOut(page, name, async () => (await loadPins())(name, "name"));
      }
    } finally {
      await page.close();
    }
  };
  for (const name of names) {
    // oxlint-disable-next-line no-await-in-loop -- home and clock state settle before the next employee
    await clockOutFromHome(name).catch((error: unknown) => errors.push(error));
  }
  if (errors.length > 0) throw new AggregateError(errors, "Could not clock out all borrowed people.");
}

export const test = base.extend<
  {
    notes: Notes;
    book: AppointmentBook;
    people: People;
    switches: void;
    timesheet: Timesheet;
    newEmployee: NewEmployee;
  },
  { store: Store; signIn: SignIn; loadPins: () => Promise<PinOf>; pinOf: PinOf }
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

  /** Steps and cleanup share the same look-up, and skip it until they need a PIN. */
  loadPins: [
    // oxlint-disable-next-line eslint/no-empty-pattern -- Playwright reads the names from this pattern
    async ({}, use) => {
      let pins: Promise<PinOf> | undefined;
      await use(() => (pins ??= lookUpPins()));
    },
    { scope: "worker" },
  ],
  pinOf: [async ({ loadPins }, use) => use(await loadPins()), { scope: "worker", timeout: 90_000 }],

  /** Who a case has borrowed. The time to wait for somebody does not count as time of the case. */
  people: [
    ({ $bddTestData, browser, signIn, store, loadPins }, use, testInfo) =>
      withPeople($bddTestData?.steps ?? [], testInfo, use, async (people) => {
        // The test may have failed on another page, and its video should end on that page.
        const context = await browser.newContext({
          baseURL: store.address,
          timezoneId: store.timeZone,
          storageState: signIn,
        });
        try {
          await clockOutBorrowed(context, people.names(), loadPins);
        } finally {
          await context.close();
        }
      }),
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

  timesheet: ({ page }, use) => use(new Timesheet(page)),

  newEmployee: [
    async ({ page, browser, store, pinOf }, use) => {
      const employee = new NewEmployee(page);
      try {
        await use(employee);
      } finally {
        await employee.cleanUp(async () => {
          const context = await browser.newContext({
            baseURL: store.address,
            timezoneId: store.timeZone,
            storageState: await page.context().storageState({ indexedDB: true }),
          });
          try {
            return await context.newPage();
          } catch (error) {
            await context.close();
            throw error;
          }
        }, pinOf("Owner"));
      }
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
