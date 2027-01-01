// Compares our test cases with the public list of the Google Sheet, see docs/test-case-sheet.md.
// `mise run case:number APT zoom control` finds the number for a new case, and `mise run check` looks for numbers that stand for two cases.
import { globSync, readFileSync } from "node:fs";
import { join } from "node:path";

/** The tab "IDs", which the owner published on 2027-01-01. It holds only numbers and names, and the other tabs with the steps stay private. */
const address =
  "https://docs.google.com/spreadsheets/d/e/2PACX-1vSITKtn1wlmmXt_H82P4xVykrMV6N2ZFCVIjNspbKZ-1SaUUxRDYvWHn2ZpLhbXxcJoAGjs_yXfRve8/pub?gid=1229002&single=true&output=csv";

interface Row {
  /** Missing when nobody has given the case a number yet. */
  number?: string;
  name: string;
}

export const readSheet = (csv: string): Row[] =>
  csv
    .split(/\r?\n/)
    .slice(1)
    .flatMap((line) => {
      const [, number, quoted, plain = ""] =
        /^([A-Z]+-\d+)?,(?:"((?:[^"]|"")*)"|([^,]*))(?:,|$)/.exec(line) ?? [];
      const name = quoted?.replaceAll('""', '"') ?? plain;
      return name ? [{ ...(number && { number }), name }] : [];
    });

/** Every case by its number, also those that are a part of a journey. There, the comment has the name of the case itself. */
export function readNames(specs: string): Map<string, string> {
  const names = new Map<string, string>();
  for (const [, number = "", name = ""] of specs.matchAll(/^ *# - ([A-Z]+-\d+): (.+)/gm))
    names.set(number, name);
  for (const [, number = "", name = ""] of specs.matchAll(
    /^ *@([A-Z]+-\d+)\b.*\n *Scenario(?: Outline)?: *(.+)/gm,
  ))
    if (!names.has(number)) names.set(number, name);
  return names;
}

const small = new Set(
  "a all an and another are as at by can for from has in into is it its no not of off on one only or out same shows still that the their then to two up when with without".split(
    " ",
  ),
);
const wordsIn = (name: string) =>
  new Set((name.toLowerCase().match(/[\p{L}\d]+/gu) ?? []).filter((word) => !small.has(word)));
const shared = (one: string, other: string) => wordsIn(one).intersection(wordsIn(other)).size;

/** Two names of one case can differ, but they share a word. When they share none, the number stands for two cases. */
export const findClashes = (rows: Row[], names: Map<string, string>): string[] =>
  rows.flatMap(({ number = "", name }) => {
    const ours = names.get(number);
    return ours !== undefined && shared(name, ours) === 0
      ? [`${number} is "${ours}" in specs/, and "${name}" in the sheet.`]
      : [];
  });

/** One more than the highest number in both places, also of removed cases, because nobody uses a number twice. */
export function nextNumber(prefix: string, rows: Row[], names: Map<string, string>): number {
  const taken = [...rows.map(({ number = "" }) => number), ...names.keys()]
    .filter((number) => number.startsWith(`${prefix}-`))
    .map((number) => Number(number.slice(prefix.length + 1)));
  return Math.max(0, ...taken) + 1;
}

export const findSimilar = (words: string, rows: Row[]): Row[] =>
  rows
    .map((row) => ({ row, hits: shared(words, row.name) }))
    .filter(({ hits }) => hits > 0)
    .toSorted((a, b) => b.hits - a.hits)
    .slice(0, 10)
    .map(({ row }) => row);

async function loadSheet(): Promise<Row[]> {
  const answer = await fetch(address, { signal: AbortSignal.timeout(10_000) });
  const text = await answer.text();
  // Google answers with a page for people when the tab is not public any more.
  if (!answer.ok || !text.startsWith("ID,")) throw new Error(`Google answered ${answer.status}`);
  return readSheet(text);
}

if (import.meta.main) {
  const [wanted, ...words] = process.argv.slice(2);
  const prefix = wanted?.toUpperCase();
  const app = join(import.meta.dirname, "..");
  const specs = globSync("specs/**/*.feature", { cwd: app }).map((file) =>
    readFileSync(join(app, file), "utf8"),
  );
  const names = readNames(specs.join("\n"));
  try {
    const rows = await loadSheet();
    if (prefix) {
      for (const { number = "no number", name } of findSimilar(words.join(" "), rows))
        console.log(`Similar: ${number}, ${name}`);
      console.log(
        `The next number is ${prefix}-${nextNumber(prefix, rows, names)}. Take it only when no similar case is the same one.`,
      );
    } else {
      const clashes = findClashes(rows, names);
      for (const clash of clashes) console.error(clash);
      if (clashes.length > 0) {
        console.error(
          "The one that is newer needs another number: mise run case:number <prefix> <words>. When it is the same case, give both names a word in common.",
        );
        process.exitCode = 1;
      }
      const inSheet = new Set(rows.map(({ number }) => number));
      const missing = [...names].filter(([number]) => !inSheet.has(number));
      for (const [number, name] of missing)
        console.log(`Remind the person to add ${number}, "${name}", to the sheet.`);
    }
  } catch (error) {
    console.error(`Nobody could look into the sheet: ${String(error)}`);
    // Without the sheet, a number would be a guess. But the checks must not depend on Google.
    if (prefix) process.exitCode = 1;
  }
}
