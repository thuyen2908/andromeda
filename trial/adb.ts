/* oxlint-disable */
// Trial for AND-42, not for main: `adb` to the phone in the browser tab.
// The phone calls out to the bridge, because nothing can call into it. `adb connect 127.0.0.1:15555` then reaches adbd.
import { readFileSync } from "node:fs";
import { createServer, type Socket } from "node:net";
import { homedir } from "node:os";

import { chromium } from "../apps/galaxy-access/node_modules/@playwright/test/index.mjs";

const t0 = Date.now();
const say = (text: string) => console.log(`${((Date.now() - t0) / 1000).toFixed(0).padStart(4)} s  ${text}`);
const waiting: Socket[] = [];
createServer((phone) => {
  phone.setNoDelay(true);
  phone.on("error", () => {});
  phone.on("close", () => {
    const i = waiting.indexOf(phone);
    if (i >= 0) waiting.splice(i, 1);
  });
  waiting.push(phone);
  say(`the phone called, ${waiting.length} line(s) free`);
}).listen(7555, "127.0.0.1");
createServer((client) => {
  const phone = waiting.shift();
  if (!phone) return client.destroy();
  say("adb is connected to the phone");
  client.setNoDelay(true);
  client.on("error", () => phone.destroy());
  client.on("close", () => phone.destroy());
  phone.on("close", () => client.destroy());
  client.pipe(phone);
  phone.pipe(client);
}).listen(15555, "127.0.0.1");

// A profile on disk, because a private window gives the phone too little space, and its disk then turns read-only.
const context = await chromium.launchPersistentContext(".scratch/profile", {
  viewport: { width: 1600, height: 1000 },
  args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"],
});
const page = context.pages()[0] ?? (await context.newPage());
await page.goto("http://127.0.0.1:8497/");
await page
  .getByRole("button", { name: /^start/i })
  .first()
  .click();
await page.getByText(/^Running$/).waitFor({ timeout: 180_000 });
say("Android runs");
await page.getByRole("button", { name: /terminal/i }).click();
await page.waitForTimeout(3000);
const sh = async (command: string) => {
  await page.keyboard.insertText(command);
  await page.keyboard.press("Enter");
  await page.waitForTimeout(1500);
};
const key = readFileSync(`${homedir()}/.android/adbkey.pub`, "utf8").trim().split(" ")[0]!;
await sh("mkdir -p /data/misc/adb; : > /data/misc/adb/adb_keys");
await sh(
  `echo '${key} trial' > /data/misc/adb/adb_keys; chown system:shell /data/misc/adb/adb_keys; chmod 640 /data/misc/adb/adb_keys; wc -c /data/misc/adb/adb_keys`,
);
await sh(
  "clear; settings put global development_settings_enabled 1; settings put global adb_enabled 1; setprop service.adb.tcp.port 5555; stop adbd; start adbd; sleep 1; getprop init.svc.adbd; netstat -lnt | grep 5555",
);
await page.screenshot({ path: ".scratch/adb-1.png" });
for (const n of [1, 2])
  await sh(
    `mkfifo /data/local/tmp/f${n}; (while true; do nc 127.0.0.1 5555 < /data/local/tmp/f${n} | nc 192.0.2.1 7555 > /data/local/tmp/f${n}; sleep 1; done) > /dev/null 2>&1 &`,
  );
await page.waitForTimeout(3000);
await page.screenshot({ path: ".scratch/adb-2.png" });
say(
  `space for the phone: ${await page.evaluate(async () => {
    const e = await navigator.storage.estimate();
    return `${Math.round(e.usage! / 1e6)} MB used of ${Math.round(e.quota! / 1e6)} MB`;
  })}`,
);
say("ready");
setInterval(() => {}, 1000);
