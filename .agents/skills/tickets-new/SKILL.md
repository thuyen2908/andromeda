---
name: tickets-new
description: Creates one or more tickets on the project board from a request or a discussion. Use when someone asks to create, add or write a ticket, or to turn an idea or a conversation into tickets, or asks which AI tests should be converted to coded tests, or wants the existing tests to support a new platform, such as "support Windows".
---

# Create tickets

A ticket here is work on our board. The app also has tickets, which are the bills of customers. When a request could mean either, ask.

1. Read [docs/board.md](../../../docs/board.md) for how to reach the board, and [docs/workflow.md](../../../docs/workflow.md) for the labels.
2. Search the board for a ticket that already covers the request. If there is one, say so and offer to update it.
3. Split the request into tickets that each fit in one pull request, and that each deliver something a person can see or check. A few [journeys](../../../docs/journeys.md) of one feature that share their steps are such a ticket, with the page of the feature. For a new test case, first find out whether it [joins a journey](../../../docs/journeys.md#a-new-test-case-join-or-start) that we have. "All the pages first" and "part 1 of 3" are not. The first ticket for something new runs from start to end with one real case, and we keep it and build on it.
4. If one short question would make a ticket ready, ask it. Ask only what changes the ticket.
5. For more than one ticket, first show the list: title, status, what it delivers, which ticket it has to wait for, and for test cases its size and priority. Create them after a yes. For more than ten, first count the tickets on the board and follow its [limits](../../../docs/board.md#limits).
6. Create the tickets with exactly one label each, for the kind of work. Never add a label that begins with `devin:` here, because it [starts Devin](../../../docs/workflow.md#which-agent-in-devin) at once. When one has to wait for another, create the other one first, and set "blocked by" on the board. A new test gets `tc:coded-test`. Only when the person asks for AI, it gets `tc:ai-test`, so never suggest AI as the normal way. A ticket with one of these two labels always gets a [size and a priority](../../../docs/board.md#size-and-priority), in the fields of the board and not in its text. Use Todo when the ticket is ready, as described in [the board](../../../docs/board.md#statuses). Otherwise use Backlog: it is only an idea, still unclear, or too big to split without decisions. When still in doubt, use Backlog.
7. Reply with a link to each ticket and its status, and its size and priority with the reason in a few words. When a person wants Devin to do it, name the [agent](../../../docs/workflow.md#which-agent-in-devin) that fits. In Claude's cloud, offer Devin yourself for a ticket that runs on Android, because [no Android runs there](../../../docs/setup/cloud.md#no-android-in-claudes-cloud). After a yes, add the label of that agent, such as `devin:normal`, and do not assign Devin. Add it only to a ticket in Todo that waits for no other one, because Devin starts at once. For one in Backlog, say what is missing, and that claiming it starts the talk to clear it up.

## Suggest AI tests to convert

An AI test costs money on every run, and a coded test does not. So over time, AI tests should get code.

1. List the cases that still run with AI, with the command in [From AI to code](../../../docs/workflow.md#from-ai-to-code).
2. Leave out the cases that already have an open `tc:coded-test` ticket.
3. Suggest up to five, the best ones first. One reason each, in one sentence:
   - It checks money or something that a salon needs every day.
   - It runs often, so AI costs the most there.
   - Most of its phrases already have code on that platform, so little is missing.
   - The AI gave different results for the same app version.
4. Say when a case should wait, such as a screen that the developers are changing.
5. Create `tc:coded-test` tickets only for the ones that the person chooses, following the steps above.

## Support a new platform

For "support Windows", "run our tests on iOS too" and the like.
The text of a case is the same on every platform, so most cases only need a tag. The work is to find the ones that need more.

1. **Is the platform connected?** It is when [tools](../../../docs/tools.md) lists its tool as set up, and one case runs there. If not, suggest only one `repo:setup` ticket: connect it, with the simplest existing case as proof. Stop here. Groups planned before that are guesses.
2. **List the cases that say nothing about it.** This shows the tags and the name of every case. Leave out those with `@<platform>`, `@<platform>-ai` or `@no-<platform>`. The command leaves out the [placeholders](../../../docs/writing-tests.md#a-case-that-nobody-has-automated-yet), because they have no steps yet:

   ```sh
   git grep -nE -A1 -e "^ *@" --and --not -e "@(todo|blocked)" -- "*.feature"
   ```

   Say how many there are, per feature.
3. **Read them, and sort out what cannot work there**, such as a feature that the app does not have on this platform. A business page or the person must say so, not your feeling. Those get `@no-<platform>` with the reason, in the first ticket.
4. **Try about five with AI**, simple ones from different features. AI costs money, so first say which ones and ask. What breaks in all of them, such as the sign-in, gets its own ticket that comes before the groups.
5. **Suggest groups**, one ticket per feature, up to ten cases each. Put the features first that a salon needs every day. They go to Backlog, because the person chooses which group comes first. Then go on with step 5 of [Create tickets](#create-tickets): show the list, and create the tickets after a yes.

Each ticket of a group has the label `tc:ai-test`, a [size and a priority](../../../docs/board.md#size-and-priority), the names of its cases, and this under "Done when":

- [ ] Every case in the list says something about the platform:

  | What happened | What to do |
  | --- | --- |
  | It works | Add `@<platform>-ai` |
  | A step does not fit | Follow [when platforms differ](../../../docs/writing-tests.md#when-platforms-differ). A second scenario is the last way out |
  | The feature is missing there | `@no-<platform>`, with the reason |
  | The result is wrong | Ask the person if it is a bug. Never change the expected result |

- [ ] The pull request names the cases in each row.

## What a ticket says

- **Title:** the area and the result, such as "tickets: close a $0.00 ticket". It starts with a small letter, like the [title of a pull request](../../../docs/pull-requests.md#title).
- **Why:** one or two sentences.
- **Done when:** a [checklist](../../../docs/board.md#checklists), with one `- [ ]` for each result that someone can check. Also in Backlog.
- **Open questions**, only in Backlog: what a person still has to decide.
- **A case from our list:** search for its number in `apps/<app>/specs/`, and name that file in the ticket. The text stays there, so do not copy it. Several cases get one box each under "Done when".
- **Test case**, for `tc:ai-test` and `tc:coded-test`: its [number](../../../docs/writing-tests.md#the-number-of-a-case), the feature, the platforms, as many as the case makes sense on, the role of the user, the steps and the expected results.
- **Preferred model to implement**, **Written by** and **Updated by**, the last lines: see [the last lines](#the-last-lines).

### The last lines

A person wants to see which model to start, and how far they can trust the ticket:

```text
---
Preferred model to implement: Sonnet or higher, in Devin Normal, because every choice is made and one test checks it
Written by: Opus 5.6, 2026-12-28
Updated by: Sonnet 5.6, 2026-12-30, added the steps for Android
```

- **Preferred model to implement** is the smallest one that should be enough, and a stronger one is always fine. Name the agent in Devin next to it, so that a person knows which [label](../../../docs/workflow.md#which-agent-in-devin) to add. Give the reason in a few words. Write the name without a version, because versions change:

  | Preferred model to implement | The ticket | In Devin |
  | --- | --- | --- |
  | Haiku or higher | One small change that is described completely, such as a word on a page | Lite |
  | Sonnet or higher | It is [clear enough](#clear-enough-for-a-smaller-model), and its checks show a mistake | Normal |
  | Opus or higher | Hard choices are left, it connects something new, or it touches secrets or who may do what | Fusion |

- **Written by** and **Updated by** are for the model that wrote the text, with its version and the date.
- **Sign only your own work.** When you do not know which model you are, write the tool and its mode, such as "Devin, Normal". Never guess a name.
- **Keep the lines of others.** Each change of the text adds one line that says what changed. A second change by the same model on the same day goes into its line.
- **A new status, a tick or a new assignee** is no change of the text, and needs no line.
- **What a person wrote or decided** gets a line too, without a private address: "Written by: a person" for the first text, and "Updated by: a person" with the date and the change for a later one.

### Clear enough for a smaller model

A strong model writes the ticket, and often a cheaper one does it.
So the ticket holds the thinking, and the one who does it does not have to guess or search for long.
Add these parts:

- **Scope:** what belongs to it, and under "Not in this ticket" what looks close but does not.
- **Decided:** the choices that you or the person made already, each with its reason, so that nobody makes them again. Also the way that you would go, in one or two sentences.
- **Start here:** the one to three places to look first, and one finished example to copy, such as a feature or a step that is close to this one. Say that they can have moved.
- **Watch out:** what you tried or know that can go wrong, and what to do then.

Make them work for a reader who follows them word by word:

- **Every point under "Done when" says how to check it:** a command, or something that a person can see. "`mise run test:web` passes three times" is one, "the test is stable" is not.
- **Keep it short.** A long ticket hides what matters, so leave out what `AGENTS.md`, a page or a skill says already.
- **Write the fact into the ticket** instead of a link to a conversation, another ticket or a long page.
- **Say when to stop, as something that happens:** "When the button is missing on staging, stop and call the person." A cheaper model seldom notices by itself that it is stuck, so "ask when you are unsure" does not help.
- **Give the direction, not the code.** A plan for every line is out of date when someone starts, and then it misleads.

Look at the places yourself before you name them, and try what you can try in a few minutes, such as whether staging behaves as the case says.

A ticket that still needs hard choices, or that touches secrets or who may do what, is not for a smaller model.
Say so in the line "Preferred model to implement": "Opus or higher, in Devin Fusion".

Before you move it to Todo, read it once like somebody who knows only this repo: is there a word, a choice or a check that they would have to ask about?
Never put a username, a password, a PIN or a key in a ticket. Name the role instead.
