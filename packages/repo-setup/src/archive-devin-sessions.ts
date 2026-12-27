// Archives the session of Devin that made a merged pull request, so that its list shows only open work.
// GitHub runs it after every merge, see .github/workflows/archive-devin-sessions.yml.
const api = "https://api.devin.ai/v3/organizations";

export interface Session {
  session_id: string;
  pull_requests: { pr_url: string; pr_state: string | null }[];
}

const has = <Key extends string>(value: unknown, key: Key): value is Record<Key, unknown> =>
  typeof value === "object" && value !== null && key in value;

/** Only what we read from Devin's answer. A changed answer must stop the workflow, not archive the wrong session. */
export function readSessions(answer: unknown): Session[] {
  const isPullRequest = (value: unknown) =>
    has(value, "pr_url") &&
    typeof value.pr_url === "string" &&
    has(value, "pr_state") &&
    (typeof value.pr_state === "string" || value.pr_state === null);
  const isSession = (value: unknown): value is Session =>
    has(value, "session_id") &&
    typeof value.session_id === "string" &&
    has(value, "pull_requests") &&
    Array.isArray(value.pull_requests) &&
    value.pull_requests.every(isPullRequest);

  if (!has(answer, "items") || !Array.isArray(answer.items) || !answer.items.every(isSession)) {
    throw new Error("The list of sessions from Devin looks different than its API page says.");
  }
  return answer.items;
}

/** A session can have several pull requests. It stays while another one is open, because Devin still needs it. */
export function finishedSessions(sessions: Session[], merged: string): string[] {
  return sessions
    .filter(({ pull_requests }) => {
      const others = pull_requests.filter(({ pr_url }) => pr_url !== merged);
      const madeIt = others.length < pull_requests.length;
      return madeIt && others.every(({ pr_state }) => /^(merged|closed)$/i.test(pr_state ?? ""));
    })
    .map(({ session_id }) => session_id);
}

if (import.meta.main) {
  const { DEVIN_API_KEY: key, DEVIN_ORG_ID: organization } = process.env;
  const merged = process.argv[2];
  if (!key || !organization)
    throw new Error("DEVIN_API_KEY or DEVIN_ORG_ID is missing, see docs/setup/devin.md.");
  if (!merged) throw new Error("Name the merged pull request by its address.");

  const ask = async (path: string, method = "GET"): Promise<unknown> => {
    const answer = await fetch(`${api}/${organization}/sessions${path}`, {
      method,
      headers: { Authorization: `Bearer ${key}` },
    });
    if (!answer.ok) throw new Error(`Devin answered ${answer.status} to ${method} sessions.`);
    return answer.json();
  };

  // 200 is the most that one answer can hold, and far more than we have open at once.
  const sessions = readSessions(await ask("?first=200&is_archived=false"));
  const finished = finishedSessions(sessions, merged);
  for (const id of finished) {
    // oxlint-disable-next-line no-await-in-loop -- there is hardly ever more than one
    await ask(`/${id.startsWith("devin-") ? id : `devin-${id}`}/archive`, "POST");
  }
  console.log(finished.length === 0 ? "No session of Devin to archive." : `Archived ${finished.length}.`);
}
