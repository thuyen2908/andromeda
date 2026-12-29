import { chromium, expect } from "@playwright/test";
import { execa } from "execa";

import { signIn } from "./portal.ts";
import { env, storeName, timeZone } from "./store.ts";

/** An employee as the portal sends it. It calls the PIN "password". */
export interface Employee {
  nickName: string;
  isActive: boolean;
  password: string;
}

/** Gives the PIN of an employee, by the name that the app shows. */
export type PinOf = (name: string) => string;

/**
 * Asks the portal in a program of its own. Playwright writes every answer that a test program gets into the trace
 * of a failed test, also when a worker fixture asked, and this answer holds the PINs of everyone.
 */
export async function lookUpPins(): Promise<PinOf> {
  const { stdout, stderr, failed } = await execa("node", [import.meta.filename], { reject: false });
  if (failed) throw new Error(`Could not look up the employees in the portal. ${stderr}`);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- printed below
  const employees = JSON.parse(stdout) as Employee[];
  return (name) => findPin(employees, name);
}

/** Reads the employees of our test store, with the login of the merchant. */
async function readEmployees(): Promise<Employee[]> {
  const browser = await chromium.launch();
  try {
    const context = await browser.newContext({ baseURL: env("STAGING_PORTAL_URL"), timezoneId: timeZone });
    const page = await context.newPage();
    page.setDefaultTimeout(30_000);
    await signIn(page, env("STAGING_WEB_USERNAME"), env("STAGING_WEB_PASSWORD"));
    const [response] = await Promise.all([
      page.waitForResponse((answer) => new URL(answer.url()).pathname.endsWith("/employee/get-all")),
      page.goto("/employees"),
    ]);
    await expect(page.getByRole("banner").getByText(storeName, { exact: true })).toBeVisible();
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the portal
    const { dataSource } = (await response.json()) as { dataSource?: Employee[] };
    if (!Array.isArray(dataSource)) {
      throw new Error("The answer of the portal has no list of employees, so its format may have changed.");
    }
    return dataSource.map(({ nickName, isActive, password }) => ({ nickName, isActive, password }));
  } finally {
    await browser.close();
  }
}

export function findPin(employees: Employee[], name: string): string {
  const [employee, ...others] = employees.filter(({ nickName, isActive }) => isActive && nickName === name);
  const place = "Look in the portal under Employees, Employee Settings, Employee List.";
  if (!employee) throw new Error(`${storeName} has no active employee "${name}". ${place}`);
  if (others.length > 0)
    throw new Error(`${storeName} has more than one active employee "${name}". ${place}`);
  if (!/^\d+$/.test(employee.password)) throw new Error(`The employee "${name}" has no PIN. ${place}`);
  return employee.password;
}

if (import.meta.main) {
  try {
    console.log(JSON.stringify(await readEmployees()));
  } catch (error) {
    // Only the first line, because the others can show what was typed into the sign-in.
    console.error(String(error).split("\n")[0]);
    process.exitCode = 1;
  }
}
