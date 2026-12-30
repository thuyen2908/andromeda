import { expect, type Locator, type Page } from "@playwright/test";

import { storeDay } from "../shared/store.ts";

/** The page object of the appointment book: where things are and what a person can do there. The steps say what to check. */
export class AppointmentBook {
  readonly #page: Page;

  constructor(page: Page) {
    this.#page = page;
  }

  async open(): Promise<void> {
    await this.#page.getByText("APPT BOOK").click();
  }

  /** The book while it shows this day, such as -1 for yesterday. */
  day(daysFromToday: number): Locator {
    return this.#page.getByRole("application", { name: `Day of ${storeDay(daysFromToday)}` });
  }

  /** The head of a column, such as a technician or "Anyone". */
  column(name: string): Locator {
    return this.#page.getByRole("application").getByRole("cell", { name, exact: true });
  }

  async previousDay(): Promise<void> {
    await this.#iconButton("ArrowLeftIconIcon").click();
  }

  async nextDay(): Promise<void> {
    await this.#iconButton("ArrowRightIconIcon").click();
  }

  /** `time` is such as "10:00 AM". */
  async book(column: string, time: string): Promise<void> {
    await expect(this.column(column)).toBeVisible();
    const head = this.#page.getByRole("cell", { name: column, exact: true });
    const heads = this.#page.getByRole("row").filter({ has: head }).getByRole("cell");
    const names = (await heads.allInnerTexts()).map((name) => name.trim());
    // The name of a slot is "Thursday, December 24, 2026 at 10:00:00 AM GMT-05:00 Ends At ...", without its column.
    const [hourAndMinute, half] = time.split(" ");
    const slots = this.#page.getByRole("gridcell", {
      name: new RegExp(`^\\D+\\d+, \\d+ at ${hourAndMinute}:00 ${half} `),
    });
    await expect(slots).toHaveCount(names.length);
    const place = names.indexOf(column);
    if (place === -1) throw new Error(`The book has no "${column}". It has: ${names.join(", ")}`);
    // oxlint-disable-next-line playwright/no-nth-methods -- a slot does not say its column, only its place in the row does
    await slots.nth(place).dblclick();
  }

  /** The button has no name for screen readers, only its icon tells what it does. */
  #iconButton(icon: string): Locator {
    return this.#page.getByRole("button").filter({ has: this.#page.getByTestId(icon) });
  }
}
