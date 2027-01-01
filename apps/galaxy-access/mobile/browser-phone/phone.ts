// A phone for a computer that cannot run the emulator, such as the one of Claude's cloud. Why and how: docs/setup/cloud.md
import { once } from "node:events";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { createServer, type Socket } from "node:net";
import { homedir, tmpdir } from "node:os";
import { join } from "node:path";

import { chromium, expect, type Page } from "@playwright/test";
import { execa } from "execa";

import { adb, adminPort } from "../emulator.ts";
import { phoneFiles } from "./files.ts";
import { bridge, pageAddress, serve } from "./server.ts";

const adbPort = 15_555;

export async function startBrowserPhone(): Promise<{ device: string; stop: () => Promise<void> }> {
  const device = `127.0.0.1:${adbPort}`;
  await installAdb();
  // Closes what is open, the newest first. Also when a later part does not start, because an open server keeps Node running.
  const open = new AsyncDisposableStack();
  const stop = () => open.disposeAsync();
  try {
    const pages = await serve(await phoneFiles());
    open.defer(() => {
      pages.close();
      pages.closeAllConnections();
    });
    const lines = await openBridge();
    open.defer(lines.close);
    // On disk, because a private window gives the phone too little space, and its own disk then turns read-only.
    const profile = mkdtempSync(join(tmpdir(), "andromeda-phone-"));
    open.defer(() => rmSync(profile, { recursive: true, force: true }));
    const browser = await chromium.launchPersistentContext(profile, {
      // Draws with the processor, because the computer has no graphics card.
      args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"],
      viewport: { width: 1600, height: 1000 },
    });
    open.defer(() => browser.close());
    const page = await browser.newPage();
    await page.goto(pageAddress);
    await page.getByRole("button", { name: "Start", exact: true }).click();
    await letAdbIn(page);
    await lines.called();
    await adb("connect", device);
    open.defer(async () => {
      await adb("disconnect", device).catch(() => {});
    });
    await adb("-s", device, "wait-for-device");
    // Our app needs a wide screen. The page still draws the phone upright, but pictures through `adb` are right.
    await adb(
      "-s",
      device,
      "shell",
      "settings put system accelerometer_rotation 0; settings put system user_rotation 1",
    );
    return { device, stop };
  } catch (error) {
    await stop();
    throw error;
  }
}

/** The computer of Claude's cloud is new for each session, and has no Android tools. There we are root, and may install. */
async function installAdb(): Promise<void> {
  const isThere = await adb("version").then(
    () => true,
    () => false,
  );
  if (isThere || process.env["CLAUDE_CODE_REMOTE"] !== "true") return;
  console.log("Installing adb.");
  const install = ["install", "-y", "adb"];
  await execa("apt-get", install).catch(async () => {
    // It does not know the package before it has the newest list.
    await execa("apt-get", ["update"]);
    await execa("apt-get", install);
  });
}

/** Its terminal is a root shell. It starts Android's own part of `adb`, and connects that to our bridge. */
async function letAdbIn(page: Page): Promise<void> {
  await page.getByText("Running", { exact: true }).waitFor({ timeout: 180_000 });
  await page.getByRole("button", { name: "Terminal" }).click();
  await expect.poll(() => page.getByText("root@wasmdroid").count()).toBeGreaterThan(0);
  // Makes the key of this computer, when it has none yet.
  await adb("start-server");
  const [kind] = readFileSync(join(homedir(), ".android", "adbkey.pub"), "utf8").split(" ");
  const commands = [
    // Android asks Google whether it is online, and lets no program out before the answer. Claude's cloud blocks Google.
    "settings put global captive_portal_mode 0; ip link set eth0 down; sleep 1; ip link set eth0 up",
    "until ip rule | grep -q '0x0/0xffff .*lookup eth0'; do sleep 1; done",
    `mkdir -p /data/misc/adb; echo '${kind} andromeda' > /data/misc/adb/adb_keys`,
    "chown system:shell /data/misc/adb/adb_keys; chmod 640 /data/misc/adb/adb_keys",
    "settings put global adb_enabled 1; setprop service.adb.tcp.port 5555; stop adbd; start adbd",
    // For the switches of the store, see mobile/switches.ts. Only programs inside the phone reach it.
    `(nc -s 127.0.0.1 -p ${adminPort} -L sh) > /dev/null 2>&1 &`,
    // Nothing can call into the phone, so it calls us. `nc` ends with the connection, and then calls again.
    "mkfifo /data/local/tmp/line; until netstat -lnt | grep -q :5555; do sleep 1; done",
    `(while true; do nc 127.0.0.1 5555 < /data/local/tmp/line | nc ${bridge.host} ${bridge.port} > /data/local/tmp/line; sleep 1; done) > /dev/null 2>&1 &`,
  ];
  for (const command of commands) {
    // oxlint-disable no-await-in-loop -- one after the other, as a person types them
    await page.keyboard.insertText(command);
    await page.keyboard.press("Enter");
    // oxlint-enable no-await-in-loop
  }
}

/** Joins the phone, which calls `bridge`, and `adb`, which calls `adbPort`. */
async function openBridge(): Promise<{ called: () => Promise<void>; close: () => void }> {
  const waiting: Socket[] = [];
  const forPhone = createServer((phone) => {
    phone.on("error", () => phone.destroy());
    waiting.push(phone);
  });
  const forAdb = createServer((client) => {
    const phone = waiting.findLast((one) => !one.destroyed);
    if (!phone) {
      client.destroy();
      return;
    }
    waiting.length = 0;
    client.on("error", () => phone.destroy());
    client.on("close", () => phone.destroy());
    phone.on("close", () => client.destroy());
    client.pipe(phone).pipe(client);
  });
  const close = () => {
    forPhone.close();
    forAdb.close();
  };
  forPhone.listen(bridge.port, "127.0.0.1");
  forAdb.listen(adbPort, "127.0.0.1");
  try {
    await Promise.all([once(forPhone, "listening"), once(forAdb, "listening")]);
  } catch (error) {
    close();
    throw error;
  }
  return {
    called: async () => {
      if (waiting.length > 0) return;
      await once(forPhone, "connection", { signal: AbortSignal.timeout(60_000) }).catch(() => {
        throw new Error("The phone in the browser tab started, but did not call `adb` within a minute.");
      });
    },
    close,
  };
}
