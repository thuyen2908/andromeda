---
title: Appointments
type: feature
---

# Appointments

The appointment book of the salon.
Open it with **APPT BOOK** on the home page.
The cases are in [specs/appointments.feature](../specs/appointments.feature).

## The book

- Each technician has a column, and each row is 15 minutes. The first column, **Any Technician**, is for customers who do not mind who serves them.
- A double click on a free slot starts a new appointment. In the Android app, one tap on a slot is enough to see the message for a past day.
- The arrows next to the date go to the day before or after.
- The round button with a magnifying glass, at the bottom left, opens **Zoom In / Zoom Out**. It has a slider for the height of the rows, which starts at 50.

## Around the book

From the manual of tech support, read on 2026-12-30.
We did not try most of it.

| Where | What is there |
| --- | --- |
| Top bar | New online bookings with their number, PRINT, STATUS, CHECK IN, BLOCK, SEARCH. PRINT, STATUS and CHECK IN are off until an appointment is chosen |
| Views | TODAY, DAY, WEEK, MONTH |
| Panel on the side | MAIN, UN-ASSIGN (nobody has it yet), FILTER (only some technicians), CANCEL (cancelled ones, with REBOOK) |
| Buttons for an appointment | Edit, Copy, Move, Delete, Refund. Refund works only with a deposit |

- **Status:** Phone, Email and SMS confirm it. New, Check In, Completed, Cancel and No Show say how it goes. Each one has its own color.
- **Type:** Misc, New Customer, Chosen Tech, Any Tech, Walk In, Online.
- **Block:** a technician cannot be booked for some hours or days.
- **Search:** at least two characters of a phone number, technician or service, on the chosen day.

### Messages

| Message | When |
| --- | --- |
| "Cannot make appointment prior to today" | A slot on a past day, with **Add / Edit Past Appts** off |
| "The time slot you selected is not available." "Do you want to book anyway?" | The time is taken, and **Check Conflict on Move** is on. CONFIRM books it anyway |
| "This technician is not working at the selected time" | Outside the hours of the technician, with **Allow Appt After Tech Hours** off |
| "Cannot check in to this appointment because the appointment status is not New." | A ticket from an appointment that is checked in already, with **Allow Create Ticket When Status Check In** off |
| "... has not clocked in yet. Please clock in and try again." | CHECK IN, but the technician has not clocked in, with **Allow Change Technician When Not Clock In** off. With it on, the app offers another technician |

About 80 [settings](../settings.md#appointments--pos-appointment-book) change how the book looks and what it allows.
Some of our cases depend on one, see [there](../settings.md#which-of-our-cases-need-which-setting).

## Rules

| Rule | Where we know it from |
| --- | --- |
| With **Add / Edit Past Appts** off, nobody can make an appointment on a day in the past. The app says "Cannot make appointment prior to today" | person: from the test cases of the owner, 2026-12-26 |
| With **Go Back to Current Date** on, reopening the book from the home page shows today in the store's time zone, even if the book was on another day when you left it. | person: Thylia, from the owner's test cases, 2026-12-27 ([AND-21](https://linear.app/thylia/issue/AND-21)) |

## Good to know for a test, on the web

- Click the logo at the top left of the book to go back to the home page. The logo has the test ID `LogoSVGIcon`.
- Each slot has a name with its day and time, such as "Tuesday, December 29, 2026 at 10:00:00 AM", but without its technician. The step "I try to book" finds both, so use it.
- A slot has a small label with its time, "Slot time: 10:00 AM". It appears when the mouse is over the slot.

## Good to know for a test, on Android

- A slot is no element of its own. The step "I try to book" taps where the column of the technician and the row of the time meet.
- The arrows next to the date have no name, so the step finds them by their place.
- On a day in the past, the book starts at 9 in the morning. On today, it starts near the time of now.

## Probably bugs

We saw these, and the owner knows them. Until the developers answer, no test relies on them.

| What we saw | How sure |
| --- | --- |
| A click on **APPT BOOK** in the first 2 seconds after the sign-in shows "Default appointment list technician not found", and the book does not open | Seen on GitHub, and repeated on a Mac on 2026-12-26 |
| The label of the slot at 10:00 AM said 05:00 PM. That is 7 hours off, the difference between Arizona and world time | Seen once, at 7:04 PM in the store on 2026-12-25. After midnight it was right |
| On Android staging, Search Appointment accepts 11/30/2026–01/01/2027, a 32-day range | Seen once in an Android APT-1 run on 2027-01-02; the failing assertion recorded both dates |
