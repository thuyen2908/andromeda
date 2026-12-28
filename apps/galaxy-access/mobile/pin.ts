import { around } from "./cover.ts";
import { middle, type Phone } from "./phone.ts";

const title = "ENTER PASSWORD";

/** Taps the PIN on the number pad, and confirms it. The video does not show the pad, because a key stays grey after a tap. */
export async function enterPin(app: Phone, pin: string): Promise<void> {
  await app.run({ extendedWaitUntil: { visible: title, timeout: 30_000 } });
  const screen = await app.screen();
  const keys = new Map(screen.filter(({ text }) => /^\d$/.test(text)).map((key) => [key.text, key]));
  // No message here may name a digit, or the place of a tap. So the error of Maestro is left out on purpose.
  if (keys.size !== 10) throw new Error(`The number pad has ${keys.size} digits instead of 10.`);
  const showAgain = app.cover(around([...keys.values()], 100));
  const taps = pin.split("").map((digit) => {
    const [x, y] = middle(keys.get(digit)!).map(Math.round);
    return { tapOn: { point: `${x},${y}` } };
  });
  await app.run(...taps).catch(() => {
    throw new Error("Could not tap the PIN on the number pad.");
  });
  await app.tapText("CONFIRM");
  await app.run({ extendedWaitUntil: { notVisible: title, timeout: 30_000 } });
  showAgain();
}
