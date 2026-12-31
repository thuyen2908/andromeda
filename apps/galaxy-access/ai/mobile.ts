import { createBdd } from "playwright-bdd";

import { adbProgram } from "../mobile/emulator.ts";
import { test as base } from "../mobile/fixtures.ts";
import { Ai, anyStep, refuseTable } from "./agent.ts";

export const test = base.extend<{ ai: Ai }>({
  ai: async ({ app, notes, $tags }, use, testInfo) => {
    // `app` is activated, so nothing needs the login of the portal any more. It can change every store on staging,
    // and Midscene brings many packages. So they are loaded only after it is gone.
    for (const name of Object.keys(process.env)) if (name.startsWith("STAGING_")) delete process.env[name];
    const { AndroidAgent, AndroidDevice } = await import("@midscene/android");
    // Without `RunAdbShell`, the AI can only do what a person can do on the screen.
    const device = new AndroidDevice(app.device, {
      androidAdbPath: adbProgram,
      exposeRunAdbShellAction: false,
    });
    await device.connect();
    const ai = new Ai((options) => new AndroidAgent(device, options), notes, $tags);
    await use(ai);
    await ai.finish(testInfo);
  },
});

const { When, Then } = createBdd(test);

When(anyStep, async ({ ai, people }, step: string, table?: unknown) => {
  refuseTable(table);
  await ai.do(people.fill(step));
});

Then(anyStep, async ({ ai, people }, expected: string, table?: unknown) => {
  refuseTable(table);
  await ai.check(people.fill(expected));
});
