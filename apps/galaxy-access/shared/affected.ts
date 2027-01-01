// Finds the cases that a pull request can break. The rules: docs/decisions/where-tests-run.md#what-a-pull-request-runs
// It runs before any package is installed, so it reads the files itself. When it is not sure, it takes more cases and not fewer.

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

/** Nobody has automated these yet, so they cannot run. */
const isReady = (tags: string) => !/@todo\b/.test(tags);

/** The tags of each case, such as "@APT-11 @web @android". */
export const readCases = (texts: string[]): string[] =>
  texts
    .flatMap((text) => casesOf(text).cases)
    .flatMap(tagsOf)
    .filter(isReady);

/** Without comments, because nobody runs them. The ones above a case also stand at the end of the case before it. */
const withoutComments = (text: string) =>
  text
    .replaceAll(/^ *#.*$/gm, "")
    .replaceAll(/\n\s*\n/g, "\n")
    .trim();

/** The tags of the cases that are new or different since the branch it goes into. `before` reads a file from there. */
export function changedCases(specs: Map<string, string>, before: (file: string) => string): string[] {
  return [...specs].flatMap(([file, text]) => {
    const old = casesOf(before(file));
    const { top, cases } = casesOf(text);
    const oldCases = new Set(old.cases.map(withoutComments));
    return (
      cases
        // Something new above the first case counts for all of them.
        .filter(
          (one) => withoutComments(top) !== withoutComments(old.top) || !oldCases.has(withoutComments(one)),
        )
        .flatMap(tagsOf)
        .filter(isReady)
    );
  });
}

const everything = /^/;

/** The phrases that a step file has code for, such as `I open the log {string}`. */
export function phrasesOf(code: string): RegExp[] {
  const all = [...code.matchAll(/^(?:Given|When|Then|Step)\(\s*(?:"([^"\\]+)"|\/((?:[^/\\]|\\.)+)\/),/gm)];
  // One in another form, which would be missing here.
  if (all.length < [...code.matchAll(/^\s*(?:Given|When|Then|Step)\b.*\(/gm)].length) return [everything];
  return all.map(([, words, pattern]) => {
    if (words === undefined) return new RegExp(pattern ?? "");
    // `(s)` and `a/b` have a meaning in a phrase, and nobody here needs them yet.
    if (/[()/]/.test(words)) return everything;
    const parts = words.split(/\{(\w*)\}/);
    const text = parts.map((part, index) => {
      if (index % 2 === 0) return RegExp.escape(part);
      return part === "string" ? `(?:"[^"]*"|'[^']*')` : ".+";
    });
    return new RegExp(`^${text.join("")}$`);
  });
}

const stepsIn = (text: string) =>
  [...text.matchAll(/^ *(?:Given|When|Then|And|But|\*) +(.*?) *$/gm)].map(([, step = ""]) => step);

/** The tags of the cases that use a step of these files. `others` has the code of the other step files of the platform. */
function usersOf(files: string[], others: string[], specs: Iterable<string>): string[] {
  const phrases = files.flatMap(phrasesOf);
  const elsewhere = others.flatMap(phrasesOf);
  const isUsed = (step: string) => {
    const fits = (phrase: RegExp) => phrase.test(step);
    // A step that no file knows can be a phrase with a value from a table, such as `<name>`.
    return phrases.some(fits) || !elsewhere.some(fits);
  };
  return [...specs].flatMap((text) => {
    const { top, cases } = casesOf(text);
    return cases
      .filter((one) => [...stepsIn(top), ...stepsIn(one)].some(isUsed))
      .flatMap(tagsOf)
      .filter(isReady);
  });
}

const platforms = { web: "web", android: "mobile" };
const folderOf = (file: string) => file.split("/")[0] ?? "";
export type Platform = keyof typeof platforms;

export interface Repo {
  /** What the pull request changes, such as "apps/galaxy-access/web/fixtures.ts". */
  changed: string[];
  /** The files of the app, by their path in its folder, such as "specs/logs.feature". */
  specs: Map<string, string>;
  steps: Map<string, string>;
  /** Reads a file of the app from the branch that it goes into. Empty when it is not there. */
  before: (file: string) => string;
}

/** The tags of the cases that can break on each platform, or "all". */
export function affectedCases({ changed, specs, steps, before }: Repo): Record<Platform, string[] | "all"> {
  const files = changed
    .filter((file) =>
      /^(?:apps\/galaxy-access|packages\/pool)\/|^\.github\/workflows\/tests\.yml$/.test(file),
    )
    .filter((file) => !/\.md$|\.test\.ts$/.test(file))
    .map((file) => file.replace(/^apps\/galaxy-access\//, ""))
    .filter((file) => !/^specs\/.*\.feature$/.test(file));
  const isShared = files.some((file) => !Object.values(platforms).includes(folderOf(file)));
  const different = changedCases(specs, before);

  const on = (platform: Platform): string[] | "all" => {
    const own = files.filter((file) => folderOf(file) === platforms[platform]);
    if (isShared || own.some((file) => !file.endsWith(".steps.ts"))) return "all";
    const ofPlatform = [...steps].filter(([file]) => folderOf(file) === platforms[platform]);
    const code = (isChanged: boolean) =>
      ofPlatform.filter(([file]) => own.includes(file) === isChanged).map(([, text]) => text);
    const users = own.length > 0 ? usersOf(code(true), code(false), specs.values()) : [];
    return [...new Set([...different, ...users])];
  };
  return { web: on("web"), android: on("android") };
}
