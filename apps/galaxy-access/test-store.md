---
title: Set up a test store
type: app
---

# Set up a test store

What a store needs in the [portal](overview.md#galaxy-portal) before our tests can use it.
Read this page when you set up a new test store, or when a test suddenly misses something.
PINK TESTING NATIVE has all of it, except what [is still missing](#still-missing-in-our-store).

The values are here because our cases expect exactly these amounts.
Other settings are not here: a test [brings its switches itself](../../docs/writing-tests.md#switches-of-the-store).

## When something goes wrong

| What you see | What is missing |
| --- | --- |
| A tap on a membership or a product opens **Pick Other Technician** with "No Technician Available" | Nobody [may sell it](#who-may-do-and-sell-what) |
| The category Membership is empty, or a customer gets no benefit | [Membership](#membership) |
| No **REFERRAL** button at the payment, and no "Referred By (Phone)" for a new customer | [Referral](#referral) |
| **Pick Technician** of the waiting list is empty | [The categories](#menu) have no employees |
| Ombre gets no discount by itself | [The discount "$3 Off"](#menu) |
| **Save** on the page of an employee stays gray, and the hours have a red border | [The opening hours](#opening-hours-and-employees) are too short |
| The sign-in says "Invalid time zone" | [The time zone](overview.md#test-environment) |
| A run stops before the first test, and names people or POS profiles | [Employees](#opening-hours-and-employees), or [POS profiles](overview.md#activation-codes-and-pos-profiles) |

## In this order

Each part needs the ones before it.

### Opening hours and employees

1. **Settings > Company Profile, Business Hours:** choose opening hours that cover the working hours of all employees. Otherwise the portal and the app refuse every change of an employee, also one that has nothing to do with hours.
2. **Create the people that our tests borrow.** How many, and with which settings, is in `kinds` in [people.ts](shared/people.ts). Before each run, our code checks that they are there.
3. Somebody with each role that a test names, such as "Owner", with [a PIN](rules/employee-pin.md).

### Menu

1. **The services and products with their prices**, such as Manicure for $6.00. The cases in [specs](specs) name them.
2. **Transactions > Menu Setup > Menu Categories:** in each category with services, the tab **Employees Show on Check-In** has all employees. Without them, the waiting list offers nobody.
3. **Transactions > Menu Setup > Discounts:** "$3 Off" applies by itself, and only to Ombre.

### Who may do and sell what

**Employees > Employee Settings > Employee List**, then a person, tab **Service/Product:** tick what this person may do and sell.
A service also has this list on its own page, in the tab **Employees**.
Products and memberships do not, so you have to open each person.

The app asks for two things before it sells a product or a membership: the tick here, and that the person may sell products at all.

### Membership

[Membership](features/membership.md) explains what the fields mean.

1. **Customers > Membership > Settings**, tab **Settings:** Enable Membership on, Apply Mode **Automatically**, Commission Based On **Discounted Price**.
2. Tab **Packages:** these five programs. Each one is **Active**, and its Annual Uses Multiplier is 12.

   | Program | Badge | Fee | Discount on services, uses in a month | Free services, uses in a month | More |
   | --- | --- | --- | --- | --- | --- |
   | Bronze | Bronze | $10 a month | 10%: Cut cuticle 2, Manicure 1 | | |
   | Silver | Silver | $20 a month, $200 a year | | Cut cuticle 1, Pedicure 1 | |
   | Gold | Gold | $30 a month | | Acrylic removal 1, Fill gel 2, Gel polish 1 | Birthday Reward: Free Service, On Birthday, Acrylic removal and Gel removal |
   | Platinum | Platinum | $50 a month | $5, so Percent is off: Full set 2, Gel X 1 | Gel removal 1, French full set 2 | Gift card: 10%, 2 a month |
   | Gold Birthday Discount | Gold | $35 a month | | | Birthday Reward: Discount, Within Days, 3 days, 20% |

   Turn **Sell Annually** off where no fee for a year is in the table. Otherwise a year costs $0.00.

3. **Transactions > Menu Setup > Menu Items:** an item for each program, in the category Membership, with the program under **Membership Program**. They are called Bronze Membership, Silver Membership, Gold Membership, Platinum Membership and Gold Birthday Discount.
4. Everybody who sells one needs [the tick](#who-may-do-and-sell-what).

> [!WARNING]
> Save one program after the other, in one browser.
> The portal sends the whole list with every save, so the second of two open windows takes back what the first one saved.
> It happened to us on 2027-01-02.

### Referral

**Customers > Referral:** a customer who brings a friend gets money off, and the friend too.

| Field | Value |
| --- | --- |
| Enable Referral Reward | on |
| New Customer Reward | Amount, $5.00 |
| Referrer Reward | Amount, $10.00 |
| Max Rewards Per Ticket | 1 |
| Calculate Commission On | Discounted Price (TECHNICIAN) |
| Max Referrals Per Customer, Minimum Spend On Ticket, Minimum Visit Count | 0 |

"Enable Referral Program" under Settings > Advanced is something else, and the app does not read it for this.

## Still missing in our store

Seen in PINK TESTING NATIVE on 2027-01-02:

- **Nobody may sell the five memberships or Shampoo**, the only product. Every case that sells one of them stops there.
- **The store is open from 9 AM to 8 PM, and all its people work longer**, from 7 AM to 10 PM or the whole day. So nobody can give them the tick, or change anything else about them.

## Check it

1. Sign in to the web app again. It loads the settings of the store when you sign in.
2. Open a ticket, and choose the category Membership. It shows five programs.
3. Choose a customer, and then Bronze Membership. The window says "Activate Bronze Monthly" and $10.00.
4. Close the window, and choose **Cancel** on the ticket.
