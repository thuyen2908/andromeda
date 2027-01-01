import { readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { type Choice, makePlan, planPullRequest } from "./plan.ts";

const cases = ["@APT-1 @web @android", "@APT-11 @web @android", "@LOG-3 @web @smoke", "@TKT-2 @web-ai"];
const everything: Choice = { feature: "all cases", cases: "", platform: "all" };
const plan = (choice: Partial<Choice>) =>
  makePlan(cases, { ...everything, ...choice }, { web: 5, android: 5 });

const read = (file: string) => readFileSync(join(import.meta.dirname, file), "utf8");

test("a full run has everything, but no more parts than cases", () => {
  expect(plan({})).toMatchObject({
    web: [
      { part: 1, task: "web", shard: "1/3", only: "" },
      { part: 2 },
      { part: 3 },
      { part: "ai", task: "web-ai" },
    ],
    android: [{ part: 1 }, { part: 2 }],
  });
});

const coded = Array.from({ length: 160 }, (_, index) => `@GC-${index + 1} @web @android`);
const shards = (parts: { shard: string; only: string }[]) =>
  parts.map(({ shard, only }) => `${shard} ${only}`);

test("a pull request runs only the cases that it can break, and says so", () => {
  const made = planPullRequest(cases, { web: ["@APT-11 @web @android", "@LOG-3 @web"], android: [] }, []);
  expect(shards(made.web)).toEqual(["1/1 APT-11,LOG-3"]);
  expect(made.android).toEqual([]);
  expect(made.says).toBe(
    "Web: APT-11, LOG-3. This pull request cannot break the other 1, so they did not run. Android: no case, because nothing that runs there has changed.",
  );
});

test("a pull request that changes shared code runs everything, in up to 7 parts", () => {
  const few = planPullRequest(cases, { web: "all", android: "all" }, []);
  expect([shards(few.web), shards(few.android)]).toEqual([["1/1 "], ["1/1 "]]);
  expect(few.says).toContain("Android: all 2 cases, because shared code has changed.");
  expect(planPullRequest(coded.slice(0, 16), { web: "all", android: [] }, []).web).toHaveLength(2);
  expect(planPullRequest(coded, { web: "all", android: "all" }, []).android).toHaveLength(7);
});

const ai = (different: string[]) =>
  planPullRequest(cases, { web: "all", android: "all" }, different).web.filter(({ part }) => part === "ai");

test("in a pull request, AI does only the cases that are new or changed there", () => {
  expect(ai([])).toEqual([]);
  expect(ai(["@TKT-9 @web-ai:helium", "@TKT-10 @android-ai"])).toMatchObject([{ only: "TKT-9" }]);
  expect(planPullRequest(cases, { web: [], android: [] }, ["@TKT-9 @web-ai"]).says).toMatch(
    /^Web: no case with code. With AI: TKT-9. Android: no case, because/,
  );
});

test.each<[string, Partial<Choice>, string, number, number]>([
  ["a feature", { feature: "appointments (APT)" }, "APT", 2, 2],
  ["one case, and not the one with a longer number", { cases: "APT-1" }, "APT-1", 1, 1],
  [
    "a list, instead of the feature",
    { feature: "logs (LOG)", cases: "apt-11, @LOG-3" },
    "apt-11,LOG-3",
    2,
    1,
  ],
  ["any other tag", { cases: "smoke" }, "smoke", 1, 0],
  ["one platform", { platform: "web" }, "", 4, 0],
  ["a case that AI does", { cases: "TKT-2" }, "TKT-2", 1, 0],
])("chooses %s", (_name, choice, only, web, android) => {
  const made = plan(choice);
  expect([made.web[0]?.only, made.web.length, made.android.length]).toEqual([only, web, android]);
});

test.each<[string, Partial<Choice>, string]>([
  ["nothing fits", { cases: "NOPE" }, "These have cases: APT, LOG, TKT"],
  ["the feature is not on this platform", { cases: "LOG", platform: "android" }, 'platform "android"'],
  ["the text could run as a command", { cases: 'APT"; ls' }, "is no tag"],
  ["the text has no word", { cases: "," }, "is no tag"],
  // Its name on GitHub would say "Only", but it would run everything.
  ["the text has only spaces", { cases: " " }, "is no tag"],
])("stops when %s", (_name, choice, message) => {
  expect(() => plan(choice)).toThrow(message);
});

test("the dropdown on GitHub has every feature of the app", () => {
  const features = read("overview.md").matchAll(/^\| `([\w-]+)` \| `([A-Z]+)` \|/gm);
  const options = read("../../.github/workflows/tests.yml").matchAll(/^ +- ([\w-]+ \([A-Z]+\))$/gm);
  expect([...options].map(([, option]) => option)).toEqual(
    [...features].map(([, name, prefix]) => `${name} (${prefix})`),
  );
});
