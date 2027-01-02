import { expect, type Locator, type Page } from "@playwright/test";

/** The records that a case makes in the Back Office. Each name is unique, so that a case never touches data of another one. */
export class Records {
  readonly #page: Page;
  readonly #names = new Map<string, string>();
  readonly #left = new Map<string, () => Promise<void>>();

  constructor(page: Page) {
    this.#page = page;
  }

  /** The unique name for a name in the case, such as "Auto Item Xkqzab" for "Auto Item". */
  nameOf(name: string): string {
    const known = this.#names.get(name);
    if (known) return known;
    // Only letters, because the search for customers takes many digits for a phone number. And the app itself writes the first one large.
    const letters = Date.now()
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

  /** Call it before the record is saved. `openList` opens its page from the home page. */
  willMake(name: string, openList: () => Promise<void>): void {
    this.#left.set(this.nameOf(name), openList);
  }

  row(name: string): Locator {
    return this.#page.getByRole("row").filter({ hasText: this.nameOf(name) });
  }

  /** What a list without any row says. The text depends on the list. */
  get emptyList(): Locator {
    return this.#page.getByText(/^(No rows|No results found\.)$/);
  }

  async search(name: string): Promise<void> {
    await this.#page.getByPlaceholder("Search").fill(this.nameOf(name));
  }

  async delete(name: string): Promise<void> {
    await this.#delete(this.nameOf(name));
  }

  /** Deletes what is still there, for example after a failed case. */
  async cleanUp(openHome: () => Promise<void>): Promise<void> {
    for (const [unique, openList] of this.#left) {
      // oxlint-disable no-await-in-loop -- there is only one page
      await openHome();
      await openList();
      // A list that still loads also says that it has no rows.
      // oxlint-disable-next-line playwright/no-nth-methods -- any record is enough
      await expect(this.#page.getByRole("menuitem", { name: "Edit" }).first()).toBeVisible();
      await this.#page.getByPlaceholder("Search").fill(unique);
      const row = this.#page.getByRole("row").filter({ hasText: unique });
      await expect(row.or(this.emptyList)).toBeVisible();
      if (await row.isVisible()) await this.#delete(unique);
      // oxlint-enable no-await-in-loop
    }
  }

  async #delete(unique: string): Promise<void> {
    const row = this.#page.getByRole("row").filter({ hasText: unique });
    await row.getByRole("menuitem", { name: "Delete" }).click();
    const dialog = this.#page.getByRole("dialog", { name: "Delete Confirmation" });
    await dialog.getByRole("button", { name: "Delete" }).click();
    await expect(dialog).toBeHidden();
    await expect(row).toBeHidden();
    this.#left.delete(unique);
  }
}
