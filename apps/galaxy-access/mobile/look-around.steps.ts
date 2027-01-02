import { expect } from "@playwright/test";
import { execa } from "execa";
import { createBdd } from "playwright-bdd";

import { earliestSearchDate } from "../shared/appointment-range.ts";
import { lookUpBookEmployees } from "../shared/employees.ts";
import { storeDayOnAndroid as day, timeZone } from "../shared/store.ts";
import { changeDay, minuteY, showHour } from "./appointment-book.ts";
import { adb, screenshot } from "./emulator.ts";
import { test } from "./fixtures.ts";
import { find, middle, type Element, type Phone } from "./phone.ts";

const { When, Then } = createBdd(test);
const dateField = /^\d{2}\/\d{2}\/\d{4}$/;

async function pixels(app: Phone) {
  const png = Buffer.from(await screenshot(app.device));
  const width = png.readUInt32BE(16);
  const { stdout } = await execa(
    "ffmpeg",
    ["-loglevel", "error", "-i", "pipe:0", "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgb24", "pipe:1"],
    { input: png, encoding: "buffer", maxBuffer: 64 * 1024 * 1024 },
  );
  const pixel = (x: number, y: number) => {
    const offset = (Math.round(y) * width + Math.round(x)) * 3;
    return Buffer.from(stdout.subarray(offset, offset + 3)).toString("hex");
  };
  return { pixel, width };
}

async function visitHeaders(
  app: Phone,
  names: Set<string>,
  visit: (headers: Element[]) => Promise<boolean | void> | boolean | void,
) {
  let previous = "";
  // oxlint-disable eslint/no-await-in-loop -- each swipe starts from the currently visible columns
  for (;;) {
    const screen = await app.screen();
    const headers = screen.filter(({ text }) => names.has(text)).toSorted((a, b) => a.left - b.left);
    const signature = headers.map(({ text, left }) => `${text}:${left}`).join(",");
    if (signature === previous) return;
    previous = signature;
    if (await visit(headers)) return;
    const first = headers[0];
    if (!first) throw new Error("No technician columns are visible in Day view.");
    const y = String(Math.round(middle(first)[1]));
    const right = Math.max(...screen.map((element) => element.right));
    await adb(
      "-s",
      app.device,
      "shell",
      "input",
      "swipe",
      String(Math.round(right * 0.85)),
      y,
      String(Math.round(right * 0.2)),
      y,
      "350",
    );
  }
  // oxlint-enable eslint/no-await-in-loop
}

Then("the technician columns follow the portal order and colors", async ({ app }) => {
  const employees = await lookUpBookEmployees();
  const expected = new Map(employees.map((employee) => [employee.name, employee]));
  const orders = new Map<string, number>();
  const checkedColors = new Set<string>();
  await visitHeaders(app, new Set(expected.keys()), async (headers) => {
    const { pixel, width } = await pixels(app);
    for (const header of headers) {
      const employee = expected.get(header.text);
      if (!employee) continue;
      orders.set(employee.name, employee.order);
      if (checkedColors.has(employee.name) || header.right > width * 0.98) continue;
      const hex = employee.color.slice(1, 7).toLowerCase();
      const color = hex.length === 3 ? hex.replace(/[\da-f]/g, "$&$&") : hex;
      const actual = pixel(header.right + 18, header.top - 3);
      for (const index of [0, 2, 4]) {
        const channel = (rgb: string) => Number.parseInt(rgb.slice(index, index + 2), 16);
        expect(
          Math.abs(channel(actual) - channel(color)),
          `${employee.name}: #${actual} vs #${color}`,
        ).toBeLessThanOrEqual(1);
      }
      checkedColors.add(employee.name);
    }
  });
  expect([...checkedColors].toSorted()).toEqual([...orders.keys()].toSorted());
  const configured = [...orders.values()].filter((order) => order > 0);
  expect(new Set(configured).size).toBeGreaterThan(1);
  expect(configured).toEqual(configured.toSorted((a, b) => a - b));
  await app.tapText("TODAY");
  if (!(await app.screen()).some(({ text }) => text === "Any Technician")) {
    await app.run({ scrollUntilVisible: { element: "Any Technician", direction: "LEFT" } });
  }
});

Then("the current-time line matches the store clock", async ({ app }) => {
  await app.tapText("TODAY");
  const clock = new Intl.DateTimeFormat("en-US", { hour: "2-digit", minute: "2-digit", timeZone });
  const now = clock.format(new Date());
  const minute = Number(now.match(/:(\d{2})/)?.[1]);
  const time = now.replace(/:\d{2}/, ":00");
  if (!Number.isFinite(minute)) throw new Error("Could not read the store clock.");
  const grid = await showHour(app, time);
  const hourLabel = find(grid, time);
  const y = hourLabel.top + minuteY(grid, time, minute) - middle(hourLabel)[1];
  const { pixel } = await pixels(app);
  const [x] = middle(find(grid, "Any Technician"));
  const tolerance = minuteY(grid, time, 3) - minuteY(grid, time, 0);
  const line = Array.from({ length: Math.ceil(tolerance * 2) }, (_, i) => Math.round(y - tolerance) + i).some(
    (lineY) => {
      const color = pixel(x, lineY);
      const red = Number.parseInt(color.slice(0, 2), 16);
      const green = Number.parseInt(color.slice(2, 4), 16);
      return red > green + 40 && color === pixel(x + 25, lineY);
    },
  );
  expect(line, `current-time line near ${now}`).toBe(true);
});

