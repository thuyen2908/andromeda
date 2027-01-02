import { expect, type Page } from "@playwright/test";
import { createBdd } from "playwright-bdd";

import { earliestSearchDate } from "../shared/appointment-range.ts";
import { lookUpBookEmployees } from "../shared/employees.ts";
import { storeDay, timeZone } from "../shared/store.ts";
import { test } from "./fixtures.ts";

const { When, Then } = createBdd(test);
const dayMs = 86_400_000;
const storeDate = new Intl.DateTimeFormat("en-US", { dateStyle: "short", timeZone });
const storeClock = new Intl.DateTimeFormat("en-US", { hour: "2-digit", minute: "2-digit", timeZone });

Then("the technician columns follow the portal order and colors", async ({ book, page }) => {
  const employees = await lookUpBookEmployees();
  const expected = new Map(employees.map((employee) => [employee.name, employee]));
  const headers = await book.headers().evaluateAll((elements) =>
    elements.map((element) => ({
      name: element.textContent.trim(),
      color: getComputedStyle(element).backgroundColor,
    })),
  );
  const shown = headers.filter(({ name }) => expected.has(name));
  const orders = shown.map(({ name }) => expected.get(name)?.order ?? 0).filter((order) => order > 0);
  expect(new Set(orders).size).toBeGreaterThan(1);
  expect(orders).toEqual(orders.toSorted((a, b) => a - b));
  const colors = await page.evaluate(
    (values) =>
      values.map((color) => {
        const element = document.createElement("span");
        element.style.backgroundColor = color;
        document.body.append(element);
        const result = getComputedStyle(element).backgroundColor;
        element.remove();
        return result;
      }),
    shown.map(({ name }) => expected.get(name)?.color ?? ""),
  );
  expect(shown.map(({ color }) => color)).toEqual(colors);
});

Then("the current-time line matches the store clock", async ({ book }) => {
  await book.today();
  const now = Date.now();
  const times = [-1, 0, 1].map((minute) => storeClock.format(now + minute * 60_000));
  await expect(book.currentTime()).toHaveText(
    new RegExp(`^(?:${times.map((time) => RegExp.escape(time)).join("|")})$`),
  );
  const [earliest, latest] = await Promise.all([
    book.timeRowTop(now - 2 * 60_000),
    book.timeRowTop(now + 2 * 60_000),
  ]);
  const lines = await book
    .currentTimeline()
    .evaluateAll((markers) => markers.map((marker) => marker.getBoundingClientRect().top));
  expect(lines.length).toBeGreaterThan(0);
  for (const line of lines) {
    expect(line).toBeGreaterThanOrEqual(earliest - 2);
    expect(line).toBeLessThanOrEqual(latest + 2);
  }
});

When("I open the appointment book zoom control", async ({ book }) => {
  await book.zoom();
});

Then("I see {string}", async ({ page }, text: string) => {
  await expect(page.getByText(text, { exact: true })).toBeVisible();
});

When("I close the appointment book zoom control", async ({ page }) => {
  const dialog = page.getByRole("dialog").filter({ hasText: "Zoom In / Zoom Out" });
  await dialog
    .getByRole("button")
    .filter({ has: page.getByTestId("CloseIcon") })
    .click();
  await expect(dialog).toBeHidden();
});

Then("I can navigate back, forward and to today in Day, Week and Month", async ({ book }) => {
  // oxlint-disable eslint/no-await-in-loop -- each view and navigation changes the same calendar
  for (const view of ["Day", "Week", "Month"] as const) {
    const panel = await book.view(view);
    await book.today();
    await expect
      .poll(async () =>
        (await book.visibleDates(panel)).some(
          (date) => storeDate.format(date) === storeDate.format(Date.now()),
        ),
      )
      .toBe(true);
    const today = Math.min(...(await book.visibleDates(panel)));
    await book.previousDay();
    await expect.poll(async () => Math.min(...(await book.visibleDates(panel)))).toBeLessThan(today);
    await book.today();
    await expect.poll(async () => Math.min(...(await book.visibleDates(panel)))).toBe(today);
    await book.nextDay();
    await expect.poll(async () => Math.min(...(await book.visibleDates(panel)))).toBeGreaterThan(today);
    await book.today();
    await expect.poll(async () => Math.min(...(await book.visibleDates(panel)))).toBe(today);
  }
  // oxlint-enable eslint/no-await-in-loop
  await book.view("Day");
  await book.today();
});

