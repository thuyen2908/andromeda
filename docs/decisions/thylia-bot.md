---
title: The bot never holds a key and an AI in one job
type: decision
date: 2026-12-29
---

# The bot never holds a key and an AI in one job

The owner wants an assistant on GitHub that people can tag, see [thylia-bot](../thylia-bot.md).
Everybody can read this repo, and text in a pull request can try to steer an AI.
The [action of Anthropic](https://github.com/anthropics/claude-code-action/blob/v1.0.298/docs/security.md) warns that a permanent token next to the AI can leak bit by bit.
So the work is split into three jobs:

| Job | What it does | What it holds |
| --- | --- | --- |
| `check` | Asks GitHub whether the person can write, and whether the branch is in this repo | Nothing secret |
| `claude` | Reads and edits files. No shell, no web, nothing outside its folder | The token for Claude |
| `publish` | Compares the files, makes the commit, and writes the answer. No AI | The token of the bot |

All three run only code of `main`, and none has a key for our secrets of staging.

## What could go wrong

| Risk | What stops it |
| --- | --- |
| A stranger starts it | `check` refuses, and the action asks once more |
| Text of a stranger steers Claude | Claude gets only texts of people with write access, and of CodeRabbit, Kodus and Devin. Not of Renovate, which quotes release notes |
| Claude is steered anyway | It has no tool to merge, approve, open a page or read a key. The worst it can give back is a bad text or a bad change |
| It changes the rules or the packages | A script allows only some folders, and there no settings and packages that we know of, see [what it can do](../thylia-bot.md#what-it-can-do). When a tool gets a new settings file in one of these folders, add it to `mayChange` |
| A pull request changes the workflow to get the keys | They are in environments that work only on `main`. GitHub also refuses a workflow file from the token of the bot |
| Its answer orders another tool to approve | The script takes the `@` away from the names of these tools |
| It answers itself without end | Its own comments start nothing |

On 2026-12-29 we ordered Claude Code 2.1.345, with exactly the flags of the workflow, to read, write and run things that it must not.
It refused all of them.
Test that again when the flags change.

**What stays:** the [tests](where-tests-run.md) run on the commit of the bot, with the key of GitHub for staging.
Someone who can steer Claude could get code into a test that shows a secret.
Only texts of the people and tools above reach it, and everyone with write access can do the same without the bot.
The way out would be a click of a person before each of these runs.

## Smaller choices

- **GitHub signs its commits.** A commit that is made through GitHub's own interface is Verified, with the bot as its author. So the bot needs no signing key, and it cannot overwrite a newer commit.
- **It does not approve.** An approval counts for the rule of `main`, and this agent reads texts that could steer it.
- **Only comments in the conversation start it.** For a comment at a line of code, GitHub runs the workflow of the pull request instead of `main`.
- **It uses the Claude plan of the owner.** It costs nothing extra. When more people tag the bot, take an API key, because Anthropic advises against a personal token for a whole team.
