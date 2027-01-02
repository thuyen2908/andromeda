---
title: Each running test has its own test data
type: decision
date: 2026-12-31
---

# Each running test has its own test data

Two tests can run at the same time when they do not touch the same employee, customer or gift card.
So a scenario names a role, and each running test borrows somebody with this role whom nobody else uses.
The code is in `packages/pool`, and in `apps/galaxy-access/shared/people.ts` for who can be borrowed.
`mise run pool:show` prints who and what is lent right now.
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

The owner decided this on 2027-01-01.

1. **A scenario says who it needs, in one step at its start.** The last word only tells two people apart, so "Employee A" is fine too:

   ```gherkin
   Given I work with "Employee 1" and "Employee 2"
   ```

2. **The case then borrows free people**, all at once or none, and keeps them until its end. When nobody is free, it waits.
3. **All runs use the same list:** GitHub, Devin and our own computers, on the web and on Android. It says who is taken, and until when.
4. **POS profiles are in the same list.** A run keeps one until its end, because activating the app is slow.

One step for everybody matters.
With two steps, one case can hold Dylan and another one Kim, and both wait for a second person forever.

## The portal stays the source of truth

The list never decides who exists, so the two cannot drift apart.
Before its first case, each run compares the list with the portal.
When they are the same, the list stays as it is.
When they differ, the run corrects it and writes into its log what was wrong.
Who is taken stays as it was, because other runs are working with these people.

- **We take only as many as we need**, not all 139 employees of the store.
- **The role alone is not enough.** The 139 have 8 different commission set-ups, so a payroll case would pass with one and fail with another. The run also compares pay, queue and hours, and 42 people have all of them the same (2027-01-01).
- **To borrow another kind of person**, such as one in the appointment book, add it to `kinds` in `people.ts`, with the settings that it needs.
- **When too few fit**, the run stops before the first case and says so. Then somebody has changed the store.
- **For a POS profile, the field Device ID has the last word.** The server refuses a second device, also when a person activated a phone by hand.

## When something goes wrong

| What happens | What the list does |
| --- | --- |
| A run crashes | Every loan has an end: some minutes for an employee, 50 for a POS profile |
| A slow run gives somebody back too late | Nothing. Only who holds a person can give them back |
| The answer gets lost | The same case asks again, and gets the same people |
| A case failed, or its time was over | The person may still be clocked in. So the list lends others first. Nothing clocks them out yet: that comes with the first journey that clocks somebody in |
| Nobody is free for a long time | The case stops and says who it waited for. This time does not count as time of the case |
| The list cannot be reached | The run stops and says so. There is no second way, because two ways would lend the same person twice |

## Why a Durable Object at Cloudflare

A Durable Object is a small program with a database of its own, and it does one request after the other.
So two runs can never get the same person.
It is on the [free plan](https://developers.cloudflare.com/durable-objects/platform/pricing/), with 100,000 requests a day.

| Idea | Both or none? | Why not |
| --- | --- | --- |
| Files in a bucket (R2) | No, only [one file at a time](https://developers.cloudflare.com/r2/reference/consistency/) | Half of a loan would have to be undone |
| Cloudflare KV | No | A change can take [60 seconds](https://developers.cloudflare.com/kv/concepts/how-kv-works/) to arrive |
| Cloudflare D1 | Yes, but awkward | An update that finds nobody is no error there, so we would have to check and undo it |
| Supabase | Yes | The free plan [pauses](https://supabase.com/docs/guides/platform/free-project-pausing) after a quiet week, such as over Tết. Without that it costs $25 a month. It is also one more account |

**Moving to Supabase later** is a good idea when we want to keep data for long and ask many questions about it.
Its database is a normal Postgres that every tool can open, while ours only shows in the dashboard of Cloudflare.
Three things make the move small:

- The tests know only three requests: refresh, borrow and give back. Supabase would answer the same three.
- The rules are plain SQL. In Postgres, `for update skip locked` takes the place of "one request after the other".
- There is nothing to copy, because the first run fills an empty list from the portal. Switch while no test runs.

## What else we thought about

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
| Somebody who works: clocks in, gets tickets and turns | "Employee 1" | Yes. In our 162 planned [journeys](../journeys.md), about 120 need one, 21 need two and one needs three |
| A technician who can take appointments in the POS book | "Bookable employee 1" | Yes. The store has eight |
| Hourly pay | "Hourly employee 1" | Yes. It is no role, but the payroll is another one |
| Something rare, such as a day off or another queue | In words: "an employee who is off today" | Yes. There is only one, so the few journeys wait for each other |
| The default technician. The app gives this person every ticket of the button FAST SALE, without asking who does the work | "Default technician 1" | Yes. A store has only one, so these few journeys wait for each other. One of them checks that this person has no ticket |
| A new role or a new employee | The case makes it with a name of its own, and deletes it | No |
| Somebody whose own data the case changes, such as the commission | The case makes this employee too | No. Otherwise the next case gets a person with another commission |

One person stays with a journey from its start to its end, and nobody else gets them in between.
No case may need what another case left behind with the same person.

**Bookable employee:** These technicians have the Employee role and work from 7:00 to 22:00 every day.
In the portal, appointment-book visibility is on (`isAddToApptBook: true`), online booking is off (`isAddToOnlineAppt: false`), and auto clock-in is off (`isAutoClockIn: false`).
Each can do every service, including Combo 1, and has all five memberships and Shampoo selected under Service/Product.

**Owner and Manager:** the store has two Owners and one Manager with a PIN (2027-01-01).
That is enough, because typing a PIN takes nobody away: seven phones typed the same one within 30 seconds on 2026-12-31, and it worked.
Nobody borrows them for that, so a run that crashes leaves nothing behind, and no other run waits.
A few old cases clock in the people named "Owner" and "Jamie".
They only need a technician, so they become "Employee 1".

**For AI steps**, the code puts the real name into the sentence, because "Employee 1" stands nowhere in the app.

## What this does not solve

Some cases look at the whole store, such as the order of all closed tickets, or a total of everybody.
Every other test that pays changes that, whoever its employee is.
Such a case has to run alone, and nothing does that yet.
A store for each running test would, see [AND-16](https://linear.app/thylia/issue/AND-16).

Most cases of Close Out are no such case: they search for one technician first, and a case can borrow that one.

## How much it brings

Calculated, not measured, for 160 journeys on the web, with 1 second for a click and 12 for each start:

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
