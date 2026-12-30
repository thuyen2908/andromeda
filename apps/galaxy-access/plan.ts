// Says which parts a run on GitHub has: .github/workflows/tests.yml starts it before the tests, and `Run workflow` gives the choices.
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
interface Plan {
  only: string;
  web: number[];
  android: { part: number; profile: string }[];
}

const has = (tags: string, pattern: string) => new RegExp(pattern, "i").test(tags);

/** `cases` has the tags of each case, such as "@APT-11 @web @android". */
export function makePlan(cases: string[], choice: Choice, parts: Parts, pullRequest = 0): Plan {
  const words = wordsOf(choice.cases || (/\((\w+)\)$/.exec(choice.feature)?.[1] ?? ""));
  const chosen = words.length > 0 ? cases.filter((tags) => has(tags, patternOf(words))) : cases;
  /** Never more parts than cases, so that no phone starts for nothing. */
  const partsOf = (platform: keyof Parts) => {
    if (!["all", platform].includes(choice.platform)) return [];
    const count = chosen.filter((tags) => has(tags, patternOf([platform]))).length;
    return Array.from({ length: Math.min(count, parts[platform]) }, (_, index) => index + 1);
  };
  const plan = {
    only: words.join(","),
    web: partsOf("web"),
    // A POS profile works for one phone at a time, and GitHub has POS-1 to POS-5.
    // Parts and pull requests with the same one wait for each other.
    android: partsOf("android").map((part) => ({
      part,
      profile: `POS-${((pullRequest + part - 1) % 5) + 1}`,
    })),
  };
  if (plan.web.length + plan.android.length === 0) {
    const prefixes = [...new Set(cases.flatMap((tags) => /@([A-Z]+)-\d+/.exec(tags)?.[1] ?? []))];
    throw new Error(
      `No case fits "${words.join(", ")}" on the platform "${choice.platform}". These have cases: ${prefixes.toSorted().join(", ")}. One case is APT-11.`,
    );
  }
  return plan;
}

export const readCases = (): string[] =>
  globSync(join(import.meta.dirname, "specs/**/*.feature")).flatMap((file) =>
    [...readFileSync(file, "utf8").matchAll(/^\s*(@.+)$/gm)]
      .map(([, tags = ""]) => tags)
      // Nobody has automated these yet, so they cannot be chosen.
      .filter((tags) => !/@todo\b/.test(tags)),
  );

if (import.meta.main) {
  const { FEATURE, CASES, PLATFORM, WEB_PARTS, ANDROID_PARTS, PULL_REQUEST, GITHUB_OUTPUT } = process.env;
  const parts = PULL_REQUEST
    ? { web: 1, android: 1 }
    : { web: Number(WEB_PARTS), android: Number(ANDROID_PARTS) };
  const choice = { feature: FEATURE ?? "", cases: CASES ?? "", platform: PLATFORM || "all" };
  try {
    const { only, web, android } = makePlan(readCases(), choice, parts, Number(PULL_REQUEST));
    const isFull = !PULL_REQUEST && only === "" && choice.platform === "all";
    const lines = `full=${isFull ? "yes" : ""}\nonly=${only}\nweb=${JSON.stringify(web)}\nandroid=${JSON.stringify(android)}\n`;
    console.log(lines);
    if (GITHUB_OUTPUT) appendFileSync(GITHUB_OUTPUT, lines);
  } catch (error) {
    console.log(`::error::${error instanceof Error ? error.message : String(error)}`);
    process.exitCode = 1;
  }
}
