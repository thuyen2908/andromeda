import { globSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { models } from "../ai/models.ts";
import { readCases } from "./affected.ts";
import { changesOf } from "./switches.ts";

// The rules are in docs/writing-tests.md, and the table is in overview.md.
const app = resolve(import.meta.dirname, "..");
const read = (file: string) => readFileSync(join(app, file), "utf8");

const table = [...read("overview.md").matchAll(/^\| `[a-z-]+` \| `([A-Z]+)` \| (\d+) \|/gm)];
const nextFree = new Map(table.map(([, prefix = "", next]) => [prefix, Number(next)]));

const stepsIn = (text: string) => [...text.matchAll(/^ *(?:Given|When|Then|And|But|\*) /gm)].length;

const scenarios = globSync("specs/**/*.feature", { cwd: app }).flatMap((file) => {
  const [top = "", ...parts] = read(file).split(/^(?= *@.*\n *Scenario)/m);
  return parts.map((text) => ({
    steps: stepsIn(text),
    // A `Background` stands above the first scenario, and runs before each one.
    background: stepsIn(top),
    name: /Scenario(?: Outline)?: *(.*)/.exec(text)?.[1] ?? "",
    // The tags of the scenario stay in front, because the tests below take the first one for its number.
    tags: [...text.matchAll(/^ *(@.*)\n *(?:Scenario|Examples)/gm)].flatMap(([, tags = ""]) =>
      tags.trim().split(/ +/),
    ),
  }));
});

test("the table of features gives each prefix once", () => {
  expect(table.length).toBeGreaterThan(0);
  expect(nextFree.size).toBe(table.length);
});

test("every scenario has tags that this test can read", () => {
  const all = globSync("specs/**/*.feature", { cwd: app }).flatMap(
    (file) => read(file).match(/^ *Scenario/gm) ?? [],
  );
  expect(scenarios).toHaveLength(all.length);
});

test.each(scenarios)("$name has a number from the table as its first tag", ({ tags: [first = ""] }) => {
  const [, prefix = "", number] = /^@([A-Z]+)-([1-9]\d*)$/.exec(first) ?? [];
  expect(nextFree.has(prefix), `${first} is no number with a prefix from overview.md`).toBe(true);
  expect(Number(number), `raise the next free number of ${prefix} in overview.md`).toBeLessThan(
    nextFree.get(prefix) ?? 0,
  );
});

const names = Object.keys(models).map((name) => RegExp.escape(name));
const platform = new RegExp(`^@(web|android|windows|ios)(?:-ai(?::(?:${names.join("|")}))?)?$`);

/** Nobody has automated it yet, or nobody can. */
const isPlaceholder = (tags: string[]) => tags.includes("@todo") || tags.includes("@blocked");

test("every tag is one that we know, because a case with a wrong one would never run", () => {
  const known = [
    platform,
    /^@no-(?:web|android|windows|ios)$/,
    /^@[A-Z]+-\d+$/,
    /^@(?:todo|blocked|skip)$/,
    /^@toggle-(?:on|off):/, // The next test looks at the names of the switches.
  ];
  const unknown = scenarios.flatMap(({ tags }) => tags.filter((tag) => !known.some((one) => one.test(tag))));
  expect(unknown).toEqual([]);
});

test("every switch in a tag is in default-switches.json, and never on and off in one case", () => {
  const texts = globSync("specs/**/*.feature", { cwd: app }).map(read);
  // `readCases` has each Examples table as a case of its own, because one may have a switch on and the next one off.
  const placeholders = scenarios.map(({ tags }) => tags).filter(isPlaceholder);
  const wrong = [...readCases(texts).map((tags) => tags.split(" ")), ...placeholders].flatMap((tags) => {
    try {
      changesOf(tags);
      return [];
    } catch (error) {
      return `${tags[0]}: ${String(error)}`;
    }
  });
  expect(wrong).toEqual([]);
});

test("a number is used twice only for different platforms", () => {
  const used = scenarios.flatMap(({ tags: [number = "", ...others] }) =>
    others.flatMap((tag) => {
      const name = platform.exec(tag)?.[1];
      return name ? [`${number} ${name}`] : [];
    }),
  );
  expect(used.filter((entry, index) => used.indexOf(entry) !== index)).toEqual([]);
});

test("a case is either automated, or a placeholder that never runs", () => {
  const wrong = scenarios.filter(({ tags, steps }) => {
    const runs = tags.some((tag) => platform.test(tag));
    const hasSteps = steps > 0;
    // Without steps, a case that runs would always pass. Without a platform, it would never run.
    return isPlaceholder(tags) ? runs || hasSteps : !runs || !hasSteps;
  });
  expect(wrong.map(({ name }) => name)).toEqual([]);
});

test("a placeholder goes when its case is automated", () => {
  const all = scenarios.map(({ tags }) => ({ number: tags[0], isOpen: isPlaceholder(tags) }));
  const open = all.filter(({ isOpen }) => isOpen).map(({ number }) => number);
  expect(open.filter((number) => all.filter((one) => one.number === number).length > 1)).toEqual([]);
});

test("a case is short enough, because a failure hides everything after it", () => {
  const long = scenarios.filter(
    ({ tags, steps, background }) => !isPlaceholder(tags) && background + steps > 60,
  );
  expect(
    long.map(({ name, steps, background }) => `${name}: ${background + steps} steps`),
    "split it into two jobs, see docs/journeys.md",
  ).toEqual([]);
});

const mergedIn = (text: string) =>
  [...text.matchAll(/^ *# *Merged from\b.*\n((?: *#.*\n)*) *(?:@(\S+))?/gim)].map(
    ([, lines = "", journey]) => ({
      journey,
      // Every line that looks like an entry, also a misspelled one. Otherwise its number would be lost.
      numbers: [...lines.matchAll(/^ *(#(?:\W*[A-Z]+-\d| - ).*)/gm)].map(
        ([, line = ""]) => /^# - ([A-Z]+-\d+): \S/.exec(line)?.[1],
      ),
    }),
  );

const wrongMerges = (merged: ReturnType<typeof mergedIn>, own: string[]) => {
  const joined = merged.flatMap(({ numbers }) => numbers.slice(1));
  return [
    ...merged
      .filter(({ numbers }) => numbers.includes(undefined))
      .map(({ journey }) => `${journey}: write each line like "# - TKT-39: void a ticket"`),
    ...merged
      .filter(({ journey, numbers }) => numbers.length < 2 || numbers[0] !== journey)
      .map(({ journey }) => `${journey}: its own number comes first in the comment, then the others`),
    ...joined
      .filter(
        (number, index) => number !== undefined && (own.includes(number) || joined.indexOf(number) !== index),
      )
      .map((number) => `${number} is used twice`),
  ];
};

test.each([
  ["fine", "# Merged from:\n# - TKT-1: a\n# - TKT-2: b\n@TKT-1 @web\n", ["TKT-1"], 0],
  [
    "fine with a reason below",
    "# Merged from:\n# - TKT-1: a\n# - TKT-2: b\n# no-web: c\n@TKT-1 @android\n",
    ["TKT-1"],
    0,
  ],
  ["another number first", "# Merged from:\n# - TKT-2: b\n# - TKT-1: a\n@TKT-1 @web\n", ["TKT-3"], 1],
  ["a line without a colon", "# Merged from:\n# - TKT-1: a\n# - TKT-2 b\n@TKT-1 @web\n", ["TKT-1"], 1],
  [
    "a line with a star",
    "# Merged from:\n# - TKT-1: a\n# - TKT-2: b\n# * TKT-3: c\n@TKT-1 @web\n",
    ["TKT-1"],
    1,
  ],
  [
    "a line without a space",
    "# Merged from:\n# - TKT-1: a\n# - TKT-2: b\n#- TKT-3: c\n@TKT-1 @web\n",
    ["TKT-1"],
    1,
  ],
  ["another heading", "#merged from\n# - TKT-1: a\n# - TKT-2: b\n@TKT-1 @web\n", ["TKT-1", "TKT-2"], 1],
  ["nothing merged", "# Merged from:\n# - TKT-1: a\n@TKT-1 @web\n", ["TKT-1"], 1],
  [
    "a case that is still there",
    "# Merged from:\n# - TKT-1: a\n# - TKT-2: b\n@TKT-1 @web\n",
    ["TKT-1", "TKT-2"],
    1,
  ],
])("a comment about merged cases, %s", (_, text, own, problems) => {
  expect(wrongMerges(mergedIn(text), own)).toHaveLength(problems);
});

test("a number that joined a journey is not used again", () => {
  const merged = globSync("specs/**/*.feature", { cwd: app }).flatMap((file) => mergedIn(read(file)));
  const own = scenarios.flatMap(({ tags }) => tags.map((tag) => tag.slice(1)));
  expect(wrongMerges(merged, own)).toEqual([]);
  const tooHigh = merged
    .flatMap(({ numbers }) => numbers)
    .filter((number = "") => {
      const [prefix = "", count] = number.split("-");
      return !(Number(count) < (nextFree.get(prefix) ?? 0));
    });
  expect(tooHigh, "raise the next free number in overview.md").toEqual([]);
});

// After the word PIN, or a placeholder for one, every number counts, except a price.
// So a placeholder with two digits in a row stays, because it could hold the PIN.
const hasPin = (line: string) =>
  /\b(?:PIN|password|passcode)\b\D{0,40}(?<!\$)\d{2,}/i.test(
    line
      .replaceAll(/<PIN: *[a-z](?:(?!\d\d)[^<>])*>/gi, "PIN")
      .replaceAll(/<(?!PIN\b)(?:(?!\d\d)[^<>])*>/gi, "it"),
  );

test.each([
  "PIN: 0000",
  "PIN is 0000",
  "PIN of Owner: 0000",
  "PIN of <technician>: 0000",
  "PIN <0000>",
  "<PIN: 0000>",
  "<PIN: Owner 0000>",
  "PIN: <code 0000>",
  '"<PIN: Owner>" is 0000',
  "PIN of <technician 2>: 0000",
  'the PIN "0000"',
  "Password (Owner) 0000",
])("%s counts as a readable PIN", (line) => {
  expect(hasPin(line)).toBe(true);
});

test.each([
  "<PIN: Owner>",
  'PIN "<PIN: Jaml4>"',
  'the PIN of the role "Owner"',
  "Opens 2 windows for the PIN",
  'PIN "<PIN: Owner>" and refund $10',
])("%s counts as no PIN", (line) => {
  expect(hasPin(line)).toBe(false);
});

test("no case holds a PIN, because everyone can read them", () => {
  const readable = globSync("specs/**/*.feature", { cwd: app }).flatMap((file) =>
    read(file)
      .split("\n")
      .flatMap((line, index) => (hasPin(line) ? [`${file}:${index + 1}`] : [])),
  );
  // Only the place, because the log of this test is public too.
  expect(readable, "write <PIN: Owner> instead").toEqual([]);
});