When("I open the appointment book zoom control", async ({ app }) => {
  const zoom = (await app.screen())
    .filter(({ text, clickable }) => !text && clickable)
    .toSorted((a, b) => b.bottom - a.bottom)[0];
  if (!zoom) throw new Error("The appointment book has no zoom button.");
  await app.tap(...middle(zoom));
});

Then("I see {string}", async ({ app }, title: string) => {
  await app.run({ assertVisible: RegExp.escape(title.toUpperCase()) });
});

When("I close the appointment book zoom control", async ({ app }) => {
  await app.tapText("OK");
});

Then("I can navigate back, forward and to today in Day, Week and Month", async ({ app }) => {
  const week = /^\w{3} \d{2} - \w{3} \d{2}, \d{4}$/;
  const month = /^\w{3}, \d{4}$/;
  const date = async (format: RegExp) => {
    const element = (await app.screen()).find(({ text }) => format.test(text));
    if (!element) throw new Error(`No date heading matching ${format}.`);
    return element.text;
  };
  // oxlint-disable eslint/no-await-in-loop -- all views share the same calendar
  for (const [view, format] of [
    ["DAY", /^\w+ \w{3} \d{2}, \d{4}$/],
    ["WEEK", week],
    ["MONTH", month],
  ] as const) {
    await app.run({ tapOn: view }, { tapOn: "TODAY" });
    const today = await date(format);
    if (view === "DAY") expect(today).toBe(day(0));
    await changeDay(app, "left", today);
    const previous = await date(format);
    expect(previous).not.toBe(today);
    await app.run({ tapOn: "TODAY" });
    await app.run({ assertVisible: RegExp.escape(today) });
    await changeDay(app, "right", today);
    const next = await date(format);
    expect(next).not.toBe(today);
    expect(next).not.toBe(previous);
    await app.run({ tapOn: "TODAY" });
    await app.run({ assertVisible: RegExp.escape(today) });
  }
  // oxlint-enable eslint/no-await-in-loop
  await app.run({ tapOn: "DAY" }, { tapOn: "TODAY" });
});

Then("{string} appears on a workday and not on the next day off", async ({ app }, name: string) => {
  const employees = await lookUpBookEmployees();
  const employee = employees.find((entry) => entry.name === name);
  if (!employee) throw new Error(`No appointment book schedule in the portal for ${name}.`);
  const works = (offset: number) => employee.workingDays.includes(day(offset).slice(0, 3));
  const workday = Array.from({ length: 7 }, (_, offset) => offset).find(
    (offset) => works(offset) && !works(offset + 1),
  );
  if (workday === undefined) throw new Error(`No workday followed by a day off for ${name}.`);
  const names = new Set(employees.map((entry) => entry.name));
  await app.run({ tapOn: "TODAY" });
  // oxlint-disable-next-line eslint/no-await-in-loop -- each arrow advances one day at a time
  for (let offset = 0; offset < workday; offset++) await changeDay(app, "right", day(offset));
  await app.run({ assertVisible: day(workday) });
  let shown = false;
  await visitHeaders(app, names, (headers) => (shown = headers.some(({ text }) => text === name)));
  expect(shown, `${name} on ${day(workday)}`).toBe(true);
  await changeDay(app, "right", day(workday));
  await app.run({ assertVisible: day(workday + 1) });
  shown = false;
  await visitHeaders(app, names, (headers) => (shown = headers.some(({ text }) => text === name)));
  expect(shown, `${name} on ${day(workday + 1)}`).toBe(false);
  await app.run({ tapOn: "TODAY" });
});

When("I open Search Appointment", async ({ app }) => {
  await app.tapText("SEARCH");
  await app.run({ assertVisible: "SEARCH APPOINTMENT" });
});

When("I close Search Appointment", async ({ app }) => {
  await app.tapText("Close");
});

Then("the Search Appointment date range is limited to one calendar month", async ({ app }) => {
  const dates = async () => (await app.screen()).filter(({ text }) => dateField.test(text)).slice(0, 2);
  const [from, through] = await dates();
  if (!from || !through) throw new Error("No date range in Search Appointment.");
  await app.tap(...middle(through));
  await app.tapText("1");
  await app.tapText("OK");
  await app.tap(...middle(from));
  await app.tapText("‹");
  await app.tapText("1");
  await app.tapText("OK");
  const [start, end] = (await dates()).map(({ text }) => text);
  if (!start || !end) throw new Error("No date range in Search Appointment after picking a date.");
  expect(Date.parse(`${start} UTC`), `Search Appointment: ${start}–${end}`).toBe(
    earliestSearchDate(Date.parse(`${end} UTC`)),
  );
});

Then("on web the Appointment Log date range is limited to 30 days", () => {});
