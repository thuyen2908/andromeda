import { readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { type Choice, makePlan, newAiCases, readCases } from "./plan.ts";

const cases = ["@APT-1 @web @android", "@APT-11 @web @android", "@LOG-3 @web @smoke", "@TKT-2 @web-ai"];
const everything: Choice = { feature: "all cases", cases: "", platform: "all" };
const plan = (choice: Partial<Choice>, pullRequest?: number, newOnes?: string[]) =>
  makePlan(cases, { ...everything, ...choice }, { web: 5, android: 5 }, pullRequest, newOnes);

const read = (file: string) => readFileSync(join(import.meta.dirname, file), "utf8");

test("a full run has everything, but no more parts than cases", () => {
  expect(plan({})).toMatchObject({
    only: "",
    web: [{ part: 1, task: "web", shard: "1/3" }, { part: 2 }, { part: 3 }, { part: "ai", task: "web-ai" }],
    android: [{ part: 1 }, { part: 2 }],
  });
});

const aiParts = (newOnes: string[]) => plan({}, 74, newOnes).web.filter(({ part }) => part === "ai");

test("a tag above an Examples table counts only for that table", () => {
  const text = `Feature: A

  @A-4
  Scenario Outline: table
    When I do <it>

    @web-ai

    # Only what AI can do
    Examples:
      | it |

    @android
    Examples: on a phone
      | it |

  @A-5 @todo
  Scenario: later
`;
  expect(readCases([text])).toEqual(["@A-4 @web-ai", "@A-4 @android"]);
});

test("in a pull request, AI does only the cases that are new or changed there", () => {
  expect(aiParts([])).toEqual([]);
  expect(aiParts(["@TKT-9 @web-ai:helium", "@TKT-10 @android-ai"])).toMatchObject([{ only: "TKT-9" }]);
});

test("finds the AI cases that a pull request adds or changes", () => {
  const top = "Feature: A\n\n  Background:\n    Given one\n\n";
  const old = "  @A-1 @web-ai\n  Scenario: old\n    When I do it\n";
  const found = (text: string) => newAiCases(new Map([["a.feature", text]]), () => top + old);
  expect(found(top + old)).toEqual([]);
  expect(found(`${top}${old}\n  @A-2 @web @android-ai\n  Scenario: new\n    When I do it\n`)).toEqual([
    "@A-2 @web @android-ai",
  ]);
  const outline =
    "  @A-4\n  Scenario Outline: table\n    When I do <it>\n\n    @web-ai\n    Examples:\n      | it |\n";
  expect(found(`${top}${old}\n${outline}`)).toEqual(["@A-4 @web-ai"]);
  expect(found(top + old.replace("do it", "do more"))).toEqual(["@A-1 @web-ai"]);
  expect(found(top.replace("one", "two") + old)).toEqual(["@A-1 @web-ai"]);
  // A tag above the feature is of no case.
  expect(found(`@web-ai\n${top}  @A-5 @web\n  Scenario: coded\n    When I do it\n`)).toEqual([]);
  expect(found(`${top}${old}\n  @A-3 @web\n  Scenario: coded\n    When I do it\n`)).toEqual([]);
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
  expect([made.only, made.web.length, made.android.length]).toEqual([only, web, android]);
});

test("each phone has a POS profile of its own", () => {
  expect(plan({}, 74).android.map(({ profile }) => profile)).toEqual(["POS-5", "POS-1"]);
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
