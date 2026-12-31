---
title: Each running test has its own test data
type: decision
date: 2026-12-31
---

# Each running test has its own test data

Two tests can run at the same time when they do not touch the same technician, customer or gift card.
So each running test gets a set of its own, and a scenario never names one of them.
**The sets are not built yet**, see [what is missing](#what-is-missing).
The rules for [writing such a test](../writing-tests.md#tests-at-the-same-time) count already.

## Why the old tests wait for each other

The old web tests had one store for everything, like us.
Two tests that use the same technician at the same time break each other:

- Clocking out in one test takes the technician out of the queue of the other one.
- A ticket of one test changes the turns, the total of today, the Close Out and the payroll that the other one checks.
- Two appointments at the same time and for the same technician are a conflict.

So first, each test that made a ticket got a technician of its own.
With hundreds of tests that became too many, more than 100 technicians.
Then tests shared them again, and those with the same technician had to run one after another.

A person had to plan that by hand.
The tests stood in files named after technicians, and in about 25 groups, of which many waited for others.
A new test had to find its place in this plan, and a mistake only showed as a test that failed sometimes.

The cause is a name in the text of a test.
"Dylan" can only be in one test at a time, but "a technician" can be anyone.

## What we do instead

1. **A scenario asks for a kind of person, not for a name:** "technician "A"", or "an hourly technician". The code puts the real name in.
2. **Each running test has a set:** some technicians, a gift card and customers. No other running test has the same ones.
3. **A set belongs to one [POS profile](../../apps/galaxy-access/overview.md#activation-codes-and-pos-profiles).** The run that has POS-7 also has set 7. An Android run takes a free profile already and gives it back at the end, so the sets need no second way to do that.
4. **A run that changes data takes only a profile that has a set.** With 5 sets, it chooses from POS-1 to POS-5 and waits when all are taken. The other runs may use every profile, but look at those without a set first. So two runs never share a set, and there can be fewer sets than profiles.

Not chosen:

| Idea | Why not |
| --- | --- |
| Take any technician who is not clocked in | Two runs can choose the same one in the same second. The server even allows the same person to be clocked in twice, say the old tests |
| A new technician for each test | They stay in the portal and in every report, and a run that was stopped leaves some behind |
| A list by hand of who runs after whom | That is the old way |
| A store for each running test | The best one, also for checks of the whole store. It needs more stores first, see [AND-16](https://linear.app/thylia/issue/AND-16). The scenarios can stay the same then |

## Is the role enough?

The app has three roles by default: Employee, Manager and Owner.
[The role](../../apps/galaxy-access/rules/employee-pin.md) decides what a PIN may do, but not how a technician works.

| What a case needs | Who | One in each set? |
| --- | --- | --- |
| A PIN that may do something, such as a void | Anyone with the role, Owner or Manager | No. Typing a PIN changes nothing, so all tests can share one |
| Somebody who works: clocks in, gets tickets, turns and appointments | A technician with the role Employee, and always the same commission, hours and services | Yes. In our 160 planned [journeys](../journeys.md), 120 need one, 21 need two and one needs three |
| Hourly pay | An hourly technician | Yes |
| Something rare: a day off, another queue such as Hair, a fixed order of names | One special person with a name | No. The few journeys with this person wait for each other |
| The default technician for Quick Sale | A store has only one | No. Find the ticket by its own number |
| A new role or a new employee | The test makes it with a name of its own, and deletes it | No |

So a set is three technicians and an hourly one.

## How much it brings

Calculated, not measured, for all 160 journeys on the web, with 1 second for a click and 12 for each start:

| Tests at the same time | With the old names | With sets |
| --- | --- | --- |
| 1, as today | 115 minutes | 115 minutes |
| 2 | 58 | 57 |
| 5 | 28 | 23 |
| 10 | 19 | 11 |

Names are not the only limit.
In the old tests, staging answered with errors for some seconds when too much ran at once.
Ten phones at once worked on 2026-12-31, with cases that change no data.
So add a few at a time, and look at the errors.

## What is missing

1. **The people.** Begin with 5 sets, so 20 employees with the role Employee. Everyone in a set has the same settings as in the other sets. Each new one is also a column in the appointment book, so do not make many in advance.
2. **A way to make them by code**, so that a set can be repaired and a second store can get the same. Today a QA does it in the portal, which can also import a list. That list holds PINs, so it never goes into this repo.
3. **The step** that turns "technician "A"" into a name, and looks up the PIN of this person. It has to know the profile. Only `activate()` in `mobile/activate.ts` knows that today, and prints it.
4. **The choice** of a profile with a set, in `inOrder()` in `shared/profiles.ts`.
5. **A lock for the web.** A web run takes no POS profile today, so two web runs do not know of each other. Until that is solved, web runs that change data must not run at the same time.
