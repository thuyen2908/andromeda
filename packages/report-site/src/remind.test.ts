import { expect, test } from "vitest";

import { unknownErrors } from "./dashboard.ts";
import { type Ask, remind } from "./remind.ts";
import { type Run, readRun } from "./runs.ts";

const day = 24 * 60 * 60 * 1000;
const line = (run: number, messages: string[]) =>
  JSON.stringify({
    name: `Galaxy Access, run ${run}`,
    timestamp: run * day,
    testResults: Object.fromEntries(
      messages.map((message, index) => {
        const labels = [
          { name: "tag", value: `GC-${index + 1}` },
          { name: "platform", value: "web" },
        ];
        return [index, { name: `Case ${index}`, status: "failed", message, labels }];
      }),
    ),
  });

/** The day of a run is its number. */
const runs = (...numbers: number[]): Run[] => {
  const result = { job: "failure", passed: 0, failed: 1, skipped: 0, seconds: 1 };
  const platforms = { web: result, android: result };
  return numbers.map((number) =>
    readRun(JSON.stringify({ number, id: number, date: new Date(number * day).toISOString(), platforms })),
  );
};
/** As "Publish reports" finds them. */
const errorsIn = (history: string[]) =>
  unknownErrors(history, runs(...history.map((one) => Number(/run (\d+)/.exec(one)?.[1]))));

interface Ticket {
  url: string;
  title: string;
  description: string;
  state: { type: string };
  completedAt: string | null;
  canceledAt: null;
  archivedAt: string | null;
}
/** Linear, as far as we use it. */
function standIn() {
  const tickets: Ticket[] = [];
  const answer = (question: string, values: { mark?: string; input?: Ticket }) => {
    if (values.input) {
      const url = `https://linear.app/AND-${tickets.length + 1}`;
      tickets.push({
        ...values.input,
        url,
        state: { type: "backlog" },
        completedAt: null,
        canceledAt: null,
        archivedAt: null,
      });
      return { issueCreate: { success: true, issue: { url } } };
    }
    if (question.includes("teams"))
      return { teams: { nodes: [{ id: "team", states: { nodes: [{ id: "backlog" }] } }] } };
    const nodes = tickets.filter(({ description }) => description.includes(values.mark ?? "")).toReversed();
    return { issues: { nodes } };
  };
  const ask: Ask = (question, values) => Promise.resolve(answer(question, values));
  return { tickets, ask };
}
const address = "https://reports.example.com/";

test("an unknown error that comes in three runs gets one ticket, and the next run makes no second one", async () => {
  const { tickets, ask } = standIn();
  const history = [
    line(61, ["Error: slot 7 ``` is odd"]),
    line(62, ["Error: slot 12 ``` is odd", "Error: rare"]),
  ];

  expect(await remind(errorsIn(history), address, ask)).toEqual([]);
  history.push(line(63, ["Error: slot 3 ``` is odd", "expect(locator).toBeVisible() failed"]));
  expect(await remind(errorsIn(history), address, ask)).toEqual(["New ticket: https://linear.app/AND-1"]);
  history.push(line(64, ["Error: slot 9 ``` is odd"]));
  expect(await remind(errorsIn(history), address, ask)).toEqual([
    "There is a ticket already: https://linear.app/AND-1",
  ]);

  expect(tickets).toHaveLength(1);
  expect(tickets[0]?.title).toBe(`tests: an unknown error comes often, "Error: slot 3 ''' is odd"`);
  expect(tickets[0]?.description).toContain("came in 3 of the newest 10 full runs");
  expect(tickets[0]?.description).toContain("* GC-1 on Web, [run 61](https://reports.example.com/runs/61/)");
});

test("after the repair, only new failures count", async () => {
  const { tickets, ask } = standIn();
  const history = [61, 62, 63].map((run) => line(run, ["Error: odd"]));
  await remind(errorsIn(history), address, ask);
  const [first] = tickets;
  if (first)
    Object.assign(first, { state: { type: "completed" }, completedAt: new Date(63.5 * day).toISOString() });

  history.push(line(64, ["Error: odd"]));
  expect(await remind(errorsIn(history), address, ask)).toEqual([]);
  history.push(line(65, ["Error: odd"]), line(66, ["Error: odd"]));
  expect(await remind(errorsIn(history), address, ask)).toEqual(["New ticket: https://linear.app/AND-2"]);
});

test("an archived ticket counts as closed", async () => {
  const { tickets, ask } = standIn();
  const history = [61, 62, 63].map((run) => line(run, ["Error: odd"]));
  await remind(errorsIn(history), address, ask);
  const [first] = tickets;
  if (first) first.archivedAt = new Date(63.5 * day).toISOString();
  history.push(...[64, 65, 66].map((run) => line(run, ["Error: odd"])));
  expect(await remind(errorsIn(history), address, ask)).toEqual(["New ticket: https://linear.app/AND-2"]);
});

test("an older ticket that is open again is enough", async () => {
  const { tickets, ask } = standIn();
  const history = [61, 62, 63].map((run) => line(run, ["Error: odd"]));
  await remind(errorsIn(history), address, ask);
  const [first] = tickets;
  if (first) tickets.push({ ...first, url: "https://linear.app/AND-2", state: { type: "completed" } });
  expect(await remind(errorsIn(history), address, ask)).toEqual([
    "There is a ticket already: https://linear.app/AND-1",
  ]);
});

test("one run where everything fails is no reason for a ticket", async () => {
  const { ask } = standIn();
  const history = [line(61, ["Error: down", "Error: down", "Error: down", "Error: down"])];
  expect(await remind(errorsIn(history), address, ask)).toEqual([]);
});

test("only the newest 10 runs count, also those without a report", () => {
  const history = [61, 62, 63].map((run) => line(run, ["Error: odd"]));
  const all = runs(...Array.from({ length: 12 }, (_, index) => 61 + index));
  expect(unknownErrors(history, all).flatMap(({ seen }) => seen.map(({ run }) => run))).toEqual([63]);
});

test("many new errors at once do not fill the board", async () => {
  const { tickets, ask } = standIn();
  const errors = ["one", "two", "three", "four", "five"].map((word) => `Error: ${word}`);
  const said = await remind(errorsIn([61, 62, 63].map((run) => line(run, errors))), address, ask);
  expect(tickets).toHaveLength(3);
  expect(said.at(-1)).toContain("There are more unknown errors");
});
