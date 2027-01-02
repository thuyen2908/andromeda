---
title: The sheet with all test cases
type: guide
---

# The sheet with all test cases

A Google Sheet of the owner lists every test case on its own.
In `specs/`, several of them are one [journey](journeys.md), so only the sheet can say how many test cases we really have.
The owner reports that number, and the tab **Counts** adds it up for each feature.
It also counts the red rows, so take them off.

The sheet is private, apart from two tabs that everyone can read without a login: **IDs**, with the number and the name of each case, and **Counts**.
They fill themselves, so nobody edits them.
Google needs up to 5 minutes until a change is public.

The link to the whole sheet is the secret `TEST_CASE_SHEET_URL` in `fnox.toml`, which the owner and Devin can open.
Ask the owner for access when you need it.
It is the one secret that an agent may print, with `fnox get TEST_CASE_SHEET_URL`, because its tool for Google Sheets needs the link.
Do that only on the computer of the owner or in Devin, never in a run on GitHub.
Never write the link into a file, a ticket, a pull request or a chat.

## What a row says

| In the sheet | Meaning |
| --- | --- |
| Green and struck through, in all columns | The case is in `specs/`, also as a placeholder with `@todo` or `@blocked`, or as a part of a journey |
| No color | The case is only in the sheet. Somebody can [move it to the repo](#from-the-sheet-to-the-repo) |
| Red and struck through, in all columns | We took the case out on purpose, and **Skip / Note** says why. Do not add it again |
| **Checked** | For people. Agents leave it alone |

The number in **ID** is the [number of the case](writing-tests.md#the-number-of-a-case), and it means the same case in both places.
`mise run check` compares the names in both places, and fails when two names with one number share no word.
On 2027-01-01, two numbers stood for one case in the sheet and for another one in `specs/`.
It also names the cases that are missing in the sheet and the numbers that two rows there share, and passes when Google does not answer.

## From the repo to the sheet

Whoever adds a case to `specs/` adds it to the sheet too, also when it joins a journey.

1. **Get the number from the command**, and never count by yourself. It looks into the sheet and into `specs/`, and shows cases with similar names:

   ```sh
   mise run case:number APT zoom control
   ```

   The first word is the prefix of the feature, and the others describe the case.
   `mise run case:list` shows all prefixes, and `mise run case:list APT` all cases of one.
   `mise run case:list APT-90` says whether that number is taken.
   Raise the [next free number](../apps/galaxy-access/overview.md#features) too.

2. **Is a similar case the same one?** Then take its number and its row, and add no second one. A row without a number gets the one of the command. When another case in `specs/` has its number already, ask.
3. In your last message, **remind the person** that the case has to go into the sheet, and name it. Offer to do it when you can write in Google Sheets. When you cannot, give them the rows to paste.
4. A new case is one row below the last one, never a whole journey. Write it like the rows above: name and objective, precondition, numbered steps, and the expected results with the number of their step.
5. Make the row green and struck through, by copying the format of another green row. When the pull request is closed without a merge, take the color away again.

A case that we remove from `specs/` becomes red and struck through, like LOG-7, and **Skip / Note** gets "REMOVED", the date and the reason.
Do not delete its row without a yes from the owner.

## From the sheet to the repo

Somebody asks, for example: "Move the new cases from the sheet to our code."

1. Take the rows without color. Tell the person how many there are in each feature, and ask which ones they want when they did not say.
2. **A row without a number** gets one from `mise run case:number`. Write it into the sheet and raise the table. A number that is there stays, unless another case in `specs/` has it. Then ask.
3. **A group that we do not have**, such as a new kind of payment, is often only in the sheet, so look at `mise run case:list` first. In `specs/`, it needs [its own row and prefix](writing-tests.md#the-number-of-a-case) in the table of features.
4. Decide for each case whether it [joins a journey or starts one](journeys.md#a-new-test-case-join-or-start), and write it as a [placeholder](writing-tests.md#a-case-that-nobody-has-automated-yet). Change no meaning. Write what **Skip / Note** says in English.
5. Never copy a PIN, a login, an address or a real customer. The repo is public, so write the [stand-in](writing-tests.md#a-case-that-nobody-has-automated-yet), such as `<PIN: Owner>`.
6. Open the pull request, and then make the rows green and struck through. When it is closed without a merge, take the color away again.

## Before you write in it

- **Other people work in it.** Read the rows again right before you change them, because they can have moved. Change only the rows of your cases, and never sort or delete.
- **Read it back afterwards**, and tell the person which rows you changed.
- **Steps are text.** Some tools turn "1/2" or "=" into a date or a formula, so check what the cell shows.
