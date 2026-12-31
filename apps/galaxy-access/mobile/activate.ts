import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import type { Browser } from "@playwright/test";

import { type Portal, type Profile, withPortal } from "../shared/portal.ts";
import { leftBehind } from "../shared/profiles.ts";
import { adb, reports } from "./emulator.ts";
import type { Phone } from "./phone.ts";

/** Says which device has to give its profile back. Not in the folder of one run, so the next run still finds it. */
export const deviceFile = join(reports, "../pos-device.txt");

/**
 * The profiles that this computer may use, see "Galaxy Portal" in overview.md.
 * With only one name, nobody else uses it at the same time, so the run takes it from whoever had it before.
 */
const names = (
  process.env["POS_PROFILES"] ?? "POS-11,POS-12,POS-13,POS-14,POS-15,POS-16,POS-17,POS-18,POS-19"
).split(",");

/** Activates the app with a profile that nobody else uses. After that, the app needs no sign-in. */
export async function activate(phone: Phone, browser: Browser): Promise<void> {
  await withPortal(browser, async (portal) => {
    // After a failed test, Playwright starts again in a new process, and this device still has a profile.
    if (existsSync(deviceFile)) await portal.giveBack(readFileSync(deviceFile, "utf8"));

    for (let tries = 0; tries < 3; tries += 1) {
      // oxlint-disable no-await-in-loop -- each try needs the result of the one before
      const profile = await choose(portal);
      const code = await portal.free(profile);
      if (!code) continue; // Another run was faster.
      const refusal = await enter(phone, code);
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
    throw new Error("The app was not activated after three tries. The lines above say why.");
  });
}

async function choose(portal: Portal): Promise<Profile> {
  const profiles = (await portal.profiles()).filter(({ computerName }) => names.includes(computerName));
  const free = names.length === 1 ? profiles : profiles.filter(({ deviceId }) => !deviceId);
  // Not the first one, because runs that start in the same moment would then all want the same one.
  const any = free[Math.floor(Math.random() * free.length)];
  if (any) return any;

  const taken = [];
  for (const profile of profiles) {
    // oxlint-disable-next-line no-await-in-loop -- the portal shows one profile at a time
    taken.push({ profile, takenAt: await portal.activatedAt(profile) });
  }
  return leftBehind(taken);
}

/** The app has accepted us and refuses every other device, so the device in the portal is ours. */
async function remember(portal: Portal, { id, computerName }: Profile): Promise<void> {
  const device = (await portal.profiles()).find((profile) => profile.id === id)?.deviceId;
  if (!device) throw new Error(`The portal shows no device for ${computerName}, but the app is activated.`);
  mkdirSync(reports, { recursive: true });
  writeFileSync(deviceFile, device);
  console.log(`This run uses the POS profile ${computerName}.`);
}

/**
 * Types the code into the app. Returns what the app says when it refuses the code.
 * No picture and no message of Maestro may leave this function, because the code is readable on the screen.
 */
async function enter(phone: Phone, code: string): Promise<string | undefined> {
  if (process.env["GITHUB_ACTIONS"]) console.log(`::add-mask::${code}`);
  await phone.runFile("open-app.yaml", 240_000); // It tries twice, for 90 seconds each.
  const field = (await phone.screen()).find(({ kind }) => kind.endsWith("EditText"));
  if (!field) throw new Error("The activation screen has no field for the code.");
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
