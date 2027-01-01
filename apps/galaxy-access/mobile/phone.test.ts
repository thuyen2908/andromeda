import { expect, test } from "vitest";

import { flatten, limitOf, messagesIn } from "./phone.ts";

test("lists everything on the screen with its text and place", () => {
  const arrow = { b: "[230,27][290,87]", cls: "android.view.View", clickable: true };
  const date = { b: "[304,21][630,61]", cls: "android.widget.TextView", txt: "Saturday Dec 26, 2026" };
  const [, first, second] = flatten({ b: "[0,0][2400,1080]", c: [arrow, date] });

  expect(first).toMatchObject({ text: "", clickable: true, left: 230, right: 290 });
  expect(second).toMatchObject({ text: "Saturday Dec 26, 2026", clickable: false, top: 21, bottom: 61 });
});

test("keeps the place of what is partly outside the screen", () => {
  const [element] = flatten({ b: "[-10,20][100,200]" });

  expect(element).toMatchObject({ left: -10, top: 20, right: 100, bottom: 200 });
});

test("gives Maestro the time that the commands say, and some more", () => {
  const wait = { extendedWaitUntil: { visible: "User", timeout: 30_000 } };
  expect(limitOf([wait, { tapOn: "OK" }, wait])).toBe(90_000);
  expect(limitOf([{ tapOn: "OK" }])).toBe(30_000);
});

test("finds a message of the app at the top, and nothing else that is there", () => {
  const screen = "[0,0][2400,1080]";
  const text = { b: "[1085,37][1535,71]", txt: "Technician not found or not have permission" };
  const message = { b: "[975,0][1554,107]", c: [{ b: "[975,0][1554,107]", clickable: true, c: [text] }] };
  const menu = { b: "[0,0][120,107]", clickable: true, c: [{ b: "[10,10][110,90]", txt: "MENU" }] };
  const openMenu = {
    b: "[800,0][1600,1080]",
    clickable: true,
    c: [{ b: "[810,10][900,90]", txt: "Logging" }],
  };
  const button = { b: "[1085,20][1535,90]", clickable: true, txt: "BALANCE" };

  expect(messagesIn([{ b: screen, c: [{ b: screen, c: [message, menu, openMenu, button] }] }])).toEqual([
    text.txt,
  ]);
});
