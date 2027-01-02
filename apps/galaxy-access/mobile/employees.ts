import { randomUUID } from "node:crypto";

import type { Notes } from "../shared/notes.ts";
import { clockIn, clockInOther, clockOut, isInQueue, verifyQueue } from "./clock.ts";
import { around } from "./cover.ts";
import { exactText, openProtectedPage, waitForText } from "./menu.ts";
import { find, middle, type Element, type Phone } from "./phone.ts";

const noResults = "No results found.";

export async function openEmployees(app: Phone, pin: string): Promise<void> {
  const start = Date.now();
  const screen = around(await app.screen());
  const reveal = app.cover(screen, start);
  await openProtectedPage(app, "Back Office", "Employees", pin, "Nickname");
  const table = await app.screen();
  const nickname = find(table, "Nickname");
  const role = find(table, "Role");
  app.cover({ left: nickname.right, top: nickname.bottom, right: role.left, bottom: screen.bottom }, start);
  reveal();
}

export class NewEmployee {
  readonly #app: Phone;
  readonly #notes: Notes;
  readonly #name = `AutoTestNick${Date.now()}${randomUUID().slice(0, 8)}`;
  #pin = "";
  #needsDeletion = false;

  constructor(app: Phone, notes: Notes) {
    this.#app = app;
    this.#notes = notes;
  }

