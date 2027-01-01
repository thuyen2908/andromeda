import { expect, test } from "vitest";

import {
  findClashes,
  findSimilar,
  findTwice,
  listCases,
  listGroups,
  nextNumber,
  readNames,
  readSheet,
  readTable,
} from "./sheet.ts";

const rows = readSheet(
  [
    'ID,Test case name,Removed,,"Fills itself, please do not edit"',
    "APT-3,Zoom In / Zoom Out is available in the appointment book,,,",
    'APT-7,"Book returns to today when ""Go Back to Current Date"" is on",,,',
    "APT-78,Edit Multiple: one note for all services,,,",
    "LOG-7,Open the Connection Log page,yes,,",
    ",A new case without a number,,,",
  ].join("\r\n"),
);
const table = readTable("| `logs` | `LOG` | 9 | The pages under Logging |");
const names = readNames(`  # Merged from:
  # - APT-3: Open the zoom control
  # - APT-7: Show today again when I reopen the appointment book
  @APT-3 @web @android
  Scenario: Look around the book
    When I open the appointment book

  @APT-78 @web
  Scenario: Book on a past date when the store allows it
`);

test("reads the list of Google, also a name with quotes and a case without a number", () => {
  expect(rows.map(({ number }) => number)).toEqual(["APT-3", "APT-7", "APT-78", "LOG-7", undefined]);
  expect(rows[1]?.name).toBe('Book returns to today when "Go Back to Current Date" is on');
});

test("reads a name that goes on in the next line", () => {
  expect(readSheet('ID,Test case name\r\nAPT-3,"Can use\nzoom control",,\r\nAPT-4,Week view,,')).toEqual([
    { number: "APT-3", name: "Can use zoom control" },
    { number: "APT-4", name: "Week view" },
  ]);
});

test("a part of a journey has its own name, and not the one of the journey", () => {
  expect(names.get("APT-3")).toBe("Open the zoom control");
});

test("finds a number that stands for two cases, and accepts two names of one case", () => {
  expect(findClashes(rows, names)).toEqual([
    'APT-78 is "Book on a past date when the store allows it" in specs/, and "Edit Multiple: one note for all services" in the sheet.',
  ]);
});

test("finds a number that two rows of the sheet have", () => {
  expect(findTwice(rows)).toEqual([]);
  expect(findTwice([...rows, { number: "LOG-7", name: "Another one" }, { name: "No number" }])).toEqual([
    "LOG-7",
  ]);
});

test("a new number is higher than all others, also than one of a case that is gone from both places", () => {
  expect(nextNumber("APT", rows, names, table)).toBe(79);
  expect(nextNumber("LOG", rows, names, table)).toBe(9);
  expect(nextNumber("APT", rows, new Map([["APT-94", "Another one"]]), table)).toBe(95);
  expect(nextNumber("PAX", rows, names, table)).toBe(1);
});

test("shows the most similar case first", () => {
  expect(findSimilar("note for multiple services", rows)[0]?.number).toBe("APT-78");
  expect(findSimilar("the", rows)).toEqual([]);
});

test("lists the groups of both places, and the cases of one", () => {
  const more = new Map([...names, ["GC-4", "Sell a gift card"]]);
  expect(listGroups(rows, more, table).map((line) => line.split(".")[0])).toEqual([
    "APT: 3 cases, the next number is APT-79",
    "GC: 1 cases, the next number is GC-5",
    "LOG: 1 cases, the next number is LOG-9",
  ]);
  expect(listCases("LOG", rows, more)).toEqual(["LOG-7, Open the Connection Log page"]);
  expect(listCases("APT-7", rows, more)).toEqual([
    'APT-7, Book returns to today when "Go Back to Current Date" is on',
  ]);
  // A prefix can be the beginning of another one, such as PAY and PAYROLL.
  expect(listCases("AP", rows, more)).toEqual([]);
});
