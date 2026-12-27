---
name: tickets-update
description: Changes one or more existing tickets on the project board, or repairs a board that does not match its pull requests. Use when someone asks to edit, move, relabel, split, close or clean up tickets.
---

# Update tickets

1. Read [docs/board.md](../../../docs/board.md) for how to reach the board, and [docs/workflow.md](../../../docs/workflow.md) for the rules.
2. Read each ticket before you change it. Keep what the person did not mention.
3. For more than five tickets, or to cancel any, list the changes and wait for a yes.
4. Make the changes. When you change the text, put your line into [the last lines](../tickets-new/SKILL.md#the-last-lines) in the same step, so that it never names a change that failed. Check if the preferred model is still right.
5. Reply with what changed, with links.

## Mark finished cases in the owner's list

Temporary, until every case of the list has a scenario. Then the list retires, and this part goes with it.

The owner's Google Sheet lists all cases that we want, with the number of each in the column "ID".
A finished case has its row struck through, so that the owner sees what is left.
Do this after each merge that adds a scenario, or when someone asks what is left:

1. Collect the numbers of all scenarios on `main`: `git grep -hoE "@[A-Z]+-[0-9]+" origin/main -- "*.feature"`. A case that AI runs counts too.
2. Open the sheet with a connector for Google Sheets. `fnox get TEST_CASES_SHEET_URL` gives its address, which is not for a ticket, a pull request or a report.
3. Strike through each row whose number is in step 1, from the first to the last column. Change only `textFormat.strikethrough`, and nothing else in the row.
4. Compare all of them each time, not only the new one. So a merge that somebody forgot is repaired too.

Without access to the sheet, as in Devin, say in your last message which numbers are new.

## Repair the board

When asked to clean up or check the board, compare each ticket with its pull request:

| Pull request | Status should be |
| --- | --- |
| Merged | Done |
| Open | In Review |
| Closed without merging | Todo, after asking |
| None, but the ticket is In Progress or Done | Ask the assignee |

The pull request is right, not the card.
