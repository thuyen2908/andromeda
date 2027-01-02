import { adb } from "./emulator.ts";
import { waitForText } from "./menu.ts";
import { find, middle, type Element, type Phone } from "./phone.ts";
import { enterPin } from "./pin.ts";

export async function dailyTask(app: Phone, name: string): Promise<void> {
  await app.tapText("FUNCTIONS");
  await app.tapText(name);
}

export async function isInQueue(app: Pick<Phone, "device" | "screen">, name: string): Promise<boolean> {
  const deadline = Date.now() + 12_000;
  let screen = await app.screen();
  const queueTop = find(screen, "NAILS").bottom;
  const queueBottom = Math.max(...screen.map(({ bottom }) => bottom));
  const x = middle(find(screen, "HAIR"))[0];
  const y1 = queueTop + (queueBottom - queueTop) * 0.15;
  const y2 = queueTop + (queueBottom - queueTop) * 0.8;
  const swipe = async (from: number, to: number) => {
    await adb(
      "-s",
      app.device,
      "shell",
      "input",
      "swipe",
      x.toFixed(0),
      from.toFixed(0),
      x.toFixed(0),
      to.toFixed(0),
      "550",
    );
  };
  const cards = () => screen.filter(({ text }) => /^#\d+ /.test(text));
  const position = () => JSON.stringify(cards().map(({ text, top }) => [text, top]));
  const goToTop = async () => {
    const visited = new Set<string>();
    while (cards().length && !cards().some(({ text, top }) => text.startsWith("#1 ") && top >= queueTop)) {
      const current = position();
      if (visited.has(current) || Date.now() >= deadline) break;
      visited.add(current);
      // oxlint-disable no-await-in-loop -- each swipe depends on the list position
      await swipe(y1, y2);
      screen = await app.screen();
      // oxlint-enable no-await-in-loop
    }
  };
  await goToTop();
  const visited = new Set<string>();
  try {
    for (;;) {
      if (cards().some(({ text }) => text.replace(/^#\d+ /, "") === name)) return true;
      const current = position();
      if (visited.has(current) || cards().length === 0) return false;
      if (Date.now() >= deadline) throw new Error("Timed out inspecting the home queue.");
      visited.add(current);
      // oxlint-disable no-await-in-loop -- inspect each page before advancing
      await swipe(y2, y1);
      screen = await app.screen();
      // oxlint-enable no-await-in-loop
    }
  } finally {
    await goToTop();
  }
}

export async function verifyQueue(
  app: Pick<Phone, "device" | "screen">,
  name: string,
  present: boolean,
): Promise<void> {
  const deadline = Date.now() + 12_000;
  do {
    try {
      // oxlint-disable-next-line no-await-in-loop -- the queue may update while a scan is in progress
      if ((await isInQueue(app, name)) === present) return;
    } catch (error) {
      if (Date.now() >= deadline) throw error;
      continue;
    }
  } while (Date.now() < deadline);
  throw new Error(`Expected the employee to be ${present ? "in" : "absent from"} the home queue.`);
}

export async function clockOut(app: Phone, name: string, pin: string): Promise<void> {
  await submitClockOut(app, pin);
  await verifyQueue(app, name, false);
}

export async function submitClockOut(app: Phone, pin: string): Promise<void> {
  await dailyTask(app, "Clock Out");
  await enterPin(app, pin);
  await app.run({ extendedWaitUntil: { visible: "^NAILS$|^NOTIFICATION$", timeout: 30_000 } });
  if (await dismissMissingPrinter(app, await app.screen())) await waitForText(app, "NAILS");
}

export async function dismissMissingPrinter(app: Phone, screen: Element[]): Promise<boolean> {
  if (!screen.some(({ text }) => text === "Print failed: No USB printer found")) return false;
  await app.tap(...middle(find(screen, "OK")));
  return true;
}

export async function clockIn(app: Phone, name: string, pin: string): Promise<void> {
  if (await isInQueue(app, name)) await clockOut(app, name, pin);
  await dailyTask(app, "Clock In");
  await enterPin(app, pin);
}

export async function openClockInOthers(app: Phone, pin: string): Promise<void> {
  await dailyTask(app, "Clock In Others");
  await enterPin(app, pin);
  await waitForText(app, "Clock In Others");
}

export async function clockInOther(app: Phone, name: string): Promise<void> {
  const field = (await app.screen()).find(({ kind }) => kind.endsWith("EditText"));
  if (!field) throw new Error("Clock In Others has no search field.");
  await app.tap(...middle(field));
  await app.run({ inputText: name }, { pressKey: "Back" });
  await waitForText(app, "CLOCK IN");
  const screen = await app.screen();
  const header = find(screen, "Nick Name");
  const matches = screen.filter(
    ({ text, top, right }) => text === name && top >= header.bottom && right < field.left,
  );
  const buttons = screen.filter(
    ({ text, top, bottom }) =>
      text === "CLOCK IN" &&
      matches.some((candidate) => {
        const [, y] = middle(candidate);
        return top <= y && bottom > y;
      }),
  );
  const [button] = buttons;
  if (buttons.length !== 1 || !button)
    throw new Error("Could not identify the selected employee's Clock In button.");
  await app.tap(...middle(button));
}
