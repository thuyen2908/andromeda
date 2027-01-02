import { expect, type Locator, type Page } from "@playwright/test";

import { storeDay, timeZone } from "../shared/store.ts";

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

  async today(): Promise<void> {
    await this.#page.getByRole("button", { name: "Today", exact: true }).click();
  }

  async view(view: "Day" | "Week" | "Month"): Promise<Locator> {
    await this.#page.getByRole("button", { name: view, exact: true }).click();
    // oxlint-disable-next-line playwright/no-raw-locators -- Syncfusion identifies rendered views by class
    const panel = this.#page
      .getByRole("application")
      .locator(`.e-${view.toLowerCase()}-view.e-current-panel`);
    await expect(panel).toBeVisible();
    return panel;
  }

  async zoom(): Promise<void> {
    await this.#iconButton("ZoomOutIcon").click();
  }

  headers(): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- the resource cells also hold non-header content
    return this.#page.getByRole("application").locator(".header-cover-full-data");
  }

  currentTime(): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- the clock marker has no semantic role
    return this.#page.getByRole("application").locator(".e-current-time");
  }

  currentTimeline(): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- Syncfusion renders a line in each column
    return this.#page.getByRole("application").locator(".e-current-timeline:visible");
  }

  async timeRowTop(time: number): Promise<number> {
    const interval = 15 * 60_000;
    const rowStart = Math.floor(time / interval) * interval;
    // oxlint-disable-next-line playwright/no-raw-locators -- the schedule dates are stored on the work cells
    const row = this.#page
      .getByRole("application")
      .locator(`.e-work-cells[data-group-index="0"][data-date="${rowStart}"]`);
    return row.evaluate(
      (cell, fraction) => {
        const bounds = cell.getBoundingClientRect();
        return bounds.top + bounds.height * fraction;
      },
      (time - rowStart) / interval,
    );
  }

  async visibleDates(panel: Locator): Promise<number[]> {
    // oxlint-disable-next-line playwright/no-raw-locators -- these are Syncfusion's timestamps for the rendered view
    return panel
      .locator("[data-date]")
      .evaluateAll((cells) => [...new Set(cells.map((cell) => Number(cell.getAttribute("data-date"))))]);
  }

  async openSearch(): Promise<void> {
    await this.#page.getByRole("button", { name: /^Search\b/i }).click();
  }

  events(): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- scheduler events have the same button role as other scheduler controls
    return this.#page.getByRole("application").locator(".e-appointment");
  }

  async refreshDay(daysFromToday: number): Promise<void> {
    await expect(this.day(daysFromToday)).toBeVisible();
    const date = new Date(Date.now() + daysFromToday * 24 * 60 * 60 * 1000);
    const day = new Intl.DateTimeFormat("sv-SE", { dateStyle: "short", timeZone }).format(date);
    const [response] = await Promise.all([
      this.#page.waitForResponse((candidate) =>
        new URL(candidate.url()).pathname.endsWith(`/appointment/fetch-sync-appt-recurrence/${day}`),
      ),
      this.#iconButton("RefreshOutlinedIconIcon").click(),
    ]);
    if (!response.ok())
      throw new Error(`Could not refresh appointments for ${day}: HTTP ${response.status()}`);
    await response.finished();
    await expect(this.#iconButton("RefreshOutlinedIconIcon")).toBeEnabled();
  }

  async columnEvents(column: string): Promise<Locator> {
    const index = await this.#columnIndex(column);
    // Syncfusion uses the same group index for each column's slots and events.
    return this.events().and(this.#page.locator(`[data-group-index="${index}"]`));
  }

  async clearColumn(column: string): Promise<void> {
    if (column === "Any Technician") throw new Error("The shared Any Technician column cannot be cleared");
    await this.clearEvents(await this.columnEvents(column));
  }

  // oxlint-disable eslint/no-await-in-loop -- each dialog must close before selecting the next event
  async clearEvents(events: Locator): Promise<void> {
    while ((await events.count()) > 0) {
      // oxlint-disable-next-line playwright/no-nth-methods -- all events in the borrowed column must be removed
      const event = events.first();
      const id = await event.getAttribute("data-id");
      if (!id) throw new Error("The appointment book event has no ID");
      await event.click();
      await this.deleteSelected("Confirm Delete", (await event.getByText("Blocked Time").count()) > 0);
      await expect(events.and(this.#page.locator(`[data-id="${id}"]`))).toHaveCount(0);
    }
  }
  // oxlint-enable eslint/no-await-in-loop

  async deleteSelected(title = "Confirm Delete", block = false): Promise<void> {
    await this.#iconButton("ApptDeleteIconIcon").click();
    const dialog = this.#page.getByRole("dialog").filter({ hasText: title });
    await expect(dialog.getByText(title, { exact: true })).toBeVisible();
    const [response] = await Promise.all([
      this.#page.waitForResponse((candidate) => {
        const request = candidate.request();
        return (
          candidate.ok() &&
          new URL(candidate.url()).pathname.endsWith("/api/offline-sync/process") &&
          (block || /"action"\s*:\s*"DeleteAppointment"/.test(request.postData() ?? ""))
        );
      }),
      dialog.getByRole("button", { name: /^confirm$/i }).click(),
    ]);
    const result: { result?: boolean; dataSource?: { action: string; result: boolean }[] } =
      await response.json();
    if (
      !result.result ||
      !result.dataSource?.some((item) => (block || item.action === "DeleteAppointment") && item.result)
    ) {
      throw new Error("The server did not confirm the appointment deletion");
    }
  }

  async editSelected(): Promise<void> {
    await this.#iconButton("EditApptIconIcon").click();
  }

  async moveSelected(column: string, time: string): Promise<void> {
    await this.#iconButton("IconMoveApptIcon").click();
    await (await this.#slot(column, time)).click();
  }

  async copySelected(): Promise<void> {
    await this.#iconButton("ApptCopyIconIcon").click();
  }

  /** `time` is such as "10:00 AM". */
  async book(column: string, time: string): Promise<void> {
    await (await this.#slot(column, time)).dblclick();
  }

  async #slot(column: string, time: string): Promise<Locator> {
    const index = await this.#columnIndex(column);
    // The name of a slot is "Thursday, December 24, 2026 at 10:00:00 AM GMT-05:00 Ends At ...", without its column.
    const [hourAndMinute, half] = time.split(" ");
    return this.#page
      .getByRole("application")
      .getByRole("gridcell", {
        name: new RegExp(`^\\D+\\d+, \\d+ at ${hourAndMinute}:00 ${half} `),
      })
      .and(this.#page.locator(`.e-work-cells[data-group-index="${index}"]`));
  }

  async #columnIndex(column: string): Promise<number> {
    const head = this.column(column);
    await expect(head).toBeVisible();
    return head.evaluate((cell) => {
      if (!(cell instanceof HTMLTableCellElement))
        throw new Error("A technician header must be a table cell");
      return cell.cellIndex;
    });
  }

  /** The button has no name for screen readers, only its icon tells what it does. */
  #iconButton(icon: string): Locator {
    return this.#page.getByRole("button").filter({ has: this.#page.getByTestId(icon) });
  }
}
