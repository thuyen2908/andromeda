// Sets up Cloudflare for the reports: the bucket, the program that shows them, and the login in front of it.
// The owner runs it with `mise run report:setup`, and types the key. It makes only what is missing, so it can run again.
import { resolve } from "node:path";
import { createInterface } from "node:readline/promises";
import { Writable } from "node:stream";

import { execaSync } from "execa";

const name = "andromeda-reports";
/** Who may open the reports. Only this group decides it, so nothing else has to change for a new person. */
const groupName = "People who can open the reports";
const appName = "Test reports";

interface Named {
  id: string;
  name: string;
  type?: string;
}
interface App extends Named {
  destinations?: { type: string; worker_id?: string }[];
  policies?: { decision: string; include: { group?: { id: string } }[] }[];
}
/** Asks Cloudflare, for one account. The answer is what stands under `result`. */
export type Ask = <Answer>(method: "GET" | "POST", path: string, body?: object) => Promise<Answer>;

type Wanted = { name: string } & Record<string, unknown>;

async function findOrMake(ask: Ask, path: string, wanted: Wanted): Promise<Named> {
  const all = await ask<Named[]>("GET", `${path}?per_page=1000`);
  // There can be only one login by code, whatever its name is. And another login could have the name of ours.
  const byCode = wanted["type"] === "onetimepin";
  const same = (one: Named) => (byCode ? one.type === "onetimepin" : one.name === wanted.name);
  const found = all.find((one) => same(one));
  const thing = found ?? (await ask<Named>("POST", path, wanted));
  console.log(`${found ? "Already there" : "Made"}: ${wanted.name}`);
  return thing;
}

/** Whether the login guards our Worker, and only the people in our group get in. */
const isOurs = ({ destinations = [], policies = [] }: App, worker: string, group: string): boolean =>
  destinations.some(({ type, worker_id }) => type === "worker" && worker_id === worker) &&
  policies.length > 0 &&
  policies.every(
    ({ decision, include }) => decision === "allow" && include.every((rule) => rule.group?.id === group),
  );

/** Makes everything in the account that is missing. It never changes what is there, such as the people in the group. */
export async function setUp(ask: Ask, askEmail: () => Promise<string>, deploy: () => void): Promise<void> {
  const { buckets } = await ask<{ buckets: { name: string }[] }>("GET", "/r2/buckets?per_page=1000");
  if (!buckets.some((bucket) => bucket.name === name)) await ask("POST", "/r2/buckets", { name });

  // It shows nothing before the login works, so it can be online already.
  deploy();
  const workers = await ask<Named[]>("GET", "/workers/workers?per_page=100");
  const worker = workers.find((one) => one.name === name);
  if (!worker)
    throw new Error(`Cloudflare has no Worker ${name}, although it was just put online. Try again.`);

  // New accounts do not have it.
  const code = await findOrMake(ask, "/access/identity_providers", {
    name: "Code by email",
    type: "onetimepin",
    config: {},
  });
  const groups = await ask<Named[]>("GET", "/access/groups?per_page=1000");
  const group =
    groups.find((one) => one.name === groupName) ??
    (await ask<Named>("POST", "/access/groups", {
      name: groupName,
      include: [{ email: { email: await askEmail() } }],
    }));
  // Another one with this name could let in other people, or guard a Worker that was deleted since then.
  const apps = await ask<App[]>("GET", "/access/apps?per_page=1000");
  if (apps.some((app) => app.name === appName && !isOurs(app, worker.id, group.id))) {
    throw new Error(
      `Cloudflare has a login "${appName}" that guards something else, or lets in more than the group "${groupName}". Look at it under Zero Trust, Access controls, Applications. Delete it there when nobody needs it, and run this again.`,
    );
  }
  await findOrMake(ask, "/access/apps", {
    name: appName,
    type: "self_hosted",
    // The Worker itself, so every address of it needs the login.
    destinations: [{ type: "worker", worker_id: worker.id }],
    allowed_idps: [code.id],
    auto_redirect_to_identity: true,
    // One month, the longest that Cloudflare allows.
    session_duration: "730h",
    policies: [{ name: groupName, decision: "allow", include: [{ group: { id: group.id } }] }],
  });
}

if (import.meta.main) {
  let hidden = false;
  const output = new Writable({
    write(chunk, _encoding, done) {
      if (!hidden) process.stdout.write(chunk);
      done();
    },
  });
  // Without a history, or the arrow key would bring the hidden key back at the next question.
  const prompt = createInterface({ input: process.stdin, output, terminal: true, historySize: 0 });
  const question = async (text: string, hide = false): Promise<string> => {
    // Only the prompt itself may write a visible question. It clears the line first, also what somebody else wrote there.
    if (hide) process.stdout.write(text);
    hidden = hide;
    const answer = (await prompt.question(hide ? "" : text)).trim();
    hidden = false;
    if (hide) process.stdout.write("\n");
    if (!answer) throw new Error("Nothing was typed. Run it again.");
    return answer;
  };

  const base = "https://api.cloudflare.com/client/v4";
  const key = await question("Paste the key from Cloudflare. It stays hidden: ", true);
  const ask = async <Answer>(method: string, path: string, body?: object): Promise<Answer> => {
    const answer = await fetch(`${base}${path}`, {
      method,
      headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
      ...(body ? { body: JSON.stringify(body) } : {}),
    });
    const { success, errors, result }: { success: boolean; errors: { message: string }[]; result: Answer } =
      await answer.json();
    if (!success) {
      const why = errors.map(({ message }) => message).join(", ");
      throw new Error(
        `Cloudflare refused ${method} ${path}: ${why}. Does the key have every right on the page?`,
      );
    }
    return result;
  };

  const [account, ...others] = await ask<Named[]>("GET", "/accounts");
  if (!account || others.length > 0) throw new Error("The key must be for exactly one account.");
  const inAccount: Ask = (method, path, body) => ask(method, `/accounts/${account.id}${path}`, body);
  await setUp(
    inAccount,
    () => question("Your email address, for the code to sign in: "),
    () => {
      // On Windows, wrangler is a script. Unlike Node, execa starts one without a shell.
      execaSync("wrangler", ["deploy"], {
        cwd: resolve(import.meta.dirname, ".."),
        env: { CLOUDFLARE_API_TOKEN: key, CLOUDFLARE_ACCOUNT_ID: account.id },
        stdio: "inherit",
      });
    },
  );
  prompt.close();

  const { subdomain } = await inAccount<{ subdomain: string }>("GET", "/workers/subdomain");
  const address = `https://${name}.${subdomain}.workers.dev/`;
  const answer = await fetch(address, { redirect: "manual" });
  const login = new URL(answer.headers.get("Location") ?? address).host.endsWith(".cloudflareaccess.com");
  console.log(
    login
      ? "The login works: without it, nobody sees anything."
      : `Without a login, the page answers ${answer.status}, and not yet with the login page. Wait a minute and open it.`,
  );
  console.log(`Address: ${address}\nAccount ID, for the agent: ${account.id}`);
}
