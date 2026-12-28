import { expect, test } from "vitest";

import worker, { type Bucket } from "./worker.ts";

const files: Record<string, string> = { "index.html": "start", "runs/61/index.html": "report" };
const REPORTS: Bucket = {
  get: async (key, { onlyIf }) => {
    const text = files[key];
    if (text === undefined) return null;
    const known = onlyIf.get("If-None-Match") === '"1"';
    const about = {
      httpEtag: '"1"',
      writeHttpMetadata: (headers: Headers) => headers.set("Content-Type", "text/html"),
    };
    return known ? about : { ...about, body: new Blob([text]).stream() };
  },
};
const open = (path: string, options: RequestInit = {}, login: { access?: object } = { access: {} }) =>
  worker.fetch(new Request(`https://reports.example${path}`, options), { REPORTS }, login);

test.each(["/", "/runs/61/", "/runs/61/data/attachments/1.mp4"])(
  "shows nothing of %s without a login",
  async (path) => {
    const answer = await open(path, {}, {});
    expect(answer.status).toBe(403);
    expect(await answer.text()).toBe("Only for people who signed in.");
  },
);

test.each([
  ["/", "start"],
  ["/runs/61/", "report"],
  ["/runs/61/index.html?v=1", "report"],
])("%s shows its file", async (path, text) => {
  expect(await (await open(path)).text()).toBe(text);
});

test("says that a report is gone, and links to the list", async () => {
  const answer = await open("/runs/1/");
  expect(answer.status).toBe(404);
  expect(await answer.text()).toContain('href="/runs/"');
});

test("sends nothing again that the browser has already", async () => {
  expect((await open("/", { headers: { "If-None-Match": '"1"' } })).status).toBe(304);
});

test("only reads", async () => {
  expect((await open("/", { method: "DELETE" })).status).toBe(405);
});
