import { expect, test } from "vitest";

import type { Ask } from "./cloudflare.ts";
import { entries, letIn } from "./people.ts";
import { groupName } from "./setup.ts";

/** Stands in for Cloudflare, and writes down every change. */
function cloudflare(users: string[] = []) {
  const changes: { path: string; body: unknown }[] = [];
  const answers: Record<string, unknown> = {
    "/access/groups?per_page=1000": [
      { id: "1", name: "Another group" },
      { id: "2", name: groupName },
    ],
    "/access/users?per_page=1000": users.map((email) => ({ email })),
  };
  const ask = async (method: string, path: string, body?: object) => {
    if (method !== "GET") changes.push({ path, body });
    return answers[path];
  };
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- it answers only what the test needs
  return { ask: ask as Ask, changes };
}

const jane = new Map([["REPORT_JANE", "Jane@Salon.test"]]);

test("finds every person in the file, and no other secret", () => {
  const config =
    'STAGING_WEB_URL = {}\nREPORT_JANE = { provider = "github" }\n# REPORT_OLD = {}\nREPORT_JOHN_DOE= {}';
  expect(entries(config)).toEqual(["REPORT_JANE", "REPORT_JOHN_DOE"]);
});

test("lets in exactly the people in the list", async () => {
  const { ask, changes } = cloudflare();
  await letIn(ask, jane);
  expect(changes).toEqual([
    {
      path: "/access/groups/2",
      body: { name: groupName, include: [{ email: { email: "jane@salon.test" } }] },
    },
  ]);
});

test("ends the login of everyone who is not in the list", async () => {
  const { ask, changes } = cloudflare(["jane@salon.test", "john@salon.test"]);
  await letIn(ask, jane);
  expect(changes.slice(1)).toEqual([
    { path: "/access/organizations/revoke_user", body: { email: "john@salon.test" } },
  ]);
});

test.each([
  ["an empty list", new Map<string, string>()],
  ["a value that is no address", new Map([...jane, ["REPORT_JOHN", "john"]])],
])("changes nothing with %s", async (_name, people) => {
  const { ask, changes } = cloudflare(["john@salon.test"]);
  await expect(letIn(ask, people)).rejects.toThrow("REPORT_");
  expect(changes).toEqual([]);
});

test.each(["PUT", "POST"])("never names an address in an error of %s", async (failing) => {
  const { ask } = cloudflare(["john@salon.test"]);
  const broken: Ask = (method, path, body) =>
    method === failing ? Promise.reject(new Error("john@salon.test not found")) : ask(method, path, body);
  await expect(letIn(broken, jane)).rejects.toThrow(/^(?!.*@).*$/);
});
