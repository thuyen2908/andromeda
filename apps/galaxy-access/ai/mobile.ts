import { AndroidAgent, AndroidDevice } from "@midscene/android";
import { createBdd } from "playwright-bdd";

import { adbProgram } from "../mobile/emulator.ts";
import { test as base } from "../mobile/fixtures.ts";
import { Ai, anyStep, refuseTable } from "./agent.ts";

export const test = base.extend<{ ai: Ai }>({
  ai: async ({ app, notes }, use, testInfo) => {
    // Without `RunAdbShell`, the AI can only do what a person can do on the screen.
    const device = new AndroidDevice(app.device, {
      androidAdbPath: adbProgram,
      exposeRunAdbShellAction: false,
    });
    await device.connect();
    const ai = new Ai((options) => new AndroidAgent(device, options), notes);
    await use(ai);
    await ai.finish(testInfo);
  },
});

const { When, Then } = createBdd(test);

When(anyStep, async ({ ai }, step: string, table?: unknown) => {
  refuseTable(table);
  await ai.do(step);
});

Then(anyStep, async ({ ai }, expected: string, table?: unknown) => {
  refuseTable(table);
  await ai.check(expected);
});
