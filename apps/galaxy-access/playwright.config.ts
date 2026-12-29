import { join } from "node:path";

import { defineConfig, devices, type PlaywrightTestConfig } from "@playwright/test";
import { defineBddConfig } from "playwright-bdd";

import { models } from "./ai/models.ts";

/**
 * One run is for one tag, such as `@web`, or `@web-ai` where AI does the steps. `run-tests.ts` says which one.
 * Tools such as knip read this file without it.
 */
const platform = process.env["PLATFORM"] ?? "web";
const ai = platform.endsWith("-ai");
const folder = platform.startsWith("android") ? "mobile" : "web";
/** For the runner, `@web-ai` and `@web-ai:helium` are two different tags, so it needs all of them. */
const withModels = ["", ...Object.keys(models).map((key) => `:${key}`)]
  .map((model) => `@${platform}${model}`)
  .join(" or ");
const reports = join("../../reports", platform);

const web: PlaywrightTestConfig["use"] = {
  ...devices["Desktop Chrome"],
  viewport: { width: 1920, height: 1080 },
  screenshot: "on",
  // Also when a test passes, so that a person can see what it does. It starts after the sign-in and never shows the login.
  // It shows the step of the test case, and marks every click.
  video: {
    mode: "on",
    size: { width: 1280, height: 720 },
    // Not for AI: this text is on the page itself, so the AI would read the expected result there, and never fail.
    ...(ai
      ? {}
      : {
          show: {
            actions: { duration: 800, style: { title: "display: none" } },
            test: { level: "step", position: "bottom", fontSize: 18 },
          },
        }),
  },
  // It holds a login and the address of staging, so it never leaves your own computer.
  // A full run on GitHub makes one too, and `traces.ts` takes the secrets out.
  trace: process.env["CI"] && !process.env["TRACES"] ? "off" : "retain-on-failure",
};
// For the portal, which shows codes, logins and names of people. So nothing may film, photograph or record it.
const portal: PlaywrightTestConfig["use"] = { screenshot: "off", video: "off", trace: "off" };

export default defineConfig({
  testDir: defineBddConfig({
    features: "specs/**/*.feature",
    // `Given` is always our code, because it can need a login, which the AI must never see.
    steps: ai
      ? [`${folder}/fixtures.ts`, `${folder}/given.steps.ts`, `ai/${folder}.ts`]
      : [`${folder}/fixtures.ts`, `${folder}/*.steps.ts`],
    matchKeywords: ai,
    tags: ai ? withModels : `@${platform}`,
    outputDir: join(".features-gen", platform),
  }),
  outputDir: join(reports, "files"),
  // One test store, so one test at a time.
  workers: 1,
  // With one worker it runs nothing at the same time. It splits the cases of one file too, when GitHub runs them in parts.
  fullyParallel: true,
  // The recorder of Android stops after 3 minutes.
  timeout: ai ? 170_000 : 90_000,
  // On your own computer, other runs may take its POS profile 30 minutes after the activation, see shared/profiles.ts.
  // On GitHub nobody can, because runs with the same profile wait for each other. The limit only stops a run that hangs.
  globalTimeout: folder === "mobile" ? (process.env["GITHUB_ACTIONS"] ? 60 : 25) * 60_000 : 0,
  expect: { timeout: 30_000 },
  reporter: [
    ["list", { printSteps: true }],
    // Without `detail: false`, it writes down every action, also what is typed into a field for a password.
    [
      "allure-playwright",
      { resultsDir: join(reports, "results"), detail: false, globalLabels: { platform } },
    ],
  ],
  projects: [
    { name: "setup", testDir: "shared", testMatch: "*.setup.ts", use: portal },
    // Without a name, because Allure would take it into the history of each case.
    // On Android, the only browser is the portal. The video of the phone is made in mobile/fixtures.ts.
    { dependencies: ["setup"], use: folder === "web" ? web : portal },
  ],
});
