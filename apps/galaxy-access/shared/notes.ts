import { mkdirSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";
import { stripVTControlCharacters } from "node:util";

/** What the app shows for some seconds, such as "Technician not found". */
const message = "message of the app";

/**
 * Writes down what happened in a test: its steps, and what the app said in between.
 * A message of the app is gone after some seconds, so the screenshot at the end often misses it.
 * Anyone can read these notes on GitHub, so they never hold an address or a login.
 */
export class Notes {
  readonly #lines: { what: string; text: string; seconds: string }[] = [];
  readonly #start = Date.now();
  readonly #secrets: string[];

  constructor(secrets: string[]) {
    // The longest first, because a password can start with the username, and then its end would stay readable.
    this.#secrets = secrets.toSorted((a, b) => b.length - a.length);
  }

  keepPrivate(secret: string): void {
    if (!secret) return;
    this.#secrets.push(secret);
    this.#secrets.sort((a, b) => b.length - a.length);
  }

  add(what: string, text: string): void {
    const seconds = ((Date.now() - this.#start) / 1000).toFixed(1).padStart(5);
    const [firstLine = ""] = text.split("\n"); // The rest is only where in the code of the app.
    this.#lines.push({ what, text: firstLine, seconds });
  }

  /** On Android, we see the same message on several looks. */
  addMessage(text: string): void {
    const last = this.#lines.at(-1);
    if (!last || this.clean(last.text) !== this.clean(text)) this.add(message, text);
  }

  /**
   * Puts the last message of the app in front of an error, because it often is the reason, and a check says only what is missing.
   * Not one from before the last two steps, because that has nothing to do with the failure.
   */
  explain(error: { message?: string; stack?: string } | undefined): void {
    const steps = this.#lines.flatMap(({ what }, index) => (what === "step" ? index : []));
    const last = this.#lines.slice(steps.at(-2) ?? 0).findLast(({ what }) => what === message);
    if (!last || !error?.message) return;
    // The stack first, because JavaScript writes it when somebody reads it, and then with the new message.
    const { message: before, stack } = error;
    const after = `The app says: ${this.clean(last.text)}\n${before}`;
    error.message = after;
    if (stack) error.stack = stack.replace(before, () => after);
  }

  save(file: string, title: string, error: string): void {
    mkdirSync(dirname(file), { recursive: true });
    const lines = this.#lines.map(({ what, text, seconds }) => `${seconds} s  ${what}: ${this.clean(text)}`);
    writeFileSync(file, `${title}\n\n${lines.join("\n")}\n\n${this.clean(error)}\n`);
  }

  /** The text without addresses and logins, so that others may read it. */
  clean(text: string): string {
    let clean = stripVTControlCharacters(text).replaceAll(/\b(?:https?|wss?):\/\/[^\s"'<>)]+/g, "<address>");
    for (const secret of this.#secrets) clean = clean.replaceAll(secret, "<secret>");
    return clean;
  }
}
