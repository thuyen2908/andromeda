type Attendance = { id: string; clockOutDt: string | null };

export function changedAttendance(
  before: ReadonlyMap<string, string | null>,
  after: readonly Attendance[],
): Attendance {
  const added = after.filter(({ id }) => !before.has(id));
  const matches =
    added.length > 0 ? added : after.filter(({ id, clockOutDt }) => before.get(id) !== clockOutDt);
  const [entry] = matches;
  if (matches.length !== 1 || !entry?.id)
    throw new Error("Expected exactly one new or updated timesheet entry.");
  return entry;
}
