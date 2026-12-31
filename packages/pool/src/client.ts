// How the tests ask the list of who and what is lent. The list is at Cloudflare, see docs/decisions/tests-at-the-same-time.md
import { randomUUID } from "node:crypto";
import { setTimeout as wait } from "node:timers/promises";

import type { Loan } from "./pool.ts";
import type { Question } from "./worker.ts";

/** No secret, because it answers nobody without the key. */
const address = process.env["POOL_URL"] ?? "https://andromeda-pool.thylia.workers.dev";

interface Answer {
  changes?: string[];
  loans?: Loan[] | null;
  things?: { kind: string; name: string; lentUntil: string | null; leftBehind: boolean }[];
  error?: string;
}

/** The pool of one store. Two environments never share one, because their stores have other people. */
export class PoolClient {
  readonly #url: string;
  readonly #key: string;

  constructor(environment: string, store: string) {
    const key = process.env["POOL_KEY"];
    if (!key) throw new Error("POOL_KEY is missing. Start this with one of the tasks of mise.");
    this.#key = key;
    this.#url = `${address}/${encodeURIComponent(environment)}/${encodeURIComponent(store)}`;
  }

  /** Compares the list with who and what really exists, and corrects only what differs. Loans of other runs stay. */
  async refresh(pool: Record<string, string[]>): Promise<void> {
    const { changes = [] } = await this.#ask({ do: "refresh", pool });
    for (const change of changes) console.log(`The shared list was corrected. ${change}.`);
  }

  /** Borrows all of these kinds at once, and waits until enough are free. */
  async borrow(
    kinds: string[],
    { minutes, longestWait }: { minutes: number; longestWait: number },
  ): Promise<{ holder: string; loans: Loan[] }> {
    const holder = randomUUID();
    const end = Date.now() + longestWait * 60_000;
    const what = [...new Set(kinds)].join(" or ");
    let told = false;
    for (;;) {
      // oxlint-disable no-await-in-loop -- asks again and again
      const { loans } = await this.#ask({ do: "borrow", holder, kinds, minutes });
      if (loans) return { holder, loans };
      if (Date.now() > end)
        throw new Error(
          `No ${what} was free for ${longestWait} minutes, because other runs use them all. \`mise run pool:show\` says until when.`,
        );
      if (!told) console.log(`Other runs use every ${what}. Waiting for a free one.`);
      told = true;
      // Not all at the same time.
      await wait(2000 + Math.random() * 3000);
      // oxlint-enable no-await-in-loop
    }
  }

  async giveBack(holder: string, clean: boolean): Promise<void> {
    await this.#ask({ do: "give back", holder, clean });
  }

  async show(): Promise<NonNullable<Answer["things"]>> {
    return (await this.#ask({ do: "show" })).things ?? [];
  }

  /** Asks again when no answer came. That is safe, because the same question twice changes nothing more. */
  async #ask(question: Question): Promise<Answer> {
    let problem = "";
    for (let attempt = 1; attempt <= 5; attempt++) {
      // oxlint-disable no-await-in-loop -- each try only after the one before
      if (attempt > 1) await wait(attempt * 1000);
      try {
        const response = await fetch(this.#url, {
          method: "POST",
          headers: { Authorization: `Bearer ${this.#key}` },
          body: JSON.stringify(question),
          signal: AbortSignal.timeout(10_000),
        });
        // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the answer of worker.ts
        const answer = (await response.json()) as Answer;
        if (response.ok) return answer;
        problem = answer.error ?? `Status ${response.status}`;
        if (response.status < 500) break;
      } catch (error) {
        problem = String(error);
      }
      // oxlint-enable no-await-in-loop
    }
    throw new Error(`The shared list of people and POS profiles gave no good answer. ${problem}`);
  }
}
