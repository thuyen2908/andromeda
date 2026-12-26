import { expect, test } from "vitest";

import { minutesToWait, plainText } from "./review.ts";

test("waits as long as the tool says, and one minute more", () => {
  expect(minutesToWait("> **Next included review available in 40 minutes.**")).toBe(41);
  expect(minutesToWait("Next included review available in 1 hour and 5 minutes.")).toBe(66);
});

test("does not wait when there is no limit", () => {
  expect(minutesToWait("No actionable comments were generated in the recent review.")).toBeUndefined();
});

test("shows a finding without the parts for programs", () => {
  const comment = `<!-- v1 -->\n**<img src="x"/> Minor**\n\n**Report the failure.**\n\nIt waits.\n\n<details><summary>Prompt</summary>\n<details>x</details>\n</details>\n<!-- end -->`;
  expect(plainText(comment)).toBe("** Minor**\n\n**Report the failure.**\n\nIt waits.");
});
