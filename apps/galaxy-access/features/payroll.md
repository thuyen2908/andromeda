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
| Overtime Calculation | None, by day or by week, with a number of hours. By day, each clock-in counts alone: twice 5 hours with a threshold of 8 is no overtime. A threshold of 0 makes every hour overtime |
| Show Commission Hourly | It looks like a switch for the printout, but it also pays product commission and non-cash tips to employees who are paid by the hour |
| Allow Check/Cash Recalculation | On, payroll splits check and cash by the average of the days. Off, it takes the share that the employee has now |
| Daily Maintenance Fee | Taken from the pay for each day of work that is chosen in the portal |

The last three, and how overtime counts, come from the code, in the [list of a developer](../settings.md#where-this-comes-from), and nobody has tried them.

**Show Payroll Formula** prints the formula next to each line, which helps to check a number by hand.

## Good to know for a test

Seen on the web on 2027-01-02, in a store without a paid ticket:

- **The server calculates the payroll.** So a [switch in a tag](../../../docs/writing-tests.md#switches-of-the-store) changes almost nothing here. The app itself uses only a few, such as **View Detail Pay 1**, see [who uses a switch](../settings.md#who-uses-a-switch).
- **Some views are pictures without text:** the **Employee View** in Payroll, the receipt in **Quick Payroll**, and the reports in **Close Out**. The **Owner View** and the tab **TIMESHEET** are text.
- **The Owner View comes some seconds after the click on a person.** Wait for "Payroll Date:".

## Pay 1 and Pay 2

**Pay 1 is the part by check, and Pay 2 the part in cash.**
The code says so, and the formulas in a picture of the manual too.
Only the text of the manual says it the other way round.
With **View Detail Pay 1** on, Pay 1 is shown in parts: the check, the net non-cash tip and the daily maintenance fee.
