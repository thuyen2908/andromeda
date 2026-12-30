import { type Browser, expect, type Page } from "@playwright/test";

import { env, storeName, timeZone } from "./store.ts";

export interface Profile {
  id: string;
  computerName: string;
  /** The device that uses the profile. Empty when it is free. */
  deviceId: string;
}

/** Signs in to the portal, does the work in our test store, and closes it again. */
export async function withPortal<T>(browser: Browser, work: (portal: Portal) => Promise<T>): Promise<T> {
  const context = await browser.newContext({ baseURL: env("STAGING_PORTAL_URL"), timezoneId: timeZone });
  try {
    const page = await context.newPage();
    page.setDefaultTimeout(30_000);
    await signIn(page, env("STAGING_PORTAL_USERNAME"), env("STAGING_PORTAL_PASSWORD"));
    await selectTestStore(page);
    return await work(new Portal(page));
  } catch (error) {
    // Only its message. The error of a failed `expect` also holds the text of the page, such as an activation code,
    // and Playwright writes that into `error-context.md`, which everyone can download on GitHub.
    // oxlint-disable-next-line preserve-caught-error -- the cause would bring the text back
    throw new Error(error instanceof Error ? error.message : String(error));
  } finally {
    await context.close();
  }
}

/** The POS profiles of our test store. */
export class Portal {
  readonly #page: Page;

  constructor(page: Page) {
    this.#page = page;
  }

  async profiles(): Promise<Profile[]> {
    const list = await this.#open("/pos-profile", /\/profile\/get-all$/);
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the portal
    return (list as { dataSource: Profile[] }).dataSource;
  }

  async activatedAt(profile: Profile): Promise<Date> {
    const detail = await this.#edit(profile);
    // Without a time, somebody may use it right now, so it must never look old.
    return new Date(detail.activatedDate ?? Date.now());
  }

  /**
   * Returns the activation code of a profile, and frees the profile before when a device uses it.
   * That device is then signed out. Returns nothing when another device took the profile a moment ago.
   */
  async free(profile: Profile): Promise<string | undefined> {
    const { deviceId } = await this.#edit(profile);
    const page = this.#page;
    const code = page.getByRole("textbox", { name: "Activation Code" });
    await expect(page.getByRole("textbox", { name: "Computer Name" })).toHaveValue(profile.computerName);
    const before = await code.inputValue();
    // No device has used the profile yet, so its code is still good, and there is nothing to clear.
    if (!deviceId && before) return before;
    if (deviceId !== profile.deviceId) return undefined; // Another run took it a moment ago.

    await page.getByRole("button", { name: "Clear" }).click();
    // Compares it here, because a failed `toHaveValue` would write the code into the report.
    await expect.poll(async () => (await code.inputValue()) !== before).toBe(true);
    const fresh = await code.inputValue();
    if (!/^\d{9}$/.test(fresh))
      throw new Error(`The portal gave no new activation code for ${profile.computerName}.`);

    const [response] = await Promise.all([
      page.waitForResponse((candidate) => candidate.url().endsWith("/profile/save")),
      page.getByRole("button", { name: "Save" }).click(),
    ]);
    if (!response.ok())
      throw new Error(`The portal did not save ${profile.computerName}: ${response.status()}.`);
    return fresh;
  }

  /** Frees the profile that this device uses, if there is one. So it never takes one away from another device. */
  async giveBack(deviceId: string): Promise<void> {
    const mine = (await this.profiles()).find((profile) => profile.deviceId === deviceId);
    if (!mine) return;
    await this.free(mine);
    console.log(`Gave back the POS profile ${mine.computerName}.`);
  }

  async #edit({ id }: Profile): Promise<{ deviceId: string | null; activatedDate: string | null }> {
    const detail = await this.#open(`/pos-profile/edit/${encodeURIComponent(id)}`, /\/profile\/get-detail\//);
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the format of the portal
    return (detail as { data: { deviceId: string | null; activatedDate: string | null } }).data;
  }

  /** Opens a page, and returns what the server sent for it. */
  async #open(path: string, answer: RegExp): Promise<unknown> {
    // Stops what the page before still loads, because its answer could look like the one we wait for.
    await this.#page.goto("about:blank");
    const [response] = await Promise.all([
      this.#page.waitForResponse((candidate) => answer.test(new URL(candidate.url()).pathname)),
      this.#page.goto(path),
    ]);
    await expectTestStore(this.#page);
    return response.json();
  }
}

export async function signIn(page: Page, username: string, password: string): Promise<void> {
  await page.goto("/login");
  await page.getByRole("textbox", { name: "Username / Email Address" }).fill(username);
  await page.getByRole("textbox", { name: "Password" }).fill(password);
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForURL("**/dashboard");
}

/** The login can change every store on staging, so nothing happens before our own store is chosen. */
async function selectTestStore(page: Page): Promise<void> {
  await page.goto("/manage/select-merchant");
  await page.getByPlaceholder("Search…").fill(storeName);
  await page.getByRole("button", { name: `Switch to Merchant ${storeName}`, exact: true }).click();
  await page.getByRole("dialog").getByRole("button", { name: "OK" }).click();
  await expectTestStore(page);
}

async function expectTestStore(page: Page): Promise<void> {
  await expect(page.getByRole("banner").getByText(storeName, { exact: true })).toBeVisible();
}
