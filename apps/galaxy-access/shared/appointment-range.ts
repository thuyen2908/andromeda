export function earliestSearchDate(end: number): number {
  const through = new Date(end);
  const year = through.getUTCFullYear();
  const month = through.getUTCMonth();
  const lastDay = new Date(Date.UTC(year, month, 0)).getUTCDate();
  return Date.UTC(year, month - 1, Math.min(lastDay, through.getUTCDate()));
}
