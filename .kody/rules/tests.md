---
title: "Tests follow our page about writing tests"
scope: "file"
path: ["apps/**"]
severity_min: "high"
---

## Instructions

Check the changed tests and steps against @file:docs/writing-tests.md. Name the rule that they break.

The worst mistake is a test that passes although the app is wrong: a weaker check, a skipped test, a longer wait or another try that hides a failure, or a click on something else than the text of the case says.

The second worst is a test that cannot run next to others: it names an employee instead of borrowing one, checks a total of the whole store, takes the first row, or cleans up what other tests made. The part "Tests at the same time" of the page says what to do instead.
