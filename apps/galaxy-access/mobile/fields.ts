import { setTimeout as wait } from "node:timers/promises";

import { adb } from "./emulator.ts";
import { type Element, find, middle, type Phone } from "./phone.ts";

const isField = ({ kind }: Element) => kind.endsWith("EditText");

/** A text field has no name of its own. Its label lies in it, or on its upper edge. */
export function fieldOf(screen: Element[], label: string): Element {
  const [x, y] = middle(find(screen, label));
  const field = screen.find(
    (one) => isField(one) && one.left <= x && one.right >= x && one.top <= y + 20 && one.bottom >= y,
  );
  if (!field) throw new Error(`There is no field for "${label}".`);
  return field;
}

export async function fill(app: Phone, label: string, text: string): Promise<void> {
  await app.run({ assertVisible: label.replaceAll("*", "\\*") });
  await type(app, fieldOf(await app.screen(), label), text);
}

/** The search of a list has no label. It is the first field on the page. */
export async function search(app: Phone, text: string): Promise<void> {
  const field = (await app.screen()).find(isField);
  if (!field) throw new Error("There is no field for the search.");
  // The app keeps the search when it comes back to a list, and typing it again takes 15 seconds on GitHub.
  if (field.text === text) return;
  await type(app, field, text);
}

/** Ticks a box. It has no name, and stands to the left of its label. */
export async function tick(app: Phone, label: string): Promise<void> {
  const screen = await app.screen();
  const text = find(screen, label);
  const [, y] = middle(text);
  const box = screen
    .filter(({ clickable, top, bottom, right }) => clickable && top < y && bottom > y && right <= text.left)
    .toSorted((a, b) => b.right - a.right)
    .at(0);
  if (!box) throw new Error(`There is no box for "${label}".`);
  await app.tap(...middle(box));
}

/** With `adb`, because Maestro waits for animations before and after it types, which took 10 seconds for each field. */
async function type(app: Phone, field: Element, text: string): Promise<void> {
  await app.tap(...middle(field));
  await waitForKeyboard(app.device, true);
  if (field.text)
    await shell(app.device, "keyevent", "KEYCODE_MOVE_END", ...Array.from(field.text, () => "KEYCODE_DEL"));
  // The shell of the phone reads it, and `%s` is a space there.
  await shell(app.device, "text", `'${text.replaceAll("'", String.raw`'\''`).replaceAll(" ", "%s")}'`);
  // "Back" only hides the keyboard while it is open. Otherwise the app goes back a page.
  await shell(app.device, "keyevent", "KEYCODE_BACK");
  await waitForKeyboard(app.device, false);
}

const shell = (device: string, ...input: string[]) => adb("-s", device, "shell", "input", ...input);

async function waitForKeyboard(device: string, isOpen: boolean): Promise<void> {
  const end = Date.now() + 10_000;
  while (Date.now() < end) {
    // oxlint-disable no-await-in-loop -- looks again until it has changed
    const state = await adb("-s", device, "shell", "dumpsys", "input_method");
    if (state.includes("mInputShown=true") === isOpen) return;
    await wait(200);
    // oxlint-enable no-await-in-loop
  }
  throw new Error(`The keyboard did not ${isOpen ? "open" : "close"}.`);
}
