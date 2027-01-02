---
title: The queue and its turns
type: feature
---

# The queue and its turns

The queue on the home page says which technician gets the next customer.
A turn is the unit that makes it fair.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## The card of a technician

| On the card | Meaning |
| --- | --- |
| #6 | The place in the queue |
| T = 47.00 | The sum of all services today |
| C = 1.0 | The turns so far |
| L = 10.00 | The value of the last service |
| The upper and the lower time | The end of the last service, and the clock-in |

Press and hold a card to open the window **TURN**: Add Late Turn, Remove Late Turn, Add Go Again, Remove Go Again, Move, Remove Move.

- **Late turn:** a turn that somebody adds by hand, for example after a late start. It counts for the order.
- **Go again:** the technician keeps the place, and the next ticket counts as a round and not as a turn. The name turns red.
- **Move:** another place in the queue.

**A tap on a card** opens a new ticket, but not always.
With **Show Check In Popup** on, and as long as a customer waits without a ticket, the app shows a window with the waiting customers instead.
That comes from the code of the app, read on 2027-01-02.
The switch is on in our test store, and other tests have people waiting.
So a case that opens a ticket with a tap needs `@toggle-off:show-check-in-popup`.

The tab **TURN DETAILS** lists each technician with the rounds, the turns, and one cell for each ticket.

## How the order is made

In the portal under Employees > Turn Management > Turn Setup, as **Queue Order**:

| Choice | Who comes first |
| --- | --- |
| FIFO | Who entered the queue first |
| # of Turns; Total | Fewest turns, then the lowest sum |
| Total; Turns; Clock In | Lowest sum, then fewest turns, then the earliest clock-in |
| # of Turns; Clock In | Fewest turns, then the earliest clock-in |
| # of Turns, FIFO | Fewest turns, then who finished first |
| Clock In Time | The earliest clock-in. A finished ticket changes nothing |

## How a ticket becomes turns

1. **The amount.** **Turn Count Type** says which one: Price After Discount, Net Price, Net Price No Supply Fee, Turn Credit (a fixed value for each service), or Count by Ticket.
2. **The levels.** Under Turn Level, each range of money has a value, such as $20 to $50 is 1 turn.
3. **The method.** **Calculate Turn Method** has three:

   | Method | With $40 for 1 turn, and services of $70, $55 and $50 |
   | --- | --- |
   | Divide by Service Total | 175 / 40 = 4 turns, and $15 are left |
   | Add Only 1 Turn value if Total Met | The value of the highest level that the sum reaches, once |
   | Sum Menu Items | Each service alone first, then the rests together |

4. **The rest.** **Rollover Remainder** keeps it for the next ticket, or drops it. **Rollover Unmet Amount** does the same for a ticket that gave no turn.

Tickets from an appointment can have a calculation of their own, with a value for each type of appointment.
Only one of these can be on: Require Full Turn For 1st Round, Require 1 Turn For 1st Round, Require 1 Turn For Full Round.

The receipt in **TURN DETAILS** ends with a table TICKET, TURN, REGULAR, TOTAL, LEFT, DONE.
A test can compare its numbers there.

## Good to know for a test

This comes from the [developer's list](../settings.md#where-this-comes-from), and nobody has tried it:

- **Turn Deduction adds turns.** An employee who clocks in late gets more turns, and so comes later in the queue. With **Use Round Adjustment**, an early clock-in takes turns away, although that field is called **Turn Bonus**.
- **Count by Ticket** counts the services of a ticket, and not the ticket as one.
- **Calculate Appt Turn off** does not mean that appointments give no turn. They count like every other ticket.
- **Require Full Turn For 1st Round** is content with any part of a turn, such as 0.25. **Require 1 Turn For 1st Round** needs a whole one.
- **With FIFO**, the three settings with "Require" do nothing.
- **The app calculates the turns for its own queue.** The server calculates them again for the tech app.

## Ask a person first

| What does not fit | Where |
| --- | --- |
| The example for Sum Menu Items has $73 for one turn of $40, and says that $25 are left. The difference is $33 | Text of the manual |
| The example for Divide by Service Total says 4 turns, and the receipt in the picture says "= 5.00 turn" above a row with 4.00 | Picture of the manual |

## Probably bugs

Read in the code, in the [list of a developer](../settings.md#where-this-comes-from). Nobody has tried it, and no test relies on it.

| What we read | How sure |
| --- | --- |
| The app and the server can count different turns. A service that is marked to give no turn can still help to reach one in the app, and not on the server, which counts for the tech app | Only read |
