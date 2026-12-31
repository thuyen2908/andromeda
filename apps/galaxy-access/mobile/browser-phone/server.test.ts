import { once } from "node:events";
import { mkdtempSync, writeFileSync } from "node:fs";
import type { AddressInfo } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { afterAll, beforeAll, expect, test, vi } from "vitest";
import { WebSocket } from "ws";

import { pageAddress, serve } from "./server.ts";

let server: Awaited<ReturnType<typeof serve>>;
let address = "";

beforeAll(async () => {
  const file = join(mkdtempSync(join(tmpdir(), "andromeda-")), "big");
  writeFileSync(file, "0123456789");
  const page = { "index.html": Buffer.from("<p>phone</p>") };
  server = await serve({ page, big: new Map([["/files/big", file]]) }, 0);
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion -- it listens on a port, and not on a file
  address = `127.0.0.1:${(server.address() as AddressInfo).port}`;
});
afterAll(() => {
  vi.unstubAllEnvs();
  server.close();
});

test("gives the page with what a browser needs for shared memory", async () => {
  const answer = await fetch(`http://${address}/`);
  expect(await answer.text()).toBe("<p>phone</p>");
  expect(answer.headers.get("cross-origin-embedder-policy")).toBe("require-corp");
});

test.each([
  ["bytes=2-4", "234", "bytes 2-4/10"],
  ["bytes=7-", "789", "bytes 7-9/10"],
  ["bytes=8-99", "89", "bytes 8-9/10"],
])("gives a part of a big file, for %s", async (range, text, says) => {
  const answer = await fetch(`http://${address}/files/big`, { headers: { range } });
  expect([answer.status, await answer.text(), answer.headers.get("content-range")]).toEqual([
    206,
    text,
    says,
  ]);
});

test("gives the whole file for a range that it does not know", async () => {
  const answer = await fetch(`http://${address}/files/big`, { headers: { range: "bytes=-3" } });
  expect([answer.status, await answer.text()]).toEqual([200, "0123456789"]);
});

test("no other page can use our way to the internet", async () => {
  const socket = new WebSocket(`ws://${address}/wisp/`, { origin: "https://example.com" });
  await expect(once(socket, "open")).rejects.toThrow("socket hang up");
});

vi.mock("node:dns/promises", () => ({ lookup: () => Promise.resolve([{ address: "10.0.0.1", family: 4 }]) }));

test.each(["127.0.0.1", "192.168.1.1", "localhost", "localhost.", "127.1", "leads-inside.example.com"])(
  "the phone cannot reach %s, also with another proxy than the one of Claude's cloud",
  async (host) => {
    vi.stubEnv("CLAUDE_CODE_REMOTE", "");
    vi.stubEnv("HTTPS_PROXY", `http://${address}`);
    const socket = new WebSocket(`ws://${address}/wisp/`, { origin: new URL(pageAddress).origin });
    const messages: Buffer[] = [];
    socket.on("message", (message: Buffer) => messages.push(message));
    await once(socket, "open");
    // Open connection 7, over TCP, to port 80.
    socket.send(Buffer.concat([Buffer.from([1, 7, 0, 0, 0, 1, 80, 0]), Buffer.from(host)]));
    // Closed, number 7, because of an error.
    await expect.poll(() => messages.at(-1)?.toString("hex")).toBe("040700000003");
    socket.close();
  },
);
