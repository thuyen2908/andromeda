import { dailyTask, dismissMissingPrinter } from "./clock.ts";
import { adb } from "./emulator.ts";
import { enterProtectedPagePin, openProtectedPage, waitForText } from "./menu.ts";
import { find, middle, type Element, type Phone } from "./phone.ts";
import { closeOutTimes } from "./timesheet-times.ts";

const time = /(?:^|\s)(\d{1,2}:\d{2}(?::\d{2})?(?: [AP]M)?)$/i;

function rowOf(elements: Element[], item: Element): Element[] {
  const [, y] = middle(item);
  return elements.filter(({ top, bottom, text }) => text && top <= y && y < bottom);
}

export class Timesheet {
  readonly #app: Phone;
  #name = "";
  #older = new Set<string>();
  #open = "";
  #out = "";
  #inCloseOut = false;

  constructor(app: Phone) {
    this.#app = app;
  }

  async open(name: string, pin: string): Promise<void> {
    if (this.#inCloseOut) {
      await this.#app.run({ pressKey: "Back" });
      await waitForText(this.#app, "BALANCE");
      this.#inCloseOut = false;
    }
    this.#name = name;
    await openProtectedPage(this.#app, "Manager", "Timesheet", pin, "Nick Name");
    await this.#selectEmployee(name);
    await waitForText(this.#app, "Add New");
  }

  async rememberEntries(): Promise<void> {
    this.#older = new Set((await this.#entries()).map(({ key }) => key));
  }

  async deleteNewEntry(): Promise<void> {
    const deadline = Date.now() + 8_000;
    let remove: Element | undefined;
    do {
      // oxlint-disable-next-line no-await-in-loop -- the refreshed attendance rows may not be rendered yet
      const added = (await this.#entries()).filter(({ key }) => !this.#older.has(key));
      if (added.length > 1) break;
      remove = added[0]?.remove;
    } while (!remove && Date.now() < deadline);
    if (!remove) throw new Error("Could not identify a single new timesheet row to delete.");
    await this.#app.tap(...middle(remove));
    await waitForText(this.#app, "Delete Confirmation");
    await this.#app.tapText("OK");
  }

  async addEntry(rate: number): Promise<void> {
    await this.#app.tapText("Add New");
    await this.#app.run({
      extendedWaitUntil: { visible: "(?i)^Create New Timesheet for .+$", timeout: 30_000 },
    });
    const screen = await this.#app.screen();
    const title = screen.find(({ text }) => /^Create New Timesheet for /i.test(text));
    const cancel = find(screen, "Cancel");
    if (!title) throw new Error("The new attendance form has no title.");
    const [field] = screen
      .filter(
        ({ kind, right, top, bottom }) =>
          kind.endsWith("EditText") && right <= cancel.right && top >= title.bottom && bottom <= cancel.top,
      )
      .toSorted((a, b) => a.top - b.top || a.left - b.left);
    if (!field) throw new Error("The new attendance form has no editable rate field.");
    await this.#app.tap(...middle(field));
    await this.#app.run({ eraseText: 20 }, { inputText: String(rate) }, { pressKey: "Back" });
    await this.#app.tapText("Save");
  }

  async rememberOpenEntry(): Promise<void> {
    const deadline = Date.now() + 8_000;
    do {
      // oxlint-disable-next-line no-await-in-loop -- attendance can arrive after the employee is selected
      const open = (await this.#entries()).filter(({ times }) => times.length === 1);
      if (open.length === 1 && open[0]?.times[0]) {
        this.#open = open[0].times[0];
        return;
      }
    } while (Date.now() < deadline);
    throw new Error("Expected exactly one open timesheet entry.");
  }

  async openCloseOut(pin: string): Promise<void> {
    await dailyTask(this.#app, "Close Out");
    await enterProtectedPagePin(this.#app, pin, "Clock Out All");
    await waitForText(this.#app, "Close Out");
    this.#inCloseOut = true;
  }

  async clockOut(name: string): Promise<void> {
    this.#name = name;
    const seen = new Set<string>();
    for (;;) {
      // oxlint-disable-next-line no-await-in-loop -- inspect this page before scrolling the table again
      const screen = await this.#app.screen();
      const row = this.#closeOutRow(screen, "Clock Out");
      const button = row?.find(({ text }) => text === "Clock Out");
      if (button) {
        // oxlint-disable-next-line no-await-in-loop -- the matching action is visible on this page
        await this.#app.tap(...middle(button));
        return;
      }
      const header = find(screen, "Name");
      const actions = screen.filter(
        ({ text, top }) => (text === "Clock Out" || text === "Clock Back In") && top >= header.bottom,
      );
      const listBottom = Math.max(...actions.map(({ bottom }) => bottom));
      const position = JSON.stringify(
        screen.filter(({ top }) => top >= header.bottom).map(({ text, top }) => [text, top]),
      );
      if (seen.has(position) || !Number.isFinite(listBottom) || listBottom <= header.bottom) {
        const range = screen.find(({ text }) => /^\d+\s*[-–]\s*\d+ of \d+$/.test(text));
        const counts = range?.text.match(/\d+/g);
        if (!range || !counts || Number(counts[1]) >= Number(counts[2])) {
          throw new Error("The borrowed employee was not found in the Close Out list.");
        }
        const [, y] = middle(range);
        const [next] = screen
          .filter(
            ({ clickable, left, top, bottom }) => clickable && left >= range.right && top <= y && y < bottom,
          )
          .toSorted((a, b) => b.left - a.left);
        if (!next) throw new Error("Close Out has no next page button.");
        // oxlint-disable no-await-in-loop -- each page starts after the previous one is exhausted
        await this.#app.tap(...middle(next));
        await this.#app.run({ extendedWaitUntil: { notVisible: range.text, timeout: 8_000 } });
        // oxlint-enable no-await-in-loop
        seen.clear();
        continue;
      }
      seen.add(position);
      const [x] = middle(header);
      const height = listBottom - header.bottom;
      // oxlint-disable-next-line no-await-in-loop -- the table only exposes the currently visible rows
      await adb(
        "-s",
        this.#app.device,
        "shell",
        "input",
        "swipe",
        x.toFixed(0),
        (header.bottom + height * 0.85).toFixed(0),
        x.toFixed(0),
        (header.bottom + height * 0.15).toFixed(0),
        "550",
      );
    }
  }

  async rememberCloseOutTime(): Promise<void> {
    const deadline = Date.now() + 12_000;
    do {
      // oxlint-disable no-await-in-loop -- wait for this employee's row, not another employee's action
      const screen = await this.#app.screen();
      if (await dismissMissingPrinter(this.#app, screen)) continue;
      // oxlint-enable no-await-in-loop
      const row = this.#closeOutRow(screen, "Clock Back In");
      const [clockIn, clockOut, ...others] = closeOutTimes(
        (row ?? []).toSorted((a, b) => a.left - b.left).map(({ text }) => text),
      );
      if (clockIn === this.#open && clockOut && others.length === 0) {
        this.#out = clockOut;
        return;
      }
    } while (Date.now() < deadline);
    throw new Error("Close Out did not show both times and Clock Back In for the borrowed employee.");
  }

  async checkCloseOutTime(): Promise<void> {
    if (!this.#out) throw new Error("Timesheet did not show the clock-out time from Close Out.");
    const deadline = Date.now() + 8_000;
    do {
      // oxlint-disable-next-line no-await-in-loop -- attendance may refresh after the Timesheet opens
      const entries = await this.#entries();
      const matches = entries.filter(({ times }) => times[0] === this.#open && times[1] === this.#out);
      if (matches.length === 1) return;
      if (matches.length > 1) break;
    } while (Date.now() < deadline);
    throw new Error("Timesheet did not show the clock-out time from Close Out.");
  }

  async #entries() {
    const screen = await this.#app.screen();
    const actions = find(screen, "Actions");
    return screen.flatMap((row) => {
      const [name, , clockIn, clockOut] = row.text.split(" | ");
      if (name !== this.#name || !clockIn || !clockOut || row.top <= actions.bottom) return [];
      const times = [clockIn, clockOut].flatMap((cell) => time.exec(cell)?.[1] ?? []);
      if (times.length === 0) return [];
      const [, y] = middle(row);
      const buttons = screen
        .filter(
          ({ clickable, left, right, top, bottom }) =>
            clickable &&
            left >= actions.left - (actions.right - actions.left) &&
            right <= row.right &&
            top <= y &&
            y < bottom,
        )
        .toSorted((a, b) => a.left - b.left);
      return [{ key: row.text, times, remove: buttons.length === 2 ? buttons[1] : undefined }];
    });
  }

  #closeOutRow(screen: Element[], action: string): Element[] | undefined {
    const matches = screen
      .filter(({ text }) => text === this.#name)
      .map((item) => rowOf(screen, item))
      .filter((row) => row.some(({ text }) => text === action));
    const [row] = matches;
    return matches.length === 1 ? row : undefined;
  }

  async #selectEmployee(name: string): Promise<void> {
    const screen = await this.#app.screen();
    const { left: tableLeft } = find(screen, "Nick Name");
    const [field, ...others] = screen.filter(
      ({ kind, right }) => kind === "android.widget.EditText" && right <= tableLeft,
    );
    if (!field || others.length > 0)
      throw new Error("Could not identify the employee search field on Timesheet.");
    await this.#app.tap(...middle(field));
    await this.#app.run({ inputText: name }, { pressKey: "Back" });
    const results = (await this.#app.screen()).filter(
      ({ text, left, top }) => text === name && left < tableLeft && top >= field.bottom,
    );
    const [result] = results;
    if (!result || results.length !== 1)
      throw new Error("Could not identify a single employee search result on Timesheet.");
    await this.#app.tap(...middle(result));
  }
}
