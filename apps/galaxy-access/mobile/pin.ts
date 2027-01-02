import { around } from "./cover.ts";
import { middle, type Phone, tapAt } from "./phone.ts";

const title = "^(?:ENTER )?PASSWORD$";

/** Taps the PIN on the number pad, and confirms it. The video does not show the pad, because a key stays grey after a tap. */
export async function enterPin(app: Phone, pin: string, opened?: string): Promise<void> {
  await app.run({ extendedWaitUntil: { visible: title, timeout: 30_000 } });
  const screen = await app.screen();
  const keys = new Map(screen.filter(({ text }) => /^\d$/.test(text)).map((key) => [key.text, key]));
  // No message here may name a digit, or the place of a tap. So the error of `adb` is left out on purpose.
  if (keys.size !== 10) throw new Error(`The number pad has ${keys.size} digits instead of 10.`);
  const showAgain = app.cover(around([...keys.values()], 100));
  for (const [index, digit] of pin.split("").entries()) {
    // oxlint-disable no-await-in-loop -- like a person: waits for the star of a digit before the next one, or the app loses some
    await tapAt(app.device, ...middle(keys.get(digit)!)).catch(() => {
      throw new Error("Could not tap the PIN on the number pad.");
    });
    const stars = `\\*{${index + 1}}`;
    await app.run({ extendedWaitUntil: { visible: stars, timeout: 5000 } }).catch((error: unknown) => {
      // Something else than a missing star, such as no answer. This command holds no secret, so its error may be shown.
      if (!String(error).includes("Assertion is false")) throw error;
      throw new Error(`After ${index + 1} of ${pin.length} taps, the app does not show ${index + 1} digits.`);
    });
    // oxlint-enable no-await-in-loop
  }
  await app.tapText("CONFIRM");
  await app.run({
    extendedWaitUntil: { ...(opened ? { visible: opened } : { notVisible: title }), timeout: 30_000 },
  });
  showAgain();
}
