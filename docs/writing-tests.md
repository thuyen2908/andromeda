---
title: Writing tests
type: guide
---

# Writing tests

`mise run test:web` and `mise run test:android` run the tests on staging, and make a report in `reports/web` or `reports/android`.
They need [your key for secrets](onboarding.md#your-key-for-secrets).
Run only one Android test at a time on a computer, because the same phone starts only once.
To watch an Android test, [show the window of the emulator](decisions/where-tests-run.md#see-the-window).
Add `--grep "past date"` to run only the cases with these words in their name.
When a case fails, start with `what-happened.txt` in `reports/<platform>/files`. [Evidence](decisions/evidence-and-reports.md#what-a-failed-web-test-leaves) lists the other files and the commands to read them.
Tests on Windows cannot run yet, see [tools](tools.md).
The reasons are in [one Gherkin spec for all platforms](decisions/one-spec-for-all-platforms.md).

**Bringing a new test case, also a manual one?** Start with [test journeys](journeys.md#a-new-test-case-join-or-start).
It says whether the case joins one that we have.

## Where files go

All in `apps/galaxy-access`:

| What | Path |
| --- | --- |
| Test cases, one file per feature | `specs/<feature>.feature` |
| Code that all platforms use, such as the test store and preparing data | `shared/` |
| Code for the steps on one platform, in files named `<feature>.steps.ts` | `web/`, `mobile/`, `windows/` |

`<feature>` is a name from the [overview](../apps/galaxy-access/overview.md#features).
When a file gets long, split it: `tickets-refund.feature`.

## A test case

```gherkin
Feature: Tickets

  Background:
    Given a receptionist is signed in
    And technician "Freya" is clocked in

  # no-windows: the reason stands here
  @TKT-12 @web @android-ai @no-windows
  Scenario: Close a $0.00 ticket
    Given a new ticket for "Freya"
    When I add the service "Supper combo" to the ticket
    And I pay the ticket
    And I close the ticket
    Then I see the "Home" screen
    And "Freya" has no open ticket
```

## The number of a case

Each case has a number, such as `APT-11`, and it is the first tag of its scenario.
The name says what the case checks, and it can get better later. The number never changes, so tickets, reports and chats can point to it.

The [features of the app](../apps/galaxy-access/overview.md#features) have the prefixes, and the next free number of each.

- **A [placeholder](#a-case-that-nobody-has-automated-yet)** has its number already. Take that one.
- **A new case** takes the next free number of its feature, and raises it in the table, in the same pull request. `mise run case:number APT zoom control` finds it, because [the sheet with all test cases](test-case-sheet.md#from-the-repo-to-the-sheet) can have higher ones. When two pull requests take the same one, git reports a conflict there.
- **A new feature** gets its own row and prefix: 2 to 8 capital letters that a person understands without the table, such as `GC` for gift cards. `AND` is taken by our tickets.
- **Never use a number twice**, also not after its case is gone, or [joined another one](journeys.md#which-cases-are-in-a-journey).
- **Two scenarios for one case**, because [platforms differ](#when-platforms-differ), share its number.

The cases that [AI runs](decisions/ai-tests.md#how-it-works) have commands of their own, `mise run test:web-ai` and `mise run test:android-ai`.
With [our model](decisions/ai-tests.md#which-model), they cost less than a cent for each case.

Run one case with `mise run test:web --only APT-1`, and all cases of its feature with `--only APT`, see [run only some cases](decisions/where-tests-run.md#run-only-some-cases).
A test checks the numbers in `mise run check`.

## Tags

| Tag | Meaning |
| --- | --- |
| `@APT-11` | [The number of the case](#the-number-of-a-case), always the first tag |
| `@web`, `@android`, `@windows`, later `@ios` | Runs there, and our code does the steps |
| `@web-ai`, `@android-ai`, `@windows-ai`, later `@ios-ai` | Runs there, and AI does the `When` and `Then` steps |
| `@web-ai:helium`, `@android-ai:helium` | The same, but AI uses the stronger and more expensive model on that platform, see [when Luna is wrong](decisions/ai-tests.md#when-luna-is-wrong). A comment above the tags says what Luna got wrong |
| `@toggle-on:add-edit-past-appts`, `@toggle-off:show-customer,auto-reset` | The case runs with these [switches of the store](#switches-of-the-store) on or off |
| `@todo` | [A placeholder](#a-case-that-nobody-has-automated-yet). It has a description and no steps, and never runs |
| `@blocked` | A placeholder that nobody can automate now, because something is missing, such as a store with a tax. A comment above says what, since when, and which ticket holds it. Change it back to `@todo` when the reason is gone |
| `@skip` | A case that ran before and is broken now. It keeps its platform tags, and a comment above says why, since when, and which ticket repairs it. The report shows it as skipped. Never use it to get a green run |
| `@no-web`, `@no-android`, `@no-windows`, later `@no-ios` | Cannot work there. A comment above the tags says why |

A scenario runs on at least one platform, unless it is a `@todo` or `@blocked`, and never has two tags for the same one.
When it says nothing about a platform, nobody has checked it there yet. That is fine, but do not guess: use `@no-` only when you know the reason.
Write all tags of a scenario on one line, directly above it, and none above `Feature`. Then a search finds what is [missing for a platform](../.agents/skills/tickets-new/SKILL.md#support-a-new-platform).
To turn an AI test into a coded one, write the code for its phrases and change the tag. Do not change the text.

### Switches of the store

Many cases work only while a switch in the portal is on, or off.
Name it in a tag, and the case gets it, whatever the store has:

```gherkin
@APT-94 @web @android @toggle-on:add-edit-past-appts
Scenario: Book on a past date when the store allows it
```

- **The name** is the label of the portal in small letters with `-`. Search for the label in [default-switches.json](../apps/galaxy-access/default-switches.json). `mise run check` refuses a wrong name, and says so when a label is there twice.
- **Several switches** go into one tag with a comma and no space: `@toggle-on:add-edit-past-appts,auto-reset`. But [aim for one](journeys.md#switches) in a case.
- **Always name a switch that decides the expected result**, also when the store has it like this by default. "The book returns to today" gets `@toggle-on:go-back-to-current-date`, although it is on. So the case says what it needs, and still passes when somebody moves the switch in the portal.
- **Leave out a switch that the screen only happens to need**, such as one that could hide a column, or the lists get long.
- **Nothing changes in the portal**, so other tests at the same time keep their own switches.
- **Run all cases of one switch** with `--only toggle-on:add-edit-past-appts`.
- **On Android, the phone must allow `adb root`**, see [the phone](onboarding.md#the-phone-for-android-tests). A phone with Google Play does not, and the case then says so.
- **It works only for what the app itself decides.** Look at **Used by** in [the settings](../apps/galaxy-access/settings.md#who-uses-a-switch) first. Payroll, online booking and messages to customers are mostly [decided by the server](decisions/settings-in-tests.md#when-the-short-way-does-not-work), and some switches do nothing at all.
- **A run names every switch that differs** from our list, in its log and as a warning on its page on GitHub. Look there when many cases fail at once. An Android run compares only when one of its cases has such a tag, so there no warning can also mean that nobody looked.

## Phrases

- **Look for an existing phrase first.** Write a new one only when none fits.
- **Say what the user wants, not where the button is.** "I pay the ticket", not "I click on the "Pay" button at the top right". Then the same text fits a phone and a large screen.
- **Each step makes sense alone.** "I close the ticket", not "I click it", because AI sees one step at a time.
- **No waiting steps.** The code waits.
- **A name of a role or a technician, never a username, password or PIN.**
- **`Then` is something a person can see.** Each one is checked separately. AI answers it from one picture, so a message that is gone after some seconds can be missed.

## When platforms differ

**One scenario should run on as many platforms as possible.** So try the text that exists on the new platform before you write another one.
When a step does not fit there, try these in this order:

1. **Change the code of the step.** Each platform may do it in its own way.
2. **Change the phrase**, so that it is true on every platform: "I open the appointment book" instead of "I click on "APPT BOOK" in the top bar". It must still check the same, and never less. Run the scenario again on the platforms that it has already.
3. **Write a second scenario** only when both do not work. A comment above it says which step differs, and why.
   Only that step is new. All other steps keep their phrases, so their code is used again, and steps at the start that both share go into `Background`.

| Difference | What to do |
| --- | --- |
| The way to do it, such as dragging or a long press | One scenario. The code of each platform does it its own way |
| The steps, such as an extra screen on a phone | Two scenarios, when no phrase fits both. They have the same title with the platform behind it, and each has its own tag |
| Only a value, such as the text of a message, and it is no bug | One `Scenario Outline` with a table of `Examples` for each platform, see below. Each table has its own tag |
| Only one platform has it | One scenario with one tag, and `@no-` for the others |
| The result | First ask whether that is a bug |

A value that differs, with everything else shared:

```gherkin
  @CHECKIN-9
  Scenario Outline: Refuse an empty name
    When I save a customer without a name
    Then I see the message <message>

    @web
    Examples:
      | message             |
      | "Name is required"  |

    @android
    Examples:
      | message             |
      | "Please add a name" |
```

## All tests

- A test asks `testStore()` for its store, and never names one itself. Later each worker gets a store of its own.
- A day such as "today" is the day in the store, see `storeDay()`. It is often another day than on your computer.
- A test creates the data it needs and does not depend on another test. Code cleans up afterwards, also when the test failed, because the test stores are shared.
- **Make a new test fail once on purpose**, for example with another expected text, and look at the pictures of both runs. Does the test click what the case names? One of our tests passed for hours while it clicked the wrong time in the appointment book.
- Check what a user sees, not how the app is built.
- A check of our own setup is not a test case, such as "the app opens". It is a step that real cases start with, so it gets no file in `specs/`.
- Before a test relies on a business rule, check [where the rule comes from](writing-pages.md#business-rules).

## Tests at the same time

Many tests share one store, so write each one as if ten others were running.
A test that blocks others makes every run on GitHub longer, for everyone.
That is how [the old tests](decisions/tests-at-the-same-time.md) ended: in groups that wait for each other.

**Ask for each step: what if another test does the same right now?**
When the answer is "one of them fails", change the step:

1. **Can the case have its own?** Then make it, such as a customer or a gift card.
2. **Can the store lend it?** Employees and POS profiles come from the shared list. Borrow them, and never write a name or build a second way to share.
3. **Can the check look only at what the case changed?** Then compare with before, on a number that nobody else changes.

| Do | Not | Why |
| --- | --- | --- |
| Name everybody in one step at the start: `Given I work with "Employee 1" and "Employee 2"`. Then use these names in the other steps | "Dylan", because the old text says so | Only one test at a time can use a name. |
| "with the PIN of the role "Owner"" | A name, when the case is only about what somebody may do | Everyone can share a PIN. Nobody is borrowed for it, so nobody waits, also after a crash |
| "I clock in as "Employee 1"", for everyone who clocks in or gets a ticket | "Owner" or "Jamie", because the old text clocks them in | There they are names of people, and not roles. With two tests at once, one clocks out the technician of the other |
| "The sales of "Employee 1" are $20.11 higher than before" | "The sales of "Employee 1" are $20.11" | An earlier test may have sold something with the same person today |
| A number that only this case changes: its own ticket, or somebody it has borrowed | The total of the store, also not "$20.11 higher than before" | Another test can pay between the two looks |
| Find the ticket by its number, and the customer by a name that only this case has | The first row, or the newest one | It can belong to another test |
| Make a gift card or a customer that the case changes | The gift card 2222 for everyone | The balance changes in the middle |
| Clean up only what the case made | Void all open tickets, or empty the waiting list | That breaks the other tests |

**To compare with before, the case needs code**: a step at the start keeps the number, and the last one compares.
An AI step sees only one picture, so it cannot know what the number was.

**A few cases need the whole store**, such as the order of all closed tickets.
First try to check only the own rows: "my newer ticket stands above my older one".
When that does not work, do not automate it yet, and tell the person who gave you the ticket.
Such a case has to run alone, and we have [no way](decisions/tests-at-the-same-time.md#what-this-does-not-solve) for that yet.

A case that needs a special person, such as one with a day off, says that in words: "an employee who is off today".
When you need a person or a setting that the store does not have, stop and ask.
Do not change an employee that other tests use.

## Web tests with Playwright

**Look at the documentation of Playwright before you build something around it**, such as a set-up, a sign-in, a wait or data that cases share.
It often has a way for that, and it says which one it recommends.
Take that one.
When it does not fit here, say why to the person, and write it into the second table below.
Do not trust your memory, also not for what Playwright cannot do: try it.
On 2026-12-29 an agent built a step of its own for the time zone of the store, although Playwright recommends a [setup project](https://playwright.dev/docs/test-global-setup-teardown).
It named two reasons against it, and both were wrong.

| For | We do | Read |
| --- | --- | --- |
| Finding something on the page | `getByRole()` with its name, then `getByLabel()`, then `getByText()` for what nobody clicks, then `getByTestId()`. Narrow it down with `filter()` or inside another locator. A CSS class or `nth()` only when nothing else works, with a comment that says why | [Locators](https://playwright.dev/docs/locators) |
| Checking | `await expect(locator).toBeVisible()` and the like, because they look again until it is true. Never `expect(await locator.isVisible())`. For something bigger, `expect.poll()` or `toPass()` | [Assertions](https://playwright.dev/docs/test-assertions) |
| Waiting | Wait for what a person would wait for, with such a check. No `waitForTimeout()`, no `networkidle`, no `force: true` | [Actionability](https://playwright.dev/docs/actionability) |
| The sign-in | `web/fixtures.ts` signs in once for each worker, and every case starts with a copy. Playwright recommends this for tests that change data on the server. So no case signs in by itself. The copy stays in memory, because a file with it would be a login | [Authentication](https://playwright.dev/docs/auth) |
| What a case needs before and after | A fixture, because it cleans up in the same place, also after a failure, and runs only for cases that use it. Not `Before` and `After` | [Fixtures](https://playwright.dev/docs/test-fixtures) |
| What all cases need once | A setup project, such as `shared/store.setup.ts` | [Global setup](https://playwright.dev/docs/test-global-setup-teardown) |
| A screen that several steps use | A page object, such as `web/appointment-book.ts`: a class with the locators and actions of that screen, which the steps get as a fixture. The checks stay in the `Then` steps. A screen that only one step uses needs none | [Page object models](https://playwright.dev/docs/pom) |
| Cases that do not disturb each other | Each case makes its own data, with a name that no other case has. No case needs that another one ran before | [Parallel tests](https://playwright.dev/docs/test-parallel) |
| A server that is not ours | `page.route()` gives the answer. For our own server, see the next table | [Mock APIs](https://playwright.dev/docs/mock) |

[Best practices](https://playwright.dev/docs/best-practices) is the page to start with.
`mise run check` finds the common mistakes by itself, with the [rules for Playwright](https://github.com/mskelton/eslint-plugin-playwright) in our linter.
When one has to stay, switch the rule off for that line, with the reason behind it.

Before you take a CSS class, print the element.
The appointment book looked as if it had no names, but each slot has one with its day and time.

### Where we do something else

| Playwright says | We | Why |
| --- | --- | --- |
| Mock what you do not control | Never mock the server of Galaxy Access, with two exceptions: an error that staging cannot give when we need it, and the [switches of the store](decisions/settings-in-tests.md) | The test has to find out whether the real app works with its real server. And the same scenario runs on Android, where `page.route()` does not exist, so a case with a mock is only for the web |
| A trace on the first retry | No retries. A failed web case [keeps its trace on your own computer](decisions/evidence-and-reports.md#traces-stay-on-your-own-computer), and GitHub makes none | A trace holds secrets, and everyone can download the files of a run. A retry hides a case that fails only sometimes, so [find out why](../.agents/skills/tests-investigate/SKILL.md) instead |
| Test in all browsers | Only Chromium | Nobody has asked for the others yet |
| Tests in TypeScript files | Gherkin and steps | [One text for all platforms](decisions/one-spec-for-all-platforms.md) |
| Its [test agents](https://playwright.dev/docs/test-agents) plan, write and repair tests | We do not use them | They write TypeScript files without our Gherkin. The one that repairs changes a failed test until it passes, or skips it, and here an agent must never weaken a test |

## Tests that send messages

Staging sends real text messages.
**Use only the number in `TEST_PHONE_NUMBER`**, in `fnox.toml`.
Everyone at XSofts tests messages with it, and the owner decided on 2026-12-31 that we use no other real one.

- **Never the number of a person**, also not your own, and never one that you made up when the app really sends something to it. A made-up number can belong to a stranger.
- **Read the message in the portal**, not on a phone, see [booking online](../apps/galaxy-access/features/booking-online.md#messages-to-the-customer).
- **Expect strange data.** Other people use the number too, so its customer has old bookings, and a message can be from somebody else. Look for what your case made: its time, its name, its booking.
- **One case at a time.** Two cases that wait for a code in the same minute could take the wrong one, also in two runs at once. So a case asks again when a code is refused.
- The command that runs the case has to name it: add `--only TEST_PHONE_NUMBER` to the task in `mise.toml` with the first case that needs it.

## A case that nobody has automated yet

Write it down as a placeholder in `specs/<feature>.feature`, with the tag `@todo`, below the cases that run already.
This is the recommended way to keep an idea for a test, and nobody has to: you can also write the finished case at once.

```gherkin
  @GC-15 @todo
  Scenario: Refund a ticket that was paid with a gift card
    The money goes back to the card, and not to cash

    Before:
    - A closed ticket of $40, paid with a gift card

    Steps:
    1. Open FUNCTIONS, then Refund
    2. Choose the ticket and type $10

    Expected, with the number of the step:
    [2] The balance of the card is $10 higher
```

- **All of it is description**, so the test runner reads it and never runs it. No line may start with `Given`, `When`, `Then`, `And`, `But`, `*`, `#` or `@`.
- **It counts in the dashboard**, as a case that is still missing. With `@blocked` it does not count.
- **It has its number already**, see [the number of a case](#the-number-of-a-case).
- **No login, PIN or real customer.** Everyone can read this repo. Write what the value is, in angle brackets:

| In the text | It stands for |
| --- | --- |
| `<PIN: Owner>` | The PIN of any employee with this role, when the case is about what a role may do. Choose this one when you can, but not for somebody who [clocks in](#tests-at-the-same-time) |
| `<PIN: Dylan>` | The PIN of this person of our test store. Only old cases that nobody has automated yet still name somebody. When you automate one, borrow "Employee 1" and use the PIN of that person |
| `<TEST_PHONE_NUMBER>` | The one real phone number for [messages](#tests-that-send-messages), the secret `TEST_PHONE_NUMBER` |
| `<OTP>` | The code in the message that the app just sent. It is new each time. The test reads it in the portal, see [booking online](../apps/galaxy-access/features/booking-online.md#messages-to-the-customer), and never on a phone |
| `<TEST_EMAIL>` | An email address for the form. No case reads the inbox |
| `<address of the store>`, `<SALON_PHONE>` | What the portal shows for the store |

The code looks a PIN up in the portal while the test runs, so nobody writes it down, see [the PIN of an employee](../apps/galaxy-access/rules/employee-pin.md#in-a-test).
For customers, take made-up phone numbers such as 5555555555.
Only a case that needs a real message uses `<TEST_PHONE_NUMBER>`.
The only card number is 4111 1111 1111 1111, the public one for tests.

These files are long.
Do not read a whole one: search for the number, such as `@GC-15 `, and read until the next `Scenario`.

### Automate one

1. Read its text. An old test can be wrong or out of date, so check each expected result against the app or a business rule. Its note says when it was switched off before, and why.
   Make one good flow out of it, see [automate a journey](journeys.md#automate-a-journey). That also says what you decide alone, and what you ask first.
2. Replace its text with real steps, following the rules on this page, and move it up to the cases that run. The number stays. Do not copy the old phrases, because many name buttons and waiting.
3. Take away `@todo` or `@blocked`, and add the tags of the platforms. `mise run check` fails when a case has both, or when a placeholder and a case that runs share a number.

The first 382 placeholders came on 2026-12-30 from a Google Sheet of the owner.
It still lists every case on its own, see [the sheet with all test cases](test-case-sheet.md).
