---
title: Test journeys
type: guide
---

# Test journeys

A journey is one test case that does one job of a person in the salon, from its start to a result that they can see.
"Sell a gift card, pay with it and look at its balance" is a journey.
"The balance page has a title" is a check inside one.

Each case starts the app and cleans up again, so many tiny cases cost more time than their checks.
[Why we chose journeys](decisions/journeys.md) has the numbers and the sources.

## A new test case: join or start

Somebody brings a new case, such as a QA with a manual one.
The agent decides where it goes, and says why in one sentence: "TKT-70 joins TKT-38, because both start with an open ticket".

1. **Is it checked already?** [Search](#search-the-cases) first. If so, add no steps, only a line in the [comment](#which-cases-are-in-a-journey) of that journey.
2. **Does it fit into a journey that we have?** It joins when every answer is yes:

   | Question | Why |
   | --- | --- |
   | Same role, same first screen and same data at the start? | Otherwise it needs a start of its own |
   | Same [switches of the store](#switches)? | They are set before the app opens |
   | Does the check fit in without undoing earlier steps? | A detour is hard to follow |
   | Is it still one job, and does the name still fit? | A failure has to say what is broken |
   | Is it still under the [limit](#how-long) afterwards? | A long case hides more when it fails early |
   | Is it fine if an earlier failure hides this check? | See [amounts of money](#amounts-of-money) |

3. **One no?** Then it starts a new journey. When the right journey is full, split it into two jobs, and never in the middle of one.

In both cases, it takes the next free [number](writing-tests.md#the-number-of-a-case) of its feature, and gets a row of its own in [the sheet with all test cases](test-case-sheet.md#from-the-repo-to-the-sheet).
When nobody automates it yet, it is a [placeholder](writing-tests.md#a-case-that-nobody-has-automated-yet), or a new part of one.

### Amounts of money

Several amounts share a journey when they belong to the same job.
The test fails at the first wrong one, and the report names it.

| Together | Separate |
| --- | --- |
| What the employee and what the owner sees in one payroll | A payroll, and a gift card that somebody sold on the way |
| The receipt and the Work Slip of closed tickets | Cash Discount and Surcharge, because they need another setting |
| Three ways to pay with a surcharge | A refund, after four other ways to pay |

Put the amount that matters most first, because everything after a failure is unknown until it is repaired.

### Search the cases

Search all files in `specs/` with two or three different words, because everyone names things in their own way:

```sh
git grep -niE "refund|money back" -- "*.feature"
```

That also finds the placeholders and the comments above the journeys.
Look at the features next to it too: a gift card is also in `tickets`, `loyalty` and `ticket-adjustment`.

## How long

| | Fine | Only when it is still one job | Split it |
| --- | --- | --- | --- |
| Clicks of a manual case, or lines with a step in a case that runs, also those of `Background` | Up to 45 | 46 to 60 | More than 60 |
| Its time | Up to 1 minute on the web, 2 on Android | | |

`mise run check` refuses a case that runs with more than 60 lines, and nothing else here.
No study gives a right number, so these are our first ones.
Correct them after the first five journeys, with their real times.

- **Text of merged placeholders does not count**, because nobody has trimmed it yet.
- **The time counts more than the clicks.** On Android, a tap with its wait takes about 1 second, and the start of the app about 10. That is an estimate from LOG-1, so 45 clicks can take 60 to 90 seconds there.
- **Today a case with code ends after 90 seconds on the web and after 120 on Android**, and one that AI does after 170, see `timeout` in `playwright.config.ts`. Raise it with the first journey that needs more, to 170 seconds at most, because the video of Android ends after 3 minutes.
- **Never take out a check to stay under the limit.** Split the journey.

## Switches

**Aim for one switch in a journey.**
With two that have nothing to do with each other, a failure does not say which one it was.

This is advice, and not a limit, because some journeys need several switches at the same time:

- A switch does nothing without another one, such as "Max Rewards Per Ticket", which needs the referral program.
- Several belong to [one calculation](decisions/settings-in-tests.md#which-ones-to-test), such as tips and discounts.
- The job itself needs them, because a salon that works like this has them all set.

Then say in the pull request why the journey needs them together.

What the store has already is no change.
The case still names it, with a [tag for its switches](writing-tests.md#switches-of-the-store).

## Which cases are in a journey

A comment above its tags lists every case that it holds, with what that case checked:

```gherkin
  # Merged from:
  # - TKT-38: void an empty ticket
  # - TKT-39: void a ticket whose service is Done
  @TKT-38 @web @android
  Scenario: Void a ticket in every state
```

- **The journey has the number of its first case**, and that one is the first line.
- **A case that joins later** gets a line here too, with its own number.
- **A number in this comment is taken.** `mise run check` refuses it anywhere else.
- **A case that nobody merged** needs no comment.
- **Two scenarios for one journey**, because [platforms differ](writing-tests.md#when-platforms-differ)? Only the first one has the comment.
- **For the old text**, search the history of git for the number: `git log -S "TKT-39" -- "*.feature"`.

### Merge placeholders

Merging changes no text.
Each case becomes a part with its number, and everything that it said stays below:

```gherkin
  # Merged from:
  # - TKT-38: void an empty ticket
  # - TKT-39: void a ticket whose service is Done
  @TKT-38 @todo
  Scenario: Void a ticket in every state

    Part TKT-38: Void an empty ticket
    ...

    Part TKT-39: Void a ticket whose service is Done
    ...
```

Trimming comes later, when somebody has the app open.

### A journey that runs only in part

A part that runs already can join a journey whose other parts are still open.
Then the journey has the tags of its platforms and no `@todo`, so that the part goes on running.
The open parts stand below its last step, as a comment that begins with `Not automated yet`:

```gherkin
  @TKT-38 @web @android
  Scenario: Void a ticket in every state
    When I void an empty ticket
    Then the ticket is gone

    # Not automated yet:
    #
    # Part TKT-39: Void a ticket whose service is Done
    # ...
```

- **The dashboard counts it as automated**, so look for the open parts with `git grep "Not automated yet" -- "*.feature"`.
- **When you automate a part**, take its text out of the comment. The comment goes with the last one.

## Automate a journey

The old text says what to check, and not how to do it.

1. Read all its parts, and do the job once in the real app.
2. Look at the journeys next to it, and at the steps that exist already.
3. Write one flow that a person in the salon would really do, not the parts one after another.
4. Take the names of technicians, customers and gift cards out, so that it can run [at the same time](writing-tests.md#tests-at-the-same-time) as others.

| You want to | Do it | Ask first |
| --- | --- | --- |
| Remove a [repeated](#repeated-checks) step or check | Yes | |
| Change the order, or clean up only once | Yes | |
| Replace a name such as "Dylan" with "Employee 1". When the case needs something special about this person, such as a day off, [say that instead](writing-tests.md#tests-at-the-same-time) | Yes | |
| Replace a total of the store with the amount on the own ticket | | Yes, because that is another check. A case about the total of everybody stays a placeholder until it can [run alone](writing-tests.md#tests-at-the-same-time) |
| Remove a check that nothing else makes | | Yes |
| Move a part to another journey, or split this one | | Yes, because another ticket can be working on it |
| Change an expected result, because the app shows something else | | Yes, because it can be a bug |

- **Suggest a better flow when you see one**, with one sentence about what it saves. Having no suggestion is fine.
- **When nobody answers**, finish the journey as it is, and write the suggestion into the pull request.
- **The pull request says what became of each part:** kept, the same as another check, or removed after a yes.

When you change a journey that runs already, run it again on every platform that it has.
Make the new check [fail once on purpose](writing-tests.md#all-tests).

### Repeated checks

- **Trim** a check that says the same again when nothing in between could change it, such as "I see the service "Manicure"" three times in a row.
- **Keep** it after an action that should change it: pay, void, reopen, combine, or another service, technician, price or tip.
- **Always keep** amounts of money, checks that something is gone, and the last check of the journey.

## Suggest a missing case

You see the real app while you work, so you may notice something important that no case checks.
Suggest it, and add it only after a yes.

1. **Is it worth a test?** Yes when a mistake there costs money, stops the work of a salon or reaches a customer, and when you found a bug that no case would have caught. Not for every button, and not for every mix of switches.
2. **Is it there already?** [Search](#search-the-cases) first.
3. **Do we know the right result?** [A page or a person](writing-pages.md#business-rules) has to say it. What the app does today can be a bug. When nobody has said it, write it as a question.
4. **Suggest up to three** in the pull request, the most important one first:

   | Say | For example |
   | --- | --- |
   | What is missing | Refund a ticket that was paid with a gift card |
   | Why it matters | The money could go back to the wrong place |
   | The closest cases | TKT-20 refunds in cash, TKT-54 checks the highest refund |
   | Where it goes | Into the journey of TKT-20 |
   | What nobody has said yet | Does the money go back to the card? |

5. **After a yes**, add it like [every new case](#a-new-test-case-join-or-start). Automate it in the same pull request only when it is small and joins this journey. Otherwise it gets a ticket.

Nothing is missing? Then write nothing about it.
Something looks like a bug? Then follow [tests-investigate](../.agents/skills/tests-investigate/SKILL.md) instead.
