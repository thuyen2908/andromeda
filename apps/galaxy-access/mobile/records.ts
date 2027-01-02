import { RecordNames } from "../shared/record-names.ts";
import { search } from "./fields.ts";
import { type Element, middle, type Phone } from "./phone.ts";

const emptyList = "No rows|No results found\\.";

/** The records that a case makes in the Back Office. */
export class Records extends RecordNames {
  readonly #app: Phone;
  readonly #left = new Map<string, () => Promise<void>>();

  constructor(app: Phone) {
    super();
    this.#app = app;
  }

  /** Call it before the record is saved. `openList` opens its page from the home page. */
  willMake(name: string, openList: () => Promise<void>): void {
    this.#left.set(this.nameOf(name), openList);
  }

  async search(name: string): Promise<void> {
    await search(this.#app, this.nameOf(name));
  }

  /** What the list shows in the row of a record, such as "Auto Position Xkqzab | $0.00 | $0.00". */
  async textOf(name: string): Promise<string> {
    const { row } = await this.#find(this.nameOf(name));
    return row.text;
  }

  /** Opens it for a change. */
  async edit(name: string): Promise<void> {
    const { buttons } = await this.#find(this.nameOf(name));
    await this.#app.tap(...middle(buttons.at(-2)!));
  }

  async delete(name: string): Promise<void> {
    await this.#delete(this.nameOf(name));
  }

  async isGone(name: string): Promise<void> {
    await this.#isGone(this.nameOf(name));
  }

  /** Deletes what is still there, for example after a failed case. */
  async cleanUp(openHome: () => Promise<void>): Promise<void> {
    for (const [unique, openList] of this.#left) {
      // oxlint-disable no-await-in-loop -- there is only one phone
      await openHome();
      await openList();
      // A list that still loads also says that it has no rows.
      await this.#app.run({ extendedWaitUntil: { visible: ".* \\| .*", timeout: 30_000 } });
      await search(this.#app, unique);
      await this.#app.run({ assertVisible: `${emptyList}|${rowOf(unique)}` });
      if ((await this.#app.screen()).some(({ text }) => isRowOf(unique, text))) await this.#delete(unique);
      await this.#isGone(unique);
      // oxlint-enable no-await-in-loop
    }
  }

  /** The buttons of a row have no names. They stand in its "Actions": edit is second to last, and delete is last. */
  async #find(unique: string): Promise<{ row: Element; buttons: Element[] }> {
    await this.#app.run({ assertVisible: rowOf(unique) });
    const screen = await this.#app.screen();
    const row = screen.find(({ text }) => isRowOf(unique, text));
    const actions = screen.find(({ text }) => text === "Actions");
    if (!row || !actions) throw new Error(`The list does not show ${unique} with its buttons.`);
    const buttons = screen
      .filter(({ clickable, top, bottom, left }) => {
        const y = (top + bottom) / 2;
        return clickable && y > row.top && y < row.bottom && left > actions.left - 100;
      })
      .toSorted((a, b) => a.left - b.left);
    if (buttons.length < 2) throw new Error(`The row of ${unique} has ${buttons.length} buttons.`);
    return { row, buttons };
  }

  async #delete(unique: string): Promise<void> {
    const { buttons } = await this.#find(unique);
    await this.#app.tap(...middle(buttons.at(-1)!));
    await this.#app.run({ assertVisible: "DELETE CONFIRMATION" });
    await this.#app.tapText("DELETE");
  }

  async #isGone(unique: string): Promise<void> {
    await this.#app.run({ assertVisible: emptyList }, { assertNotVisible: rowOf(unique) });
    this.#left.delete(unique);
  }
}

// The search field has the name too, but without the other columns.
const rowOf = (unique: string) => `(.* \\| )?${unique} \\| .*`;
const isRowOf = (unique: string, text: string) => new RegExp(`^${rowOf(unique)}$`, "s").test(text);
