import { randomInt } from "node:crypto";

/** Gives each record of a case a unique name, so that a case never touches data of another one. */
export class RecordNames {
  readonly #names = new Map<string, string>();

  /** The unique name for a name in the case, such as "Auto Item Xkqzab" for "Auto Item". */
  nameOf(name: string): string {
    const known = this.#names.get(name);
    if (known) return known;
    // Only letters, because the search for customers takes many digits for a phone number. And the app itself writes the first one large.
    // The last two are random, because two runs can ask in the same millisecond.
    const letters = (Date.now() * 26 ** 2 + randomInt(26 ** 2))
      .toString(26)
      .replaceAll(/./g, (digit) => String.fromCodePoint(97 + Number.parseInt(digit, 26)))
      .replace(/^./, (first) => first.toUpperCase());
    const unique = `${name} ${letters}`;
    this.#names.set(name, unique);
    return unique;
  }

  /** Puts the unique names into a text, such as a message of the app. */
  fill(text: string): string {
    return [...this.#names].reduce((filled, [name, unique]) => filled.replaceAll(name, unique), text);
  }
}

/** Numbers from 555-0100 to 555-0199 belong to nobody, so no message can reach a person. */
export function phoneOfNobody(): string {
  return `48055501${String(Date.now() % 100).padStart(2, "0")}`;
}
