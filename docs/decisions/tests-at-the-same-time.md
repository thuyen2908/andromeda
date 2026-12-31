---
title: Each running test has its own test data
type: decision
date: 2026-12-31
---

# Each running test has its own test data

Two tests can run at the same time when they do not touch the same employee, customer or gift card.
So a scenario names a role, and each running test borrows somebody with this role whom nobody else uses.
**This is not built yet**, see [what is missing](#what-is-missing).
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
"Dylan" can only be in one test at a time, but "an employee" can be anyone.

## What we do instead

The owner suggested the first two on 2027-01-01.

1. **A scenario names the role:** "Employee 1", or "with the PIN of the role "Owner"". The number only tells two people in the same scenario apart.
2. **Before a case starts, it borrows a free person** for each of them, and gives them back at the end, also when it failed. When nobody is free, it waits.
3. **All runs look at the same list:** GitHub, Devin and our own computers, on the web and on Android. It says who is taken, and since when.

A POS profile works like this already, and the portal is its list: the field **Device ID** says who has it, and the server refuses a second device.
An employee has no such field, so we need a list of our own.
The smallest one is a file for each taken person in a bucket at Cloudflare, where our reports are.
When two runs [want the same file at the same moment](https://developers.cloudflare.com/r2/reference/consistency), only one of them gets it.

- **It holds no PIN**, only who is taken. The PIN still comes from the portal.
- **It gets a bucket and a key of its own**, because the key of the reports can delete them.
- **A run that was stopped** gives nobody back. So after some time, another run may take the person, as with a POS profile.
- **A case borrows all its people at once**, or none. Otherwise two cases can wait for each other forever.

Not chosen:

| Idea | Why not |
| --- | --- |
| Take anyone who is not clocked in | Two runs can choose the same one in the same second. The server even allows the same person to be clocked in twice, say the old tests |
| Tie people to a POS profile, so that POS-7 has its own | Web runs have no profile, and we would need people for all 19 of them |
| A new employee for each test | They stay in the portal and in every report, and a run that was stopped leaves some behind |
| A list by hand of who runs after whom | That is the old way |
| A store for each running test | The best one, also for checks of the whole store. It needs more stores first, see [AND-16](https://linear.app/thylia/issue/AND-16). The scenarios can stay the same then |

## Is the role enough?

The app has three roles by default: Employee, Manager and Owner.
[The role](../../apps/galaxy-access/rules/employee-pin.md) decides what a PIN may do, but not how a technician works.

| What a case needs | How the scenario says it | Borrowed? |
| --- | --- | --- |
| A PIN that may do something, such as a void | "with the PIN of the role "Owner"", or "Manager" | No. Typing a PIN changes nothing, so all tests can use the same person |
| Somebody who works: clocks in, gets tickets, turns and appointments | "Employee 1" | Yes. In our 160 planned [journeys](../journeys.md), 120 need one, 21 need two and one needs three |
| Hourly pay | "Hourly employee 1" | Yes. It is no role, but the payroll is another one |
| Something rare, such as a day off or another queue | In words: "an employee who is off today" | Yes. There is only one, so the few journeys wait for each other |
| The default technician for Quick Sale | "the default technician" | No. A store has only one, so find the ticket by its own number |
| A new role or a new employee | The case makes it with a name of its own, and deletes it | No |
| Somebody whose own data the case changes, such as the commission | The case makes this employee too | No. Otherwise the next case gets a person with another commission |

One person stays with a journey from its start to its end, and nobody else gets them in between.
No case may need what another case left behind with the same person.

Everyone in the pool of "Employee" needs the same commission, hours and services.
Otherwise a case passes with one of them and fails with another.

## How much it brings

Calculated, not measured, for all 160 journeys on the web, with 1 second for a click and 12 for each start:

| Tests at the same time | With the old names | With borrowed people |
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

1. **The people.** Begin with 10 employees who are all the same and 2 with hourly pay. That is enough for about 5 cases at once. Each one is also a column in the appointment book, so make more only when cases wait for long.
2. **A way to make them by code**, so that one can be repaired and a second store can get the same. Today a QA does it in the portal, which can also import a list. That list holds PINs, so it never goes into this repo.
3. **The list of who is taken**, with its key for GitHub, Devin and our own computers.
4. **The step** that turns "Employee 1" into a name, and looks up the PIN of this person.

Until then, cases that change data must not run at the same time.
