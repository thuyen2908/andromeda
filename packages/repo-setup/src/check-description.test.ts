import { expect, test } from "vitest";

import { missingParts } from "./check-description.ts";

const template = "## Why\n\n<!-- The problem -->\n\n## What we learned\n\n<!-- Facts, or Nothing new -->\n";

test("accepts a description with every part, also with the line endings of the GitHub website", () => {
  const description =
    "Closes X\r\n\r\n## Why\r\n\r\nSalons ask\r\n\r\n## What we learned\r\n\r\nNothing new\r\n";
  expect(missingParts(template, description)).toEqual([]);
});

test("names a part that is not there", () => {
  expect(missingParts(template, "## Why\n\nSalons ask\n")).toEqual(["What we learned"]);
});

test("does not take the comment of the template for an answer", () => {
  expect(missingParts(template, template)).toEqual(["Why", "What we learned"]);
});

test("does not take the next part for an answer", () => {
  expect(missingParts(template, "## Why\n\n## What we learned\n\nA fact\n")).toEqual(["Why"]);
});
