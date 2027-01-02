import { writeFileSync } from "node:fs";
import { setTimeout as wait } from "node:timers/promises";

import { createBdd, test as base } from "playwright-bdd";

import { lookUpPins, type PinOf } from "../shared/employees.ts";
import { Notes } from "../shared/notes.ts";
import { type People, withPeople } from "../shared/people.ts";
import { changesOf } from "../shared/switches.ts";
import { activate } from "./activate.ts";
import { clockOut, isInQueue } from "./clock.ts";
import { around, boxes, drawBoxes } from "./cover.ts";
import { readDatabase } from "./database.ts";
import { NewEmployee } from "./employees.ts";
import { screenshot, useEmulator } from "./emulator.ts";
import { Film } from "./film.ts";
import { installApp } from "./install.ts";
import { Phone } from "./phone.ts";
import { prepareSwitches, setSwitches } from "./switches.ts";
import { Timesheet } from "./timesheet.ts";

export const test = base.extend<
  {
    app: Phone;
    film: Film;
    notes: Notes;
    people: People;
    switches: void;
    timesheet: Timesheet;
    newEmployee: NewEmployee;
  },
  { phone: Phone; pinOf: PinOf; loadPins: () => Promise<PinOf> }
>({
  /** Installs and activates the app once per worker. After that, the app needs no sign-in. */
  phone: [
    async ({ browser }, use) => {
      const { device, stop } = await useEmulator();
      try {
        await installApp(device);
        await prepareSwitches(device);
        const phone = new Phone(device);
        try {
          await phone.connect();
          await activate(phone, browser);
          await waitForHome(phone, 90_000);
          await use(phone);
        } finally {
          await phone.stop();
        }
      } finally {
        await stop();
      }
    },
    // Also the time to wait for a free POS profile.
    { scope: "worker", timeout: 25 * 60_000 },
  ],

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
    ({ $bddTestData, phone, loadPins }, use, testInfo) =>
      withPeople($bddTestData?.steps ?? [], testInfo, use, async (people) => {
        const failures: unknown[] = [];
        for (const name of people.names()) {
          // oxlint-disable-next-line no-await-in-loop -- each attempt restores Home before operating on its own employee
          await clockOutBorrowed(phone, name, loadPins).catch((error: unknown) => failures.push(error));
        }
        if (failures.length > 0)
          throw new AggregateError(failures, "Could not clock out all borrowed people.");
      }),
    { timeout: 12 * 60_000 },
  ],

  /** The switches in the tags of the case. `film` starts the app after that. */
  switches: [
    async ({ phone, $tags }, use) => {
      const changes = changesOf($tags);
      const putBack = changes.length > 0 ? await setSwitches(phone.device, changes) : undefined;
      try {
        await use();
      } finally {
        // Also after a failure, because the next case uses the same phone.
        await putBack?.();
      }
    },
    { timeout: 60_000 },
  ],

  /** Starts the app new for every test, so that no test sees the screen of another one, and films it. */
  // oxlint-disable-next-line eslint/no-unused-vars -- naming `people` and `switches` here makes them ready first, because the recorder stops after 3 minutes
  film: async ({ phone, people, switches }, use, testInfo) => {
    await phone.run({ launchApp: { stopApp: true } });
    await waitForHome(phone);
    phone.covers = [];
    const film = await Film.start(phone);
    phone.onTap = (x, y) => film.tap(x, y);
    try {
      await use(film);
      await wait(1500); // So that a person can read the last screen in the video.
    } finally {
      phone.onTap = async () => {};
      const body = await film.stop(testInfo.outputPath("video.mp4"), phone.covers);
      await testInfo.attach("Video", { body, contentType: "text/html" });
    }
  },

  /** The app on its home page. `film` has started it. */
  // oxlint-disable-next-line eslint/no-unused-vars -- naming it here makes Playwright start it first
  app: ({ phone, film }, use) => use(phone),

  timesheet: ({ app }, use) => use(new Timesheet(app)),

  newEmployee: [
    async ({ app, notes, pinOf }, use) => {
      const employee = new NewEmployee(app, notes);
      try {
        await use(employee);
      } finally {
        await employee.cleanUp(pinOf("Owner"), () => returnHome(app));
      }
    },
    { timeout: 120_000 },
  ],

  notes: [
    // oxlint-disable-next-line eslint/no-unused-vars -- naming `switches` here takes the last picture before they stop the app
    async ({ phone, switches }, use, testInfo) => {
      const notes = new Notes([]); // Nothing here has seen a login, because the app is activated before.
      phone.onMessage = (text) => notes.addMessage(text);
      await use(notes);
      phone.onMessage = () => {};
      // Before the picture, because that needs an answer of Maestro, and it may have stopped answering.
      if (testInfo.status !== testInfo.expectedStatus) {
        notes.explain(testInfo.error);
        const file = testInfo.outputPath("what-happened.txt");
        notes.save(file, testInfo.titlePath.slice(1).join(", "), testInfo.error?.message ?? "");
        await testInfo.attach("What happened", { path: file });
      }
      const picture = testInfo.outputPath("test-finished.png");
      await savePicture(phone, picture);
      await testInfo.attach("The screen at the end", { path: picture });
    },
    { auto: true },
  ],
});

createBdd(test).BeforeStep(({ film, notes, $step }) => {
  film.step($step.title);
  notes.add("step", $step.title);
});

/** Like on the web, the technicians come last. The time is shorter than a case may take, so that the error says what is missing. */
export async function waitForHome(phone: Phone, timeout = 45_000): Promise<void> {
  await phone.run({ extendedWaitUntil: { visible: "#1 .*", timeout } }).catch(async (error: unknown) => {
    if (!String(error).includes("Assertion is false")) throw error;
    const isHome = (await phone.screen().catch(() => [])).some(({ text }) => text === "APPT BOOK");
    throw isHome ? new Error(await whyNobodyIsThere(phone.device), { cause: error }) : error;
  });
}

/** It happened twice on 2026-12-31, without a message, and nobody could make it again. */
async function whyNobodyIsThere(device: string): Promise<string> {
  const problem = "The technicians did not load on the home page.";
  let count = 0;
  try {
    await readDatabase(device, (db) => {
      count = Number(db.prepare("SELECT count(*) AS n FROM employees WHERE isDeleted = 0").get()?.["n"]);
    });
  } catch (error) {
    return `${problem} Nobody knows whether the app has them: ${error instanceof Error ? error.message : String(error)}`;
  }
  return count > 0
    ? `${problem} The app has ${count} in its database, so this is probably a bug of the app.`
    : `${problem} The app has none in its database either, so the server or the loading is the reason.`;
}

async function savePicture(phone: Phone, file: string): Promise<void> {
  const image = await screenshot(phone.device);
  const covers = phone.covers.filter(({ to }) => to === undefined);
  if (covers.length === 0) {
    writeFileSync(file, image);
    return;
  }
  const { right: width, bottom: height } = around(await phone.screen());
  await drawBoxes(image, file, boxes(covers, { width, height }));
}

async function clockOutBorrowed(phone: Phone, name: string, loadPins: () => Promise<PinOf>): Promise<void> {
  await returnHome(phone);
  if (await isInQueue(phone, name)) await clockOut(phone, name, (await loadPins())(name, "name"));
}

async function returnHome(phone: Phone): Promise<void> {
  await phone.run({ launchApp: { stopApp: true } });
  await waitForHome(phone);
}
