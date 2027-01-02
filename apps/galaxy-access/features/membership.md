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

- **A service that is not in the list of the program costs the full price.** The code of the app, read on 2027-01-02, makes its discounts only from the two lists, and our cases expect the same. A [trial on a ticket](#what-we-tried) shows it too. The portal says the opposite, see [probably bugs](#probably-bugs).
- **A year has more uses.** The uses of a month count times the **Annual Uses Multiplier**, such as 12. In the code of the app, that counts for gift cards too. The fee does not change with it.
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
- **The Membership Log** is under [Logging](logs.md). It lists new cards ("ActivateNew"), renewals and used benefits.

## Our test store

Membership is on in PINK TESTING NATIVE since 2027-01-02.
The amounts in the cases MEM-1 to MEM-8 fit only when the programs look like this, so do not change them:

| Program | Fee | Discount on services, uses in a month | Free services, uses in a month | More |
| --- | --- | --- | --- | --- |
| Bronze | $10 a month | 10%: Cut cuticle 2, Manicure 1 | | |
| Silver | $20 a month, $200 a year | | Cut cuticle 1, Pedicure 1 | |
| Gold | $30 a month | | Acrylic removal 1, Fill gel 2, Gel polish 1 | On the birthday, one free service: Acrylic removal or Gel removal |
| Platinum | $50 a month | $5: Full set 2, Gel X 1 | Gel removal 1, French full set 2 | 10% on 2 gift cards a month |
| Gold Birthday Discount | $35 a month | | | 20% within 3 days of the birthday |

Only Silver can be sold for a year.
The menu has one item for each program, in the category Membership.
The customers Membership, Membership 2 and Membership 3 of the cases are there, without a card.

With **Apply Mode** on **Automatically**, one card is used at once.
With several cards, the app asks which one.

> [!WARNING]
> Save one program after the other, in one browser.
> Each save in the portal sends the whole list, so a second open window takes back what the first one saved.

### Who may sell one

A person needs a tick for each item, for the five memberships and also for Shampoo: **Employees > Employee Settings > Employee List**, the person, tab **Service/Product**.
Without it, a tap on the item opens **Pick Other Technician** with "No Technician Available".
Since 2027-01-02, all 23 people that [our tests borrow](../shared/people.ts) have these ticks.

> [!WARNING]
> When you save a person in the portal, more changes than the tick.
> We saw this on staging on 2027-01-02:
>
> - **The person loses all combos.** The tab does not show them, and the save removes them. Put the person back on the page of each combo: **Transactions > Menu Setup > Menu Items**, tab **Employees**.
> - **The person gets a commission line for every department of the store.** So delete departments that a test left behind first. With another number of lines, the person no longer fits `kinds` in `people.ts`, and our tests stop borrowing them.
> - **Two saves at the same time can lose one of them.** Save one person after the other, and look at the list again at the end.

### What we tried

On 2027-01-02, on the web, with a Bronze card. Nobody was allowed to sell one on that day, so we allowed it only in our browser.

| What we did | What happened |
| --- | --- |
| Choose Bronze Membership with a customer on the ticket | "Activate Bronze Monthly" with $10.00, the day when it ends, and the number of the card. Then "Benefits you will receive", and **ACTIVATE** |
| Cut cuticle three times, Manicure and Pedicure, then the customer | $9.00, $9.00, $10.00, $5.40 and $8.00, together $41.40. The third Cut cuticle is over the limit, and Pedicure is not in the list |
| Void the open ticket, then the one that sold the card | The card is **Inactive** and has all uses again. Its activities are "PosVoid" and "ActivateNew (Voided)" |

## Probably bugs

We saw this, and no test relies on it.

| What we saw | How sure |
| --- | --- |
| In the portal, the form of a program says "Services not listed are discounted every time", below **Discount Limits**. The app gives them no discount | We read the text in the portal, and [tried it](#what-we-tried) with Bronze on a ticket |
