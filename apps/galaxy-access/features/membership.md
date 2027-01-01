---
title: Membership
type: feature
---

# Membership

A customer pays a fee for each month or year, and gets cheaper or free services for it.
The text comes from the document of the product manager and its pictures, read on 2027-01-02.
It is not public, so ask the owner for it.
We tried only what the page says we tried.

## What a member gets

Each program has a name, a badge, a fee for a month, a fee for a year, and these benefits:

| Benefit | What a salon chooses |
| --- | --- |
| Discount on services | A percent or an amount, and for each service how often in a month |
| Free services | Which ones, and how often in a month |
| Discount on gift cards | A percent or an amount, and for how many cards in a month |
| Birthday reward | A free service, a discount, or a discount on a gift card |

- **A year has more uses.** The uses of a month count times the **Annual Uses Multiplier**, such as 12. The fee does not change with it.
- **The birthday reward** counts on the day itself, in the month, or some days around it. With 3 days, it begins 3 days before the birthday and ends 3 days after. It needs the birthday in the profile of the customer.

## Set it up

In the [portal](../overview.md#galaxy-portal), in this order:

1. **Customers > Membership > Settings**, tab **Settings:** switch **Enable Membership** on, then choose:

   | Field | Choices |
   | --- | --- |
   | Apply Mode | **Automatically**, when the customer comes onto the ticket, or **Prompt At Checkout**, after PAY |
   | Commission Based On | Who pays for the discount: the technician (**Discounted Price**), the salon (**Original Price**), or both (**Percent**) |

2. The tab **Packages** holds the programs. Bronze, Silver, Gold and Platinum are there from the start, and **Add Program** makes more.
3. **Transactions > Menu Setup > Menu Items:** each program needs an item that somebody can sell. Department Product, Menu Type **Membership**, and the program under **Membership Program**. Such an item has no tax, no discount, no commission and no points.

The app has a page **Membership Setup** for the programs too.
Whether a receipt is printed is a choice of each POS profile, **Print Membership Receipt** under Miscellaneous.

## In the app

- **Sell one:** put the customer on the ticket first, then choose the item. The window asks for Monthly or Yearly and for the number of the card. The ticket is paid like every other one.
- **Use one:** put the customer on a ticket, from the queue, the waiting list or an appointment. A benefit stands in green below the service, such as "(M) Platinum 30% (Discounted Price)".
- **Look at one:** the customer, tab **Membership**. It has the status, the price, both dates, what is left of each benefit, and what happened.
- **All cards:** the page **Membership Cards**, with Print, Deactivate and **Renew**.
- **Renew** adds the new uses to those that are left, and moves the end. A month with 1 use, renewed with a year of 12, has 13 uses. A card that ends on 11/26/2026 then ends on 11/26/2027.
- **The Membership Log** is under [Logging](logs.md). It lists new cards, renewals and used benefits.

## Our test store

Seen in PINK TESTING NATIVE on 2027-01-02:

- Membership is off.
- The portal shows the four programs, but the app receives none.
- There is no card.
- The menu has five items for memberships, and none of them has a program.
- The customers Membership, Membership 2 and Membership 3 of the cases are there.

So no case can run yet.
The amounts in the cases MEM-1 to MEM-8 fit only when the programs look like this:

| Program | Fee | Discount on services, uses in a month | Free services, uses in a month | More |
| --- | --- | --- | --- | --- |
| Bronze | $10 a month | 10%: Cut cuticle 2, Manicure 1 | | |
| Silver | $20 a month, $200 a year | | Cut cuticle 1, Pedicure 1 | |
| Gold | $30 a month | | Acrylic removal 1, Fill gel 2, Gel polish 1 | On the birthday, one free service: Acrylic removal or Gel removal |
| Platinum | $50 a month | $5: Full set 2, Gel X 1 | Gel removal 1, French full set 2 | 10% on 2 gift cards a month |
| Gold Birthday Discount | $35 a month | | | 20% within 3 days of the birthday |

With **Apply Mode** on **Automatically**, one card is used at once.
With several cards, the app asks which one.

## Ask a person first

| What does not fit | Where |
| --- | --- |
| The portal says that services that are not in the list "are discounted every time". In MEM-2 and MEM-4, they cost the full price, such as Pedicure with Bronze | A picture of the document, and our cases |
| The uses of gift cards in a year are the uses of a month "by 12". The other benefits use the **Annual Uses Multiplier** | Text of the document |
| The log is said to write "Active New", and a picture shows "ActivateNew" | Text and picture of the document |
