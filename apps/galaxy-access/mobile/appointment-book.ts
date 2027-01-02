import { storeDayOnAndroid as day } from "../shared/store.ts";
import { type Element, find, middle, type Phone } from "./phone.ts";

const hourLabel = /^\d{2}:00 [AP]M$/;

export async function changeDay(app: Phone, side: "left" | "right", label = day(0)): Promise<void> {
  // The arrows have no names. They are the closest buttons on either side of the date.
  const screen = await app.screen();
  const date = find(screen, label);
  const [arrow] = screen
    .filter(({ clickable, top, bottom }) => clickable && top < date.bottom && bottom > date.top)
    // By their middle, because a long date such as "Wednesday Dec 30, 2026" reaches into the arrows.
    .filter((button) => (side === "left" ? middle(button)[0] < date.left : middle(button)[0] > date.right))
    .toSorted((a, b) => (side === "left" ? b.right - a.right : a.left - b.left));
  if (!arrow) throw new Error(`There is no button on the ${side} of ${date.text}.`);
  await app.tap(...middle(arrow));
}

export async function tapSlot(app: Phone, column: string, time: string): Promise<void> {
  await showColumn(app, column);
  await showHour(app, time);
  await tapVisibleSlot(app, column, time);
}

export async function showHour(app: Phone, time: string): Promise<Element[]> {
  const screen = await app.screen();
  if (screen.some(({ text }) => text === time)) return screen;
  const firstHour = screen.find(({ text }) => hourLabel.test(text));
  const direction = firstHour && hour(time) < hour(firstHour.text) ? "UP" : "DOWN";
  await app.run({ scrollUntilVisible: { element: time, direction, centerElement: true } });
  return app.screen();
}

export async function showColumn(app: Phone, column: string): Promise<void> {
  if ((await app.screen()).some(({ text }) => text === column)) return;
  const direction = column === "Any Technician" ? "LEFT" : "RIGHT";
  await app.run({
    scrollUntilVisible: { element: column, direction, centerElement: column !== "Any Technician" },
  });
}

function hour(label: string): number {
  return (Number(label.split(":")[0]) % 12) + (label.endsWith("PM") ? 12 : 0);
}

export function minuteY(screen: Element[], time: string, minutes: number): number {
  const row = find(screen, time);
  const adjacent = screen
    .filter(({ text, right }) => hourLabel.test(text) && Math.abs(right - row.right) < row.right - row.left)
    .find(({ text }) => Math.abs(hour(text) - hour(time)) === 1);
  if (!adjacent) throw new Error(`No neighboring hour row for ${time}.`);
  const y = middle(row)[1];
  const pixelsPerHour = Math.abs(middle(adjacent)[1] - y);
  return y + (pixelsPerHour * minutes) / 60;
}

export async function tapVisibleSlot(app: Phone, column: string, time: string): Promise<void> {
  // A slot is no element of its own, so it is found where its column and its row meet.
  const screen = await app.screen();
  const [x] = middle(find(screen, column));
  const [, y] = middle(find(screen, time));
  await app.tap(x, y);
}
