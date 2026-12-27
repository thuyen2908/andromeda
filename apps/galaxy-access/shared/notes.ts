import { mkdirSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";
import { stripVTControlCharacters } from "node:util";

/**
 * Writes down what happened in a test: its steps, and what the app said in between.
 * A message of the app is gone after some seconds, so the screenshot at the end often misses it.
 * Anyone can read these notes on GitHub, so they never hold an address or a login.
 */
export class Notes {
  readonly #lines: string[] = [];
  readonly #start = Date.now();
  readonly #secrets: string[];

  constructor(secrets: string[]) {
    // The longest first, because a password can start with the username, and then its end would stay readable.
    this.#secrets = secrets.toSorted((a, b) => b.length - a.length);
  }

  add(what: string, text: string): void {
    const seconds = ((Date.now() - this.#start) / 1000).toFixed(1).padStart(5);
    const [firstLine = ""] = this.clean(text).split("\n"); // The rest is only where in the code of the app.
    this.#lines.push(`${seconds} s  ${what}: ${firstLine}`);
  }

  save(file: string, title: string, error: string): void {
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, `${title}\n\n${this.#lines.join("\n")}\n\n${this.clean(error)}\n`);
  }

  /** The text without addresses and logins, so that others may read it. */
  clean(text: string): string {
    let clean = stripVTControlCharacters(text).replaceAll(/\b(?:https?|wss?):\/\/[^\s"'<>)]+/g, "<address>");
    for (const secret of this.#secrets) clean = clean.replaceAll(secret, "<secret>");
    return clean;
  }
}
