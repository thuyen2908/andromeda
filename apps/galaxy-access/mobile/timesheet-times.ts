const time = /(?:^|\s)(\d{1,2}:\d{2}(?::\d{2})?(?: [AP]M)?)$/i;

export function closeOutTimes(cells: string[]): string[] {
  return cells.flatMap((cell) => cell.split(" | ").flatMap((value) => time.exec(value)?.[1] ?? []));
}
