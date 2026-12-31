import { createInterface } from "node:readline/promises";
import { Writable } from "node:stream";

/** Asks Cloudflare. The answer is what stands under `result`. */
export type Ask = <Answer>(method: "GET" | "POST", path: string, body?: object) => Promise<Answer>;

const askCloudflare =
  (key: string): Ask =>
  async <Answer>(method: string, path: string, body?: object): Promise<Answer> => {
    const answer = await fetch(`https://api.cloudflare.com/client/v4${path}`, {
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

/** Asks the person for the key, and finds the account that it belongs to. */
export async function signInToCloudflare(): Promise<{ key: string; accountId: string; ask: Ask }> {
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
  return { key, accountId: account.id, ask };
}
