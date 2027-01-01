---
title: Setting up Linear
type: guide
---

# Setting up Linear

Followed on 2026-12-26.

| Word | Meaning |
| --- | --- |
| Workspace | The space of the company or person. Ours is called Thylia |
| Team | One board. Ours is Andromeda, with the key `AND` that starts every ticket ID |
| Issue | A ticket |
| Label | The kind of work, or which agent of Devin starts |

## The workspace and the team

1. **Person:** connect Claude Code to Linear. This is separate from signing in on the website.
   - In the Claude desktop app: open the plugins, add **Linear**, and connect it.
   - In the terminal: run `/mcp`, choose `linear`, and sign in. This uses `.mcp.json`.
2. **Person:** sign up at [linear.app](https://linear.app) and create a workspace. The free plan has no limit on people, but holds 250 tickets and 2 teams.
3. **Together:** a new workspace already has one team. Rename it and change its key, in the team's settings under **General**. A second team would use up the limit.
4. **Together:** compare the team's **Statuses** with [the board](../board.md). Linear's own ones are the same.
5. **Together:** under the team's **Labels**, create the labels in [the workflow](../workflow.md#labels), except the one that is only on GitHub. Create all of them on GitHub too, with `gh label create <name>`, because a pull request with an unknown label fails. The three that [start Devin](devin.md#labels-that-start-devin) are only in Linear. Delete Linear's own labels Bug, Feature and Improvement in the workspace settings, so that nobody picks one by mistake.
6. **Together:** set the team's **Rules**:

   | Rule | Setting | Why |
   | --- | --- | --- |
   | On draft PR open | No action | The work is not ready, so the ticket stays in In Progress |
   | On PR open | In Review | Linear starts with In Progress, but now a person has to look |
   | On PR merge | Done | The merge ends the work |
   | Auto-archive closed items | 1 month, the shortest | Archived tickets do not count for the limit of the free plan |
   | Auto-close stale issues | Off | Linear cancels a ticket after 6 quiet months. Many test cases wait longer |

   Leave cycles, triage and email intake off.
   Under **Estimates**, choose **T-Shirt**, for the [size of a ticket](../board.md#size-and-priority).

7. **Person:** in the workspace settings under **Integrations, GitHub**, connect the GitHub account, and choose **Only select repositories** with this repo. Linear asks to read and write code. It needs that only to show changes inside Linear, and moving tickets works without it.
8. **Together:** create a small ticket with `tickets-new`, do it, and see it move to Done after the merge.
9. **Person:** stay on the free plan while the [limits](../board.md#limits) are enough. Paying is under **Settings, Billing**. The Basic plan cost USD 12 per person a month in December 2026, or USD 10 when paid for a year, and has no limit on tickets.

## Your own settings

Everyone sets these once, under **Preferences**:

| Page | Setting | Why |
| --- | --- | --- |
| Reviews & Git | Both "move issue to started status": off | They move a ticket when you only copy its name. The skill `tickets-claim` moves it when the work really starts |
| Reviews & Git | Open review links in Linear: off | Pull requests then open on GitHub, where the code is |
| Reviews & Git, External coding tools | Claude Code desktop: on | Adds a button to each ticket that opens it in Claude |

In the same place, change the **prompt template**, so that the button starts our own way of working:

```text
Claim the ticket {{issue.identifier}} by following the skill tickets-claim.

Suggested branch name: {{issue.branchName}}
```

## See the board as columns

Open the team's **Issues**, choose **All issues**, and press `Cmd B`, or `Ctrl B` on Windows.
The button for display options, at the top right, has **Board** too, and **Show empty columns**.
