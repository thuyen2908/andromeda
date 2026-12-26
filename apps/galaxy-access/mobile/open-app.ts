// Installs the default version of the app in an emulator, and opens it. `mise run android:open` runs this.
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { filesFolder, findBuild, readBuilds } from "@repo/app-files/builds";
import { execa } from "execa";

import { adb, reports, screenshot, useEmulator } from "./emulator.ts";

const app = "galaxy-access";
// The app refuses to sign in when the device has another time zone than the test store.
const timeZone = "America/Phoenix";

async function timed<T>(what: string, work: () => Promise<T>): Promise<T> {
  const start = Date.now();
  const result = await work();
  console.log(`${what}: ${Math.round((Date.now() - start) / 1000)} s`);
  return result;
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

async function openApp(device: string): Promise<void> {
  const flow = join(import.meta.dirname, "open-app.yaml");
  const { failed } = await execa("maestro", ["--device", device, "test", flow], {
    env: { MAESTRO_CLI_NO_ANALYTICS: "1" },
    reject: false,
    stdio: "inherit",
  });
  if (failed) throw new Error("The app did not open. The screenshot shows what was there instead.");
}

/** Shows what was there, also when the app did not open. Its own error must not hide the one before it. */
async function saveScreenshot(device: string): Promise<void> {
  try {
    mkdirSync(reports, { recursive: true });
    writeFileSync(join(reports, "open-app.png"), await screenshot(device));
    console.log(`Screenshot: ${join(reports, "open-app.png")}`);
  } catch (error) {
    fail("Could not save the screenshot", error);
  }
}

function fail(what: string, error: unknown): void {
  console.error(`${what}: ${error instanceof Error ? error.message : String(error)}`);
  process.exitCode = 1;
}

async function run(): Promise<void> {
  const known = readBuilds(app);
  const file = findBuild(known, known.default).android?.file;
  if (!file) throw new Error(`Version ${known.default} has no file for Android in builds.json.`);

  const { device, stop } = await timed("Emulator is ready", useEmulator);
  try {
    await setTimeZone(device);
    await hideSystemMessages(device);
    await timed(`Installed ${file}`, () => adb("-s", device, "install", "-r", join(filesFolder(app), file)));
    await timed("The app is open", () => openApp(device));
  } finally {
    await saveScreenshot(device);
    await stop();
  }
}

try {
  await run();
} catch (error) {
  fail("Could not open the app", error);
}
