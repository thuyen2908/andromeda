// Says which parts a run on GitHub has: .github/workflows/tests.yml starts it before the tests, and `Run workflow` gives the choices.
import { execFileSync } from "node:child_process";
import { appendFileSync, globSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { affectedCases, changedCases, type Platform, readCases } from "./shared/affected.ts";
import { patternOf, wordsOf } from "./shared/cases.ts";

export interface Choice {
  /** One of the dropdown, such as "appointments (APT)", or "all cases". */
  feature: string;
  /** Free text, such as "APT, LOG-3". It counts instead of the feature. */
  cases: string;
  platform: string;
}
type Parts = Record<Platform, number>;
/** One job. Its name on GitHub is the platform and `part`, such as "web 2" or "android ai". */
interface Part {
  part: number | "ai";
  /** The end of `mise run test:`. */
  task: string;
  shard: string;
  only: string;
}
type Plan = Record<Platform, Part[]>;

const has = (tags: string, pattern: string) => new RegExp(pattern, "i").test(tags);
const isOn = (platform: string) => (tags: string) => has(tags, patternOf([platform]));
/** Also with a model behind it, such as `@web-ai:helium`. */
const isByAi = (platform: string) => (tags: string) => has(tags, `@${platform}-ai(?![\\w-])`);
const numbersOf = (cases: string[]) => [
  ...new Set(cases.flatMap((tags) => /@([A-Z]+-\d+)/.exec(tags)?.[1] ?? [])),
];

/** Never more parts than cases, so that no phone starts for nothing. */
const split = (platform: Platform, count: number, only: string): Part[] =>
  Array.from({ length: count }, (_, index) => ({
    part: index + 1,
    task: platform,
    shard: `${index + 1}/${count}`,
    only,
  }));
const aiPart = (platform: Platform, only: string): Part => ({
  part: "ai",
  task: `${platform}-ai`,
  shard: "1/1",
  only,
});

/** For "Run workflow". `cases` has the tags of each case, such as "@APT-11 @web @android". */
export function makePlan(cases: string[], choice: Choice, parts: Parts): Plan {
  const words = wordsOf(choice.cases || (/\((\w+)\)$/.exec(choice.feature)?.[1] ?? ""));
  const chosen = words.length > 0 ? cases.filter((tags) => has(tags, patternOf(words))) : cases;
  const only = words.join(",");
  const partsOf = (platform: Platform): Part[] => {
    if (!["all", platform].includes(choice.platform)) return [];
    const count = Math.min(chosen.filter(isOn(platform)).length, parts[platform]);
    const coded = split(platform, count, only);
    return chosen.some(isByAi(platform)) ? [...coded, aiPart(platform, only)] : coded;
  };
  const plan = { web: partsOf("web"), android: partsOf("android") };
  if (plan.web.length + plan.android.length === 0) {
    const prefixes = [...new Set(cases.flatMap((tags) => /@([A-Z]+)-\d+/.exec(tags)?.[1] ?? []))];
    throw new Error(
      `No case fits "${words.join(", ")}" on the platform "${choice.platform}". These have cases: ${prefixes.toSorted().join(", ")}. One case is APT-11.`,
    );
  }
  return plan;
}

/** So that a part takes about 15 minutes on Android. */
const casesInPart = 15;
/** The owner chose 7. Each one takes a phone and one of the 19 POS profiles, so two big runs fit at the same time. */
const mostParts = 7;

/**
 * For a pull request. It can also be empty, when nothing that runs has changed.
 * `different` has the cases that are new or changed. AI costs money, so there it does no others.
 */
export function planPullRequest(
  cases: string[],
  affected: Record<Platform, string[] | "all">,
  different: string[],
): Plan & { says: string } {
  const partsOf = (platform: Platform): Part[] => {
    const wanted = affected[platform];
    const coded = (wanted === "all" ? cases : wanted).filter(isOn(platform));
    const count = Math.min(Math.ceil(coded.length / casesInPart), mostParts);
    const byAi = numbersOf(different.filter(isByAi(platform))).join(",");
    const all = split(platform, count, wanted === "all" ? "" : numbersOf(coded).join(","));
    return byAi ? [...all, aiPart(platform, byAi)] : all;
  };
  const say = (platform: Platform, name: string): string => {
    const wanted = affected[platform];
    const total = numbersOf(cases.filter(isOn(platform))).length;
    const byAi = numbersOf(different.filter(isByAi(platform)));
    const ai = byAi.length > 0 ? ` With AI: ${byAi.join(", ")}.` : "";
    if (wanted === "all") return `${name}: all ${total} cases, because shared code has changed.${ai}`;
    const numbers = numbersOf(wanted.filter(isOn(platform)));
    if (numbers.length === 0)
      return `${name}: ${ai ? `no case with code.${ai}` : "no case, because nothing that runs there has changed."}`;
    const others = total - numbers.length;
    return others > 0
      ? `${name}: ${numbers.join(", ")}. This pull request cannot break the other ${others}, so they did not run.${ai}`
      : `${name}: all ${total} cases, because they use what has changed.${ai}`;
  };
  return {
    web: partsOf("web"),
    android: partsOf("android"),
    says: `${say("web", "Web")} ${say("android", "Android")}`,
  };
}

const git = (...args: string[]) =>
  execFileSync("git", args, { cwd: import.meta.dirname, encoding: "utf8", maxBuffer: 2 ** 26 });
const read = (pattern: string) =>
  new Map(
    globSync(pattern, { cwd: import.meta.dirname }).map((name) => [
      // On Windows, it has other slashes.
      name.replaceAll("\\", "/"),
      readFileSync(join(import.meta.dirname, name), "utf8"),
    ]),
  );

/** GitHub tests a pull request as it would be after the merge, so the first parent is the branch that it goes into. */
function readPullRequest(specs: Map<string, string>) {
  const old = new Set(
    git("ls-tree", "-r", "-z", "--name-only", "HEAD^1", "specs", "web", "mobile").split("\0"),
  );
  const before = (file: string) => (old.has(file) ? git("show", `HEAD^1:./${file}`) : "");
  // A file with a new name is two: the old one is gone, and the new one is there.
  const changed = git("diff", "-z", "--name-only", "--no-renames", "HEAD^1", "HEAD")
    .split("\0")
    .filter(Boolean);
  const steps = read("{web,mobile}/*.steps.ts");
  return {
    affected: affectedCases({ changed, specs, steps, before }),
    different: changedCases(specs, before),
  };
}

if (import.meta.main) {
  const specs = read("specs/**/*.feature");
  const cases = readCases([...specs.values()]);
  const { FEATURE, CASES, PLATFORM, WEB_PARTS, ANDROID_PARTS, PULL_REQUEST, GITHUB_OUTPUT } = process.env;
  try {
    let plan: Plan & { says?: string };
    if (PULL_REQUEST) {
      const { affected, different } = readPullRequest(specs);
      plan = planPullRequest(cases, affected, different);
    } else {
      const choice = { feature: FEATURE ?? "", cases: CASES ?? "", platform: PLATFORM || "all" };
      plan = makePlan(cases, choice, { web: Number(WEB_PARTS), android: Number(ANDROID_PARTS) });
    }
    const lines = `web=${JSON.stringify(plan.web)}\nandroid=${JSON.stringify(plan.android)}\nsays=${plan.says ?? ""}\n`;
    console.log(lines);
    if (GITHUB_OUTPUT) appendFileSync(GITHUB_OUTPUT, lines);
  } catch (error) {
    console.log(`::error::${error instanceof Error ? error.message : String(error)}`);
    process.exitCode = 1;
  }
}
