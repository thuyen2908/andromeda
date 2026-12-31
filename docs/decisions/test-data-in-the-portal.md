---
title: The portal is the source of truth for test data
type: decision
date: 2026-12-29
---

# The portal is the source of truth for test data

The [portal](../../apps/galaxy-access/overview.md#galaxy-portal) already knows everything about a test store: its employees, their PINs and roles, its settings and its POS profiles.
So a test asks the portal, and this repo keeps no copy.
A copy gets old without anyone noticing: when a QA changes a PIN in the portal, the next run just uses the new one.

It also makes it easy to test another store or environment later.
Then only the store changes, and not the tests.

## Three steps

| Step | What it does | State |
| --- | --- | --- |
| Look up | A test names a role, such as "Owner", and the code reads the PIN of somebody with that role in the portal | Works for PINs, and for the [time zone of the store](../../apps/galaxy-access/overview.md#settings-of-a-store). Android runs also get their activation code there |
| Check before a run | Is everything there that the tests need, such as an active employee with the role "Owner", and enough POS profiles? When not, the run stops before the first test, and says what is missing and where to set it up | Works for the [people that tests borrow](tests-at-the-same-time.md) and the POS profiles. The other roles come with [AND-36](https://linear.app/thylia/issue/AND-36) |
| Create by code | The code sets up what is missing. Today a QA does it by hand | Not built yet |

## What stays in this repo

- **The way in.** The portal cannot tell us its own address and login. So each environment keeps a few [encrypted secrets](encrypted-secrets.md).
- **The list of stores that we may test.** It is written down here and never looked up, so that no mistake in the portal can send a test to the store of a real salon.

The names of our secrets start with `STAGING_`, because there is only one environment.
When a run can choose its environment, that prefix goes away.

## How to look something up

- **Ask for what matters, not for a name.** The app looks at the role of an employee, so a test asks for a role. Then it also works in a store where nobody has the name that we expect.
- **Use the login of the merchant** when it can see the data. It opens only its own store, and [our portal account](../../apps/galaxy-access/overview.md#galaxy-portal) can switch to every one. The time zone and the POS profiles are exceptions, because the merchant does not see them.
- **Do it in a program of its own.** The answer of the portal holds the PINs of all employees. Playwright writes everything that a test program receives into the trace of a failed test, also what a fixture asked for before the test. We found the PINs of the whole store there on 2026-12-29.
- **Say what is wrong and where to fix it**, such as: PINK TESTING NATIVE has no active employee with the role "Owner" and a PIN. Look in the portal under Employees, Employee Settings, Employee List.

`lookUpPins()` in `apps/galaxy-access/shared/employees.ts` is the example.

## What every case needs

The time zone is needed before the first case, so a [setup project](https://playwright.dev/docs/test-global-setup-teardown) of Playwright reads it: `shared/store.setup.ts`.
The same project also compares the [people that tests can borrow](tests-at-the-same-time.md) with the portal.
The owner chose this on 2026-12-29, because it is the way that Playwright recommends. When it fails, no case runs, and the report shows why.

- **It hands over a value with `process.env`.** Playwright gives the changed variables to all cases that come after it.
- **It removes the portal login on the web.** That login sees the time zone, and it can switch to every store. A web case that still finds it stops at once.
- **It has no trace, video or screenshot**, because this page loads the names, phone numbers and accounts of all stores.
  Playwright also saves the text of the open page as `error-context.md` when a test runs out of time, also with `trace: "off"`. The variable `PLAYWRIGHT_NO_COPY_PROMPT` stops that, and the documentation does not name it. We found it in the source of 1.66.1, so try it again when Playwright gets a new version.
  A failed `expect()` holds the text of the page too, and the variable does not stop that. So `withPortal()` and the setup pass on only the message of an error.
- **It is no test case.** When it passed, `run-tests.ts` takes it out of the results, so that the numbers of the report stay right.

We also tried a step before Playwright, and `globalSetup`. Both work, but a failure is then missing in the report.
