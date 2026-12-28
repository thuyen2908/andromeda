import { expect, test } from "vitest";

import { boxes } from "./cover.ts";

const screen = { width: 2400, height: 1080 };
const area = { left: 1200, top: 270, right: 1800, bottom: 540 };
const start = { earliest: 9000, latest: 10_000 };

test("covers a part of the video, two seconds longer on both sides, whenever the video started", () => {
  const filter = boxes([{ area, from: 15_000, to: 18_000 }], screen, start);

  expect(filter).toContain("x=iw*0.5000:y=ih*0.2500:w=iw*0.2500:h=ih*0.2500");
  expect(filter).toContain("enable='gte(t,3.0)*lte(t,11.0)'");
});

test("covers it until the end when nothing shows it again", () => {
  expect(boxes([{ area, from: 10_500 }], screen, start)).toContain("enable='gte(t,0.0)'");
});

test("covers a picture without a time", () => {
  expect(boxes([{ area, from: 10_500 }], screen)).not.toContain("enable");
});
