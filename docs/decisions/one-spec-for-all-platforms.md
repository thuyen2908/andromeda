---
title: One Gherkin spec for all platforms
type: decision
date: 2026-12-25
---

# One Gherkin spec for all platforms

A test case is written once, as a scenario in Gherkin: Given, When, Then.
Tags say on which platforms it runs, and whether code or AI does the steps there.

```mermaid
flowchart TD
  S["specs/tickets.feature"] --> R["One runner: Playwright with playwright-bdd"]
  R -->|"@web"| W["Code in web/ drives a browser"]
  R -->|"@android"| A["Code in mobile/ starts Maestro"]
  R -->|"@windows-ai"| M["Midscene reads the step and does it on the screen"]
  W --> P["One report"]
  A --> P
  M --> P
```

## Why

- **One text for every platform.** Only the code behind a step is different.
- **AI and code do not compete.** Both read the same scenario. A case starts with AI, and becomes code when we change its tag. The text stays the same.
- **One runner.** Playwright's test runner opens a browser only when a step asks for one, so it can also start Maestro or Midscene. That gives one configuration and one report.
- **Preparing data is shared.** Many cases need the [Galaxy Portal](../../apps/galaxy-access/overview.md#galaxy-portal) first, which is a website. Android and Windows cases can use the same code for it.
- **The old web tests are already Gherkin**, and use the same add-on.

## What it costs

Gherkin adds a layer: every phrase needs code on each platform where code runs it.
The old suite has 976 different phrases, but 100 of them make up 76 % of its 11,574 steps.
So few phrases, used again and again, are what makes this work. See [phrases](../writing-tests.md#phrases).

## What we tried

On 2026-12-25, with playwright-bdd 10.0.0 and Playwright 1.66.1, on a Mac:

| Tried | Result |
| --- | --- |
| One file, three platforms, one run | Works. Each platform took only the scenarios with its tag |
| `Background`, and a table with `Examples` | Works, also for the AI steps |
| A phrase without code | The run stops and names the phrase |
| A wrong expected result in the browser | Fails |

Android and AI were stand-ins that only printed the step.
A real Maestro run, a real Midscene run and Windows are not tried yet.

Midscene can also read Gherkin by itself, but without `Background` and `Examples`, and it calls that feature a beta.
So our runner reads the file, and gives Midscene one step at a time.
