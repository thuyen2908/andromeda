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
| Web | An address, for Chrome, Edge, Safari and Firefox | The address of the test environment is not written down yet |
| Android, tablet and phone | An `.apk` file | No version added yet |
| Windows | An `.exe` file | No version added yet |
| iOS and iPadOS | Nothing yet | Later, the developers promised it |

[App files](../../docs/app-files.md) explains how to add an `.apk` or `.exe`.

## Test environment

Not written down yet: the address, the test stores, and the roles that can sign in.
Add them here before the first test.
Usernames, passwords and PINs do not belong here, see [secrets](../../docs/decisions/encrypted-secrets.md).

> [!WARNING]
> Tests create tickets, payments and appointments, and the app can send SMS and email.
> Run them only against the test stores listed here, and never against the store of a real salon.

## Galaxy Portal

The website for the admins of a salon, at `https://zportal.galaxyaccess.us`.
We do not test it, but tests may need it before and after:

- **Before:** settings, employees and services. The Android and Windows apps also need an **activation code** to start. It is in the portal under Settings, Device Profiles, POS.
- **After:** clean up what the test created.

An activation code belongs to one POS profile and one device.
So tests that run at the same time on two devices probably need a profile each. Nobody has tried it yet.
The code is a secret, like a PIN.

## Words

| Word | Meaning |
| --- | --- |
| Technician | The person who does the nails or the beauty service |
| Turn | The place of a technician in the queue, so that customers are shared fairly |
| Ticket | The bill of a customer: services, products, tips and payments. Work on our own board is also called a ticket, so say "salon ticket" when it could be either |
| Waiting list | Customers who walked in without an appointment |
| Station | One device at the front desk. Several stations show the same data |
| Close Out | The report that ends the day |

## Features

These are the names to use for `feature` in a test, and for the pages in `features/`:

`appointments`, `check-in`, `queue`, `tickets`, `payments`, `gift-cards`, `loyalty`, `membership`, `referral`, `timesheet`, `payroll`, `reports`, `back-office`, `multi-station`.

Not built yet: tests, feature pages and rules.
