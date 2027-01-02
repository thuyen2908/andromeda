---
title: Booking online
type: feature
---

# Booking online

Customers book on the website of the salon, without the app.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## Two versions

| Version | Where | Do we test it? |
| --- | --- | --- |
| 1 | On production. For our store on staging: `STAGING_BOOKING_URL` in `fnox.toml`, then `/` and the short name of the store | Yes |
| 2 | Not released yet. It has its own tab in the portal, **Online Appointment V2** | No, the owner decided that on 2027-01-01. It waits until it is released |

The short name is **Vanity Url** in the portal, under **Settings > Appointments > Online Appointment**.
So a test can look it up there, and another store needs no new address.

The first screen of version 2 asks for the phone and the name, and offers **Select Technician** and **Any Available**.
Version 1 begins with the service.
The open cases ONLINE-1 to ONLINE-31 describe version 2, and ONLINE-32 to ONLINE-36 version 1.

## The steps

This is the usual order.
**Online Booking Step Order** in the portal can change it.

1. **Service:** service, technician and notes. **Add Service** adds one more, and the checkbox **Group Appointment** is for several people. A store can hide both, see the [settings](../settings.md#appointments--online-appointment).
2. **Time:** a day, then a slot under Morning, Afternoon or Evening.
3. **Information:** phone and first name are required, and the switch **I'm not a robot** is above **Submit**.
4. "Booking Successful!", with a link to book another one.

The booking appears in the appointment book of the salon.
With **Hide Unconfirmed Online Appointments** on, it appears only after somebody confirms it.
There, the calendar with a number in the top bar opens the list of new bookings, with **Approve All**, **Reject All**, and the same for each row.

We went through the first three steps on staging on 2027-01-01, and sent nothing.
The manual says that the email is required too, but the page marks only the phone and the first name.

### The captcha

The last step loads reCAPTCHA of Google, version 3.
It gives each visitor a score, and a program can get a low one.
We do not know yet whether a test gets through.
Do not replace it with a fake one, because it protects the website and the developers decide about it.

**The clean way around it is a setting of the store**, but it does not work on staging yet.
[Why we chose it](../../../docs/decisions/booking-without-captcha.md).
With **Online Appt OTP Verify** on, in the portal under **Settings > Email & SMS**, the customer proves the phone number with a code by text message.
Then the last step has no robot switch, and the page never asks Google.
We tried it in our store on 2027-01-01, four times:

| Step | Result |
| --- | --- |
| Open the last step | No captcha, 4 of 4 times |
| Press **Submit** | The server refuses to make a code, 3 of 3 times, see [probably bugs](#probably-bugs). So no text message and no booking |

The setting is off again.
Leave it off until the developers have fixed the bug, because with it on our store probably takes no online booking at all.
Until then, automate no case that sends a booking.

## What the customer sees when it fails

| Message | Why |
| --- | --- |
| "Booking fail!" "Please call the store to make appointment." | The customer missed too many appointments, see **Block No Show** |
| "Booking fail!" "You have already booked this service for the selected date." | **Block Booking Same Service On Same Day** is on |

## Messages to the customer

Staging sends real text messages, such as the code for the booking history: `Your Booking Online OTP is <OTP>. It expires in 1 minute(s).`
A test needs no phone in its hand, because the portal shows each message under **Scheduler > Run Logs**, and the login of the merchant can open that page.
The old web tests of the owner did it like this, and we have not tried it here yet:

1. Remember the time, and ask for the code on the website.
2. Open Run Logs in a second browser. Wait for a new row with **Run Log Type** `OTPBookingOnline` whose notes hold the phone number, for up to 60 seconds, and load the page again in between.
3. Its status must not be "failed", so the number has to be a real one: [`TEST_PHONE_NUMBER`](../../../docs/writing-tests.md#tests-that-send-messages), and no other.
4. Take the code from the message. Two cases with the same phone in the same minute must not take the same one.

## Probably bugs

We saw this, and no test relies on it.
The owner told the developers on 2027-01-01.

| What we saw | How sure |
| --- | --- |
| With **Online Appt OTP Verify** on, **Submit** makes no code. The website shows the customer the raw error of the server: `FailedPrecondition`, "The query requires an index". The database misses an index for the list of codes | 3 of 3 times on 2027-01-01, in our store. Other stores not tried |

These come from the code, in the [list of a developer](../settings.md#where-this-comes-from). Nobody has tried them.

| What we read | How sure |
| --- | --- |
| A customer can get both the text message and the email, when one of them is on for appointments of the app and the other for online ones | Only read |
| Refusing an online booking from the list sends nothing, when only the email for cancelled appointments is on | Only read |

## Settings that are easy to get wrong

From the same list:

- **Disable Next Available on** takes Any Technician off the website. The text of the manual says the opposite.
- **Check Employee Available** and **Allow Booking All Technicians At The Same Time** turn each other off in the portal. Turning the second one off does not bring the first one back. Without both, the website offers times that are taken.
- **Business hours and online hours are two lists.** A day that is off in the first one can still be booked online.
- **The server decides most of them**, so a [tag](../../../docs/writing-tests.md#switches-of-the-store) does nothing here.

The switches are under [Appointments, Online Appointment](../settings.md#appointments--online-appointment).
