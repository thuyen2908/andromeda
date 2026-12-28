import { globSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { models } from "../ai/models.ts";

// The rules are in docs/writing-tests.md, and the table is in overview.md.
const app = resolve(import.meta.dirname, "..");
const read = (file: string) => readFileSync(join(app, file), "utf8");

const table = [...read("overview.md").matchAll(/^\| `[a-z-]+` \| `([A-Z]+)` \| (\d+) \|/gm)];
const nextFree = new Map(table.map(([, prefix = "", next]) => [prefix, Number(next)]));

const scenarios = globSync("specs/**/*.feature", { cwd: app }).flatMap((file) =>
  read(file)
    .split(/^(?= *@.*\n *Scenario)/m)
    .slice(1)
    .map((text) => ({
      name: /Scenario(?: Outline)?: *(.*)/.exec(text)?.[1] ?? "",
      // The tags of the scenario stay in front, because the tests below take the first one for its number.
      tags: [...text.matchAll(/^ *(@.*)\n *(?:Scenario|Examples)/gm)].flatMap(([, tags = ""]) =>
        tags.trim().split(/ +/),
      ),
    })),
);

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

test("every tag is one that we know, because a case with a wrong one would never run", () => {
  const known = [platform, /^@no-(?:web|android|windows|ios)$/, /^@[A-Z]+-\d+$/];
  const unknown = scenarios.flatMap(({ tags }) => tags.filter((tag) => !known.some((one) => one.test(tag))));
  expect(unknown).toEqual([]);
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
