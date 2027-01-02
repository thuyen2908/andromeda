import type { TestInfo } from "@playwright/test";
import { PoolClient } from "@repo/pool/client";

import type { Employee, Settings } from "./employees.ts";
import { storeName } from "./store.ts";

/** Says who and what is lent. All runs share it: GitHub, Devin and our own computers. See docs/decisions/tests-at-the-same-time.md */
export const sharedList = (): PoolClient => new PoolClient("staging", storeName);

const everyone: Partial<Settings> = {
  nonCashTipPct: 100,
  deductNonCashTip: "AddToCheck",
  dailySurchargeAmount: 5,
  isAddToApptBook: false,
  isAddToOnlineAppt: false,
  isAddToQueue: true,
  isAutoClockIn: false,
  isAllowMultiClockIn: false,
  isInMainQueue: true,
  isDefault: false,
};

/**
 * Who a case can borrow. Two people of one kind must be the same for a case, or it passes with one and fails with the other.
 * So everything counts that changes a ticket, a turn or a payroll. `count` is how many we take of all who fit.
 * Most cases need one, so 20 are enough for about 15 cases at the same time. Raise it when cases wait for each other.
 */
export const kinds: Record<string, { count: number; settings: Partial<Settings> }> = {
  Employee: {
    count: 20,
    settings: {
      ...everyone,
      payrollType: "Commission",
      cashPct: 50,
      checkPct: 50,
      dailySurchargeMinWorkHours: 1,
      withholdTaxOnCashPercent: 5,
      commissions: "Eyelash 60, Facial 60, Hair 60, Massage 60, Nails 60, Waxing 60",
      hours: "7:00 to 22:00",
    },
  },
  "Hourly employee": {
    count: 2,
    settings: {
      ...everyone,
      payrollType: "Hourly",
      cashPct: 40,
      checkPct: 60,
      dailySurchargeMinWorkHours: 0,
      withholdTaxOnCashPercent: 3,
      commissions: "Eyelash 60, Facial 60, Hair 60, Massage 60, Nails 60, Waxing 0",
      hours: "0:00 to 23:59",
    },
  },
  /** Gets the tickets of Quick Sale. A store has only one. */
  "Default technician": { count: 1, settings: { isDefaultFastSale: true } },
};

/** Takes the people of each kind from the portal. Fails when somebody has changed so many that too few are left. */
export function choosePeople(employees: Employee[]): Record<string, string[]> {
  const pool: Record<string, string[]> = {};
  const problems: string[] = [];
  const working = employees.filter(({ isActive }) => isActive);
  const active = working.filter(
    ({ name, role, pin }) =>
      role === "Employee" &&
      /^\d+$/.test(pin) &&
      // A step finds people by their name in the app, so nobody else may have the same one.
      working.filter((other) => other.name === name).length === 1,
  );
  for (const [kind, { count, settings }] of Object.entries(kinds)) {
    const differences = active.map(({ name, settings: theirs }) => ({
      name,
      all: compare(settings, theirs),
    }));
    const fitting = differences.filter(({ all }) => all.length === 0).map(({ name }) => name);
    pool[kind] = fitting.toSorted().slice(0, count);
    if (fitting.length >= count) continue;
    const nearly = differences.filter(({ all }) => all.length === 1).slice(0, 5);
    problems.push(
      `${storeName} has only ${fitting.length} people for "${kind}", and ${count} are needed. ${nearly.map(({ name, all }) => `${name}: ${all.join()}.`).join(" ")}`,
    );
  }
  if (problems.length === 0) return pool;
  throw new Error(`${problems.join("\n")}
Look in the portal under Employees, Employee Settings, Employee List. What they need is in apps/galaxy-access/shared/people.ts.`);
}

function compare(wanted: Partial<Settings>, theirs: Settings): string[] {
  const values = new Map<string, unknown>(Object.entries(theirs));
  return Object.entries(wanted)
    .filter(([name, value]) => values.get(name) !== value)
    .map(([name, value]) => `${name} is ${String(values.get(name))} and not ${value}`);
}

/** Reads who a case wants from its steps, such as "Employee 1" in `Given I work with "Employee 1"`. */
export function wantedBy(steps: string[]): string[] {
  const [step, ...others] = steps.filter((text) => /^\S+ I work with "/.test(text));
  // Two steps would be two loans, and then two cases can wait for each other forever.
  if (others.length > 0) throw new Error("Name everybody in one step: I work with ... and ...");
  const all = [...(step ?? "").matchAll(/"([^"]+)"/g)].map(([, name = ""]) => name);
  for (const name of all)
    if (!kinds[kindOf(name)])
      throw new Error(
        `Nobody can be borrowed as "${name}". Use ${Object.keys(kinds).join(" or ")}, and one more word, such as "Employee 1".`,
      );
  if (new Set(all).size < all.length) throw new Error(`Two people have the same name: ${all.join(", ")}.`);
  return all;
}

/** The last word only tells two people apart, such as "Hourly employee 1" or "Employee A". */
const kindOf = (name: string) => name.replace(/ \S+$/, "");

/** The people of one case. */
export class People {
  readonly #names: Map<string, string>;

  constructor(names: Map<string, string>) {
    this.#names = names;
  }

  /** The name in the app of "Employee 1", such as "Avery". */
  name(wanted: string): string {
    const name = this.#names.get(wanted);
    if (!name)
      throw new Error(`"${wanted}" is not in this case. Begin it with: Given I work with "${wanted}"`);
    return name;
  }

  names(): string[] {
    return [...this.#names.values()];
  }

  /** A step as the AI needs it, with the names that it sees in the app. */
  fill(step: string): string {
    let text = step;
    for (const [wanted, name] of this.#names) text = text.replaceAll(`"${wanted}"`, `"${name}"`);
    return text;
  }
}

/** Borrows everybody that a case names, and gives them back at its end. */
export async function withPeople(
  steps: { textWithKeyword: string }[],
  testInfo: TestInfo,
  use: (people: People) => Promise<void>,
  cleanUp?: (people: People) => Promise<void>,
): Promise<void> {
  const wanted = wantedBy(steps.map(({ textWithKeyword }) => textWithKeyword));
  if (wanted.length === 0) {
    await use(new People(new Map()));
    return;
  }
  const list = sharedList();
  // The longest that a case can need: Playwright gives it `timeout`, and the same time once more for cleaning up.
  // The first look-up of a PIN (90 s) and asking the list again (about 60 s) can come on top.
  // Never shorter, or somebody else gets a person who is still at work. After a crash, others wait for this long.
  const minutes = Math.ceil((testInfo.timeout * 2 + 150_000) / 60_000);
  const { holder, loans } = await list.borrow(wanted.map(kindOf), { minutes, longestWait: 10 });
  const names = new Map(wanted.map((name, place) => [name, loans[place]?.name ?? ""]));
  for (const [name, person] of names) console.log(`"${name}" is ${person}.`);
  const people = new People(names);
  let isClean = false;
  try {
    await use(people);
  } finally {
    try {
      await cleanUp?.(people);
      isClean = testInfo.status === testInfo.expectedStatus;
    } finally {
      // No reason to fail a good case, because the loan ends by itself.
      await list.giveBack(holder, isClean).catch((error: unknown) => console.log(String(error)));
    }
  }
}