  async create(): Promise<void> {
    await this.#app.tapText("Add New");
    await waitForText(this.#app, "Create Employee");
    await this.#fill("First Name", this.#name.replace("Nick", "First"));
    await this.#fill("Nick Name", this.#name);
    await this.#choose("Job Title", "Nail Tech");
    await this.#choose("Role", "Employee");
    await this.#app.tapText("Same as Business Hours");
    await this.#app.tapText("COMPENSATION INFO");
    await this.#choose("Payroll Type", "Commission");
    await this.#fill("Nails", "30");
    await this.#app.tapText("ADVANCED");
    await this.#toggle("Appointment Book");
    await this.#toggle("Online Appointment");
    await this.#app.tapText("SERVICE/PRODUCT");
    await this.#toggle("Select All");
    await this.#app.tapText("QUEUE GROUP");
    await this.#toggle("Select All");
    await this.#choose("Default Queue Group For Appt", "Nails");
    await this.#app.tapText("BASIC INFO");
    const reveal = await this.#generatePin();
    this.#needsDeletion = true;
    await this.#app.tapText("Save");
    await waitForText(this.#app, "Employees");
    reveal();
  }

  async editCommission(rate: number): Promise<void> {
    await this.#find();
    const reveal = this.#app.cover(around(await this.#app.screen()));
    await this.#action("Edit");
    await this.#app.tapText("COMPENSATION INFO");
    await this.#fill("Nails", String(rate));
    await this.#app.tapText("Save");
    await waitForText(this.#app, "Employees");
    reveal();
  }

  async checkListed(): Promise<void> {
    await this.#find();
    await waitForText(this.#app, this.#name);
    await this.#action("Employee", false);
  }

  async checkNotListed(): Promise<void> {
    await waitForText(this.#app, noResults);
  }

  async delete(): Promise<void> {
    await this.#find();
    await this.#action("Delete");
    await waitForText(this.#app, "Delete Confirmation");
    const [button] = (await this.#app.screen()).filter(({ text }) => text === "Delete").slice(-1);
    if (!button) throw new Error("Employees did not show the Delete confirmation button.");
    await this.#app.tap(...middle(button));
    await this.#app.run({
      extendedWaitUntil: { notVisible: exactText("Delete Confirmation"), timeout: 30_000 },
    });
    await this.#app.tapText("Refresh");
    await this.#find();
    await this.checkNotListed();
    this.#needsDeletion = false;
  }

  async clockIn(): Promise<void> {
    await clockIn(this.#app, this.#name, this.#pin);
  }

  async clockOut(): Promise<void> {
    await clockOut(this.#app, this.#name, this.#pin);
  }

  async clockInFromOthers(): Promise<void> {
    await clockInOther(this.#app, this.#name);
  }

  async checkQueue(): Promise<void> {
    await verifyQueue(this.#app, this.#name, true);
  }

  async cleanUp(ownerPin: string, goHome: () => Promise<void>): Promise<void> {
    if (!this.#needsDeletion) return;
    await goHome();
    if (await isInQueue(this.#app, this.#name)) await this.clockOut();
    await openEmployees(this.#app, ownerPin);
    await this.#find();
    await this.#app.run({
      extendedWaitUntil: { visible: `${exactText(this.#name)}|${exactText(noResults)}`, timeout: 30_000 },
    });
    if (this.#row(await this.#app.screen())) await this.delete();
  }

  async #generatePin(): Promise<() => void> {
    const everything = around(await this.#app.screen());
    const field = await this.#field("POS Password");
    const showAgain = this.#app.cover(everything);
    const onMessage = this.#app.onMessage;
    this.#app.onMessage = () => {};
    try {
      await this.#app.tapText("Get New Password");
      const current = (await this.#app.screen()).find(
        ({ kind, left, top, right, bottom }) =>
          kind.endsWith("EditText") &&
          left === field.left &&
          top === field.top &&
          right === field.right &&
          bottom === field.bottom,
      );
      this.#pin = current?.text ?? "";
      if (!/^\d+$/.test(this.#pin)) throw new Error("The employee form did not generate a numeric PIN.");
      this.#notes.keepPrivate(this.#pin);
      return showAgain;
    } catch {
      throw new Error(
        "Could not read the generated employee PIN. Check that the employee form is visible and retry.",
      );
    } finally {
      this.#app.onMessage = onMessage;
    }
  }

  async #action(text: string, tap = true): Promise<void> {
    await waitForText(this.#app, this.#name);
    const screen = await this.#app.screen();
    const row = this.#row(screen);
    if (!row) throw new Error("The test employee is missing from the Employees list.");
    const [, y] = middle(row);
    const matches = screen.filter((item) => item.text === text && item.top <= y && y < item.bottom);
    const [item] = matches;
    if (matches.length !== 1 || !item) throw new Error(`The test employee has no unique ${text} in its row.`);
    if (tap) await this.#app.tap(...middle(item));
  }

  #row(screen: Element[]): Element | undefined {
    const header = find(screen, "Nickname");
    return screen.find(
      ({ text, kind, top }) => text === this.#name && top >= header.bottom && !kind.endsWith("EditText"),
    );
  }

  async #find(): Promise<void> {
    const screen = await this.#app.screen();
    const header = find(screen, "Nickname");
    const fields = screen.filter(({ kind, bottom }) => kind.endsWith("EditText") && bottom <= header.top);
    if (fields.length !== 1 || !fields[0]) throw new Error("Could not identify the Employees search field.");
    await this.#fillField(fields[0], this.#name);
  }

  async #choose(
    label: "Job Title" | "Role" | "Payroll Type" | "Default Queue Group For Appt",
    value: string,
  ): Promise<void> {
    const screen = await this.#app.screen();
    const control =
      screen.find(({ text }) => this.#matchesLabel(text, label)) ?? this.#unlabelledChoice(screen, label);
    if (!control) throw new Error(`The employee form has no control for ${label}.`);
    await this.#app.tap(...middle(control));
    await waitForText(this.#app, value);
    const option = (await this.#app.screen()).find(
      ({ text, left, right, top }) =>
        text === value && left >= control.left && right <= control.right && top >= control.top,
    );
    if (!option) throw new Error(`The employee form did not show the requested option for ${label}.`);
    await this.#app.tap(...middle(option));
  }

  #unlabelledChoice(
    screen: Element[],
    label: "Job Title" | "Role" | "Payroll Type" | "Default Queue Group For Appt",
  ): Element | undefined {
    const controls = screen.filter(({ clickable, kind }) => clickable && kind === "android.view.View");
    if (label === "Job Title" || label === "Role") {
      const phoneLabel = find(screen, "Cell Phone");
      const [, y] = middle(phoneLabel);
      return controls
        .filter(({ top, bottom, left }) => top <= y && y < bottom && left > phoneLabel.right)
        .toSorted((a, b) => a.left - b.left)[label === "Job Title" ? 0 : 1];
    }
    if (label === "Payroll Type") {
      const basePay = find(screen, "Base Pay");
      const check = find(screen, "Check");
      const [, y] = middle(basePay);
      const candidates = controls.filter(
        ({ top, bottom, left, right }) => top <= y && y < bottom && left <= check.left && check.left < right,
      );
      return candidates.length === 1 ? candidates[0] : undefined;
    }
    const tabs = find(screen, "QUEUE GROUP");
    const selectAll = find(screen, "Deselect All");
    const candidates = controls.filter(({ top, bottom }) => top > tabs.bottom && bottom < selectAll.top);
    return candidates.length === 1 ? candidates[0] : undefined;
  }

  async #toggle(label: string): Promise<void> {
    const screen = await this.#app.screen();
    const title = find(screen, label);
    const [, y] = middle(title);
    const [toggle] = screen
      .filter(({ clickable, left, top, bottom }) => clickable && left < title.left && top <= y && y < bottom)
      .toSorted((a, b) => b.left - a.left);
    if (!toggle) throw new Error(`Could not find the toggle for ${label}.`);
    await this.#app.tap((toggle.left + Math.min(toggle.right, title.left)) / 2, y);
  }

  async #field(label: string): Promise<Element> {
    const screen = await this.#app.screen();
    const direct = screen.find(
      ({ kind, text }) => kind.endsWith("EditText") && this.#matchesLabel(text, label),
    );
    if (direct) return direct;
    const title = screen.find(({ text }) => this.#matchesLabel(text, label));
    if (!title) throw new Error(`The employee form has no label for ${label}.`);
    const [, y] = middle(title);
    const field = screen
      .filter(
        (item) =>
          item.kind.endsWith("EditText") && item.top <= y && y < item.bottom && item.right >= title.left,
      )
      .toSorted((a, b) => Math.abs(a.left - title.left) - Math.abs(b.left - title.left))[0];
    if (!field) throw new Error(`The employee form has no field for ${label}.`);
    return field;
  }

  #matchesLabel(text: string, label: string): boolean {
    return text.trim().replace(/\s*(?:\*|\.{3}|…)$/, "") === label;
  }

  async #fill(label: string, value: string): Promise<void> {
    await this.#fillField(await this.#field(label), value);
  }

  async #fillField(field: Element, value: string): Promise<void> {
    if (field.text === value) return;
    await this.#app.tap(...middle(field));
    if (field.text) await this.#app.run({ eraseText: field.text.length });
    await this.#app.run({ inputText: value }, "hideKeyboard");
  }
}
