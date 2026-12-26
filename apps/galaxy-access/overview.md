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
| PINK TESTING NATIVE | Mesa, Arizona | Mountain Standard Time, `America/Phoenix` | The merchant |

- **The time zone must match.** The app compares the time zone of the browser or device with the one of the store, and refuses the sign-in when they differ. We heard this from the owner and did not try it yet.
- **Arizona has no summer time.** The portal says only "Mountain Standard Time (MST)", so check in summer that `America/Phoenix` is still right. `America/Denver` is one hour ahead then.
- **There is one store, made by hand.** Tests that change its data can disturb each other when they run at the same time. Later each worker should get a store of its own.

> [!WARNING]
> Tests create tickets, payments and appointments, and the app can send SMS and email.
> Run them only against the test stores listed here, and never against the store of a real salon.

## Galaxy Portal

The internal website of XSofts, where QA and tech support set up stores for customers.
We use the one of staging, with an admin login, so it can change every store there. Tests change only our own test stores.
We do not test it, but tests may need it before and after:

- **Before:** stores, merchants, settings, employees and services. The Android and Windows apps also need an **activation code** to start. It is in the portal under Settings, Device Profiles, POS.
- **After:** clean up what the test created.

An activation code belongs to one POS profile and one device.
To get one, open the profile in the portal and look at **Device ID**:

- **It is empty:** copy the activation code, and do not save.
- **It has a value:** choose **Clear**, copy the new activation code, and save. Do not use the code that was there before.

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
