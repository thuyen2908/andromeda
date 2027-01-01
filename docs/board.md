---
title: The board
type: guide
---

# The board

The board is in Linear.
How to use Linear is described only here.
Moving to another board means changing this page, `.mcp.json`, the [decision](decisions/linear-board.md) and the few pages that name Linear.

The team is [Andromeda](https://linear.app/thylia/team/AND/all), and GitHub is connected, see [setting up Linear](setup/linear.md).

## Access

- **Claude Code:** the Linear plugin in the desktop app, or the Linear MCP server in `.mcp.json` in the terminal, see [setting up Linear](setup/linear.md). One of them is enough. Signing in on the website is not.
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
- it has exactly one [label](workflow.md#labels) for its kind of work, and a "Done when" [checklist](#checklists)
- it fits in one pull request
- it has no open questions
- it has a [size and a priority](#size-and-priority), when it adds test cases

## Size and priority

**Every ticket that adds test cases has both**, so with the label `tc:coded-test` or `tc:ai-test`, and also in Backlog.
Whoever creates it chooses them, and says why in a few words.
On other tickets they are optional.

**The size says how hard the ticket is**, and not how long its text is.
It is the field **Estimate** in Linear.
Some tools take the name of the size, and others want its number:

| Size | Number | The ticket |
| --- | --- | --- |
| XS | 1 | One small change to cases that exist, such as a tag |
| S | 2 | All steps exist already, and the cases only put them together |
| M | 3 | Some new steps, or many simple screens |
| L | 5 | It builds steps that other tickets need, or its checks are about money, PINs or values of the store |
| XL | 8 | It needs something that nobody has tried yet, or new things in the test store, such as employees. First look whether it can be split |

**The priority says what comes first:**

| Priority | The ticket |
| --- | --- |
| Urgent | Only a person sets it, because Linear sends the assignee an email |
| High | Other tickets wait for it, or a person wants it first |
| Medium | A salon does this every day, or it is about money |
| Low | A salon seldom does it, or it is a small detail |

- **A ticket never has a higher priority than the one it [waits for](#waiting-for-another-ticket).**
- **What a salon does every day is often a guess.** Say so, and never change a priority that a person has set.

## Checklists

**"Done when" is always a checklist**, in every status, with one box for each result that someone can check:

```markdown
- [x] The time zone comes from the portal ([pull request 81](https://github.com/thuyen2908/andromeda/pull/81))
- [ ] One message names everything that is missing. Try it with two missing things.
```

- **Tick a box only when you checked it yourself**, and add the pull request behind it.
- **A pull request that does only a part** says "Part of" and not "Closes". Then tick what is finished, and write down the next steps as open boxes, so that nobody has to ask what is left. The ticket follows the pull request while that is open, a draft too, and goes back to Todo after the merge.
- **When all boxes are ticked and the pull request is merged, it is Done.** When nobody can say what the next box is, it is not ready, and goes to Backlog.
- **Nobody works on it?** Then it is not In Progress, also when only one box is left.

## Waiting for another ticket

When a ticket can only start after another one, set **blocked by** on it in Linear, and not only in the text.
It can still be in Todo, but nobody claims it before the other one is Done.

## Pull requests

Put the ticket ID in the branch name, and `Closes <link to the ticket>` in the [pull request](pull-requests.md) text.
Use the full link, because GitHub makes a link out of a bare ID only on a paid plan.
Linear's GitHub integration then moves the ticket when the pull request opens and when it is merged.
By default Linear uses In Progress for an open pull request, so In Review needs a [setting](setup/linear.md).

## Limits

Linear's free plan holds 250 tickets, and files of up to 10 MB.
Archived tickets do not count.
There are more than 370 manual test cases, so we keep the board small:

- **One ticket holds a few [journeys](journeys.md)** of one feature that share their steps, and as many as one person can review in one pull request. Each has its own box under "Done when". Their steps live in the repo, not only in the ticket.
  The exception is a [new platform](../.agents/skills/tickets-new/SKILL.md#support-a-new-platform): cases that run already share one ticket per group, because only their tags change.
- **Create tickets in small groups**, only for work of the next weeks. The other cases wait as [placeholders](writing-tests.md#a-case-that-nobody-has-automated-yet) in the repo, not in Backlog.
- **At 200 tickets, stop** and ask the owner: finish or cancel some first, or pay for the Basic plan. An agent counts them before it creates more than ten.
- **Finished tickets leave by themselves.** Linear archives a ticket that was Done, Canceled or Duplicate for a month without changes. It can still be read and restored, under the menu of the team or with `G`, then `X`.
- **Do not put tickets into a Linear project or under a parent ticket.** They would stay until the whole project or parent is finished.

Linear has no button to archive a ticket earlier.