Then("{string} appears on a workday and not on the next day off", async ({ book }, name: string) => {
  const employee = (await lookUpBookEmployees()).find((entry) => entry.name === name);
  if (!employee) throw new Error(`No appointment book schedule in the portal for ${name}`);
  const works = (offset: number) => employee.workingDays.includes(storeDay(offset).slice(0, 3));
  const workday = Array.from({ length: 7 }, (_, day) => day).find((day) => works(day) && !works(day + 1));
  if (workday === undefined) throw new Error(`No workday followed by a day off for ${name}`);
  // oxlint-disable-next-line eslint/no-await-in-loop -- the arrow advances one day at a time
  for (let day = 0; day < workday; day++) await book.nextDay();
  await expect(book.day(workday)).toBeVisible();
  await expect(book.column(name)).toBeVisible();
  await book.nextDay();
  await expect(book.day(workday + 1)).toBeVisible();
  await expect(book.column(name)).toHaveCount(0);
  await book.today();
});

When("I open Search Appointment", async ({ book }) => {
  await book.openSearch();
});

When("I close Search Appointment", async ({ page }) => {
  await page
    .getByRole("dialog", { name: "Search Appointment" })
    .getByRole("button", { name: "Close" })
    .click();
});

Then("the Search Appointment date range is limited to one calendar month", async ({ page }) => {
  await checkDateRange(page, "Search Appointment");
});

Then("the Appointment Log date range is limited to 30 days", async ({ page }) => {
  await checkDateRange(page, "Appointment Log");
});

async function checkDateRange(page: Page, title: string) {
  const search = title === "Search Appointment";
  const scope = search ? page.getByRole("dialog", { name: title }) : page;
  const dates = scope.getByRole("button", { name: /^\d{2}\/\d{2}\/\d{4}$/ });
  await expect(dates).toHaveCount(2);
  const [from, through] = await dates.all();
  if (!from || !through) throw new Error(`No date range in ${title}`);
  const oldDate = await through.evaluate((button, isSearch) => {
    const date = new Date(button.textContent.trim());
    if (isSearch) {
      const lastDay = new Date(date.getFullYear(), date.getMonth(), 0).getDate();
      date.setMonth(date.getMonth() - 1, Math.min(lastDay, date.getDate()));
      date.setDate(date.getDate() - 1);
    } else date.setDate(date.getDate() - 31);
    return date.getTime();
  }, title === "Search Appointment");
  await from.click();
  const previous = page.getByRole("button", { name: "Previous month", exact: true });
  await expect(previous).toBeVisible();
  // oxlint-disable-next-line playwright/no-raw-locators -- MUI identifies the exact date, even during a month transition
  const oldDay = page.getByRole("gridcell").and(page.locator(`[data-timestamp="${oldDate}"]`));
  const month = new Intl.DateTimeFormat("en-US", { month: "long", year: "numeric", timeZone }).format(
    oldDate,
  );
  const monthHeading = page.getByText(month, { exact: true });
  if (!(await monthHeading.isVisible())) await previous.click();
  if (!(await monthHeading.isVisible())) await previous.click();
  await expect(oldDay).toBeVisible();
  if (await oldDay.isEnabled()) {
    await oldDay.click();
    await expect(previous).toBeHidden();
  } else {
    await page.keyboard.press("Escape");
  }
  await expect(dates).toHaveCount(2);
  const [start, end] = await dates.evaluateAll((buttons) =>
    buttons.map((button) => Date.parse(`${button.textContent.trim()} UTC`)),
  );
  if (start === undefined || end === undefined) throw new Error(`No date range in ${title}`);
  expect(start).toBeLessThanOrEqual(end);
  if (search) expect(start).toBeGreaterThanOrEqual(earliestSearchDate(end));
  else expect((end - start) / dayMs).toBeLessThanOrEqual(30);
}
