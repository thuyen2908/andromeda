---
title: The PIN of an employee
type: rule
---

# The PIN of an employee

A salon has several devices, and everyone who works there uses all of them.
So the app has two questions, and two answers:

| Question | Answer | How often |
| --- | --- | --- |
| Which store is this device for? | The login of the merchant, or an activation code on Android | Once, when the device is set up |
| Who is using it right now? | The PIN of the employee | Each time the app needs to know |

Each employee of a store has a PIN of their own.
The app shows the window **Enter password** with a number pad, finds the employee by the PIN, and looks at the role.
For example, anyone can write an order on any device, but only someone whose role allows it can cancel an appointment.

## Rules

| Rule | Where we know it from |
| --- | --- |
| The login of the merchant opens the app for the store. It does not say who uses it | person: Thylia, 2026-12-29 |
| Each employee of a store has a different PIN, and the app knows the employee by it | person: Thylia, 2026-12-29 |
| The role of the employee decides what they may do after the PIN | person: Thylia, 2026-12-29 |

## Where it is set up

In the [portal](../overview.md#galaxy-portal), for each store:

| Page | What it holds |
| --- | --- |
| Employees > Employee Settings > Employee List | The role of each employee, and the PIN in the column **Password** |
| Employees > Employee Settings > Permissions | What each role may do. Our test store has Employee, Manager and Owner |
| Settings > Required Passwords | Which actions ask for a PIN, such as **Void Ticket** or **Cancel Appointment** |

A store chooses its own actions, so the same step can ask in one store and not in another.
On 2026-12-29, PINK TESTING NATIVE asked for Quick Sale, Refund, Void Ticket, Cash Payment and Reopen Ticket.
The [log pages](../features/logs.md) ask too, although that list has no switch for them.
So do Balance, Customers, Ticket Payments, Close Out, Payroll, Quick Payroll and Timesheet, seen on the web on 2027-01-02.

**Ticket Adjustment wants another password.**
The window looks the same, but it refuses the PINs of Manager and Owner.
It compares with the **Root Pwd** of the POS profile, in the portal under Settings > Device Profiles > POS, Edit, **Remote Help Desk**.
Without a Root Pwd, nobody gets in.
The owner named the field on 2027-01-02, and the comparison comes from the code of the app.

## In a test

- **Write the role into the step**, such as `with the PIN of the role "Owner"`. The app looks only at the role, so any employee with it will do, and the code takes the first active one who has a PIN. Never write the PIN itself, because it is a secret.
- **When a case is about one person**, such as a technician who clocks in, write [the role and a number](../../../docs/writing-tests.md#tests-at-the-same-time) and not a name: `Given I work with "Employee 1"`. No case with code needs that yet, so `shared/employees.ts` finds a PIN only by role. A look-up by name is not built yet. The first case that needs it adds it: first the real name of "Employee 1", which the case has borrowed, and then the PIN of the person whose `nickName` in the portal is that name. On 2026-12-31, each of the 104 names in the [placeholders](../../../docs/writing-tests.md#a-case-that-nobody-has-automated-yet) belonged to exactly one active employee with a PIN.
- **The code looks the PIN up in the portal**, when the first step needs one, and keeps it in memory for the cases after it. After a failed case, Playwright starts a new program, which asks again, see [test data](../../../docs/decisions/test-data-in-the-portal.md). A step gets it with the fixture `pinOf`. So nobody stores a PIN, and a new one in the portal works at once.
- **A video must not show which keys are pressed**, because everyone can see our reports, and no search finds a PIN in a picture.
  - **Web:** type it with the keyboard. The app shows only stars, and the video marks no key.
  - **Android:** the number pad takes only taps, and a key stays grey after one. Use `enterPin()` in `mobile/pin.ts`. It covers the pad with a black box in the video.
- **A trace holds PINs**, so it never leaves the computer. It has the one that the test typed, and the web app itself receives employees with their PINs, in the answer of `/api/employee/fetch-sync`. Seen on 2026-12-29.
- AI cannot do such a step, because the model would have to know the PIN. So a case with a PIN gets code.
