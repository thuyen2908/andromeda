/** Asks Cloudflare. The answer is what stands under `result`. */
export type Ask = <Answer>(method: "GET" | "POST" | "PUT", path: string, body?: object) => Promise<Answer>;

export const askCloudflare =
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
