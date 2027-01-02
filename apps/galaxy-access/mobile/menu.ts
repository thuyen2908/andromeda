import { find, middle, type Phone } from "./phone.ts";

/** Opens an entry of the menu at the top left, such as `["Back Office", "Tax"]`. */
export async function openFromMenu(app: Phone, path: string[]): Promise<void> {
  await openMenu(app);
  for (const [index, name] of path.entries()) {
    const next = path[index + 1];
    // oxlint-disable no-await-in-loop -- each entry shows only after the one before
    await app.run({ scrollUntilVisible: { element: name, direction: "DOWN" } });
    // The menu can stay unfolded from the page before, and another tap would close it.
    const isUnfolded = next !== undefined && (await app.screen()).some(({ text }) => text === next);
    if (!isUnfolded) await app.tapText(name);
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
