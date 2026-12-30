import { expect, test } from "vitest";

import { costTable } from "./ai-costs.ts";

const notes = (name: string, end: string) => `${name}\n\n  0.0 s  step: one\n 18.0 s  ${end}\n\n\n`;

test("names the model and the price of each AI case, and the sum", () => {
  const table = costTable([
    { platform: "web", text: notes("Queue, Move", "AI: 6 questions to openai/gpt-6-luna for $0.0036") },
    { platform: "android", text: notes("Queue, A|B", "AI: 9 questions to google/gemini-helium for $0.0800") },
    { platform: "web", text: notes("Queue, Broken", "AI says no: it stopped") },
  ]);
  expect(table.split("\n").slice(2)).toEqual([
    "| Queue, A/B | android | google/gemini-helium | about $0.080 |",
    "| Queue, Move | web | openai/gpt-6-luna | about $0.004 |",
    "| All of them | | | about $0.084 |",
  ]);
});

test("says nothing when AI did no case", () => {
  expect(costTable([])).toBe("");
});
