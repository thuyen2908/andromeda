/* oxlint-disable */
// Trial for AND-42, not for main: can a browser without a window and without a graphics card run our app in wasmdroid?
// Usage: node trial/drive.ts <folder for pictures> <apk>
import { mkdirSync } from "node:fs";
import { cpus, loadavg, totalmem } from "node:os";

import { chromium } from "../apps/galaxy-access/node_modules/@playwright/test/index.mjs";

const [out = "out", apk] = process.argv.slice(2);
mkdirSync(out, { recursive: true });
const t0 = Date.now();
const say = (text: string) => console.log(`${((Date.now() - t0) / 1000).toFixed(0).padStart(4)} s  ${text}`);
say(`${process.platform} ${process.arch}, ${cpus().length} processors, ${Math.round(totalmem() / 1e9)} GB`);
const browser = await chromium.launch({
  args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"],
});
const page = await browser.newPage({ viewport: { width: 1600, height: 1000 } });
page.setDefaultTimeout(60_000);
page.on("console", (m: any) => {
  if (m.type() === "error") say(`page error: ${m.text().slice(0, 200)}`);
});
page.on("pageerror", (e: any) => say(`page broke: ${String(e).slice(0, 200)}`));
page.on("crash", () => say("the tab crashed"));
let n = 0;
const shot = async (name: string) => {
  await page
    .screenshot({ path: `${out}/${String(++n).padStart(2, "0")}-${name}.png`, timeout: 60_000 })
    .catch((e: any) => say(`no picture: ${String(e).split("\n")[0]}`));
};
const buttons = async () =>
  say(
    `buttons: ${(await page.getByRole("button").allInnerTexts())
      .map((t: string) => t.trim().replace(/\s+/g, " "))
      .filter(Boolean)
      .join(" | ")
      .slice(0, 500)}`,
  );
try {
  await page.goto("http://127.0.0.1:8497/");
  say(
    `WebGL: ${await page.evaluate(() => {
      const g = document.createElement("canvas").getContext("webgl2");
      const e = g?.getExtension("WEBGL_debug_renderer_info");
      return g ? g.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : g.RENDERER) : "none";
    })}, JSPI: ${await page.evaluate(() => "Suspending" in WebAssembly)}, isolated: ${await page.evaluate(() => crossOriginIsolated)}`,
  );
  await page.waitForTimeout(3000);
  await shot("page");
  await buttons();
  const start = page.getByRole("button", { name: /^start/i }).first();
  await start.waitFor({ timeout: 120_000 });
  const until = Date.now() + 240_000;
  while (!(await start.isEnabled()) && Date.now() < until) await page.waitForTimeout(1000);
  say("press Start");
  await start.click();
  const install = page.getByRole("button", { name: /install apk/i });
  await install.waitFor({ timeout: 180_000 });
  await page.getByText(/^Running$/).waitFor({ timeout: 180_000 });
  say("Android runs");
  await shot("running");
  const input = page.locator("input[type=file]");
  const [at] = await input.evaluateAll((all: any[]) =>
    all.map((x, i) => (/apk/.test(x.accept) ? i : -1)).filter((i) => i >= 0),
  );
  await input.nth(at ?? 0).setInputFiles(apk!);
  await page
    .getByRole("button", { name: /installing/i })
    .first()
    .waitFor({ timeout: 60_000 });
  await install.waitFor({ timeout: 400_000 });
  say("our app is installed");
  await page.getByRole("button", { name: /terminal/i }).click();
  await page.waitForTimeout(5000);
  const sh = async (command: string, wait: number) => {
    await page.keyboard.type(command, { delay: 5 });
    await page.keyboard.press("Enter");
    await page.waitForTimeout(wait);
  };
  await sh(
    "settings put system accelerometer_rotation 0; settings put system user_rotation 1; wm size; am start -W -n app.xsofts.pos.staging/app.xsofts.pos.MainActivity",
    15_000,
  );
  await shot("turned");
  await sh(
    "clear; screencap -p /sdcard/Download/screen.png; ls -la /sdcard/Download; dumpsys display | grep -o 'mCurrentOrientation=[0-9]' | head -1",
    6_000,
  );
  await shot("picture-taken");
  say(
    `load ${loadavg()
      .map((x) => x.toFixed(1))
      .join(" ")}`,
  );
} catch (e) {
  say(`stopped: ${String(e).split("\n")[0]}`);
  await shot("stopped");
  process.exitCode = 1;
} finally {
  await browser.close();
}
