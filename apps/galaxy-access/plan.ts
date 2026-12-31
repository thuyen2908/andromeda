// Says which parts a run on GitHub has: .github/workflows/tests.yml starts it before the tests, and `Run workflow` gives the choices.
import { execFileSync } from "node:child_process";
import { appendFileSync, globSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { patternOf, wordsOf } from "./shared/cases.ts";

export interface Choice {
  /** One of the dropdown, such as "appointments (APT)", or "all cases". */
  feature: string;
  /** Free text, such as "APT, LOG-3". It counts instead of the feature. */
  cases: string;
  platform: string;
}
interface Parts {
  web: number;
  android: number;
}
/** One job. Its name on GitHub is the platform and `part`, such as "web 2" or "android ai". */
interface Part {
  part: number | "ai";
  /** The end of `mise run test:`. */
  task: string;
  shard: string;
  only: string;
}
interface Plan {
  only: string;
  web: Part[];
  android: (Part & { profile: string })[];
}

const has = (tags: string, pattern: string) => new RegExp(pattern, "i").test(tags);

/**
 * `cases` has the tags of each case, such as "@APT-11 @web @android".
 * `newOnes` has those that a pull request adds or changes. AI costs money, so there it does no others.
 */
export function makePlan(
  cases: string[],
  choice: Choice,
  parts: Parts,
  pullRequest = 0,
  newOnes: string[] = [],
): Plan {
  const words = wordsOf(choice.cases || (/\((\w+)\)$/.exec(choice.feature)?.[1] ?? ""));
  const chosen = words.length > 0 ? cases.filter((tags) => has(tags, patternOf(words))) : cases;
  const only = words.join(",");
  /** Never more parts than cases, so that no phone starts for nothing. */
  const partsOf = (platform: keyof Parts): Part[] => {
    if (!["all", platform].includes(choice.platform)) return [];
    const count = Math.min(chosen.filter((tags) => has(tags, patternOf([platform]))).length, parts[platform]);
    const coded = Array.from({ length: count }, (_, index) => ({
      part: index + 1,
      task: platform,
      shard: `${index + 1}/${count}`,
      only,
    }));
    // Also with a model behind it, such as `@web-ai:helium`.
    const ai = (pullRequest ? newOnes : chosen).filter((tags) => has(tags, `@${platform}-ai(?![\\w-])`));
    if (ai.length === 0) return coded;
    const numbers = [...new Set(ai.map((tags) => /@([A-Z]+-\d+)/.exec(tags)?.[1]))].join(",");
    return [
      ...coded,
      { part: "ai", task: `${platform}-ai`, shard: "1/1", only: pullRequest ? numbers : only },
    ];
  };
  const plan = {
    only,
    web: partsOf("web"),
    // A POS profile works for one phone at a time, and GitHub has POS-1 to POS-5.
    // Parts and pull requests with the same one wait for each other.
    android: partsOf("android").map((part, index) =>
      Object.assign(part, { profile: `POS-${((pullRequest + index) % 5) + 1}` }),
    ),
  };
  if (plan.web.length + plan.android.length === 0) {
    const prefixes = [...new Set(cases.flatMap((tags) => /@([A-Z]+)-\d+/.exec(tags)?.[1] ?? []))];
    throw new Error(
      `No case fits "${words.join(", ")}" on the platform "${choice.platform}". These have cases: ${prefixes.toSorted().join(", ")}. One case is APT-11.`,
    );
  }
  return plan;
}

/** The text of each case, and what stands above the first one, because that can have a `Background`. */
const casesOf = (text: string) => {
  const [top = "", ...cases] = text.split(/^(?= *@.*\n *Scenario)/m);
  return { top: top.trim(), cases: cases.map((one) => one.trim()) };
};

/** Tags above an `Examples` table count only for that table. So a case with several tables is here once for each. */
const tagsOf = (one: string): string[] => {
  const [own = ""] = one.split("\n");
  // Comments and empty lines can stand in between.
  const tables = [...one.matchAll(/^((?: *(?:[@#].*)?\n)*) *Examples:/gm)].map(([, above = ""]) =>
    (above.match(/^ *@.*/gm) ?? []).join(" "),
  );
  return (tables.length > 0 ? tables : [""]).map((tags) => `${own} ${tags}`.trim().replaceAll(/\s+/g, " "));
};

export const readCases = (texts: string[]): string[] =>
  texts
    .flatMap((text) => casesOf(text).cases)
    .flatMap(tagsOf)
    // Nobody has automated these yet, so they cannot be chosen.
    .filter((tags) => !/@todo\b/.test(tags));

/** The tags of the AI cases that are new or different since the branch it goes into. `before` reads a file from there. */
export function newAiCases(files: Map<string, string>, before: (file: string) => string): string[] {
  return [...files].flatMap(([file, text]) => {
    const old = casesOf(before(file));
    const { top, cases } = casesOf(text);
    return (
      cases
        // Something new above the first case counts for all of them.
        .filter((one) => top !== old.top || !old.cases.includes(one))
        .flatMap(tagsOf)
        .filter((tags) => /@\w+-ai\b/.test(tags))
    );
  });
}

const git = (...args: string[]) =>
  execFileSync("git", args, { cwd: import.meta.dirname, encoding: "utf8", maxBuffer: 2 ** 26 });

/** GitHub tests a pull request as it would be after the merge, so the first parent is the branch that it goes into. */
function readNewAiCases(files: Map<string, string>): string[] {
  const old = new Set(git("ls-tree", "-r", "--name-only", "HEAD^1", "specs").split("\n"));
  return newAiCases(files, (file) => (old.has(file) ? git("show", `HEAD^1:./${file}`) : ""));
}

if (import.meta.main) {
  const names = globSync("specs/**/*.feature", { cwd: import.meta.dirname });
  const files = new Map(
    names.map((name) => [name, readFileSync(join(import.meta.dirname, name), "utf8")] as const),
  );
  const { FEATURE, CASES, PLATFORM, WEB_PARTS, ANDROID_PARTS, PULL_REQUEST, GITHUB_OUTPUT } = process.env;
  const parts = PULL_REQUEST
    ? { web: 1, android: 1 }
    : { web: Number(WEB_PARTS), android: Number(ANDROID_PARTS) };
  const choice = { feature: FEATURE ?? "", cases: CASES ?? "", platform: PLATFORM || "all" };
  try {
    const { only, web, android } = makePlan(
      readCases([...files.values()]),
      choice,
      parts,
      Number(PULL_REQUEST || 0),
      PULL_REQUEST ? readNewAiCases(files) : [],
    );
    const isFull = !PULL_REQUEST && only === "" && choice.platform === "all";
    const lines = `full=${isFull ? "yes" : ""}\nonly=${only}\nweb=${JSON.stringify(web)}\nandroid=${JSON.stringify(android)}\n`;
    console.log(lines);
    if (GITHUB_OUTPUT) appendFileSync(GITHUB_OUTPUT, lines);
  } catch (error) {
    console.log(`::error::${error instanceof Error ? error.message : String(error)}`);
    process.exitCode = 1;
  }
}
