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
