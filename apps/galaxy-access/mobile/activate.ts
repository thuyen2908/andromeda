import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { setTimeout as wait } from "node:timers/promises";

import type { Browser } from "@playwright/test";

import { type Portal, type Profile, withPortal } from "../shared/portal.ts";
import { inOrder, leftBehind } from "../shared/profiles.ts";
import { adb, reports } from "./emulator.ts";
import type { Element, Phone } from "./phone.ts";

/** Says which device has to give its profile back. Not in the folder of one run, so the next run still finds it. */
export const deviceFile = join(reports, "../pos-device.txt");

/** The time of the run counts too, see `globalTimeout` in playwright.config.ts. */
const longestWait = 15 * 60_000;

/** Activates the app with a profile that nobody else uses. After that, the app needs no sign-in. */
export async function activate(phone: Phone, browser: Browser): Promise<void> {
  await withPortal(browser, async (portal) => {
    // After a failed test, Playwright starts again in a new process, and this device still has a profile.
    if (existsSync(deviceFile)) await portal.giveBack(readFileSync(deviceFile, "utf8"));

    const end = Date.now() + longestWait;
    while (Date.now() < end) {
      // oxlint-disable no-await-in-loop -- each try needs the result of the one before
      // The app first, because another phone can take the profile between our choice and the activation. So that has to be short.
      const field = await openApp(phone);
      const profile = await choose(portal, end);
      const code = await portal.free(profile);
      if (!code) continue; // Another run was faster.
      const refusal = await enter(phone, field, code);
      if (!refusal) {
        await remember(portal, profile);
        return;
      }
      console.log(`The app refused ${profile.computerName}: ${refusal}`);
      // A device can have only one profile, and it still has the one of a run that was stopped.
      const device = /This device (\S+) has already been registered/.exec(refusal)?.[1];
      if (device) await portal.giveBack(device);
      // oxlint-enable no-await-in-loop
    }
    throw new Error("The app was not activated within 15 minutes. The lines above say why.");
  });
}

/** Takes a free profile. When there is none, it waits until another run gives one back. */
async function choose(portal: Portal, end: number): Promise<Profile> {
  const first = process.env["FIRST_PROFILE"];
  const names = inOrder(first ? Number(first) : undefined);
  while (Date.now() < end) {
    // oxlint-disable no-await-in-loop -- looks again and again, and the portal shows one profile at a time
    const all = await portal.profiles();
    const profiles = names.flatMap((name) => all.find(({ computerName }) => computerName === name) ?? []);
    if (profiles.length === 0)
      throw new Error("The test store has none of the POS profiles POS-1 to POS-19.");
    const free = profiles.find(({ deviceId }) => !deviceId);
    if (free) return free;

    const taken = [];
    for (const profile of profiles) taken.push({ profile, takenAt: await portal.activatedAt(profile) });
    const old = leftBehind(taken);
    if (old) return old;
    console.log(`Other runs use all ${profiles.length} POS profiles. Waiting for a free one.`);
    // Not all at the same time, or everyone who waits wants the same profile.
    await wait(15_000 + Math.random() * 30_000);
    // oxlint-enable no-await-in-loop
  }
  throw new Error("No POS profile was free for 15 minutes. Start this run again later.");
}

/** The app has accepted us and refuses every other device, so the device in the portal is ours. */
async function remember(portal: Portal, { id, computerName }: Profile): Promise<void> {
  const device = (await portal.profiles()).find((profile) => profile.id === id)?.deviceId;
  if (!device) throw new Error(`The portal shows no device for ${computerName}, but the app is activated.`);
  mkdirSync(reports, { recursive: true });
  writeFileSync(deviceFile, device);
  console.log(`This run uses the POS profile ${computerName}.`);
}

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
    return all.map((text) => text.replaceAll(code, "<code>"));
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
