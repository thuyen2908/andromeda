import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { setTimeout as wait } from "node:timers/promises";

import type { Browser } from "@playwright/test";

import { sharedList } from "../shared/people.ts";
import { type Portal, withPortal } from "../shared/portal.ts";
import { adb, reports } from "./emulator.ts";
import type { Element, Phone } from "./phone.ts";

const posProfile = "POS profile";
/** A store has at most 20, and number 20 is its default one. See "Activation codes and POS profiles" in overview.md. */
const names = Array.from({ length: 19 }, (_, index) => `POS-${index + 1}`);

/**
 * Minutes after the activation. `globalTimeout` in playwright.config.ts stops every run earlier.
 * So a device that has a profile for longer was left behind by a run that could not clean up.
 */
const longestRun = 45;

/** Minutes. The time of the run counts too, see `globalTimeout` in playwright.config.ts. */
const longestWait = 15;

/** What this computer has to give back. Not in the folder of one run, so the next run still finds it. */
const file = join(reports, "../pos-profile.json");
interface Mine {
  holder: string;
  /** Missing until the app is activated. */
  device?: string;
}
function remember(mine: Mine): void {
  mkdirSync(reports, { recursive: true });
  writeFileSync(file, JSON.stringify(mine));
}

export const hasProfile = (): boolean => existsSync(file);

export async function giveBackProfile(portal: Portal): Promise<void> {
  const { holder, device }: Mine = JSON.parse(readFileSync(file, "utf8"));
  // The portal first, because the next run looks there as soon as the list says that the profile is free.
  if (device) await portal.giveBack(device);
  await returnLoan(holder, true);
}

/** Forgets it here too, so that nobody gives it back a second time as clean. */
async function returnLoan(holder: string, clean: boolean): Promise<void> {
  await sharedList().giveBack(holder, clean);
  rmSync(file, { force: true });
}

/** Activates the app with a profile that nobody else uses. After that, the app needs no sign-in. */
export async function activate(phone: Phone, browser: Browser): Promise<void> {
  await withPortal(browser, async (portal) => {
    // After a failed test, Playwright starts again in a new process, and this device still has a profile.
    if (hasProfile()) await giveBackProfile(portal);

    const there = new Set((await portal.profiles()).map(({ computerName }) => computerName));
    const missing = names.filter((name) => !there.has(name));
    if (missing.length > 0)
      throw new Error(
        `The test store has no POS profile ${missing.join(", ")}. Look in the portal under POS Profile.`,
      );
    const list = sharedList();
    await list.refresh({ [posProfile]: names });

    const end = Date.now() + longestWait * 60_000;
    while (Date.now() < end) {
      // oxlint-disable no-await-in-loop -- each try needs the result of the one before
      // A little longer than a run, so that the device in the portal is old enough when the loan is over.
      const { holder, loans } = await list.borrow([posProfile], {
        minutes: longestRun + 5,
        longestWait: Math.ceil((end - Date.now()) / 60_000),
      });
      remember({ holder }); // At once, so that it goes back also when the portal does not answer.
      const profile = (await portal.profiles()).find(({ computerName }) => computerName === loans[0]?.name);
      if (!profile) throw new Error(`The portal does not show ${loans[0]?.name} any more.`);
      if (profile.deviceId && minutesSince(await portal.activatedAt(profile)) < longestRun) {
        console.log(`Somebody uses ${profile.computerName} without the shared list. Taking another one.`);
        await returnLoan(holder, false); // Not clean, so the list lends it last.
        await wait(15_000);
        continue;
      }
      const code = await portal.free(profile);
      if (!code) {
        await returnLoan(holder, false); // The same, but only a moment ago.
        continue;
      }
      const refusal = await enter(phone, await openApp(phone), code);
      if (!refusal) {
        // The app has accepted us and refuses every other device, so the device in the portal is ours.
        const device = (await portal.profiles()).find(({ id }) => id === profile.id)?.deviceId;
        if (!device)
          throw new Error(
            `The portal shows no device for ${profile.computerName}, but the app is activated.`,
          );
        remember({ holder, device });
        console.log(`This run uses the POS profile ${profile.computerName}.`);
        return;
      }
      console.log(`The app refused ${profile.computerName}: ${refusal}`);
      // A device can have only one profile, and it still has the one of a run that was stopped.
      const device = /This device (\S+) has already been registered/.exec(refusal)?.[1];
      if (device) await portal.giveBack(device);
      await returnLoan(holder, true);
      // oxlint-enable no-await-in-loop
    }
    throw new Error("The app was not activated within 15 minutes. The lines above say why.");
  });
}

const minutesSince = (time: Date) => (Date.now() - time.getTime()) / 60_000;

/** Opens the app on its activation screen, and returns the field for the code. */
async function openApp(phone: Phone): Promise<Element> {
  await phone.runFile("open-app.yaml", 240_000); // It tries twice, for 90 seconds each.
  const field = (await phone.screen()).find(({ kind }) => kind.endsWith("EditText"));
  if (!field) throw new Error("The activation screen has no field for the code.");
  return field;
}

/**
 * Types the code into the app. Returns what the app says when it refuses the code.
 * No picture and no message of Maestro may leave this function, because the code is readable on the screen.
 */
async function enter(phone: Phone, field: Element, code: string): Promise<string | undefined> {
  if (process.env["GITHUB_ACTIONS"]) console.log(`::add-mask::${code}`);
  await phone.tap((field.left + field.right) / 2, (field.top + field.bottom) / 2);
  await adb("-s", phone.device, "shell", "input", "text", code).catch(() => {
    throw new Error("Could not type the activation code."); // The error of adb would show the code.
  });
  const texts = async () => {
    const all = (await phone.screen()).map(({ text }) => text).filter(Boolean);
    // A digit can get lost while typing, and the rest would still be readable. The ID of a device stays, because we need it.
    const almost = /(?<!device )\b\d{6,9}\b/gi;
    return all.map((text) => text.replaceAll(code, "<code>").replaceAll(almost, "<code>"));
  };
  const refused = "already|does not correspond";
  try {
    await phone.run({ tapOn: "ACTIVATE" });
    await phone.run({
      extendedWaitUntil: { visible: `Start GalaxyPOS|.*(${refused}).*`, timeout: 120_000 },
    });
  } catch {
    throw new Error(`The app was not activated. It says: ${(await texts()).join(" | ")}`);
  }
  const refusal = (await texts()).find((text) => new RegExp(refused).test(text));
  if (!refusal) await phone.run({ tapOn: "Start GalaxyPOS" });
  return refusal;
}
