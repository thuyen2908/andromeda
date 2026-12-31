import { DatabaseSync } from "node:sqlite";

import { beforeEach, expect, test } from "vitest";

import { Pool } from "./pool.ts";

const minute = 60_000;
const now = Date.parse("2027-01-01T12:00:00Z");
let pool: Pool;

beforeEach(() => {
  const database = new DatabaseSync(":memory:");
  pool = new Pool({
    // Like at Cloudflare, the query runs at once, and `toArray` only reads the answer.
    exec: (query, ...values) => {
      const lines = database.prepare(query).all(...values);
      return { toArray: () => lines };
    },
  });
  pool.refresh("Employee", ["Avery", "Brian", "Chloe"]);
});

const borrow = (holder: string, count = 1, at = now) =>
  pool
    .borrow({ holder, kinds: Array.from({ length: count }, () => "Employee"), minutes: 5 }, at)
    ?.map(({ name }) => name);

test("lends nobody twice", () => {
  const all = [borrow("a"), borrow("b"), borrow("c")].flat();
  expect(new Set(all)).toEqual(new Set(["Avery", "Brian", "Chloe"]));
  expect(borrow("d")).toBeUndefined();
});

test("lends both or none, and keeps nobody when it cannot", () => {
  borrow("a", 2);
  expect(borrow("b", 2)).toBeUndefined();
  expect(borrow("c")).toHaveLength(1);
});

test("gives the same people in the same order when the same case asks twice", () => {
  const first = borrow("a", 2);
  expect(first).toHaveLength(2);
  expect(borrow("a", 2)).toEqual(first);
});

test("lends somebody again after the end of the loan, and says that they were left behind", () => {
  borrow("a", 3);
  expect(borrow("b", 1, now + 4 * minute)).toBeUndefined();
  const ask = () => pool.borrow({ holder: "b", kinds: ["Employee"], minutes: 5 }, now + 6 * minute);
  expect(ask()).toEqual([expect.objectContaining({ leftBehind: true })]);
  // Also when the first answer got lost.
  expect(ask()).toEqual([expect.objectContaining({ leftBehind: true })]);
});

test("a late run cannot give back what somebody else has now", () => {
  borrow("slow", 3);
  borrow("new", 3, now + 6 * minute);
  pool.giveBack("slow", true, now + 7 * minute);
  pool.giveBack("slow", false, now + 7 * minute);
  expect(borrow("other", 1, now + 7 * minute)).toBeUndefined();
});

test("lends a person of a failed case last", () => {
  const [failed] = borrow("a") ?? [];
  pool.giveBack("a", false, now);
  expect(borrow("b", 2, now + 1)).not.toContain(failed);
  expect(borrow("c", 1, now + 1)).toEqual([failed]);
});

test("changes nothing when the list is right, and says what was wrong when it is not", () => {
  expect(pool.refresh("Employee", ["Chloe", "Brian", "Avery"])).toEqual([]);
  expect(pool.refresh("Employee", ["Avery", "Brian", "Dora"])).toEqual([
    "Employee: Chloe does not fit any more",
    "Employee: Dora is new",
  ]);
  expect(pool.size("Employee")).toBe(3);
});

test("a new pool keeps the loans, and forgets who is gone", () => {
  const [lent] = borrow("a") ?? [];
  pool.refresh("Employee", ["Avery", "Brian", "Chloe"]);
  expect(borrow("b", 2)).not.toContain(lent);
  pool.giveBack("a", true);
  pool.giveBack("b", true);
  pool.refresh("Employee", ["Dora"]);
  expect(borrow("c")).toEqual(["Dora"]);
  expect(borrow("d")).toBeUndefined();
});

test("nobody can block the pool for longer than an hour", () => {
  pool.borrow({ holder: "a", kinds: ["Employee", "Employee", "Employee"], minutes: 100_000 }, now);
  expect(borrow("b", 3, now + 61 * minute)).toHaveLength(3);
});
