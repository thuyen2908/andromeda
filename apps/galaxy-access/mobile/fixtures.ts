import { writeFileSync } from "node:fs";
import { setTimeout as wait } from "node:timers/promises";

import { createBdd, test as base } from "playwright-bdd";

import { lookUpPins, type PinOf } from "../shared/employees.ts";
import { Notes } from "../shared/notes.ts";
import { activate } from "./activate.ts";
import { around, boxes, drawBoxes } from "./cover.ts";
import { screenshot, useEmulator } from "./emulator.ts";
import { Film } from "./film.ts";
import { installApp } from "./install.ts";
import { Phone } from "./phone.ts";

export const test = base.extend<{ app: Phone; film: Film; notes: Notes }, { phone: Phone; pinOf: PinOf }>({
  /** Installs and activates the app once per worker. After that, the app needs no sign-in. */
  phone: [
    async ({ browser }, use) => {
      const { device, stop } = await useEmulator();
      try {
        await installApp(device);
        const phone = new Phone(device);
        try {
          await phone.connect();
          await activate(phone, browser);
          await waitForHome(phone);
          await use(phone);
        } finally {
          await phone.stop();
        }
      } finally {
        await stop();
      }
    },
    { scope: "worker", timeout: 10 * 60_000 },
  ],

  /** Only a run with a step that needs a PIN looks them up. */
  // oxlint-disable-next-line eslint/no-empty-pattern -- Playwright reads the names from this pattern
  pinOf: [async ({}, use) => use(await lookUpPins()), { scope: "worker", timeout: 90_000 }],

  /** Starts the app new for every test, so that no test sees the screen of another one, and films it. */
  film: async ({ phone }, use, testInfo) => {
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
    async ({ phone }, use, testInfo) => {
      const notes = new Notes([]); // Nothing here has seen a login, because the app is activated before.
      await use(notes);
      const picture = testInfo.outputPath("test-finished.png");
      await savePicture(phone, picture);
      await testInfo.attach("The screen at the end", { path: picture });
      if (testInfo.status === testInfo.expectedStatus) return;
      const file = testInfo.outputPath("what-happened.txt");
      notes.save(file, testInfo.titlePath.slice(1).join(", "), testInfo.error?.message ?? "");
      await testInfo.attach("What happened", { path: file });
    },
    { auto: true },
  ],
});

createBdd(test).BeforeStep(({ film, notes, $step }) => {
  film.step($step.title);
  notes.add("step", $step.title);
});

/** Like on the web, the technicians come last. */
export async function waitForHome(phone: Phone): Promise<void> {
  await phone.run({ extendedWaitUntil: { visible: "#1 .*", timeout: 90_000 } });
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
