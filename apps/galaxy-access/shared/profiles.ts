/**
 * Minutes after the activation. `globalTimeout` in playwright.config.ts stops every run earlier, except on GitHub, where runs with the same profile wait for each other.
 * So a profile that is taken for longer was left behind by a run that could not clean up.
 */
const longestRun = 30;

interface Taken<T> {
  profile: T;
  takenAt: Date;
}

/** Chooses a profile when none is free: the oldest one, but never one that a run can still use. */
export function leftBehind<T>(taken: Taken<T>[], now = new Date()): T {
  const [oldest] = taken.toSorted((a, b) => a.takenAt.getTime() - b.takenAt.getTime());
  if (!oldest)
    throw new Error("The test store has none of the POS profiles in POS_PROFILES. Check the names there.");
  const minutes = (now.getTime() - oldest.takenAt.getTime()) / 60_000;
  if (minutes > longestRun) return oldest.profile;
  throw new Error(
    `Other runs use all ${taken.length} POS profiles. Try again in ${Math.ceil(longestRun - minutes)} minutes.`,
  );
}
