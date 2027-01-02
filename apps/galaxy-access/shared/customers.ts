import { type APIRequestContext, type APIResponse, chromium } from "@playwright/test";
import { execa } from "execa";

import { expectTestStore, signIn } from "./portal.ts";
import { env, timeZone } from "./store.ts";

/** Keeps the portal's responses and credentials out of the web test trace. */
export async function deleteBookingCustomer(name: string, phone: string): Promise<void> {
  const { failed, stderr } = await execa("node", [import.meta.filename, name, phone], {
    reject: false,
    timeout: 60_000,
  });
  if (failed) throw new Error(`Could not delete booking customer in the portal. ${stderr}`);
}

interface Customer {
  id: string;
  firstName: string;
  cellPhone: string | null;
}

type Post = (
  url: string,
  options: Parameters<APIRequestContext["post"]>[1],
) => Promise<Pick<APIResponse, "ok" | "json">>;

export async function deleteMatchingCustomer(
  post: Post,
  listUrl: string,
  authorization: string,
  name: string,
  phone: string,
): Promise<void> {
  const headers = { authorization };
  async function find(): Promise<Customer[]> {
    const response = await post(listUrl, {
      headers,
      data: {
        pageNumber: 1,
        pageSize: 100,
        isGetActive: false,
        customerFilter: { isUndeliverable: false, isSMSUnsubscribe: false },
        phoneNumber: phone,
      },
    });
    const result: { result?: boolean; total?: number; dataSource?: Customer[] } = await response.json();
    if (
      !response.ok() ||
      !result.result ||
      !Array.isArray(result.dataSource) ||
      typeof result.total !== "number" ||
      result.total > result.dataSource.length
    )
      throw new Error("The portal did not return the complete customer search results.");
    return result.dataSource.filter(
      (customer) => customer.firstName === name && customer.cellPhone?.replace(/\D/g, "") === phone,
    );
  }

  const matches = await find();
  if (!matches.length) return;
  const [customer] = matches;
  if (matches.length !== 1 || !customer?.id) throw new Error("The booking customer is not unique.");
  const url = new URL(`delete/${encodeURIComponent(customer.id)}`, listUrl);
  const response = await post(url.href, { headers });
  const result: { result?: boolean } = await response.json();
  if (!response.ok() || !result.result) throw new Error("The portal rejected customer deletion.");
  if ((await find()).length) throw new Error("The booking customer is still listed in the portal.");
}

async function removeFromPortal(name: string, phone: string): Promise<void> {
  const browser = await chromium.launch();
  try {
    const page = await browser.newPage({ baseURL: env("STAGING_PORTAL_URL"), timezoneId: timeZone });
    page.setDefaultTimeout(20_000);
    await signIn(page, env("STAGING_WEB_USERNAME"), env("STAGING_WEB_PASSWORD"));
    await expectTestStore(page);
    const [list] = await Promise.all([
      page.waitForResponse((response) =>
        new URL(response.url()).pathname.endsWith("/customer/get-pagination"),
      ),
      page.goto("/customers"),
    ]);
    await expectTestStore(page);
    const authorization = await list.request().headerValue("authorization");
    if (!authorization) throw new Error("The merchant portal did not authorize the customer list.");
    await deleteMatchingCustomer(
      page.request.post.bind(page.request),
      list.url(),
      authorization,
      name,
      phone,
    );
  } finally {
    await browser.close();
  }
}

if (import.meta.main) {
  const [, , name, phone] = process.argv;
  if (!name || !/^Appt[0-9a-f]{12}$/.test(name) || !phone || !/^000\d{7}$/.test(phone)) {
    console.error("Expected a generated booking customer name and test phone number.");
    process.exitCode = 1;
  } else {
    try {
      await removeFromPortal(name, phone);
    } catch (error) {
      console.error(
        String(error)
          .split("\n")[0]
          ?.replace(/https?:\/\/\S+/g, "the portal"),
      );
      process.exitCode = 1;
    }
  }
}
