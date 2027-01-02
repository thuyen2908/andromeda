---
title: Galaxy Access
type: app
---

# Galaxy Access

The front desk and back office of nail and beauty salons, by XSofts.
Staff use it for the appointment book, the waiting list, the turns of technicians, tickets, payments, gift cards, payroll and reports.

## Platforms

It is one product with the same features everywhere.
Screens differ a little, for example to fit a phone.

| Platform | What we get | Status |
| --- | --- | --- |
| Web | An address, for Chrome, Edge, Safari and Firefox | We have the address on staging, see [test environment](#test-environment) |
| Android 8 or newer, tablet and phone | An `.apk` file | We have staging builds, get one with `mise run app:download` |
| Windows | An `.exe` file | Later. The developers are building it again with other technology |
| iOS and iPadOS | Nothing yet | Later, the developers promised it |

[App files](../../docs/app-files.md) explains how to add an `.apk` or `.exe`.

## Test environment

We test only **staging**, never production.
The addresses and logins are [encrypted](../../docs/decisions/encrypted-secrets.md) in `fnox.toml`, because anyone can read this repo.

| Test store | Place | Time zone | Who can sign in |
| --- | --- | --- | --- |
| PINK TESTING NATIVE | Mesa, Arizona | Set in the portal, and it can change. See below | The merchant |

- **The time zone must match, and our tests look it up.** The server refuses a sign-in from another one: "Invalid time zone. Please adjust current POS timezone from America/Phoenix to America/New_York". Before each run, `shared/store.setup.ts` reads the right one in the portal, under [Store Management](#settings-of-a-store). On 2026-12-29 somebody changed it there, and every web and Android test failed until our tests looked it up.
- **There is one store, made by hand.** Tests that change its data can disturb each other when they run at the same time. Later each worker should get a store of its own.

> [!WARNING]
> Tests create tickets, payments and appointments, and the app can send SMS and email.
> Run them only against the test stores listed here, and never against the store of a real salon.

## Galaxy Portal

The internal website of XSofts, where QA and tech support set up stores for customers.
We use the one of staging, with an account that belongs to PINK TESTING NATIVE and opens this store by itself.
The owner gave it to us on 2027-01-01.
Before, we had the general admin, which opens another store first.

Every portal account can switch to other stores with **Select Merchant** in the menu, ours too.
The only difference is the store that opens first.
So look at the name of the store in the top right corner before you change anything.
Our code does the same, and stops in another store.
Tests change only our own test stores.

We do not test it, but tests may need it before and after:

- **Before:** stores, merchants, settings, employees and services. The Android and Windows apps also need an **activation code** to start. It is in the portal under Settings, Device Profiles, POS.
- **After:** clean up what the test created.

Employees, their roles and [their PINs](rules/employee-pin.md) are set up there too.
Tests [look such data up there](../../docs/decisions/test-data-in-the-portal.md), and this repo keeps no copy.
The portal and the app refuse every change of an employee who works longer than the store is open, also a change that has nothing to do with hours (seen on staging on 2027-01-02).

### Settings of a store

**Store Management** shows every store with its settings, such as the time zone, the address and the status.
Our portal account sees it.
The login of the merchant, which opens the app, has no such page, and shows no time zone anywhere else.
We looked on 2026-12-29.

1. Choose the menu button in the top right corner, then **Store Management**. Its path is `/manage/stores`.
2. Type the name of the store into **Search...**, above the table on the right. The column **Time Zone** shows the zone already.
3. Choose the name in the column **DBA Name**, such as PINK TESTING NATIVE. The page **Edit Store** opens.
4. The time zone is under **Store Info**. The top of the page says who changed the store last, and when. Ask that person when a setting is a surprise.

> [!WARNING]
> The list also holds the stores of other people. Open only our test store, and do not choose **Edit** or **Save** without a yes of the owner.

The page writes "Eastern Standard Time (EST)" where the app and the list behind the page say `America/New_York`.
Our code reads that list, so it needs no translation.

### Activation codes and POS profiles

An activation code belongs to one POS profile and one device, and is a secret, like a PIN.
To get one, open the profile in the portal and look at **Device ID**:

- **It is empty:** copy the activation code, and do not save. **Clear** is switched off then.
- **It has a value:** choose **Clear**, copy the new code, and choose **Save**. The device that used the profile before is then signed out.

Our Android tests do this by themselves.
GitHub, Devin and our own computers share POS-1 to POS-19, and a [shared list](../../docs/decisions/tests-at-the-same-time.md) says who has which one:

- **A run borrows a free one from the list**, and gives it back at the end, also when a test failed or when somebody stops it on GitHub.
- **When none is free**, the run waits up to 15 minutes, and says so in its log. `mise run pool:show` says until when they are lent.
- **When a run was stopped on a computer**, its profile stays taken. The next run on the same computer gives it back. Others get it after 50 minutes.
- **An Android run may take 40 minutes**, then it stops by itself, so nobody takes the profile of a run that is still working. Split a longer one with `--grep`. A full run on GitHub has [parts](../../docs/decisions/where-tests-run.md#a-full-run-has-parts).
- **You may take one by hand.** The Device ID in the portal has the last word: when it is there for less than 45 minutes, a run takes another profile.

The portal makes the name of a profile from its station number, and a store has only the numbers 1 to 20.
Number 20 is the default profile, which we do not use.
To see when a profile was last taken, open it in the portal and look at **activatedDate**.
Do not use `updatedAt` from the list of profiles: it also changes when the app is activated with another profile.
The login of the merchant opens the portal too, but may not see the POS profiles.
An account for one store with another role may be able to, and nobody has tried that yet.

## How the app behaves

We saw this while testing. It helps to write a test, but it is not a [rule](../../docs/writing-pages.md#business-rules) that a test may check.

| Where | What it does |
| --- | --- |
| Web | A message, such as an error, disappears by itself after about 6 seconds |
| Web | A message can come from another station. We saw "Customer deleted successfully." on an open ticket, because somebody else deleted one (2027-01-02). So never check a message alone |
| Web | A customer with a ticket cannot be deleted, also when the ticket is void: "This customer has ticket(s). Please delete ticket(s) before deleting this customer." (2027-01-02) |
| Web | The home page shows its menu about 2 seconds before its data. It is ready when the technicians are there, and `waitForHome()` waits for them |
| Android | It opens on its side, like a tablet, and first asks for the activation code. That field takes only digits. After the activation it needs no sign-in |
| Android | A code works for one device, and a device can have only one code. Both show a message: "This Activation Code already used for another device", and "This device ... has already been registered for another activation code". The device that was there first stays signed in |
| Android | A device whose profile was cleared in the portal goes on until the app starts again. Then it asks for a code |
| Android | When a code is wrong or old, its message shows that code. So take no picture before the app is activated |
| Android | On the home page, the technicians come last too. The code that opens the app waits for them |
| Android | Buttons can be found by their text. Text fields have no name for tests yet, and the owner asks the developers for one |

## Words

| Word | Meaning |
| --- | --- |
| Merchant | The salon as a customer of XSofts. Its login opens the app for the store, and says nothing about who uses it |
| Employee | Someone who works in the store, with a role such as Employee, Manager or Owner |
| PIN | The number that tells the app which employee is there. The app and the portal call it "password", see [the PIN of an employee](rules/employee-pin.md) |
| Technician | The employee who does the nails or the beauty service |
| Turn | The place of a technician in the queue, so that customers are shared fairly |
| Ticket | The bill of a customer: services, products, tips and payments. Work on our own board is also called a ticket, so say "salon ticket" when it could be either |
| Waiting list | Customers who walked in without an appointment |
| Station | One device at the front desk. Several stations show the same data |
| Close Out | The report that ends the day |
| Pink, Blue | Two versions of the look of the app. We test Pink, and some settings work only in Blue |
| Galaxy Me | The app for technicians and owners on their own phone |
| Fast Sale | The button in the app. Its permission in the portal is called Quick Sale |

## Features

These are the names to use for `feature` in a test, and for the pages in `features/`.
The prefix and the number are for the [number of a test case](../../docs/writing-tests.md#the-number-of-a-case).

| Feature | Prefix | Next free number | What it holds |
| --- | --- | --- | --- |
| `appointments` | `APT` | 96 | The appointment book |
| `booking-online` | `ONLINE` | 44 | Customers book on the website of the salon |
| `check-in` | `CHECKIN` | 23 | Check-in and the waiting list |
| `kiosk` | `KIOSK` | 7 | Customers check in by themselves |
| `tickets` | `TKT` | 72 | Create, pay, combine and void a ticket |
| `card-fees` | `FEE` | 17 | Cash discount and surcharge |
| `gift-cards` | `GC` | 15 | Sell, use and check a gift card |
| `loyalty` | `LOY` | 15 | Points and rewards |
| `membership` | `MEM` | 9 | Memberships |
| `referral` | `REF` | 15 | Referrals |
| `closed-tickets` | `CLOSED` | 19 | Find, reopen and void a closed ticket |
| `ticket-adjustment` | `ADJ` | 12 | Change a closed ticket |
| `ticket-drafts` | `DRAFT` | 17 | Drafts of a ticket, and their settings |
| `queue` | `QUEUE` | 24 | The queue and the turns |
| `multi-station` | `SYNC` | 21 | Two stations at the same time |
| `close-out` | `CLOSEOUT` | 4 | The end of the day |
| `payments` | `PAY` | 4 | The list of payments |
| `payroll` | `PAYROLL` | 19 | Payroll and quick payroll |
| `timesheet` | `TIME` | 5 | Clock in and out |
| `employees` | `EMP` | 4 | Employees |
| `back-office` | `ADMIN` | 26 | The other pages of Back Office |
| `logs` | `LOG` | 9 | The pages under Logging |

| Page | What it holds |
| --- | --- |
| [Appointments](features/appointments.md) | The book, what is around it, its messages, rules and probable bugs |
| [Booking online](features/booking-online.md) | The steps of a customer, and what they see when it fails |
| [Check-in and the waiting list](features/check-in.md) | Two ways onto the list, and the way of a customer to the payment |
| [Tickets and payment](features/tickets.md) | Create, change and pay a ticket |
| [Closed tickets](features/closed-tickets.md) | The list, its filters and sums |
| [Gift cards](features/gift-cards.md) | Sell, find and change one |
| [Loyalty points](features/loyalty.md) | Look at them, and pay with them |
| [Membership](features/membership.md) | What a member gets, how to set it up, and what our test store still needs |
| [The queue and its turns](features/queue.md) | Who is next, and how a ticket becomes turns |
| [Payroll](features/payroll.md) | How the pay is made, and what changes it |
| [Logs](features/logs.md) | The pages under Logging, and how to open them |
| [Back office](features/back-office.md) | The pages that set up the store, what our test store can do there, and the theme |
| [The PIN of an employee](rules/employee-pin.md) | Who may do what, where it is set up, and how a test uses it |
| [Permissions of a role](permissions.md) | Which permission guards which action |
| [Settings of a store](settings.md) | What each switch in the portal does, and its name inside |

The other features have no page yet.
Write one with the first test of a feature.

### The manual of tech support

Most of these pages come from it.
We read it on 2026-12-30, with all its 561 pictures.
It is not public, so ask the owner for it.
It has no text yet for Functions, Back Office, Manager, Reports and Logging in the app, and for Customers, Transactions, Reports, Scheduler, Promotions, eGift Cards and Store Management in the portal.

### The list of a developer

On 2026-12-30, a developer of XSofts wrote down what 1397 settings do, by reading the code.
It is not public either, and [the settings](settings.md#where-this-comes-from) say how we use it.
It covers the production version of the web app, the server, the portal, the signature pad and the check-in.
The code of the new booking website and of the screens for waiting customers was not there.

## Map

```mermaid
flowchart LR
  subgraph Portal["Portal: how the store is set up"]
    S["Settings"]
    P["Permissions of a role"]
    E["Employees, services, prices"]
  end
  subgraph App["App: a day in the salon"]
    B["Booking online"] --> A["Appointment book"]
    A --> C["Check-in, waiting list"]
    C --> T["Ticket"]
    Q["Queue and turns"] --> T
    T --> Y["Payment: cash, card, gift card, points"]
    Y --> K["Closed ticket"]
    K --> Z["Close Out"]
    K --> R["Payroll"]
    T --> Q
  end
  S --> App
  P --> App
  E --> App
```

### The home page of the app

| Where | What is there |
| --- | --- |
| Menu at the top left | Back Office, Manager, Reports, Logging, Select Merchant, Synchronize, Logout |
| FUNCTIONS | Clock In, Clock In Others, Close Out, Clock Out, Ticket Payments, Customers, Refund, Cash Drawer, Cash In/Out, Connect Printer |
| Top bar | BALANCE, WAIT, APPT BOOK, FAST SALE |
| Left | The queue of the technicians |
| Tabs | SERVICE, WAITING LIST, CLOSED TICKET, TURN DETAILS |

**Manager** has Payroll, Quick Payroll, Timesheet, Online Gift Card Inventory, Paid Online Gift Card, Ticket Adjustment, Register Galaxy Me, Surveys and Subscription Usages.
