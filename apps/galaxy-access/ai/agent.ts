import { setTimeout as wait } from "node:timers/promises";

import type { TestInfo } from "@playwright/test";

import type { Notes } from "../shared/notes.ts";
import { env, storeDay } from "../shared/store.ts";
import { defaultModel, models } from "./models.ts";

/**
 * A tag such as `@web-ai:helium` chooses for one case on one platform.
 * `AI_MODEL` chooses for a whole run, to try a model without changing a case.
 */
function chosenModel(tags: string[]) {
  const start = `@${env("PLATFORM")}:`;
  const inTag = tags.find((tag) => tag.startsWith(start))?.slice(start.length);
  const key = process.env["AI_MODEL"] ?? inTag ?? defaultModel;
  const model = models[key];
  if (!model) throw new Error(`There is no model ${key}. Use one of: ${Object.keys(models).join(", ")}.`);
  return model;
}

interface Usage {
  model_name?: string | undefined;
  cost?: number;
}

/** What we use of the agents of Midscene. It has one for each platform. */
interface Hands {
  act: (step: string, options: { context: string }) => Promise<unknown>;
  assert: (
    expected: string,
    message: undefined,
    options: { context: string; keepRawResponse: true },
  ) => Promise<{ pass: boolean; thought?: string } | undefined>;
  boolean: (question: string) => Promise<boolean>;
  destroy: () => Promise<void>;
}

/** The options for every agent of Midscene. */
function options(tags: string[], onLLMUsage: (usage: Usage) => void) {
  const { name, family } = chosenModel(tags);
  return {
    // It would hold the address of staging. Our own report has the video, the last screen and the notes.
    generateReport: false,
    // More tries only cost more. A step of a test case is one or two actions.
    replanningCycleLimit: 8,
    onLLMUsage,
    modelConfig: {
      MIDSCENE_MODEL_BASE_URL: "https://openrouter.ai/api/v1",
      MIDSCENE_MODEL_API_KEY: env("OPENROUTER_API_KEY"),
      MIDSCENE_MODEL_NAME: name,
      MIDSCENE_MODEL_FAMILY: family,
      MIDSCENE_MODEL_TIMEOUT: 30_000,
    },
  };
}

const context = () => `You test an app for beauty salons, one step of a test case at a time.
The step is written as if the user says it. Do only this step, and nothing that comes after it.
Never save, pay, send or delete something that the step does not ask for.
Today is ${storeDay(0)} in the store.`;

/** Does the `When` and `Then` steps of a scenario by looking at the screen. */
export class Ai {
  readonly #hands: Hands;
  readonly #notes: Notes;
  readonly #usage: Usage[] = [];

  constructor(connect: (settings: ReturnType<typeof options>) => Hands, notes: Notes, tags: string[]) {
    this.#hands = connect(options(tags, (usage) => this.#usage.push(usage)));
    this.#notes = notes;
  }

  async do(step: string): Promise<void> {
    await this.#hands.act(step, { context: context() });
  }

  /**
   * Waits up to 30 seconds while the app is loading, like our coded tests.
   * On a screen that is ready, it asks three times at most, because each question is one more chance for a wrong yes.
   */
  async check(expected: string): Promise<void> {
    const end = Date.now() + 30_000;
    for (let looks = 0; ;) {
      // oxlint-disable-next-line no-await-in-loop -- looks again until the answer is sure
      const { pass, reason } = await this.#look(expected);
      if (pass) return;
      // oxlint-disable-next-line no-await-in-loop -- the screen can be ready by the next look
      if (!(await this.#isLoading())) looks += 1;
      if (looks === 3 || Date.now() > end) throw new Error(`The AI says no to "${expected}": ${reason}`);
      // oxlint-disable-next-line no-await-in-loop -- gives the app time before the next look
      await wait(3000);
    }
  }

  async #isLoading(): Promise<boolean> {
    const loading = await this.#hands.boolean(
      "Is the app still loading? For example, it shows only a logo or a spinner, or the page is empty.",
    );
    if (loading) this.#notes.add("AI", "the app is still loading");
    return loading;
  }

  async #look(expected: string): Promise<{ pass: boolean; reason: string }> {
    const answer = await this.#hands.assert(expected, undefined, {
      context: context(),
      keepRawResponse: true,
    });
    const pass = answer?.pass ?? false;
    const reason = this.#notes.clean(answer?.thought ?? "no reason");
    this.#notes.add(pass ? "AI says yes" : "AI says no", reason);
    return { pass, reason };
  }

  /** Puts into the report what the AI saw and what it cost, also when the test passed. */
  async finish(testInfo: TestInfo): Promise<void> {
    await this.#hands.destroy();
    const names = [...new Set(this.#usage.map(({ model_name }) => model_name))].join(" and ");
    const cost = this.#usage.reduce((sum, usage) => sum + (usage.cost ?? 0), 0);
    this.#notes.add("AI", `${this.#usage.length} questions to ${names} for $${cost.toFixed(4)}`);
    const file = testInfo.outputPath("what-the-ai-saw.txt");
    this.#notes.save(file, testInfo.titlePath.slice(1).join(", "), "");
    await testInfo.attach("What the AI saw", { path: file });
  }
}

/** Every `When` and `Then` goes to the AI as one sentence, so it would never see a table below it. */
export const anyStep = /^(.+)$/;
export function refuseTable(table: unknown): void {
  if (table !== undefined)
    throw new Error("AI gets only the sentence of a step, so a step cannot have a table.");
}
