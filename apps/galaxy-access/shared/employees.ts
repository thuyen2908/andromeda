import { chromium, expect } from "@playwright/test";
import { execa } from "execa";

import { signIn } from "./portal.ts";
import { env, storeName, timeZone } from "./store.ts";

export interface Employee {
  /** How the app shows them, such as "Avery". */
  name: string;
  role: string;
  isActive: boolean;
  pin: string;
  settings: Settings;
}

export interface BookEmployee {
  name: string;
  order: number;
  color: string;
  workingDays: string[];
}

export async function lookUpBookEmployees(): Promise<BookEmployee[]> {
  const { stdout, stderr, failed } = await execa("node", [import.meta.filename, "appointment-book"], {
    reject: false,
  });
  if (failed) throw new Error(`Could not look up appointment book settings in the portal. ${stderr}`);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- printed below
  return JSON.parse(stdout) as BookEmployee[];
}

/** What makes two people different for a test, with the names of the portal. */
export interface Settings {
  payrollType: string;
  cashPct: number;
  checkPct: number;
  nonCashTipPct: number;
  deductNonCashTip: string;
  dailySurchargeAmount: number;
  dailySurchargeMinWorkHours: number;
  withholdTaxOnCashPercent: number;
  isAddToApptBook: boolean;
  isAddToOnlineAppt: boolean;
  isAddToQueue: boolean;
  isAutoClockIn: boolean;
  isAllowMultiClockIn: boolean;
  /** The one of most people. */
  isInMainQueue: boolean;
  isDefaultFastSale: boolean;
  /** The store uses this person for something special, such as the waiting list. */
  isDefault: boolean;
  /** Such as "Hair 60, Nails 60". */
  commissions: string;
  /** Such as "7:00 to 22:00", when all days are the same. */
  hours: string;
}

/** Gives the PIN of somebody with this role, such as "Owner". */
export type PinOf = (role: string) => string;

export async function lookUpPins(): Promise<PinOf> {
  const employees = await lookUpEmployees();
  return (role) => findPin(employees, role);
}

/**
 * Asks the portal in a program of its own. Playwright writes every answer that a test program gets into the trace
 * of a failed test, also when a worker fixture asked, and this answer holds the PINs of everyone.
 */
export async function lookUpEmployees(): Promise<Employee[]> {
  const { stdout, stderr, failed } = await execa("node", [import.meta.filename], { reject: false });
  if (failed) throw new Error(`Could not look up the employees in the portal. ${stderr}`);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- printed below
  return JSON.parse(stdout) as Employee[];
}

/** Reads the employees of our test store, with the login of the merchant. */
async function readEmployees(appointmentBook: boolean): Promise<Employee[] | BookEmployee[]> {
  const browser = await chromium.launch();
  try {
    const context = await browser.newContext({ baseURL: env("STAGING_PORTAL_URL"), timezoneId: timeZone });
    const page = await context.newPage();
    page.setDefaultTimeout(30_000);
    await signIn(page, env("STAGING_WEB_USERNAME"), env("STAGING_WEB_PASSWORD"));
    const answerTo = (path: string) =>
      page.waitForResponse((answer) => new URL(answer.url()).pathname.endsWith(path));
    const [employees, roles] = await Promise.all([
      answerTo("/employee/get-all"),
      answerTo("/role/get-data-lookup"),
      page.goto("/employees"),
    ]);
    await expect(page.getByRole("banner").getByText(storeName, { exact: true })).toBeVisible();
    const { dataSource }: { dataSource?: Row[] } = await employees.json();
    const roleList: { id: string; name: string }[] = await roles.json();
    if (!Array.isArray(dataSource) || !Array.isArray(roleList)) {
      throw new Error("The portal sent no list of employees or roles, so its format may have changed.");
    }
    if (appointmentBook)
      return dataSource
        .filter(({ isActive, employeeSalon }) => isActive && employeeSalon.isAddToApptBook)
        .map(({ nickName, employeeSalon }) => ({
          name: nickName,
          order: employeeSalon.apptSortOrder,
          color: employeeSalon.backColor,
          workingDays: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"].filter(
            (day) => employeeSalon.workHours[`is${day}`] === true,
          ),
        }));
    const names = new Map(roleList.map(({ id, name }) => [id, name]));
    const queues = dataSource.map(({ defaultQueueGroupId }) => defaultQueueGroupId);
    const count = (queue: string) => queues.filter((other) => other === queue).length;
    const mainQueue = queues.toSorted((a, b) => count(b) - count(a))[0];
    // The portal calls the PIN "password".
    return dataSource.map((row) => ({
      name: row.nickName,
      role: names.get(row.roleId) ?? "",
      isActive: row.isActive,
      pin: row.password,
      settings: settingsOf(row, mainQueue),
    }));
  } finally {
    await browser.close();
  }
}

