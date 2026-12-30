---
title: Booking online
type: feature
---

# Booking online

Customers book on the website of the salon, without the app.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## The steps

This is the usual order.
**Online Booking Step Order** in the portal can change it.

1. **Service:** service, technician and notes. **Add Service** adds one more, and the checkbox **Group Appointment** is for several people. A store can hide both, see the [settings](../settings.md#appointments--online-appointment).
2. **Time:** a day, then a slot under Morning, Afternoon or Evening.
3. **Information:** phone, first name and email are required.
4. "Booking Successful!", with a link to book another one.

The booking appears in the appointment book of the salon.
With **Hide Unconfirmed Online Appointments** on, it appears only after somebody confirms it.
There, the calendar with a number in the top bar opens the list of new bookings, with **Approve All**, **Reject All**, and the same for each row.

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

## Ask a person first

- **Disable Next Available:** the manual says that ON shows Any Technician. The name says the opposite.
- **Check Employee Available** and **Allow Booking All Technicians At The Same Time** exclude each other.

The switches are under [Appointments, Online Appointment](../settings.md#appointments--online-appointment).
