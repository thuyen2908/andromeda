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
    screenshot: "on",
    // Starts after the sign-in, so it never shows the login.
    video: "retain-on-failure",
    // It holds the login and the address of staging, so it never leaves your own computer.
    trace: process.env["CI"] ? "off" : "retain-on-failure",
  },
});
