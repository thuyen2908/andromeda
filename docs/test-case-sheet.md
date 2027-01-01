---
title: The sheet with all test cases
type: guide
---

# The sheet with all test cases

A Google Sheet of the owner lists every test case on its own.
In `specs/`, several of them are one [journey](journeys.md), so only the sheet can say how many test cases we really have.
The owner reports that number, and the tab **Counts** adds it up for each feature.

The sheet is private.
Its link is the secret `TEST_CASE_SHEET_URL` in `fnox.toml`, which the owner and Devin can open.
Ask the owner for access when you need it.
An agent may read the link with `fnox get TEST_CASE_SHEET_URL` to open the sheet, and never writes it into a file, a ticket, a pull request or a chat.

## What a row says

| In the sheet | Meaning |
| --- | --- |
| Green and struck through, in all columns | The case is in `specs/`, also as a placeholder with `@todo` or as a part of a journey |
| No color | The case is only in the sheet. Somebody can [move it to the repo](#from-the-sheet-to-the-repo) |
| **Skip / Note** begins with "REMOVED" | We took the case out on purpose. Do not add it again |
| **Checked** | For people. Agents leave it alone |

The number in **ID** is the [number of the case](writing-tests.md#the-number-of-a-case), and it means the same case in both places.
**Compare the names too, not only the numbers.** On 2027-01-01, two numbers stood for one case in the sheet and for another one in `specs/`.

## From the repo to the sheet

Whoever adds a case to `specs/` adds it to the sheet too, also when it joins a journey.

1. Before you choose its number, look for the highest one of its feature in the sheet. Take the next one after both places, and raise the [next free number](../apps/galaxy-access/overview.md#features).
2. In your last message, **remind the person** that the case has to go into the sheet, and name it. Offer to do it when you can write in Google Sheets. When you cannot, give them the rows to paste.
3. One case is one row below the last one, never a whole journey. Write it like the rows above: name and objective, precondition, numbered steps, and the expected results with the number of their step.
4. Make the row green and struck through, by copying the format of another green row.

A case that we remove from `specs/` loses its color, and gets the note "REMOVED" with the date and the reason.
Do not delete its row without a yes from the owner.

## From the sheet to the repo

Somebody asks, for example: "Move the new cases from the sheet to our code."

1. Take the rows without color, and leave out those with "REMOVED". Tell the person how many there are in each feature, and ask which ones they want when they did not say.
2. **A row without a number** gets the next free one of its feature. Write it into the sheet and raise it in the table. A number that is there stays, unless another case in `specs/` has it. Then ask.
3. **A group that we do not have**, such as a new kind of payment, needs [its own row and prefix](writing-tests.md#the-number-of-a-case) in the table of features.
4. Decide for each case whether it [joins a journey or starts one](journeys.md#a-new-test-case-join-or-start), and write it as a [placeholder](writing-tests.md#a-case-that-nobody-has-automated-yet). Change no meaning. Write what **Skip / Note** says in English.
5. Never copy a PIN, a login, an address or a real customer. The repo is public, so write the [stand-in](writing-tests.md#a-case-that-nobody-has-automated-yet), such as `<PIN: Owner>`.
6. Open the pull request, and then make the rows green and struck through. When it is closed without a merge, take the color away again.

## Before you write in it

- **Other people work in it.** Read the rows again right before you change them, because they can have moved. Change only the rows of your cases, and never sort or delete.
- **Read it back afterwards**, and tell the person which rows you changed.
- **Steps are text.** Some tools turn "1/2" or "=" into a date or a formula, so check what the cell shows.
