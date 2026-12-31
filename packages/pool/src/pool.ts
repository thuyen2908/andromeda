/** The part of SQLite that we use. Cloudflare has it as `storage.sql`, and our tests take the one of Node. */
export interface Sql {
  exec(query: string, ...values: (string | number)[]): { toArray(): Record<string, unknown>[] };
}

export interface Loan {
  /** Such as "Employee" or "POS profile". */
  kind: string;
  name: string;
  /** The one before did not give it back, or its case failed. So it may still be clocked in, for example. */
  leftBehind: boolean;
}

export interface Wish {
  /** Who asks. Only the same one can give it back, and gets the same again when it asks twice. */
  holder: string;
  /** One entry for each thing, such as "Employee" twice. */
  kinds: string[];
  minutes: number;
}

/** Nobody may block the others for longer, also not by mistake. */
const longestLoan = 60;

/**
 * Lends people and POS profiles, so that no two test runs use the same one.
 * Everything here runs without a break in between, so it needs no locks: Cloudflare does one request after the other.
 * A loan that is over keeps its line until somebody else gets the thing. That is how the list knows what was left behind.
 */
export class Pool {
  readonly #sql: Sql;

  constructor(sql: Sql) {
    this.#sql = sql;
    sql.exec("create table if not exists things (kind text, name text, primary key (kind, name))");
    sql.exec(
      "create table if not exists loans (kind text, name text, holder text, place integer, until integer, left_behind integer, primary key (kind, name))",
    );
  }

  /**
   * Changes the pool of one kind only when it differs from `names`, and says how.
   * Loans stay, because other runs are working with these things.
   */
  refresh(kind: string, names: string[]): string[] {
    const before = this.#names(kind);
    const added = names.filter((name) => !before.includes(name));
    const gone = before.filter((name) => !names.includes(name));
    for (const name of gone) this.#sql.exec("delete from things where kind = ? and name = ?", kind, name);
    for (const name of added) this.#sql.exec("insert into things values (?, ?)", kind, name);
    return [
      ...gone.map((name) => `${kind}: ${name} does not fit any more`),
      ...added.map((name) => `${kind}: ${name} is new`),
    ];
  }

  #names(kind: string): string[] {
    return this.#sql
      .exec("select kind, name from things where kind = ?", kind)
      .toArray()
      .map((line) => read(line).name);
  }

  /** Lends everything of a wish or nothing. A half loan could make two cases wait for each other forever. */
  borrow({ holder, kinds, minutes }: Wish, now = Date.now()): Loan[] | undefined {
    const mine = this.#sql
      .exec(
        "select kind, name, left_behind from loans where holder = ? and until > ? order by place",
        holder,
        now,
      )
      .toArray();
    if (mine.length > 0)
      return mine.map((loan) => Object.assign(read(loan), { leftBehind: loan["left_behind"] === 1 }));

    const loans: Loan[] = [];
    for (const kind of kinds) {
      // The ones that were left behind come last.
      const free = this.#sql
        .exec(
          `select things.kind, things.name, loans.until from things left join loans using (kind, name)
          where things.kind = ? and coalesce(loans.until, 0) <= ? order by coalesce(loans.until, 0), random()`,
          kind,
          now,
        )
        .toArray()
        .find(({ name }) => !loans.some((loan) => loan.kind === kind && loan.name === name));
      if (!free) return undefined;
      loans.push({ ...read(free), leftBehind: free["until"] !== null });
    }
    const until = now + Math.min(minutes, longestLoan) * 60_000;
    for (const [place, { kind, name, leftBehind }] of loans.entries())
      this.#sql.exec(
        "insert or replace into loans values (?, ?, ?, ?, ?, ?)",
        kind,
        name,
        holder,
        place,
        until,
        leftBehind ? 1 : 0,
      );
    return loans;
  }

  /** `clean` is false after a failed case, because nobody knows what it left behind. */
  giveBack(holder: string, clean: boolean, now = Date.now()): void {
    if (clean) this.#sql.exec("delete from loans where holder = ?", holder);
    else this.#sql.exec("update loans set until = ? where holder = ? and until > ?", now, holder, now);
  }

  /** How many there are of a kind, lent or not. */
  size(kind: string): number {
    return this.#names(kind).length;
  }

  /** Everything in the pool, and until when it is lent. */
  show(now = Date.now()): { kind: string; name: string; lentUntil: string | null; leftBehind: boolean }[] {
    return this.#sql
      .exec("select kind, name, until from things left join loans using (kind, name) order by kind, name")
      .toArray()
      .map((line) => {
        const until = Number(line["until"] ?? 0);
        return Object.assign(read(line), {
          lentUntil: until > now ? new Date(until).toISOString() : null,
          leftBehind: until > 0 && until <= now,
        });
      });
  }
}

const read = (line: Record<string, unknown>): { kind: string; name: string } => ({
  kind: String(line["kind"]),
  name: String(line["name"]),
});
