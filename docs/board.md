---
title: The board
type: guide
---

# The board

The board is in Linear.
How to use Linear is described only here.
Moving to another board means changing this page, `.mcp.json`, the [decision](decisions/linear-board.md) and the few pages that name Linear.

The team is [Andromeda](https://linear.app/thylia/team/AND/all), and GitHub is connected.
Moving a ticket by a pull request is not tested yet, see [setting up Linear](setup/linear.md).

## Access

- **Claude Code:** the Linear MCP server in `.mcp.json`. Sign in once with `/mcp`. Signing in on the website is not enough.
- **Devin:** its own Linear integration.

If neither works, stop and say so.
Do not keep tickets anywhere else.

## Statuses

| Status | Meaning |
| --- | --- |
| Backlog | Needs a decision from a person first: only an idea, unclear, or too big |
| Todo | Ready. Anyone can start without asking first, unless it [waits for another ticket](#waiting-for-another-ticket) |
| In Progress | Someone is working on it |
| In Review | A pull request waits for a person |
| Done | Merged |
| Canceled | We will not do it |
| Duplicate | Another ticket already covers it. Linear links the two |

Labels are in [workflow](workflow.md).

A ticket is **ready** when:

- a person agreed that we do it
- it has exactly one label, and a "Done when" list that someone can check
- it fits in one pull request
- it has no open questions

## Waiting for another ticket

When a ticket can only start after another one, set **blocked by** on it in Linear, and not only in the text.
It can still be in Todo, but nobody claims it before the other one is Done.

## Pull requests

Put the ticket ID in the branch name, and `Closes <ticket ID>` in the [pull request](pull-requests.md) text.
Linear's GitHub integration then moves the ticket when the pull request opens and when it is merged.
By default Linear uses In Progress for an open pull request, so In Review needs a [setting](setup/linear.md).

## Limits

One test case is one ticket, so that each has its own status.
There are more than 370 manual test cases, and Linear's free plan holds only 250 tickets, with files of up to 10 MB.
So we move to the paid Basic plan before we reach that number.
The steps of a test case live in the repo, not only in the ticket.
