import { type Browser, expect } from "@playwright/test";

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
 * Reads the employees of our test store in the portal, with the login of the merchant.
 * Call it before a test starts, so that no trace and no video records the PINs of everyone.
 */
export async function lookUpPins(browser: Browser): Promise<PinOf> {
  const context = await browser.newContext({ baseURL: env("STAGING_PORTAL_URL"), timezoneId: timeZone });
  try {
    const page = await context.newPage();
    page.setDefaultTimeout(30_000);
    await signIn(page, env("STAGING_WEB_USERNAME"), env("STAGING_WEB_PASSWORD"));
    const [response] = await Promise.all([
      page.waitForResponse((answer) => new URL(answer.url()).pathname.endsWith("/employee/get-all")),
      page.goto("/employees"),
    ]);
    await expect(page.getByRole("banner").getByText(storeName, { exact: true })).toBeVisible();
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the portal
    const { dataSource } = (await response.json()) as { dataSource: Employee[] };
    return (name) => findPin(dataSource, name);
  } finally {
    await context.close();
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
