---
title: Loyalty points
type: feature
---

# Loyalty points

Customers collect points with each visit and pay with them later.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## Look at the points of a customer

**BALANCE** in the top bar asks for a [PIN](../rules/employee-pin.md).
Then choose LOYALTY.

Find a customer by phone number.
The page shows the balance in points, their value in dollars, the first and the last visit, and the points used last.

| In the history | Meaning |
| --- | --- |
| Issuance | Points for a visit |
| Redemption | Points that paid for something. The number is in brackets |

`+$/PTS` and `-$/PTS` change the points by hand.

## Pay with points

When the customer of a ticket has enough points, PAY opens the window **REWARD**, see [payment](tickets.md#payment).

## Rules from the code

From the [developer's list](../settings.md#where-this-comes-from), and nobody has tried it:

- **A weekday that is off still gives points.** The weekdays only add a factor. A day that is on with a factor of 0 gives none.
- **Before or after a discount:** **Earn Loyalty Points Before Discount** decides, and a ticket keeps it from the moment it was created.
- **Auto Reset Points** takes all points as soon as the customer reaches the threshold.
- **Auto Reset Points By Inactivity:** after that many days without a visit, the points cannot be used. They go to 0 with the next closed ticket.

## Probably bugs

From the same list. Nobody has tried them, and no test relies on them.

| What we read | How sure |
| --- | --- |
| With the redemption type **Fixed**, one of the payment screens offers no points to pay with | Only read |
| On the last day before points expire, the app still takes them, and the server already deletes them | Only read |
