// Puts the list of who and what is lent online at Cloudflare. The owner runs it with `mise run pool:setup`, and types the key.
// It can run again, for example after a change of the program or of POOL_KEY in fnox.toml. The list itself stays.
import { resolve } from "node:path";

import { signInToCloudflare } from "@repo/report-site/cloudflare";
import { execaSync } from "execa";

const password = process.env["POOL_KEY"];
if (!password) throw new Error("POOL_KEY is missing. Use mise run pool:setup.");

const { key, accountId, ask } = await signInToCloudflare();
const options = {
  cwd: resolve(import.meta.dirname, ".."),
  env: { CLOUDFLARE_API_TOKEN: key, CLOUDFLARE_ACCOUNT_ID: accountId },
  stdout: "inherit",
  stderr: "inherit",
} as const;
execaSync("wrangler", ["deploy"], options);
// Until this is done, the program answers nobody.
execaSync("wrangler", ["secret", "put", "POOL_KEY"], { ...options, input: password });

const { subdomain } = await ask<{ subdomain: string }>("GET", `/accounts/${accountId}/workers/subdomain`);
console.log(`Address, for \`src/client.ts\`: https://andromeda-pool.${subdomain}.workers.dev`);
