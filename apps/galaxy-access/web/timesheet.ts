import { expect, type Locator, type Page } from "@playwright/test";

import { dailyTask, enterPin } from "./clock.ts";

type Entry = { id: string; nickName: string; clockOutDt: string | null };

export class Timesheet {
  readonly #page: Page;
  #entries: Entry[] = [];
  #olderEntries = new Set<string>();
  #openEntryId?: string;
  #closeOutRow?: Locator;
  #clockOutTime?: string;

  constructor(page: Page) {
    this.#page = page;
  }

  async open(name: string, ownerPin: string): Promise<void> {
    const page = this.#page;
    await page
      .getByRole("button")
      .filter({ has: page.getByTestId("MenuHeaderIconIcon") })
      .click();
    const entries = page.getByRole("listitem");
    const entry = entries.getByText("Timesheet", { exact: true });
    if (!(await entry.isVisible())) await entries.getByText("Manager", { exact: true }).click();
    await entry.click();
    await enterPin(page, ownerPin);
    await expect(page.getByRole("banner").getByText("Timesheet", { exact: true })).toBeVisible();
    const technicians = this.#grid("Name");
    // oxlint-disable-next-line playwright/no-nth-methods -- the two grids have unlabeled search boxes; the left one searches employees
    await page.getByRole("searchbox").first().fill(name);
    const loaded = page.waitForResponse((answer) =>
      new URL(answer.url()).pathname.endsWith("/attendance/get-timesheet-date-range"),
    );
    await technicians.getByRole("gridcell", { name, exact: true }).click();
    const response = await loaded;
    expect(response.ok()).toBe(true);
    const { dataSource }: { dataSource?: { details: Entry[] }[] } = await response.json();
    if (!Array.isArray(dataSource) || dataSource.some(({ details }) => !Array.isArray(details))) {
      throw new Error("Timesheet returned no attendance list.");
    }
    this.#entries = dataSource.flatMap(({ details }) => details.filter(({ nickName }) => nickName === name));
    await expect(this.#grid("Nick Name")).toBeVisible();
  }

  rememberEntries(): void {
    this.#olderEntries = new Set(this.#entries.map(({ id }) => id));
  }

  async deleteNewEntry(): Promise<void> {
    const newEntries = this.#entries.filter(({ id }) => !this.#olderEntries.has(id));
    const [entry] = newEntries;
    if (newEntries.length !== 1 || !entry?.id) throw new Error("Expected exactly one new timesheet entry.");
    await this.#row(this.#grid("Nick Name"), entry.id).getByRole("menuitem", { name: "Delete" }).click();
    const dialog = this.#page.getByRole("dialog", { name: "Delete Confirmation" });
    await expect(dialog).toBeVisible();
    await dialog.getByRole("button", { name: "Delete", exact: true }).click();
  }

  async addEntry(rate: number): Promise<void> {
    const page = this.#page;
    await page.getByRole("button", { name: "Add New", exact: true }).click();
    const dialog = page.getByRole("dialog", { name: /Create New Timesheet for/ });
    await expect(dialog).toBeVisible();
    // oxlint-disable-next-line playwright/no-nth-methods -- Regular Rate and Overtime Rate both have the name "numerictextbox"
    await dialog.getByRole("spinbutton").first().fill(String(rate));
    await dialog.getByRole("button", { name: "Save", exact: true }).click();
  }

  async openCloseOut(ownerPin: string): Promise<void> {
    const page = this.#page;
    await dailyTask(page, "Close Out");
    await enterPin(page, ownerPin);
    await expect(page.getByRole("banner").getByText("Close Out", { exact: true })).toBeVisible();
  }

  rememberOpenEntry(): void {
    const open = this.#entries.filter(({ clockOutDt }) => clockOutDt === null);
    const [entry] = open;
    if (open.length !== 1 || !entry?.id) throw new Error("Expected exactly one open timesheet entry.");
    this.#openEntryId = entry.id;
  }

  async clockOut(name: string): Promise<void> {
    const grid = this.#grid("Action");
    const row = grid
      .getByRole("row")
      .filter({ has: this.#page.getByText(name, { exact: true }) })
      .filter({ has: this.#page.getByRole("button", { name: "Clock Out", exact: true }) });
    const id = await row.getAttribute("data-id");
    if (!id) throw new Error("The Close Out entry has no row ID.");
    this.#closeOutRow = this.#row(grid, id);
    await row.getByRole("button", { name: "Clock Out", exact: true }).click();
  }

  async rememberCloseOutTime(): Promise<void> {
    const row = this.#closeOutRow;
    if (!row) throw new Error("Clock out from Close Out first.");
    await expect(row.getByRole("button", { name: "Clock Back In", exact: true })).toBeVisible();
    const time = this.#clockOutCell(row);
    await expect(time).toHaveText(/\d{1,2}:\d\d/);
    this.#clockOutTime = await time.innerText();
  }

  async checkCloseOutTime(): Promise<void> {
    const time = this.#clockOutTime;
    const id = this.#openEntryId;
    if (!id || !time)
      throw new Error("Remember the open entry and read the clock-out time from Close Out first.");
    await expect(this.#clockOutCell(this.#row(this.#grid("Nick Name"), id))).toHaveText(time);
  }

  #clockOutCell(row: Locator): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- the field distinguishes clock-out from clock-in
    return row.locator('[data-field="clockOutDt"]');
  }

  #grid(header: string): Locator {
    return this.#page
      .getByRole("grid")
      .filter({ has: this.#page.getByRole("columnheader", { name: header, exact: true }) });
  }

  #row(grid: Locator, id: string): Locator {
    // oxlint-disable-next-line playwright/no-raw-locators -- a technician may have more than one row
    return grid.locator(`[role="row"][data-id=${JSON.stringify(id)}]`);
  }
}
