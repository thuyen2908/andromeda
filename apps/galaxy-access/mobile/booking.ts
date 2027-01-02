import { randomInt, randomUUID } from "node:crypto";

import { deleteBookingCustomer } from "../shared/customers.ts";
import { storeDayOnAndroid as day } from "../shared/store.ts";
import { changeDay, minuteY, showColumn, showHour, tapSlot, tapVisibleSlot } from "./appointment-book.ts";
import { adb } from "./emulator.ts";
import { find, middle, type Phone } from "./phone.ts";

interface Block {
  column: string;
  time: string;
  end: string;
  reason: string;
}

export class Booking {
  readonly #app: Phone;
  readonly #name = `Appt${randomUUID().replaceAll("-", "").slice(0, 12)}`;
  readonly #phone = `000${randomInt(10_000_000).toString().padStart(7, "0")}`;
  #customerSaved = false;
  #slot: { column: string; time: string } | undefined;
  #moveFrom: { column: string; time: string } | undefined;
  #block: Block | undefined;
  #copiedBlock: Block | undefined;

  constructor(app: Phone) {
    this.#app = app;
  }

  async create(column: string, time: string, services: string[], note: string): Promise<void> {
    const app = this.#app;
    await app.run({ assertVisible: day(1) });
    await tapSlot(app, column, time);
    await app.run({ assertVisible: "Create Appointment" });
    await app.tapText("Click Here To Add Customers");
    await this.#input("First Name *", this.#name);
    await this.#input("Cell Phone *", this.#phone);
    await this.#input("Notes", note);
    this.#customerSaved = true;
    await app.tapText("Save");
    await app.run({ assertVisible: this.#name }, { assertVisible: time });
    // oxlint-disable-next-line eslint/no-await-in-loop -- services go on the appointment in this order
    for (const service of services) await app.tapText(service);
    await this.confirmation("None", "Phone");
    await app.run({ assertVisible: `Time: ${time}` });
    this.#slot = { column, time };
    await app.tapText("SAVE");
    await app.run({ assertVisible: day(1) });
  }

  async #input(label: string, text: string): Promise<void> {
    const app = this.#app;
    await app.tapText(label);
    await adb(
      "-s",
      app.device,
      "shell",
      "input",
      "text",
      `'${text.replaceAll("'", "'\\''").replaceAll(" ", "%s")}'`,
    );
    await app.run({ pressKey: "Back" });
  }

  async select(inView = false): Promise<void> {
    const { column, time } = this.#requiredSlot();
    if (!(await this.hasTooltip())) {
      if (inView) await tapVisibleSlot(this.#app, column, time);
      else await tapSlot(this.#app, column, time);
    }
    await this.#app.run({ assertVisible: this.tooltipName() });
  }

  tooltipName(count?: number): string {
    return count === undefined ? `\\d+\\) ${this.#name}` : `${count}\\) ${this.#name}`;
  }

  async hasTooltip(): Promise<boolean> {
    const name = new RegExp(`^${this.tooltipName()}$`);
    return (await this.#app.screen()).some(({ text }) => name.test(text));
  }

  async addService(service: string): Promise<void> {
    await this.#app.tapText(service);
    await this.#app.tapText("SAVE");
    await this.#app.run({ assertVisible: day(1) });
  }

  async expectService(column: string, service: string): Promise<void> {
    if (this.#requiredSlot().column !== column) throw new Error(`Expected the booking in ${column}.`);
    await this.select();
    const serviceLabel = new RegExp(`^${RegExp.escape(service)} \\(.*\\)$`);
    const screen = await this.#app.screen();
    if (screen.some(({ text }) => serviceLabel.test(text))) return;
    const { time } = this.#requiredSlot();
    const end = screen.find(({ text }) => text.startsWith(`${time} - `))?.text.split(" - ")[1];
    if (end) {
      const minutes =
        (Number(end.split(":")[1]?.slice(0, 2)) - Number(time.split(":")[1]?.slice(0, 2)) + 60) % 60;
      const [x] = middle(find(screen, column));
      await this.#app.tap(x, minuteY(screen, time, minutes + 5));
      await this.#app.run({ assertVisible: this.tooltipName() }, { assertVisible: serviceLabel.source });
      return;
    }
    throw new Error(`The booking for ${column} does not show ${service}.`);
  }

  async move(column: string, time: string): Promise<void> {
    const source = this.#requiredSlot();
    await tapSlot(this.#app, source.column, source.time);
    await this.#app.run({ assertVisible: this.tooltipName() });
    await this.#app.tapText("Move");
    this.#moveFrom = this.#requiredSlot();
    this.#slot = { column, time };
    await tapSlot(this.#app, column, time);
    await this.#app.run(
      { assertVisible: "The appointment has been updated successfully!" },
      { assertNotVisible: "The appointment has been updated successfully!" },
    );
    await tapSlot(this.#app, column, time);
    await this.#app.run(
      { assertVisible: this.tooltipName() },
      { assertVisible: `^${RegExp.escape(time)} - .+$` },
    );
  }

  async block(column: string, start: string, end: string, reason: string): Promise<void> {
    const app = this.#app;
    await app.run({ assertVisible: day(1) });
    await app.tapText("BLOCK");
    await app.tapText("Technician *");
    if (!(await app.screen()).some(({ text }) => text === column))
      await app.run({ scrollUntilVisible: { element: column, direction: "DOWN" } });
    await app.tapText(column);
    await app.run({ pressKey: "Back" }, { assertVisible: column });
    await this.#blockTime("Start Time", start);
    await this.#blockTime("End Time", end);
    await app.run({ assertVisible: start }, { assertVisible: end });
    const uniqueReason = `${reason} ${this.#name.slice(-6)}`;
    await this.#input("Reason block", uniqueReason);
    this.#block = { column, time: start, end, reason: uniqueReason };
    await app.tapText("SAVE");
    await app.run({ assertVisible: "Blocked time has been saved successfully." });
  }

  async #blockTime(label: string, time: string): Promise<void> {
    await this.#app.tapText(label);
    const [digits, half] = time.split(" ");
    if (!digits || !half) throw new Error(`Invalid block time: ${time}`);
    const keypad = await this.#app.screen();
    for (const digit of digits.replace(":", "").padStart(4, "0")) {
      // oxlint-disable-next-line eslint/no-await-in-loop -- the keypad takes one digit at a time
      await this.#app.tap(...middle(find(keypad, digit)));
    }
    await this.#app.tapText(half);
    await this.#app.tapText("OK");
  }

  async selectBlock(column: string): Promise<void> {
    const block = this.#block;
    if (!block || block.column !== column) throw new Error(`No block was created for ${column}.`);
    await this.#selectBlock(block);
  }

  async copyAndDeleteBlock(column: string): Promise<void> {
    const original = this.#block;
    if (!original || original.column !== column) throw new Error(`No block was created for ${column}.`);
    const copy = { ...original, time: original.end };
    await this.#app.tapText("Copy");
    await this.#app.run({ assertVisible: "Appointment copied !" });
    // Paste before deleting the original: Android did not expose the copied block when pasting after deletion.
    this.#copiedBlock = copy;
    await tapSlot(this.#app, copy.column, copy.time);
    await this.#selectBlock(copy);
    await this.#deleteBlock(copy);
    await tapSlot(this.#app, copy.column, copy.time);
    await this.#app.run(
      { assertVisible: "Create Appointment" },
      { pressKey: "Back" },
      { assertVisible: day(1) },
    );
    await this.#selectBlock(original);
    await this.#deleteBlock(original);
  }

  async #selectBlock(block: Block): Promise<void> {
    await tapSlot(this.#app, block.column, block.time);
    const screen = await this.#app.screen();
    if (!screen.some(({ text }) => text === `Reason: ${block.reason}`))
      throw new Error(`The block for ${block.column} at ${block.time} does not show this run's reason.`);
  }

  async #deleteBlock(block: Block): Promise<void> {
    await this.#app.tapText("Delete");
    await this.#app.run({ assertVisible: "CONFIRM DELETE" });
    const dialog = await this.#app.screen();
    const matchesBlock = dialog.some(({ text }) => {
      const [, kind, technician, range] = text.split("\n").map((line) => line.trim());
      return (
        kind === "Blocked Time" &&
        technician === `Technician: ${block.column}` &&
        range?.startsWith(`${block.time} - `)
      );
    });
    if (!matchesBlock)
      throw new Error(`The delete dialog does not show the block for ${block.column} at ${block.time}.`);
    await this.#app.tapText("CONFIRM");
    const message = `Blocked time for ${block.column} has been deleted successfully!`;
    await this.#app.run({ assertVisible: message });
    await this.#app.run({ assertNotVisible: message });
    if (this.#block === block) this.#block = undefined;
    if (this.#copiedBlock === block) this.#copiedBlock = undefined;
  }

  async confirmation(from: "None" | "Phone" | "Email", to: "Phone" | "Email" | "SMS"): Promise<void> {
    await this.#app.tapText(from);
    await this.#app.tapText(to);
    await this.#app.run({ assertVisible: to });
  }

  async delete(title: string): Promise<void> {
    await this.select();
    await this.#app.tapText("Delete");
    await this.#app.run({ assertVisible: title.toUpperCase() });
    await this.#app.tapText("CONFIRM");
    const message = `Successfully deleted appointment for ${this.#name}!`;
    await this.#app.run({ assertVisible: message });
    await this.#app.tapText("OK");
    await this.#app.run({ assertNotVisible: message });
  }

  async expectGone(): Promise<void> {
    const { column, time } = this.#requiredSlot();
    await tapSlot(this.#app, column, time);
    await this.#app.run({ assertVisible: "Create Appointment" });
    await this.#app.run({ pressKey: "Back" }, { assertVisible: day(1) });
    await this.#expectNoCustomer(column, time);
    if (this.#moveFrom) await this.#expectNoCustomer(this.#moveFrom.column, this.#moveFrom.time);
    this.#slot = undefined;
    this.#moveFrom = undefined;
  }

  async #expectNoCustomer(column: string, time: string): Promise<void> {
    await showColumn(this.#app, column);
    const screen = await showHour(this.#app, time);
    const header = find(screen, column);
    if (
      screen.some(
        ({ text, left, right, top }) =>
          text.includes(this.#name) && left < header.right && right > header.left && top >= header.bottom,
      )
    )
      throw new Error(`An appointment for this customer is still visible in ${column} near ${time}.`);
  }

  async cleanup(): Promise<void> {
    const app = this.#app;
    const errors: unknown[] = [];
    if (this.#slot || this.#block || this.#copiedBlock) {
      try {
        await this.#openTomorrow();
        // oxlint-disable eslint/no-await-in-loop -- both block locations share the same screen
        for (const block of [this.#copiedBlock, this.#block]) {
          if (!block) continue;
          await tapSlot(app, block.column, block.time);
          const screen = await app.screen();
          if (screen.some(({ text }) => text === "Create Appointment"))
            await app.run({ pressKey: "Back" }, { assertVisible: day(1) });
          else if (screen.some(({ text }) => text === `Reason: ${block.reason}`))
            await this.#deleteBlock(block);
          else throw new Error(`Could not verify cleanup of the block for ${block.column}.`);
        }
        // oxlint-enable eslint/no-await-in-loop
        const slots = [this.#slot, this.#moveFrom].filter((slot) => slot !== undefined);
        // oxlint-disable eslint/no-await-in-loop -- the two possible locations share the same screen
        for (const slot of slots) {
          this.#slot = slot;
          await tapSlot(app, slot.column, slot.time);
          if (await this.hasTooltip()) {
            await this.delete("Confirm Delete");
            await this.#expectNoCustomer(slot.column, slot.time);
          } else {
            if ((await app.screen()).some(({ text }) => text === "Create Appointment"))
              await app.run({ pressKey: "Back" }, { assertVisible: day(1) });
            await this.#expectNoCustomer(slot.column, slot.time);
          }
        }
        // oxlint-enable eslint/no-await-in-loop
      } catch (error) {
        errors.push(error);
      }
    }
    if (this.#customerSaved) {
      try {
        await deleteBookingCustomer(this.#name, this.#phone);
      } catch (error) {
        errors.push(error);
      }
    }
    if (errors.length) throw new AggregateError(errors, "Could not clean up the Android booking");
  }

  async #openTomorrow(): Promise<void> {
    const app = this.#app;
    await app.run({ launchApp: { stopApp: true } }, { assertVisible: "#1 .*" });
    await app.tapText("APPT BOOK");
    if (!(await app.screen()).some(({ text }) => text === day(1))) {
      await app.tapText("TODAY");
      await changeDay(app, "right");
    }
    await app.run({ assertVisible: day(1) });
  }

  #requiredSlot(): { column: string; time: string } {
    if (!this.#slot) throw new Error("No appointment slot was saved by this test.");
    return this.#slot;
  }
}
