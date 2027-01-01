// The program at Cloudflare that says who and what is lent. `mise run pool:setup` puts it online.
import { Pool, type Sql, type Wish } from "./pool.ts";

interface Settings {
  /** `mise run pool:setup` takes it from fnox.toml. */
  POOL_KEY?: string;
  /** The part of Cloudflare's namespace that we use, see https://developers.cloudflare.com/durable-objects/api/namespace/ */
  POOLS: { getByName(name: string): { fetch(request: Request): Promise<Response> } };
}

/** What the tests can ask. Whoever moves this to another database has to answer the same. */
export type Question =
  | { do: "refresh"; pool: Record<string, string[]> }
  | ({ do: "borrow" } & Wish)
  | { do: "give back"; holder: string; clean: boolean }
  | { do: "show" };

/** One for each store and environment. Cloudflare lets it do one thing at a time. */
export class PoolObject {
  readonly #pool: Pool;

  constructor(state: { storage: { sql: Sql } }) {
    this.#pool = new Pool(state.storage.sql);
  }

  async fetch(request: Request): Promise<Response> {
    // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- only our own client has the key
    const question = (await request.json()) as Question;
    // No `await` from here on, so nothing else can come in between.
    switch (question.do) {
      case "refresh":
        return Response.json({
          changes: Object.entries(question.pool).flatMap(([kind, names]) => this.#pool.refresh(kind, names)),
        });
      case "borrow": {
        for (const kind of new Set(question.kinds)) {
          const wanted = question.kinds.filter((other) => other === kind).length;
          const all = this.#pool.size(kind);
          // Waiting would never help.
          if (wanted > all)
            return Response.json(
              { error: `The pool has ${all} of "${kind}", and ${wanted} are needed at once.` },
              { status: 400 },
            );
        }
        return Response.json({ loans: this.#pool.borrow(question) ?? null });
      }
      case "give back":
        this.#pool.giveBack(question.holder, question.clean);
        return Response.json({});
      case "show":
        return Response.json({ things: this.#pool.show() });
      default:
        return Response.json({ error: "Unknown question." }, { status: 400 });
    }
  }
}

/** Comparing the keys themselves takes longer the more of them is right. */
const isSame = async (one: string, other: string): Promise<boolean> =>
  (await hash(one)) === (await hash(other));
const hash = async (text: string) =>
  new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text))).toString();

export default {
  async fetch(request: Request, { POOL_KEY, POOLS }: Settings): Promise<Response> {
    // Without a key in the settings, nobody gets in.
    const given = request.headers.get("Authorization") ?? "";
    if (!POOL_KEY || !(await isSame(given, `Bearer ${POOL_KEY}`)))
      return Response.json({ error: "Wrong key." }, { status: 401 });
    if (request.method !== "POST") return Response.json({ error: "Only POST." }, { status: 405 });
    return POOLS.getByName(new URL(request.url).pathname).fetch(request);
  },
};
