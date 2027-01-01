---
name: tickets-update
description: Changes one or more existing tickets on the project board, or repairs a board that does not match its pull requests. Use when someone asks to edit, move, relabel, split, close or clean up tickets.
---

# Update tickets

1. Read [docs/board.md](../../../docs/board.md) for how to reach the board, and [docs/workflow.md](../../../docs/workflow.md) for the rules.
2. Read each ticket before you change it. Keep what the person did not mention.
3. For more than five tickets, or to cancel any, list the changes and wait for a yes.
4. Make the changes. When you change the text, put your line into [the last lines](../tickets-new/SKILL.md#the-last-lines) in the same step, so that it never names a change that failed. Check if the preferred model and its agent in Devin are still right. For a ticket with test cases, also check its [size and priority](../../../docs/board.md#size-and-priority), and set them when they are missing. A label that begins with `devin:` [starts Devin](../../../docs/workflow.md#which-agent-in-devin), so add one only when the person wants that now.
5. Reply with what changed, with links.

## Repair the board

When asked to clean up or check the board, compare each ticket with its pull request:

| Pull request | Status should be |
| --- | --- |
| Merged, and every box under "Done when" is ticked | Done |
| Merged, but boxes are open | Todo, with the finished boxes [ticked](../../../docs/board.md#checklists). Backlog when nobody can say what the next box is |
| Open as a draft | In Progress |
| Open and ready | In Review |
| Closed without merging | Todo, after asking |
| None, but the ticket is In Progress or Done | Ask the assignee |

The pull request is right, not the card.
