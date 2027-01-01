---
title: Booking online without the captcha
type: decision
date: 2027-01-01
---

# Booking online without the captcha

The last step of [booking online](../../apps/galaxy-access/features/booking-online.md#the-captcha) has a captcha, which is there to stop programs such as our tests.
**So our test store asks for a code by text message instead**, with the setting **Online Appt OTP Verify** of the portal.
**It does not work yet**, because staging fails to make the code.
The owner told the developers on 2027-01-01, and we wait for their fix.

## Why this way

| Way | Why, or why not |
| --- | --- |
| A code by text message | The app offers it to every salon, so the test does what a real customer does. With it on, the page shows no captcha and never asks Google |
| A fake captcha, or a service that solves it | No. It goes around a protection of the website, and the test would no longer prove that a real booking works |
| The developers switch the captcha off for our store | Not possible, the owner said on 2027-01-01 |

## How a case does it

Only the first two steps are tried.

1. The setting is on, in the portal under **Settings > Email & SMS**.
2. The case fills in the last step with [`TEST_PHONE_NUMBER`](../writing-tests.md#tests-that-send-messages), and presses **Submit**. Today the server answers with [an error](../../apps/galaxy-access/features/booking-online.md#probably-bugs).
3. It reads the code [in the portal](../../apps/galaxy-access/features/booking-online.md#messages-to-the-customer), under **Scheduler > Run Logs**. The code is good for one minute.
4. It types the code, and sees "Booking Successful!".
5. It deletes the appointment that it made.

## After the fix

1. Switch the setting on, and go through all five steps once by hand or with a script.
2. Ask the owner whether the setting stays on. Everyone who books online in this store then needs a code too.
3. Write here what worked. Then ONLINE-32 to ONLINE-36 can be automated.

Until then, the setting stays off and no case sends a booking.