interface Row {
  nickName: string;
  roleId: string;
  isActive: boolean;
  password: string;
  defaultQueueGroupId: string;
  isDefaultRefund: boolean;
  isDefaultWaitingList: boolean;
  isDefaultFastSale: boolean;
  isDefaultAppointment: boolean;
  employeeSalon: Omit<
    Settings,
    "isInMainQueue" | "isDefaultFastSale" | "isDefault" | "commissions" | "hours"
  > & {
    isDefaultOnlineAppt: boolean;
    serviceCommissions: { deptName: string; percent: number }[];
    workHours: Record<string, boolean | { hours: number; minutes: number }>;
    apptSortOrder: number;
    backColor: string;
  };
}

function settingsOf(row: Row, mainQueue: string | undefined): Settings {
  const { serviceCommissions, workHours, isDefaultOnlineAppt, ...salon } = row.employeeSalon;
  const time = (name: string) => {
    const value = workHours[name];
    return typeof value === "object" ? `${value.hours}:${`${value.minutes}`.padStart(2, "0")}` : "";
  };
  const days = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"].map((day) => {
    const works = workHours[`is${day[0]?.toUpperCase()}${day.slice(1)}`];
    return works ? `${time(`${day}FromHour`)} to ${time(`${day}ToHour`)}` : "free";
  });
  return {
    payrollType: salon.payrollType,
    cashPct: salon.cashPct,
    checkPct: salon.checkPct,
    nonCashTipPct: salon.nonCashTipPct,
    deductNonCashTip: salon.deductNonCashTip,
    dailySurchargeAmount: salon.dailySurchargeAmount,
    dailySurchargeMinWorkHours: salon.dailySurchargeMinWorkHours,
    withholdTaxOnCashPercent: salon.withholdTaxOnCashPercent,
    isAddToApptBook: salon.isAddToApptBook,
    isAddToOnlineAppt: salon.isAddToOnlineAppt,
    isAddToQueue: salon.isAddToQueue,
    isAutoClockIn: salon.isAutoClockIn,
    isAllowMultiClockIn: salon.isAllowMultiClockIn,
    isInMainQueue: row.defaultQueueGroupId === mainQueue,
    isDefaultFastSale: row.isDefaultFastSale,
    isDefault:
      row.isDefaultRefund ||
      row.isDefaultWaitingList ||
      row.isDefaultFastSale ||
      row.isDefaultAppointment ||
      isDefaultOnlineAppt,
    commissions: serviceCommissions
      .map(({ deptName, percent }) => `${deptName} ${percent}`)
      .toSorted()
      .join(", "),
    hours: [...new Set(days)].join(" or "),
  };
}

/** Takes the first one, because the app looks only at the role. */
export function findPin(employees: Pick<Employee, "role" | "isActive" | "pin">[], role: string): string {
  const found = employees.find((one) => one.isActive && one.role === role && /^\d+$/.test(one.pin));
  if (found) return found.pin;
  throw new Error(
    `${storeName} has no active employee with the role "${role}" and a PIN. Look in the portal under Employees, Employee Settings, Employee List.`,
  );
}

if (import.meta.main) {
  try {
    console.log(JSON.stringify(await readEmployees(process.argv[2] === "appointment-book")));
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in.
    console.error(String(error).split("\n")[0]);
    process.exitCode = 1;
  }
}
