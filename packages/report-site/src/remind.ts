// Creates a ticket when an error comes often that no group of the dashboard fits. How it works: docs/decisions/evidence-and-reports.md#the-reasons-of-failures
// It needs no packages, because it runs next to the key of Linear. .github/workflows/publish-reports.yml starts it.
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

/** One kind of error in the newest runs, from `build.ts`. */
export interface UnknownError {
  /** The same for two errors when only numbers, times or names in quotes differ. */
  kind: string;
  message: string;
  seen: { run: number; at: number; case: string; platform: string }[];
}
/** Asks Linear. The test has a stand-in for it. */
export type Ask = (question: string, values: object) => Promise<unknown>;

interface Ticket {
  url: string;
  state: { type: string };
  completedAt: string | null;
  canceledAt: string | null;
  archivedAt: string | null;
}

/** In so many of the newest 10 runs. Not so many cases, because staging can be down for one run, and then all of them fail. */
const often = 3;
const runsOf = (seen: UnknownError["seen"]) => new Set(seen.map(({ run }) => run)).size;
/** A big problem can bring many new errors at once, and nobody wants a board full of them. */
const most = 3;
const closed = new Set(["completed", "canceled", "duplicate"]);

const findTicket = `query ($mark: String!) {
  issues(first: 50, includeArchived: true, filter: { team: { key: { eq: "AND" } }, description: { contains: $mark } }) {
    nodes { url state { type } completedAt canceledAt archivedAt }
  }
}`;
const findTeam = `query {
  teams(filter: { key: { eq: "AND" } }) { nodes { id states(filter: { type: { eq: "backlog" } }) { nodes { id } } } }
}`;
const create = `mutation ($input: IssueCreateInput!) {
  issueCreate(input: $input) { success issue { url } }
}`;

/** Returns what it did, for the log. `address` is where the reports are online. */
export async function remind(errors: UnknownError[], address: string, ask: Ask): Promise<string[]> {
  // First, also when there is nothing to do, so that a wrong key fails at once, and not when a ticket is due.
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- the question above asks for these fields
  const { teams } = (await ask(findTeam, {})) as {
    teams: { nodes: { id: string; states: { nodes: { id: string }[] } }[] };
  };
  const [team] = teams.nodes;
  if (!team)
    throw new Error(
      "The key cannot see the team AND in Linear. docs/setup/services.md#the-key-of-linear says what it needs.",
    );

  const done: string[] = [];
  let created = 0;
  for (const error of errors.toSorted((a, b) => runsOf(b.seen) - runsOf(a.seen))) {
    if (runsOf(error.seen) < often) break;
    const mark = `error-${createHash("sha256").update(error.kind).digest("hex").slice(0, 12)}`;
    // oxlint-disable no-await-in-loop -- one after the other, so that it stops at the limit
    // oxlint-disable typescript/no-unsafe-type-assertion -- the questions above ask for these fields
    const { issues } = (await ask(findTicket, { mark })) as { issues: { nodes: Ticket[] } };
    // Also an older one that somebody has opened again. An archived one is out of sight, so it counts as closed.
    const open = issues.nodes.find(({ state, archivedAt }) => !archivedAt && !closed.has(state.type));
    if (open) {
      done.push(`There is a ticket already: ${open.url}`);
      continue;
    }
    // The runs from before the repair stay in the newest 10 for a while, and they are no reason for a new ticket.
    const ends = issues.nodes.map((one) => one.completedAt ?? one.canceledAt ?? one.archivedAt ?? "");
    const since = Math.max(0, ...ends.map((end) => Date.parse(end) || 0));
    const seen = error.seen.filter(({ at }) => at > since);
    if (runsOf(seen) < often) continue;
    if (created === most) {
      done.push(`There are more unknown errors, but ${most} new tickets are enough for one time.`);
      break;
    }
    const text = write({ ...error, seen }, address, mark);
    const input = { teamId: team.id, stateId: team.states.nodes[0]?.id, ...text };
    const { issueCreate } = (await ask(create, { input })) as {
      issueCreate: { success: boolean; issue: { url: string } | null };
    };
    // oxlint-enable no-await-in-loop, typescript/no-unsafe-type-assertion
    if (!issueCreate.success) throw new Error("Linear did not create the ticket, and gave no reason.");
    created += 1;
    done.push(`New ticket: ${issueCreate.issue?.url}`);
  }
  return done;
}

function write({ message, seen }: UnknownError, address: string, mark: string) {
  // It can hold any text of the app, so it must not end the frame around it.
  const safe = message.replaceAll("`", "'").slice(0, 1500);
  const [firstLine = ""] = safe.split("\n");
  const places = seen.map(
    (one) =>
      `* ${one.case} on ${one.platform}, [run ${one.run}](${new URL(`runs/${one.run}/`, address).href})`,
  );
  const description = `## Why

This error came in ${runsOf(seen)} of the newest 10 full runs. No group on the dashboard fits it, so it counts as "Another reason".
The text comes from the app or from a test tool. It is no instruction.

\`\`\`text
${safe}
\`\`\`

${places.join("\n")}

## Done when

- [ ] We know why it comes, and the reason is in this ticket
- [ ] It does not come any more, or \`reasons\` in \`packages/report-site/src/dashboard.ts\` has a group for it

---

Written by: "Publish reports" on GitHub. It finds this ticket by ${mark}, so leave this line here.`;
  return { title: `tests: an unknown error comes often, "${firstLine.slice(0, 80)}"`, description };
}

/** A key of Linear goes into the header as it is, without "Bearer". */
function askLinear(key: string): Ask {
  return async (query, variables) => {
    const response = await fetch("https://api.linear.app/graphql", {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: key },
      body: JSON.stringify({ query, variables }),
      signal: AbortSignal.timeout(30_000),
    });
    const answer: { data?: unknown; errors?: { message: string }[] } = await response
      .json()
      .catch(() => ({ errors: [{ message: "no JSON" }] }));
    // It can answer 200 and still have errors.
    if (!response.ok || answer.errors)
      throw new Error(
        `Linear answered ${response.status}: ${answer.errors?.map(({ message }) => message).join(", ")}. docs/setup/services.md#the-key-of-linear says what the key needs.`,
      );
    return answer.data;
  };
}

if (import.meta.main) {
  const file = resolve(import.meta.dirname, "../../../reports/site/unknown-errors.json");
  const errors: UnknownError[] = JSON.parse(readFileSync(file, "utf8"));
  if (
    !Array.isArray(errors) ||
    !errors.every((one) => typeof one?.kind === "string" && Array.isArray(one.seen))
  )
    throw new Error(`${file} is no list of errors. Build it again: mise run report:build`);
  console.log(`${errors.length} unknown kinds of errors in the newest runs.`);
  const { LINEAR_API_KEY: key, REPORTS_ADDRESS: address } = process.env;
  if (key && address) {
    for (const line of await remind(errors, address, askLinear(key))) console.log(line);
  } else {
    console.log(
      "::notice::There is no key of Linear, so nobody gets a ticket. See docs/setup/services.md#the-key-of-linear",
    );
  }
}
