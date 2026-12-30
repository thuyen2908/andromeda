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
  channel: "chromium",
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
  for (let i = 0; i < 6; i++) {
    await page.waitForTimeout(10_000);
    await shot("after-start");
  }
  await buttons();
  if (apk) {
    const input = page.locator("input[type=file]");
    say(
      `file fields: ${await input.count()}, take: ${await input.evaluateAll((all: any[]) => all.map((x) => x.accept).join(" ; "))}`,
    );
    const [i] = await input.evaluateAll((all: any[]) =>
      all.map((x, at) => (/apk/.test(x.accept) ? at : -1)).filter((x) => x >= 0),
    );
    if (i !== undefined) {
      await input.nth(i).setInputFiles(apk);
      say("gave it the app file");
    }
    for (let k = 0; k < 12; k++) {
      await page.waitForTimeout(10_000);
      await shot("install");
    }
    say(`text: ${(await page.locator("body").innerText()).replace(/\s+/g, " ").slice(0, 900)}`);
  }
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
