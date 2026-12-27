import { expect, test } from "vitest";

import { unusedSecrets } from "./unused-secrets.ts";

const config = `[secrets]
WEB_URL = { provider = "web", value = "abc" }
WEB_URL_OLD = { provider = "web", value = "abc" }

[providers.web]
type = "age"
`;

test("names a secret that no file mentions, also when a longer or shorter name is used", () => {
  expect(unusedSecrets(config, "fnox get WEB_URL")).toEqual(["WEB_URL_OLD"]);
  expect(unusedSecrets(config, "fnox get WEB_URL_OLD")).toEqual(["WEB_URL"]);
});

test("is quiet when each secret is used", () => {
  expect(unusedSecrets(config, "WEB_URL\nWEB_URL_OLD")).toEqual([]);
});

test("reads each way to write a name, and only the names of secrets", () => {
  const others = `[secrets] # ours\nDB = "x"\n  lower_case = { value = "x" }\n"quoted" = "x"\n[providers.web]\ntype = "age"\n`;
  expect(unusedSecrets(others, "")).toEqual(["DB", "lower_case", "quoted"]);
  expect(unusedSecrets("[secrets]\nDB = 'x'", "process.env.DB")).toEqual([]);
});
