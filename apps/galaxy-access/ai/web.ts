import { PlaywrightAgent } from "@midscene/web/playwright";
import { createBdd } from "playwright-bdd";

import { test as base } from "../web/fixtures.ts";
import { Ai, anyStep, refuseTable } from "./agent.ts";

export const test = base.extend<{ ai: Ai }>({
  ai: async ({ page, notes, $tags }, use, testInfo) => {
    const ai = new Ai((options) => new PlaywrightAgent(page, options), notes, $tags);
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
