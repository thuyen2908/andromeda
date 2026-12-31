---
title: Cases are journeys
type: decision
date: 2026-12-31
---

# Cases are journeys

A test case does one job of a person in the salon, and checks everything on the way.
The owner chose this on 2026-12-31, because many of the old cases were as small as unit tests: 186 of 382 had fewer than 15 clicks.
[Test journeys](../journeys.md) says how it works.

## What a small case costs us

Measured on GitHub on 2026-12-31, with the 5 coded cases that we had:

| For each case | Web | Android |
| --- | --- | --- |
| Before its first step and after its last one | 7.6 seconds | 12.0 seconds |
| Its own steps | 6.6 seconds | 7.6 seconds |

The sign-in is not in it, because it happens once for each run.
Many old cases also clock a technician in, make a ticket, void it and clock out again, only to look at one thing.

Merging saves these repeated starts, and not the checks.
So the number of cases falls much more than the time of a run.

## What others found

| Source | What it says | How far it goes |
| --- | --- | --- |
| [Cypress](https://docs.cypress.io/app/core-concepts/best-practices) | Tiny end-to-end tests are a mistake, and so is one test for a whole checkout. A failure should still tell where to look | Advice |
| [Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid.html) | Few end-to-end tests, for the journeys that matter most | Advice. It expects many unit tests below, and we do not know which ones the developers have |
| [Rothermel and others, 2004](https://dl.acm.org/doi/pdf/10.1145/1027092.1027093) | Bigger cases took much less time, 222 minutes instead of 782 in one program. When all of them ran, they found about as many bugs | An experiment with two command-line programs |
| [Xie and Memon, 2006](https://www.cs.umd.edu/~atif/papers/XieMemonISSRE2006.pdf) | Cases with 10 clicks still found 12 new bugs, those with 16 to 18 found none, and 19 and 20 found 5. It suggests many short cases and a few long ones | An experiment with small desktop apps |
| [Fraser and Gargantini, 2009](https://cs.unibg.it/gargantini/research/papers/ast09.pdf) | Mostly fewer and longer ones | An experiment with generated tests |
| [Sauce Labs](https://saucelabs.com/resources/blog/speeding-up-your-tests-short-tests-in-parallel) | Tests under 2 minutes pass twice as often as those over 7 | Many real runs, by a company that sells testing |
| [Playwright](https://playwright.dev/docs/best-practices) | Each test runs alone, without another one before it | Advice |

They agree that both ends are bad, and none of them gives a right length.
Longer cases are not proven to find more bugs.
So we merge to save the starts, and stop where a failure would hide too much.

## What we give up

- **When a journey fails early, its later checks do not run.** The report names the step, but the rest is unknown until it is repaired.
- **Some checks lose their fresh start.** A bug that only shows right after the app opened can be missed.

So a journey has a limit, and amounts of money share one only when they belong to [the same job](../journeys.md#amounts-of-money).
The owner chose that on 2027-01-01.
Before, the only check of an amount had to stay separate.
That would have split 14 of the first 162 journeys, and each part would make its own paid ticket again.

## Why a comment, and not a tag for each number

The first idea was `@TKT-38 @TKT-39 @TKT-40` on one journey.
Then the report, the totals and `--only` would all need to know that several numbers are one case.
A comment does the same for a person who looks for an old case, and a check keeps its numbers from being used again.
So the totals count journeys.
