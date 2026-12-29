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

## In a test

- **Write the role into the step**, such as "with the PIN of the owner". Never write the PIN itself, because it is a secret.
- `ownerPin()` in `shared/store.ts` gives the PIN of the employee "Owner", who may do everything. It is encrypted as `STAGING_STORE_PIN`.
- **A video must not show which keys are pressed**, because everyone can see our reports, and no search finds a PIN in a picture.
  - **Web:** type it with the keyboard. The app shows only stars, and the video marks no key.
  - **Android:** the number pad takes only taps, and a key stays grey after one. Use `enterPin()` in `mobile/pin.ts`. It covers the pad with a black box in the video.
- AI cannot do such a step, because the model would have to know the PIN. So a case with a PIN gets code.
