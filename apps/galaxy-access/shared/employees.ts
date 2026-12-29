import { chromium, expect } from "@playwright/test";
import { execa } from "execa";

import { signIn } from "./portal.ts";
import { env, storeName, timeZone } from "./store.ts";

export interface Employee {
  role: string;
  isActive: boolean;
  pin: string;
}

/** Gives the PIN of somebody with this role, such as "Owner". */
export type PinOf = (role: string) => string;

/**
 * Asks the portal in a program of its own. Playwright writes every answer that a test program gets into the trace
 * of a failed test, also when a worker fixture asked, and this answer holds the PINs of everyone.
 */
export async function lookUpPins(): Promise<PinOf> {
  const { stdout, stderr, failed } = await execa("node", [import.meta.filename], { reject: false });
  if (failed) throw new Error(`Could not look up the employees in the portal. ${stderr}`);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- printed below
  const employees = JSON.parse(stdout) as Employee[];
  return (role) => findPin(employees, role);
}

/** Reads the employees of our test store, with the login of the merchant. */
async function readEmployees(): Promise<Employee[]> {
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
    const { dataSource }: { dataSource?: { roleId: string; isActive: boolean; password: string }[] } =
      await employees.json();
    const roleList: { id: string; name: string }[] = await roles.json();
    if (!Array.isArray(dataSource) || !Array.isArray(roleList)) {
      throw new Error("The portal sent no list of employees or roles, so its format may have changed.");
    }
    const names = new Map(roleList.map(({ id, name }) => [id, name]));
    // The portal calls the PIN "password".
    return dataSource.map(({ roleId, isActive, password }) => ({
      role: names.get(roleId) ?? "",
      isActive,
      pin: password,
    }));
  } finally {
    await browser.close();
  }
}

/** Takes the first one, because the app looks only at the role. */
export function findPin(employees: Employee[], role: string): string {
  const found = employees.find((one) => one.isActive && one.role === role && /^\d+$/.test(one.pin));
  if (found) return found.pin;
  throw new Error(
    `${storeName} has no active employee with the role "${role}" and a PIN. Look in the portal under Employees, Employee Settings, Employee List.`,
  );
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
