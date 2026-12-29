import { expect, test } from "vitest";

import { zoneIn } from "./time-zone.ts";

test.each([
  ["Invalid time zone. Please adjust current POS timezone from UTC to America/New_York", "America/New_York"],
  [
    "Invalid time zone. Please adjust current POS timezone from UTC to America/Indiana/Knox.",
    "America/Indiana/Knox",
  ],
  ["Wrong password", undefined],
])("reads the zone in %j", (message, zone) => {
  expect(zoneIn(message)).toBe(zone);
});
