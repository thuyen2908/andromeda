import { writeFileSync } from "node:fs";
import { setTimeout as wait } from "node:timers/promises";

import { createBdd, test as base } from "playwright-bdd";

import { lookUpPins, type PinOf } from "../shared/employees.ts";
import { Notes } from "../shared/notes.ts";
import { type People, withPeople } from "../shared/people.ts";
import { changesOf } from "../shared/switches.ts";
import { activate } from "./activate.ts";
import { around, boxes, drawBoxes } from "./cover.ts";
import { screenshot, useEmulator } from "./emulator.ts";
import { Film } from "./film.ts";
import { installApp } from "./install.ts";
import { Phone } from "./phone.ts";
import { prepareSwitches, setSwitches } from "./switches.ts";

export const test = base.extend<
  { app: Phone; film: Film; notes: Notes; people: People; switches: void },
  { phone: Phone; pinOf: PinOf }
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

  /** Only a run with a step that needs a PIN looks them up. */
  // oxlint-disable-next-line eslint/no-empty-pattern -- Playwright reads the names from this pattern
  pinOf: [async ({}, use) => use(await lookUpPins()), { scope: "worker", timeout: 90_000 }],

  /** Who a case has borrowed. The time to wait for somebody does not count as time of the case. */
  people: [
    // oxlint-disable-next-line eslint/no-unused-vars -- naming `phone` here starts it first, because that takes longer than a loan may
    ({ $bddTestData, phone }, use, testInfo) => withPeople($bddTestData?.steps ?? [], testInfo, use),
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

  notes: [
    // oxlint-disable-next-line eslint/no-unused-vars -- naming `switches` here takes the last picture before they stop the app
    async ({ phone, switches }, use, testInfo) => {
      const notes = new Notes([]); // Nothing here has seen a login, because the app is activated before.
      await use(notes);
      // Before the picture, because that needs an answer of Maestro, and it may have stopped answering.
      if (testInfo.status !== testInfo.expectedStatus) {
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
  await phone.run({ extendedWaitUntil: { visible: "#1 .*", timeout } });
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
