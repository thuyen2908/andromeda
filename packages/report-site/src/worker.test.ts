import { expect, test } from "vitest";

import worker, { type Bucket } from "./worker.ts";

const video = "/runs/61/data/attachments/1.mp4";
const files: Record<string, string> = {
  "index.html": "start",
  "runs/61/index.html": "report",
  [video.slice(1)]: "0123456789",
};

/** Cloudflare's page says that its bucket fails for a part after the end. `wrangler dev` sends the whole file. */
let failsAfterTheEnd = true;

const REPORTS: Bucket = {
  head: async (key) => (files[key] === undefined ? null : { size: files[key].length }),
  get: async (key, { onlyIf, range }) => {
    const text = files[key];
    if (text === undefined) return null;
    const about = {
      size: text.length,
      httpEtag: '"1"',
      writeHttpMetadata: (headers: Headers) => headers.set("Content-Type", "video/mp4"),
    };
    if (onlyIf.get("If-None-Match") === '"1"') return about;
    const [, first = "", last = ""] = /^bytes=(\d*)-(\d*)$/.exec(range?.get("Range") ?? "") ?? [];
    const wanted = first ? Number(first) : last ? Math.max(0, text.length - Number(last)) : 0;
    if (wanted >= text.length && failsAfterTheEnd) throw new Error("get: not satisfiable (10039)");
    const offset = wanted >= text.length ? 0 : wanted;
    const end = first && last ? Math.min(Number(last) + 1, text.length) : text.length;
    const body = new Blob([text.slice(offset, end)]).stream();
    return { ...about, range: { offset, length: end - offset }, body };
  },
};
const right = "right";
const login = (text: string) => `Basic ${btoa(text)}`;
const open = (path: string, options: RequestInit = {}, Authorization = login(`andromeda:${right}`)) => {
  const request = new Request(`https://reports.example${path}`, options);
  if (Authorization) request.headers.set("Authorization", Authorization);
  return worker.fetch(request, { REPORTS, REPORTS_PASSWORD: right });
};
const openPart = (Range: string, path = video, method = "GET", headers: Record<string, string> = {}) =>
  open(path, { method, headers: { Range, ...headers } });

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

test.each([
  ["no login", "/", ""],
  ["no login, for a video", video, ""],
  ["a wrong password", "/", login("andromeda:wrong")],
  ["a wrong username", "/", login("somebody:right")],
  ["a part of the password", "/", login("andromeda:righ")],
])("shows nothing and asks for the login with %s", async (_name, path, Authorization) => {
  const answer = await open(path, {}, Authorization);
  expect(answer.status).toBe(401);
  expect(answer.headers.get("WWW-Authenticate")).toContain("Basic");
  expect(await answer.text()).toContain("needs the username");
});

test.each(["", "undefined"])(
  "lets nobody in when the program has no password, also not with '%s'",
  async (typed) => {
    const headers = { Authorization: login(`andromeda:${typed}`) };
    expect(
      (await worker.fetch(new Request("https://reports.example/", { headers }), { REPORTS })).status,
    ).toBe(401);
  },
);

test("sends nothing again that the browser has already", async () => {
  expect((await open("/", { headers: { "If-None-Match": '"1"' } })).status).toBe(304);
});

test("only reads", async () => {
  expect((await open("/", { method: "DELETE" })).status).toBe(405);
});

test("says that a player can ask for a part of a video", async () => {
  const answer = await open(video);
  expect(answer.status).toBe(200);
  expect(answer.headers.get("Accept-Ranges")).toBe("bytes");
  expect(answer.headers.get("Content-Length")).toBe("10");
});

test.each([
  ["the first bytes", "bytes=0-1", "01", "bytes 0-1/10"],
  ["the middle", "bytes=4-6", "456", "bytes 4-6/10"],
  ["everything from a place on", "bytes=7-", "789", "bytes 7-9/10"],
  ["the end", "bytes=-3", "789", "bytes 7-9/10"],
  ["more than there is", "bytes=8-99", "89", "bytes 8-9/10"],
  ["the whole file as a part", "bytes=0-", "0123456789", "bytes 0-9/10"],
])("sends %s", async (_name, range, text, place) => {
  const answer = await openPart(range);
  expect(answer.status).toBe(206);
  expect(answer.headers.get("Content-Range")).toBe(place);
  expect(answer.headers.get("Content-Length")).toBe(`${text.length}`);
  expect(await answer.text()).toBe(text);
});

test.each([true, false])("refuses a part after the end, also when the bucket fails: %s", async (fails) => {
  failsAfterTheEnd = fails;
  const answer = await openPart("bytes=10-");
  expect(answer.status).toBe(416);
  expect(answer.headers.get("Content-Range")).toBe("bytes */10");
});

test("sends no part that the browser has already", async () => {
  const answer = await openPart("bytes=0-1", video, "GET", { "If-None-Match": '"1"' });
  expect(answer.status).toBe(304);
  expect(answer.headers.get("Content-Range")).toBeNull();
});

test.each([
  ["several parts", "bytes=0-1,4-5", video],
  ["a part that ends before it starts", "bytes=5-3", video],
  ["the last 0 bytes", "bytes=-0", video],
  ["something else", "lines=1-2", video],
  ["a part of a page, which can change", "bytes=0-1", "/"],
])("sends the whole file when asked for %s", async (_name, range, path) => {
  const answer = await openPart(range, path);
  expect(answer.status).toBe(200);
  expect(await answer.text()).toBe(files[path === "/" ? "index.html" : path.slice(1)]);
});

test("HEAD says how long the whole file is, and sends nothing", async () => {
  const answer = await openPart("bytes=0-1", video, "HEAD");
  expect(answer.status).toBe(200);
  expect(answer.headers.get("Content-Length")).toBe("10");
  expect(await answer.text()).toBe("");
});
