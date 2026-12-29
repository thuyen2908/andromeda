import { expect, test } from "vitest";

import type { Ask } from "./cloudflare.ts";
import { setUp } from "./setup.ts";

type Thing = Record<string, unknown> & { id: string; name: string };

/** An account at Cloudflare that remembers what was made in it. */
function account(existing: Record<string, Thing[]> = {}) {
  const things: Record<string, Thing[]> = { ...existing };
  const made: { path: string; body: object }[] = [];
  const ask = async (method: string, address: string, body?: object): Promise<unknown> => {
    const path = address.split("?")[0] ?? "";
    if (method === "GET")
      return path === "/r2/buckets" ? { buckets: things[path] ?? [] } : (things[path] ?? []);
    made.push({ path, body: body ?? {} });
    const thing = { name: "", ...body, id: `${path}-${made.length}` };
    things[path] = [...(things[path] ?? []), thing];
    return thing;
  };
  const deploy = () => {
    things["/workers/workers"] = [{ id: "worker-id", name: "andromeda-reports" }];
  };
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the answers have the shape that the caller asks for
  return { ask: ask as Ask, made, deploy };
}
const email = async () => "owner@example.com";

test("only the group knows an email address, and the login asks the group", async () => {
  const { ask, made, deploy } = account();
  await setUp(ask, email, deploy);
  const withEmail = made.filter(({ body }) => JSON.stringify(body).includes("owner@example.com"));
  expect(withEmail.map(({ path }) => path)).toEqual(["/access/groups"]);
  const group = made.findIndex(({ path }) => path === "/access/groups") + 1;
  expect(made.at(-1)?.body).toMatchObject({
    destinations: [{ type: "worker", worker_id: "worker-id" }],
    session_duration: "730h",
    policies: [{ decision: "allow", include: [{ group: { id: `/access/groups-${group}` } }] }],
  });
});

test("takes the login by code that is there, and not another login with our name", async () => {
  const { ask, made, deploy } = account({
    "/access/identity_providers": [
      { id: "saml", name: "Code by email", type: "saml" },
      { id: "code", name: "One-time PIN login", type: "onetimepin" },
    ],
  });
  await setUp(ask, email, deploy);
  expect(made.map(({ path }) => path)).not.toContain("/access/identity_providers");
  expect(made.at(-1)?.body).toMatchObject({ allowed_idps: ["code"] });
});

test("a second run changes nothing, and asks for no address", async () => {
  const { ask, made, deploy } = account();
  await setUp(ask, email, deploy);
  const before = made.length;
  await setUp(ask, () => Promise.reject(new Error("It asked for an address.")), deploy);
  expect(made).toHaveLength(before);
});

/** Sets it up in an account that has our group and a login with our name already. */
const setUpAgain = (app: object) => {
  const { ask, deploy } = account({
    "/access/groups": [{ id: "ours", name: "People who can open the reports" }],
    "/access/apps": [{ id: "app", name: "Test reports", ...app }],
  });
  return setUp(ask, email, deploy);
};
const guards = (worker_id: string) => [{ type: "worker", worker_id }];
const ourGroup = { decision: "allow", include: [{ group: { id: "ours" } }] };
const everyone = { decision: "allow", include: [{ everyone: {} }] };

test("takes the login that is there when it guards our Worker for our group", async () => {
  await expect(
    setUpAgain({ destinations: guards("worker-id"), policies: [ourGroup] }),
  ).resolves.toBeUndefined();
});

test.each([
  ["guards a Worker that was deleted", { destinations: guards("deleted"), policies: [ourGroup] }],
  ["lets in everyone", { destinations: guards("worker-id"), policies: [ourGroup, everyone] }],
  ["lets in nobody", { destinations: guards("worker-id"), policies: [] }],
])("stops at a login with our name that %s", async (_why, app) => {
  await expect(setUpAgain(app)).rejects.toThrow("guards something else");
});
