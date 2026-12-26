import { defineConfig, devices } from "@playwright/test";
import { defineBddConfig } from "playwright-bdd";

const reports = "../../reports/web";

export default defineConfig({
  testDir: defineBddConfig({
    features: "specs/**/*.feature",
    steps: ["web/fixtures.ts", "web/*.steps.ts"],
    tags: "@web",
    outputDir: ".features-gen",
  }),
  outputDir: `${reports}/files`,
  // One test store, so one test at a time.
  workers: 1,
  timeout: 90_000,
  expect: { timeout: 30_000 },
  reporter: [
    ["list", { printSteps: true }],
    ["allure-playwright", { resultsDir: `${reports}/results` }],
  ],
  use: {
    ...devices["Desktop Chrome"],
    viewport: { width: 1920, height: 1080 },
    // No trace: it would hold the login and the address of staging.
    screenshot: "on",
  },
});
