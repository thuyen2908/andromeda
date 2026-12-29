// Lets the people in fnox.toml open the reports, and nobody else. `REPORT_<NAME ON GITHUB>` holds the email address of one.
// .github/workflows/report-people.yml starts it on `main`. No message here may show an address, because everyone can read the log.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { execa } from "execa";

import { type Ask, askCloudflare } from "./cloudflare.ts";
import { groupName } from "./setup.ts";

interface Group {
  id: string;
  name: string;
}
interface User {
  email?: string;
}

export const entries = (config: string): string[] =>
  [...config.matchAll(/^\s*(REPORT_\w+)\s*=/gm)].map(([, name = ""]) => name);

/** Everything is checked before the first change, so a mistake in the file never locks somebody out. */
export async function letIn(
  ask: Ask,
  people: Map<string, string>,
): Promise<{ allowed: number; out: number }> {
  if (people.size === 0) throw new Error("fnox.toml has no REPORT_ entry, so nobody could open the reports.");
  for (const [name, email] of people) {
    if (!/^[^\s@,;<>]+@[^\s@,;<>]+\.[^\s@,;<>]+$/.test(email)) {
      throw new Error(`${name} holds no email address. Set it again with \`fnox set ${name} -p github\`.`);
    }
  }
  const allowed = new Set([...people.values()].map((email) => email.toLowerCase()));

  const groups = await ask<Group[]>("GET", "/access/groups?per_page=1000");
  const group = groups.find(({ name }) => name === groupName);
  if (!group) throw new Error(`Cloudflare has no group "${groupName}". First run mise run report:setup.`);
  const include = [...allowed].map((email) => ({ email: { email } }));
  // The answer of Cloudflare may repeat an address, so it is not passed on. The same below.
  await ask("PUT", `/access/groups/${group.id}`, { name: groupName, include }).catch(() => {
    throw new Error("Cloudflare did not take the new list, so nothing changed. Run this again.");
  });

  // A login lasts a month, so it has to end here. For everyone who is not in the list, and not only for those who left it now:
  // then the next run repeats what this one did not finish.
  const users = await ask<User[]>("GET", "/access/users?per_page=1000");
  const out = users.flatMap(({ email }) => (email && !allowed.has(email.toLowerCase()) ? [email] : []));
  for (const email of out) {
    // oxlint-disable-next-line no-await-in-loop -- one after another, so that an error says how far it came
    await ask("POST", "/access/organizations/revoke_user", { email }).catch(() => {
      throw new Error("Cloudflare did not end the login of somebody who is not in the list. Run this again.");
    });
  }
  return { allowed: allowed.size, out: out.length };
}

if (import.meta.main) {
  const { CLOUDFLARE_ACCOUNT_ID: account, CLOUDFLARE_ACCESS_TOKEN: key } = process.env;
  if (!account || !key)
    throw new Error("The account or the key of Cloudflare is missing. Only GitHub has it.");
  const names = entries(readFileSync(resolve(import.meta.dirname, "../../../fnox.toml"), "utf8"));
  const people = new Map<string, string>();
  for (const name of names) {
    // oxlint-disable-next-line no-await-in-loop -- there are only a few
    const { stdout } = await execa("fnox", ["get", name], { reject: false });
    const email = stdout.trim();
    if (!email)
      throw new Error(`${name} cannot be opened here. Set it again with \`fnox set ${name} -p github\`.`);
    // GitHub hides only the exact text, and Cloudflare gets the address in lowercase.
    if (process.env["GITHUB_ACTIONS"])
      console.log(`::add-mask::${email}\n::add-mask::${email.toLowerCase()}`);
    people.set(name, email);
  }
  const ask = askCloudflare(key);
  const { allowed, out } = await letIn(
    (method, path, body) => ask(method, `/accounts/${account}${path}`, body),
    people,
  );
  console.log(
    `${allowed} people may open the reports. ${out} others were signed out, if they were signed in.`,
  );
}
