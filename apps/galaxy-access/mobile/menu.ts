import { find, middle, type Phone } from "./phone.ts";
import { enterPin } from "./pin.ts";

export async function openMenu(app: Phone): Promise<void> {
  const screen = await app.screen();
  const balance = find(screen, "BALANCE");
  const [, y] = middle(balance);
  const [menu] = screen
    .filter(({ clickable, top, bottom, right }) => clickable && top < y && bottom > y && right < balance.left)
    .toSorted((a, b) => a.left - b.left);
  if (!menu) throw new Error("There is no button for the menu at the top left.");
  await app.tap(...middle(menu));
}

export const exactText = (text: string): string => `^${text.replace(/[.*+?^$${}()|[\]\\]/g, "\\$&")}$`;

export async function waitForText(app: Phone, text: string): Promise<void> {
  await app.run({ extendedWaitUntil: { visible: exactText(text), timeout: 30_000 } });
}

export async function openProtectedPage(
  app: Phone,
  group: "Back Office" | "Manager",
  title: string,
  pin: string,
  opened?: string,
): Promise<void> {
  await openMenu(app);
  await waitForText(app, group);
  if (!(await app.screen()).some(({ text }) => text === title)) await app.tapText(group);
  await app.tapText(title);
  await enterProtectedPagePin(app, pin, opened);
  await waitForText(app, title);
  await app.run({ assertNotVisible: exactText(group) });
}

export async function enterProtectedPagePin(app: Phone, pin: string, opened?: string): Promise<void> {
  if (opened) {
    const prompt = /^(?:ENTER )?PASSWORD$/;
    await app.run({
      extendedWaitUntil: { visible: `${prompt.source}|${exactText(opened)}`, timeout: 30_000 },
    });
    const screen = await app.screen();
    if (screen.some(({ text }) => text === opened) && !screen.some(({ text }) => prompt.test(text))) return;
  }
  await enterPin(app, pin, opened ? exactText(opened) : undefined);
}
