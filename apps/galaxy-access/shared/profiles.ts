/** Every phone needs one of these, and all runs share them: GitHub, Devin and our own computers. See "Galaxy Portal" in overview.md. */
export const pool = Array.from({ length: 19 }, (_, index) => `POS-${index + 1}`);

/**
 * Minutes after the activation. `globalTimeout` in playwright.config.ts stops every run earlier.
 * So a profile that is taken for longer was left behind by a run that could not clean up.
 */
const longestRun = 45;

/**
 * The names of the pool in the order in which a run looks for a free one. Each run begins at another place,
 * because phones that start in the same moment would otherwise all want the same one.
 */
export function inOrder(first = Math.floor(Math.random() * pool.length)): string[] {
  const start = first % pool.length;
  return [...pool.slice(start), ...pool.slice(0, start)];
}

interface Taken<T> {
  profile: T;
  takenAt: Date;
}

/** The oldest profile that no run can still use, when there is one. */
export function leftBehind<T>(taken: Taken<T>[], now = new Date()): T | undefined {
  const [oldest] = taken.toSorted((a, b) => a.takenAt.getTime() - b.takenAt.getTime());
  if (!oldest) return undefined;
  const minutes = (now.getTime() - oldest.takenAt.getTime()) / 60_000;
  return minutes > longestRun ? oldest.profile : undefined;
}
