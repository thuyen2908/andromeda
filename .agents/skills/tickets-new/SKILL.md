---
name: tickets-new
description: Creates one or more tickets on the project board from a request or a discussion. Use when someone asks to create, add or write a ticket, or to turn an idea or a conversation into tickets, or asks which AI tests should be converted to coded tests.
---

# Create tickets

A ticket here is work on our board. The app also has tickets, which are the bills of customers. When a request could mean either, ask.

1. Read [docs/board.md](../../../docs/board.md) for how to reach the board, and [docs/workflow.md](../../../docs/workflow.md) for the labels.
2. Search the board for a ticket that already covers the request. If there is one, say so and offer to update it.
3. Split the request into tickets that each fit in one pull request, and that each deliver something a person can see or check. One test case with its page is such a ticket, and never several cases in one ticket. "All the pages first" and "part 1 of 3" are not.
4. If one short question would make a ticket ready, ask it. Ask only what changes the ticket.
5. For more than one ticket, first show the list: title, status, what it delivers, and which ticket it has to wait for. Create them after a yes. For more than ten, first count the tickets on the board and follow its [limits](../../../docs/board.md#limits).
6. Create the tickets with exactly one label each. When one has to wait for another, create the other one first, and set "blocked by" on the board. A new test gets `ai-test`, unless the person asks for code. Use Todo when the ticket is ready, as described in [the board](../../../docs/board.md#statuses). Otherwise use Backlog: it is only an idea, still unclear, or too big to split without decisions. When still in doubt, use Backlog.
7. Reply with a link to each ticket and its status. When a person wants Devin to do it, name the [agent](../../../docs/workflow.md#which-agent-in-devin) that fits. For one in Backlog, say what is missing, and that claiming it starts the talk to clear it up.

## Suggest AI tests to convert

An AI test costs money on every run, and a coded test does not. So over time, AI tests should get code.

1. List the cases that still run with AI, with the command in [From AI to code](../../../docs/workflow.md#from-ai-to-code).
2. Leave out the cases that already have an open `coded-test` ticket.
3. Suggest up to five, the best ones first. One reason each, in one sentence:
   - It checks money or something that a salon needs every day.
   - It runs often, so AI costs the most there.
   - Most of its phrases already have code on that platform, so little is missing.
   - The AI gave different results for the same app version.
4. Say when a case should wait, such as a screen that the developers are changing.
5. Create `coded-test` tickets only for the ones that the person chooses, following the steps above.

## What a ticket says

- **Title:** the area and the result, such as "tickets: close a $0.00 ticket". It starts with a small letter, like the [title of a pull request](../../../docs/pull-requests.md#title).
- **Why:** one or two sentences.
- **Done when:** a short list that someone can check.
- **Open questions**, only in Backlog: what a person still has to decide.
- **Test case**, for `ai-test` and `coded-test`: the feature, the platforms, the role of the user, the steps and the expected results.

Describe the result, not the files or the code, because those change before someone starts.
Only the name of the scenario that gets code is fine.
Never put a username, a password, a PIN or a key in a ticket. Name the role instead.
