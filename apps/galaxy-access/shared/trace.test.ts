import { strFromU8, strToU8, unzipSync, zipSync } from "fflate";
import { expect, test } from "vitest";

import { cleanTrace } from "./trace.ts";

const secrets = ["https://app.shop.test/", "jane@salon.test", 'pass"word1', "4711"];
// In parts, so that our own search for secrets does not take it for a real one.
const key = ["eyJhbGciOiJIUzI1NiJ9", "eyJzdWIiOiIxMjM0NTY3ODkwIn0", "c2lnbmF0dXJl"].join(".");

/** What is left of one file of a trace. */
function clean(name: string, content: string): string {
  const cleaned = unzipSync(cleanTrace(zipSync({ [name]: strToU8(content) }), secrets));
  return strFromU8(cleaned[name] ?? strToU8("left out"));
}

test.each([
  [
    "our address and the others of its domain",
    "see https://api.shop.test/x and app.shop.test",
    "see https://staging.example/x and staging.example",
  ],
  ["our username", "Hello Jane@Salon.test", "Hello <hidden>"],
  ["our username in an address", "/user/jane%40salon.test/tickets", "/user/<hidden>/tickets"],
  ["our password in JSON", String.raw`{"typed":"pass\"word1"}`, '{"typed":"<hidden>"}'],
  [
    "a PIN, but no number that holds it",
    'PIN 4711, ticket 47110, id "a4711"',
    'PIN <hidden>, ticket 47110, id "a4711"',
  ],
  ["a session key", `Bearer ${key}`, "Bearer <hidden>"],
  [
    "the PINs of all employees",
    '{"nickName":"Freya","password":"0815","pin":1234}',
    '{"nickName":"Freya","password":"<hidden>","pin":"<hidden>"}',
  ],
  ["a PIN from Firestore", '{"password":{"stringValue":"0815"}}', '{"password":{"stringValue":"<hidden>"}}'],
  [
    "a field in a text of a text",
    String.raw`"{\"accessToken\":\"abc\",\"name\":\"Freya\"}"`,
    String.raw`"{\"accessToken\":\"<hidden>\",\"name\":\"Freya\"}"`,
  ],
  ["a whole number", '{"pin":1.5e+3,"id":2}', '{"pin":"<hidden>","id":2}'],
  [
    "a whole value with quotes in it",
    String.raw`{"token":"ab\"cd","body":"{\"pin\":\"1\\\"2\",\"name\":\"Freya\"}"}`,
    String.raw`{"token":"<hidden>","body":"{\"pin\":\"<hidden>\",\"name\":\"Freya\"}"}`,
  ],
  [
    "what stands in a field for a password, but not in others",
    '["INPUT",{"type":"password","__playwright_value_":"0}8{15"}],["INPUT",{"type":"text","__playwright_value_":"Freya"}]',
    '["INPUT",{"type":"password","__playwright_value_":"<hidden>"}],["INPUT",{"type":"text","__playwright_value_":"Freya"}]',
  ],
  [
    "a key in an address",
    "/listen?database=x&gsessionid=AbC-1&SID=q_2&page=2",
    "/listen?database=x&gsessionid=<hidden>&SID=<hidden>&page=2",
  ],
])("hides %s", (_name, content, expected) => {
  expect(clean("resources/1.json", content)).toBe(expected);
});

test("hides cookies and keys of a call, and keeps the rest", () => {
  const request = {
    url: "https://app.shop.test/api",
    headers: [
      { name: "Authorization", value: "Basic abc" },
      { name: "accept", value: "text/html" },
    ],
    cookies: [{ name: "session", value: "abc" }],
    queryString: [{ name: "SID", value: "abc" }],
  };
  const call = { type: "resource-snapshot", snapshot: { request, response: { headers: [], cookies: [] } } };
  expect(JSON.parse(clean("0-trace.network", JSON.stringify(call)))).toMatchObject({
    snapshot: {
      request: {
        url: "https://staging.example/api",
        headers: [
          { name: "Authorization", value: "<hidden>" },
          { name: "accept", value: "text/html" },
        ],
        cookies: [],
        queryString: [{ name: "SID", value: "<hidden>" }],
      },
    },
  });
});

test.each([
  { method: "keyboardType", title: 'Type "0815"', params: { text: "0815" } },
  { method: "fill", title: 'Fill "0815"', params: { selector: "input", value: "0815" } },
])("hides what a test types with $method, also a PIN that we do not know", (action) => {
  const typed = { type: "before", ...action };
  expect(clean("0-trace.trace", JSON.stringify(typed))).not.toContain("0815");
});

test("leaves out the pictures between the steps", () => {
  const picture = { type: "screencast-frame", sha1: "1.jpeg" };
  expect(clean("0-trace.trace", `${JSON.stringify(picture)}\n`)).toBe("");
  expect(clean("screencast/1.jpeg", "x")).toBe("left out");
});

test("refuses a trace when a secret is left in a file that is no text", () => {
  const picture = new Uint8Array([0xff, 0xd8, ...strToU8("jane@salon.test")]);
  expect(() => cleanTrace(zipSync({ "resources/1.jpeg": picture }), secrets)).toThrow("A secret is left");
});
