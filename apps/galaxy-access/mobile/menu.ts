import { find, middle, type Phone } from "./phone.ts";

/** Opens an entry of the menu at the top left, such as `["Back Office", "Tax"]`. */
export async function openFromMenu(app: Phone, path: string[]): Promise<void> {
  await openMenu(app);
  // It is below the list, so it is there wherever the list is scrolled to.
  await app.run({ assertVisible: "BUSINESS DATE" });
  for (const [index, name] of path.entries()) {
    const next = path[index + 1];
    // oxlint-disable no-await-in-loop -- each entry shows only after the one before
    await scrollTo(app, name, next !== undefined);
    // The menu can stay unfolded from the page before, and another tap would close it.
    const isUnfolded = next !== undefined && (await app.screen()).some(({ text }) => text === next);
    if (!isUnfolded) await app.tapText(name);
    // oxlint-enable no-await-in-loop
  }
}

/** Scrolls until the entry is there, and in the upper half when it unfolds, so that its own entries are there too. */
async function scrollTo(app: Phone, name: string, unfolds: boolean): Promise<void> {
  let before: number | undefined;
  for (let swipes = 0; swipes < 5; swipes++) {
    // oxlint-disable no-await-in-loop -- looks again after each swipe
    const screen = await app.screen();
    const top = screen.find(({ text }) => text === name)?.top;
    const isHighEnough = !unfolds || (top ?? 0) < Math.max(...screen.map(({ bottom }) => bottom)) / 2;
    // The list can also be at its end.
    if (top !== undefined && (isHighEnough || top === before)) return;
    before = top;
    // Starts inside the list, because the part with the name of the store below it does not move.
    await app.run({ swipe: { start: "15%,65%", end: "15%,25%" } });
    // oxlint-enable no-await-in-loop
  }
}

async function openMenu(app: Phone): Promise<void> {
  // The button has no name. It is the first one on the left, in the row of "BALANCE".
  const screen = await app.screen();
  const balance = find(screen, "BALANCE");
  const [, y] = middle(balance);
  const [menu] = screen
    .filter(({ clickable, top, bottom, right }) => clickable && top < y && bottom > y && right < balance.left)
    .toSorted((a, b) => a.left - b.left);
  if (!menu) throw new Error("There is no button for the menu at the top left.");
  await app.tap(...middle(menu));
}
