/** The words of `--only`, such as "APT, LOG-3". They go into a pattern and a command, so nothing else gets through. */
export function wordsOf(only: string): string[] {
  const words = only
    .split(/[\s,]+/)
    .filter(Boolean)
    .map((word) => word.replace(/^@/, ""));
  const wrong = words.find((word) => !/^[\w-]+$/.test(word));
  if (wrong !== undefined || (only.trim() !== "" && words.length === 0)) {
    throw new Error(`"${wrong ?? only}" is no tag. Write them like this: APT, LOG-3`);
  }
  return words;
}

/** Finds the tags of a case. APT is every case of a feature, APT-1 is one case and never APT-11, and smoke is the tag @smoke. */
export const patternOf = (words: string[]): string => `@(?:${words.join("|")})(?:-\\d+)?(?![\\w:-])`;
