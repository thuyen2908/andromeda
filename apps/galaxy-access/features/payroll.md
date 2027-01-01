---
title: Payroll
type: feature
---

# Payroll

What each employee earns.
In the app: the menu at the top left, **Manager**, then **Payroll**.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## Three ways to be paid

| Type | How |
| --- | --- |
| Commission | A share of the sales |
| Hourly | The rate of the position, and another one for overtime |
| Base | A fixed amount for a day. **Use Commission If Higher** pays the commission when that is more |

The share is split into **Check** and **Cash**, such as 60% and 40%.

## What changes the amount

| Setting in the portal | Effect |
| --- | --- |
| Discount Commission Type | Who pays for a discount: the employee, the owner, or both. Together they must be 100 |
| Subtract Surcharge After Commission, on | (sale x share) - supply fee. Example: 95.00 x 60% - 2.00 = 55.00 |
| The same, off | (sale - supply fee) x share. Example: 93.00 x 60% = 55.80 |
| Ticket Supply Fee | Up to five ranges of the ticket amount, each with a fee in dollars |
| Product Commissions | An amount or a share for each product, or for ranges of its price. Never for gift cards |
| Overtime Calculation | None, by day or by week, with a number of hours |

**Show Payroll Formula** prints the formula next to each line, which helps to check a number by hand.

## Good to know for a test

Seen on the web on 2027-01-02, in a store without a paid ticket:

- **The server calculates the payroll.** So a [switch in a tag](../../../docs/writing-tests.md#switches-of-the-store) changes nothing here.
- **Some views are pictures without text:** the **Employee View** in Payroll, the receipt in **Quick Payroll**, and the reports in **Close Out**. The **Owner View** and the tab **TIMESHEET** are text.
- **The Owner View comes some seconds after the click on a person.** Wait for "Payroll Date:".

## Ask a person first

The manual calls Pay 1 cash and Pay 2 check.
The formulas in its own picture say Pay 1 is check and Pay 2 is cash.
