import { expect, test } from "vitest";

import { minuteY } from "./appointment-book.ts";
import type { Element } from "./phone.ts";

function label(text: string, top: number, left = 154): Element {
  return {
    text,
    top,
    bottom: top + 26,
    left,
    right: left + 74,
    kind: "android.widget.TextView",
    clickable: false,
  };
}

test("finds minutes within the timeline rather than within a tooltip", () => {
  const screen = [label("10:00 AM", 280), label("11:00 AM", 340, 530), label("11:00 AM", 516)];
  expect(minuteY(screen, "10:00 AM", 25)).toBeCloseTo(391.33);
});

test("uses the preceding hour when the following hour is outside the screen", () => {
  expect(minuteY([label("10:00 AM", 280), label("11:00 AM", 516)], "11:00 AM", 15)).toBe(588);
});

test("reports a missing time", () => {
  expect(() => minuteY([], "10:00 AM", 25)).toThrow('"10:00 AM" is not on the screen.');
});

test("reports a timeline with no neighboring hour", () => {
  expect(() => minuteY([label("10:00 AM", 280)], "10:00 AM", 25)).toThrow("No neighboring hour row");
});
