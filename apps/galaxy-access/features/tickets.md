---
title: Tickets and payment
type: feature
---

# Tickets and payment

A salon ticket is the bill of a customer, from the first service to the receipt.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## Ways to create one

| From | How |
| --- | --- |
| The queue | Choose a technician who is clocked in |
| Fast Sale | **FAST SALE** in the top bar. The ticket goes to the employee who is the default for Quick Sale, and that one has to be clocked in. A store has only one |
| The waiting list | Double-click the row, then **Create Ticket** |
| An appointment | Choose the appointment, then **CHECK IN** |

## The ticket view

On the left are the customer, the services and the totals: TIP, TAX, DISCOUNT, TOTAL.
On the right are the categories with their services.
Choose a service of the ticket, and the buttons for it appear in the middle:

| Button | What it does |
| --- | --- |
| SHOW MENU | Shows all services again |
| TRANSFER | Moves the service to another open ticket |
| CHANGE PRICE | Changes the price of this service |
| VOID ITEM | Takes the service off the ticket |
| REQUEST | Adds a note or a wish |
| DISCOUNT ITEM | A discount for this service only |
| SPLIT ITEM | Two entries with half the price each, for two technicians |
| START, WAIT, DONE | The status of the service |

HOLD pauses the ticket, and COMBINE joins several into one.
VOID TICKET cancels everything, CANCEL leaves without saving, and PAY opens the payment.
VOID TICKET and PAY are off while the ticket is empty.
Tap TIP, TAX or DISCOUNT in the totals to change them for the whole ticket.

## The card on the home page

| On the card | Meaning |
| --- | --- |
| #109 | The number of the ticket |
| W, S, D | Waiting, in service, done and ready for payment |
| "Waiting for Service", "Ready for Payment", "Ready to Close" | The same in words. During a service, the card shows its name and price |
| 10:12 PM - Now, and minutes | When it began, and how long it takes |

## Payment

PAY sets all services to done.
After that, nobody can change a service or the customer on this screen.

| On the screen | Meaning |
| --- | --- |
| AMT DUE | What is still open |
| CD/TOT, or SC/TOT | The fee of cash discount or surcharge, and the total with it |
| TENDER | What the customer gives now |
| PAYMENT HISTORY | Each payment so far. A tap on one asks "Are you sure you want to remove this payment ?" |

The ways to pay are CASH, CREDIT, CHECK, GIFT and LOYALTY.
The profile of the device decides which of them appear.
COUPON works only with a customer on the ticket.
When a customer pays more than the total, the window **CHANGE DUE** says how much to give back.

- **Gift card:** type or scan the number, tap the magnifying glass to see the balance, then PAY. The tip on a gift card counts as a non-cash tip.
- **Loyalty:** when the customer has enough points, PAY first opens the window **REWARD**. OK goes on with points, CANCEL with the first way to pay.
- **When a ticket is voided, or the payment is removed,** the line of the gift card or the points disappears from their history too.

## Rules

| Rule | Where we know it from |
| --- | --- |
| Selling a gift card with a credit card adds no cash discount and no surcharge | documented: [the manual](../overview.md#the-manual-of-tech-support) |
| A refund above **Max Refund Allow** is refused, with that amount in the message, such as "Refunds are limited to a maximum of $200.00." | documented: [the manual](../overview.md#the-manual-of-tech-support) |
| A combined ticket can be taken apart again only while nothing is paid, with **UNCOMBINE** | documented: [the manual](../overview.md#the-manual-of-tech-support) |
| A ticket that another station has open can be locked: "Ticket Is Locked By Station #20." | documented: [the manual](../overview.md#the-manual-of-tech-support) |
| **Max Refund Allow** counts tip and tax too, and 0 refuses every refund | [developer's list](../settings.md#where-this-comes-from), not tried |
| **Cash discount adds money for cards.** Credit and debit cards pay more, and cash pays the normal price. **Surcharge** is only for credit cards | [developer's list](../settings.md#where-this-comes-from), not tried |
| A ticket keeps the fees for cards from the moment it was created. A change in the portal counts for the next one | [developer's list](../settings.md#where-this-comes-from), not tried |
| **Require Tender Amount For Cash Payments** is also for Cash App, Venmo, Zelle and Check | [developer's list](../settings.md#where-this-comes-from), not tried |

After the payment, the ticket is in the list of [closed tickets](closed-tickets.md).

Many details depend on [settings](../settings.md#advanced--ticket) and [permissions](../permissions.md).
