import { readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { affectedCases, changedCases, phrasesOf, readCases, startsTests } from "./affected.ts";

const top = "Feature: A\n\n  Background:\n    Given I am in\n\n";
const old = "  @A-1 @web-ai\n  Scenario: old\n    When I do it\n";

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

  @A-6 @blocked
  Scenario: when we have a kiosk
`;
  expect(readCases([text])).toEqual(["@A-4 @web-ai", "@A-4 @android"]);
});

test("finds the cases that a pull request adds or changes", () => {
  const found = (text: string) => changedCases(new Map([["a.feature", text]]), () => top + old);
  expect(found(top + old)).toEqual([]);
  expect(found(`${top}${old}\n  @A-2 @web @android-ai\n  Scenario: new\n    When I do it\n`)).toEqual([
    "@A-2 @web @android-ai",
  ]);
  const outline =
    "  @A-4\n  Scenario Outline: table\n    When I do <it>\n\n    @web-ai\n    Examples:\n      | it |\n";
  expect(found(`${top}${old}\n${outline}`)).toEqual(["@A-4 @web-ai"]);
  expect(found(top + old.replace("do it", "do more"))).toEqual(["@A-1 @web-ai"]);
  expect(found(top.replace("am in", "am out") + old)).toEqual(["@A-1 @web-ai"]);
  // Nobody runs a comment or a placeholder. This comment is for the next case, and stands at the end of this one.
  expect(found(`${top}${old}\n  # Merged from: A-3\n  @A-2 @todo\n  Scenario: later\n`)).toEqual([]);
  // The case is gone.
  expect(found(top)).toEqual([]);
});

const specs = new Map([
  ["specs/a.feature", `${top}  @A-1 @web @android\n  Scenario: a\n    When I go home\n    Then I see "x"\n`],
  [
    "specs/b.feature",
    "Feature: B\n\n  @B-1 @web @android\n  Scenario: b\n    When I open <log>\n    * I go home\n",
  ],
  [
    "specs/c.feature",
    'Feature: C\n\n  @C-1 @web @android\n  Scenario: c\n    Then I see "y"\n\n  @C-2 @todo\n',
  ],
]);
const steps = new Map([
  ["web/given.steps.ts", 'Given("I am in", go);'],
  ["web/a.steps.ts", 'When("I go home", async () => {});\nThen("I see {string}", look);'],
  ["web/b.steps.ts", "When(\n  /^I open (the|a) log$/, open);"],
  ["mobile/a.steps.ts", 'When("I go home", go);\nThen("I see {string}", look);\nWhen(/^I open \\w+/, open);'],
  ["mobile/given.steps.ts", 'Given("I am in", go);'],
]);
const full = (file: string) =>
  /^(?:(?:packages|\.github|docs)\/|mise)/.test(file) ? file : `apps/galaxy-access/${file}`;
const short = (cases: string[] | "all") =>
  cases === "all" ? cases : cases.map((tags) => tags.slice(1, 4)).join(" ");
const affected = (changed: string[]) => {
  const before = (file: string) => (file === "specs/c.feature" ? "" : (specs.get(file) ?? ""));
  const { web, android } = affectedCases({ changed: changed.map(full), specs, steps, before });
  return [short(web), short(android)];
};

// The file of C is new, so C-1 is always there.
test.each<[string, string[], string, string]>([
  ["a case", ["specs/c.feature"], "C-1", "C-1"],
  ["a step file, also for other features", ["web/a.steps.ts"], "C-1 A-1 B-1", "C-1"],
  ["steps of a Background", ["web/given.steps.ts"], "C-1 A-1 B-1", "C-1"],
  ["a step file on the other platform", ["mobile/given.steps.ts"], "C-1", "C-1 A-1 B-1"],
  ["two step files", ["web/b.steps.ts", "mobile/a.steps.ts"], "C-1 B-1", "C-1 A-1 B-1"],
  ["a page object", ["web/book.ts"], "all", "C-1"],
  ["the fixtures of Android and a step file", ["mobile/fixtures.ts", "web/b.steps.ts"], "C-1 B-1", "all"],
  ["shared code", ["shared/people.ts"], "all", "all"],
  ["the version of the app", ["builds.json"], "all", "all"],
  ["the shared list", ["packages/pool/src/client.ts"], "all", "all"],
  ["the tools", ["mise.toml"], "all", "all"],
  ["the workflow", [".github/workflows/tests.yml"], "all", "all"],
  ["pages, unit tests and other packages", ["overview.md", "shared/a.test.ts", "docs/a.md"], "C-1", "C-1"],
])("a change of %s", (_name, changed, web, android) => {
  expect(affected(changed)).toEqual([web, android]);
});

const fits = (code: string, step: string) => phrasesOf(code).some((phrase) => phrase.test(step));

test("a step file that it cannot read counts for every case", () => {
  const code = 'When("I go home", go);\nThen("I see {string} and {int} more", look);';
  expect(fits(code, 'I see "a b" and 7 more')).toBe(true);
  expect(fits(code, "I go home again")).toBe(false);
  expect(fits(`${code}\nconst phrase = "x";\nWhen(phrase, go);`, "anything")).toBe(true);
  expect(fits('When("I see one table(s)", look);', "anything")).toBe(true);
});

test("a case that still uses the old words of a step runs, and then it fails", () => {
  const renamed = new Map([...steps, ["web/a.steps.ts", 'When("I walk home", go);'] as const]);
  const before = (file: string) => specs.get(file) ?? steps.get(file) ?? "";
  const changed = [full("web/a.steps.ts")];
  expect(short(affectedCases({ changed, specs, steps: renamed, before }).web)).toContain("A-1");
});

test("the workflow starts for the same files as the plan knows", () => {
  const workflow = readFileSync(join(import.meta.dirname, "../../../.github/workflows/tests.yml"), "utf8");
  const [, paths = ""] = /^ {4}paths:\n((?: {6}.*\n)+)/m.exec(workflow) ?? [];
  const places = [...paths.matchAll(/^ +- ([^"\n]+?)(?:\*\*)?$/gm)].map(([, place]) => place);
  expect(new Set(places)).toEqual(new Set(startsTests));
});
