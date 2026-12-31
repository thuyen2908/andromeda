// Sets up Cloudflare for the reports: the bucket, the program that shows what is in it, and its password.
// The owner runs it with `mise run report:setup`, and types the key. It can run again, for example after a change of the password in fnox.toml.
import { resolve } from "node:path";
import { createInterface } from "node:readline/promises";
import { Writable } from "node:stream";

import { execaSync } from "execa";

import { type Ask, askCloudflare } from "./cloudflare.ts";

const name = "andromeda-reports";
const password = process.env["REPORTS_PASSWORD"];
// Short ones can be guessed, wrangler cuts a space at the end, and the program cannot compare other letters.
if (!/^[!-~]{16,}$/.test(password ?? "")) {
  throw new Error(
    "REPORTS_PASSWORD needs at least 16 letters, digits or signs of the English keyboard, without spaces. Set a new one with `fnox set REPORTS_PASSWORD`, and use mise run report:setup.",
  );
}

// The key stays hidden, so only our own code writes to the screen.
const prompt = createInterface({
  input: process.stdin,
  output: new Writable({ write: (_chunk, _encoding, done) => done() }),
  terminal: true,
});
process.stdout.write("Paste the key from Cloudflare. It stays hidden: ");
const key = (await prompt.question("")).trim();
prompt.close();
process.stdout.write("\n");
if (!key) throw new Error("Nothing was typed. Run it again.");

const ask = askCloudflare(key);
const [account, ...others] = await ask<{ id: string }[]>("GET", "/accounts");
if (!account || others.length > 0) throw new Error("The key must be for exactly one account.");
const inAccount: Ask = (method, path, body) => ask(method, `/accounts/${account.id}${path}`, body);

const { buckets } = await inAccount<{ buckets: { name: string }[] }>("GET", "/r2/buckets?per_page=1000");
if (!buckets.some((bucket) => bucket.name === name)) await inAccount("POST", "/r2/buckets", { name });

const options = {
  cwd: resolve(import.meta.dirname, ".."),
  env: { CLOUDFLARE_API_TOKEN: key, CLOUDFLARE_ACCOUNT_ID: account.id },
  stdout: "inherit",
  stderr: "inherit",
} as const;
// On Windows, wrangler is a script. Unlike Node, execa starts one without a shell.
execaSync("wrangler", ["deploy"], options);
// Until this is done, the program lets nobody in.
execaSync("wrangler", ["secret", "put", "REPORTS_PASSWORD"], { ...options, input: password });

const { subdomain } = await inAccount<{ subdomain: string }>("GET", "/workers/subdomain");
console.log(`Address: https://${name}.${subdomain}.workers.dev/\nAccount ID, for the agent: ${account.id}`);
