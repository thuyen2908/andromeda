import { copyFile, mkdtempDisposable } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { filesFolder, findBuild, readBuilds, sha256 } from "@repo/app-files/builds";

import { timeZone } from "../shared/store.ts";
import { adb } from "./emulator.ts";

const app = "galaxy-access";

/** Gives the emulator the time zone of the test store, and installs the default version of the app. */
export async function installApp(device: string): Promise<void> {
  const known = readBuilds(app);
  const build = findBuild(known, known.default).android;
  if (!build) throw new Error(`Version ${known.default} has no file for Android in builds.json.`);

  await setTimeZone(device);
  await hideSystemMessages(device);
  await stopAnimations(device);
  // A tap on a dark screen is lost, and a phone can wait up to 15 minutes for a free POS profile.
  await adb("-s", device, "shell", "svc", "power", "stayon", "true");
  // Not in `reports`, because the search for secrets reads that folder, and the app holds addresses of staging.
  await using folder = await mkdtempDisposable(join(tmpdir(), "andromeda-"));
  const copy = join(folder.path, build.file);
  await copyChecked(join(filesFolder(app), build.file), copy, build.sha256);
  await adb("-s", device, "install", "-r", copy);
}

/** Checks the copy and not the file, because all worktrees share the file, and one of them can change it after the check. */
export async function copyChecked(file: string, copy: string, checksum: string): Promise<void> {
  await copyFile(file, copy);
  if ((await sha256(copy)) === checksum) return;
  throw new Error(
    `${file} is not the file in builds.json. Run \`mise run app:download --app ${app}\`, then try again.`,
  );
}

async function setTimeZone(device: string): Promise<void> {
  await adb("-s", device, "shell", "settings", "put", "global", "auto_time_zone", "0");
  await adb("-s", device, "shell", "cmd", "alarm", "set-timezone", timeZone);
  const now = await adb("-s", device, "shell", "getprop", "persist.sys.timezone");
  if (now !== timeZone)
    throw new Error(`The emulator has the time zone ${now}, but the test store has ${timeZone}.`);
}

/** On a slow machine, messages of Android itself cover the app. */
async function hideSystemMessages(device: string): Promise<void> {
  const put = (...setting: string[]) => adb("-s", device, "shell", "settings", "put", ...setting);
  await put("global", "hide_error_dialogs", "1"); // "Pixel Launcher isn't responding"
  await put("secure", "immersive_mode_confirmations", "confirmed"); // "Viewing full screen"
}

/** As the phone on GitHub does, so that a case behaves the same on every computer. */
async function stopAnimations(device: string): Promise<void> {
  for (const scale of ["window_animation_scale", "transition_animation_scale", "animator_duration_scale"]) {
    // oxlint-disable-next-line no-await-in-loop -- there are only three
    await adb("-s", device, "shell", "settings", "put", "global", scale, "0");
  }
}
