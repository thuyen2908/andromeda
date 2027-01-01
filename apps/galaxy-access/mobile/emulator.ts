import { randomUUID } from "node:crypto";
import { existsSync, mkdirSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join, resolve } from "node:path";
import { setTimeout as wait } from "node:timers/promises";

import { execa } from "execa";

const defaultFolders: Partial<Record<NodeJS.Platform, string>> = {
  darwin: join(homedir(), "Library", "Android", "sdk"),
  win32: join(process.env["LOCALAPPDATA"] ?? homedir(), "Android", "Sdk"),
};
const sdk =
  process.env["ANDROID_HOME"] ?? defaultFolders[process.platform] ?? join(homedir(), "Android", "Sdk");

export const reports = resolve(import.meta.dirname, "../../../reports/android");

const adbOfSdk = join(sdk, "platform-tools", process.platform === "win32" ? "adb.exe" : "adb");
/** A computer without Android Studio, such as the one of Claude's cloud, can have it from its own packages. */
export const adbProgram = existsSync(adbOfSdk) ? adbOfSdk : "adb";

/**
 * On Windows, the emulator and Maestro only start the real program, so stopping them must also stop that one.
 * Not on other systems, because there Ctrl+C would no longer reach it.
 */
export const killDescendants = process.platform === "win32";

export async function adb(...args: string[]): Promise<string> {
  // An emulator that hangs must not keep us waiting forever. Installing the app can take a minute on a busy computer.
  const { stdout } = await execa(adbProgram, args, { timeout: 300_000 });
  return stdout.trim();
}

/** In the browser phone, `adb` is never admin. So its root terminal answers commands on this port inside the phone. */
export const adminPort = 5556;

export async function screenshot(device: string): Promise<Uint8Array> {
  const args = ["-s", device, "exec-out", "screencap", "-p"];
  const { stdout } = await execa(adbProgram, args, { encoding: "buffer", timeout: 30_000 });
  return stdout;
}

/** Every emulator that is ready. Never a real phone, because tests install an app and change settings. */
export function emulators(devices: string): string[] {
  return [...devices.matchAll(/^(emulator-\d+)\s+device$/gm)].flatMap(([, device]) => device ?? []);
}

/** Finds the emulator that we started. The others belong to somebody else, so we only ask them for their ID. */
export async function findOurs(
  devices: string,
  id: string,
  idOf: (device: string) => Promise<string>,
): Promise<string | undefined> {
  // One that does not answer is no error, because it can be the one of somebody else. We ask again a second later.
  const ids = await Promise.all(
    emulators(devices).map(async (device) => ({ device, id: await idOf(device).catch(() => "") })),
  );
  return ids.find((emulator) => emulator.id === id)?.device;
}

/** One that hangs must not keep us waiting, because it can be the one of somebody else. */
async function askId(device: string): Promise<string> {
  const { stdout } = await execa(adbProgram, ["-s", device, "emu", "avd", "id"], { timeout: 5000 });
  return readId(stdout);
}

/** The next line is "OK". On Windows, a line ends with two `\r`. */
export function readId(answer: string): string {
  return answer.split("\n")[0]?.trim() ?? "";
}

/** Starts the first emulator of this computer. Never uses one that is already running. */
export async function useEmulator(): Promise<{ device: string; stop: () => Promise<void> }> {
  // Claude's cloud cannot run an emulator. `ANDROID_PHONE=browser` is for trying the same on another computer.
  if (process.env["CLAUDE_CODE_REMOTE"] === "true" || process.env["ANDROID_PHONE"] === "browser") {
    console.log("Starting Android in a browser tab, because this computer cannot run an emulator.");
    const { startBrowserPhone } = await import("./browser-phone/phone.ts");
    return startBrowserPhone();
  }
  const [running] = emulators(await adb("devices").catch(explainMissingSdk));
  // There, the workflow has started one for this run, and nobody else uses that computer.
  if (running && process.env["GITHUB_ACTIONS"]) {
    console.log(`Using ${running}, which the workflow has started.`);
    await waitForBoot(running);
    return { device: running, stop: async () => {} };
  }

  const program = join(sdk, "emulator", "emulator");
  const { stdout } = await execa(program, ["-list-avds"]).catch(explainMissingSdk);
  // The emulator can print notes before the names, and a name has no spaces.
  const name = stdout.split(/\r?\n/).find((line) => /^[\w.-]+$/.test(line));
  if (!name) {
    throw new Error(
      "This computer has no Android emulator. Create a phone in Android Studio, Device Manager.",
    );
  }

  // To watch a run. Otherwise no window takes the screen while you work.
  const shown = process.env["ANDROID_WINDOW"] === "1";
  console.log(`Starting the emulator ${name}. It has ${shown ? "a" : "no"} window.`);
  // Not a port of our own: when it is taken, the emulator moves to another one and does not say so.
  const id = randomUUID();
  const options = ["-id", id, "-no-audio", "-no-boot-anim", "-no-snapshot-save"];
  if (!shown) options.push("-no-window");
  // Without a window, the emulator draws with the processor. On a small Mac, Android then stops responding.
  if (process.platform === "darwin") options.push("-gpu", "host");
  mkdirSync(reports, { recursive: true });
  const log = { file: join(reports, "emulator.log") };
  const emulator = execa(program, ["-avd", name, ...options], {
    killDescendants,
    reject: false,
    stdio: ["ignore", log, log],
  });
  let stopped = false;
  void emulator.then(() => (stopped = true));
  const failWhenStopped = () => {
    if (!stopped) return;
    const lastLines = readFileSync(log.file, "utf8").trim().split(/\r?\n/).slice(-5).join("\n");
    throw new Error(
      `The emulator ${name} stopped while it was starting. If it is already open, close it, or wait for the other run. When you see no window, docs/decisions/where-tests-run.md says how. If it is not open, start it in Android Studio, Device Manager, to repair it. Its last lines, all are in ${log.file}:\n${lastLines}`,
    );
  };
  const stop = async () => {
    emulator.kill();
    await emulator;
  };
  try {
    const device = await waitFor(
      "The emulator did not start, or did not answer `adb emu avd id`,",
      async () => {
        failWhenStopped();
        return findOurs(await adb("devices"), id, askId);
      },
    );
    await waitForBoot(device, failWhenStopped);
    return { device, stop };
  } catch (error) {
    await stop();
    throw error;
  }
}

async function waitForBoot(device: string, failWhenStopped = () => {}): Promise<void> {
  await waitFor("Android did not finish starting", async () => {
    failWhenStopped();
    const done = await adb("-s", device, "shell", "getprop", "sys.boot_completed").catch(() => "");
    return done === "1" || undefined;
  });
}

async function waitFor<T>(problem: string, look: () => Promise<T | undefined>): Promise<T> {
  const seconds = 240;
  const end = Date.now() + seconds * 1000;
  while (Date.now() < end) {
    // oxlint-disable-next-line no-await-in-loop -- looks again and again until it is there
    const found = await look();
    if (found) return found;
    // oxlint-disable-next-line no-await-in-loop
    await wait(1000);
  }
  throw new Error(`${problem} within ${seconds} seconds.`);
}

function explainMissingSdk(error: unknown): never {
  throw new Error(`Cannot use the Android tools in ${sdk}. Install Android Studio, or set ANDROID_HOME.`, {
    cause: error,
  });
}
