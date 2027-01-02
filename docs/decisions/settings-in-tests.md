---
title: Tests that need a setting
type: decision
date: 2026-12-30
---

# Tests that need a setting

A store has more than 500 switches in the portal, see [the settings](../../apps/galaxy-access/settings.md).
All combinations of only 20 switches are already a million.
So we need a way to choose, and a way to set them.
How to use the tags is in [writing tests](../writing-tests.md#switches-of-the-store).
This page says why they work like this.

## How the switches work

Tried on 2026-12-30 with PINK TESTING NATIVE, without the code of the app:

- After the sign-in, the web app asks for `/company-profile/get-company-profile` once. The answer holds about 1000 switches, and the app itself decides with them what to show and what to allow.
- Each switch in the portal has the same name inside as in that answer, such as `appointments.isAllowAppointmentPriorToCurrentDate` for **Add / Edit Past Appts**.
- We changed two of them only in the answer, on its way to the browser. The book then kept yesterday when we opened it again, and a slot on a past day opened **Create Appointment** instead of "Cannot make appointment prior to today". Nothing changed in the portal.

So a web test can have its own settings, without touching the store, and at the same time as other tests.

On Android, tried on 2026-12-31 with APT-7, APT-11 and version 0.1.6 of the app:

- The app asks the same address, and its code has the same names. It keeps the answer in a database on the phone, in the table `company_profiles`, and reads the switches from there.
- Changing the value in that table is not enough, because the app gets the answer again when it starts, and writes over it. The case then ran as if nothing had changed.
- With a trigger in that database, which puts our value back after each write, it stayed. We switched **Go Back to Current Date** off, and the book kept tomorrow when we opened it again. We switched **Add / Edit Past Appts** on, and a slot on a past day opened **Create Appointment**.
- This needs an emulator that gives us admin rights with `adb root`. The one on GitHub does, with the image `google_apis`. A phone with the Play Store does not, and Android Studio suggests one of those first. The [browser phone](../setup/cloud.md) of Claude's cloud has another way.
- The Android app knows almost every switch that the web app uses. We compared the names on 2027-01-02, and 20 of 275 are missing there. [The settings](../../apps/galaxy-access/settings.md#who-uses-a-switch) call them "POS on the web".

**The server uses many switches too.** A developer looked into the code for us on 2026-12-30, and we compared the list with both apps on 2027-01-02.
Of our 469 switches, the app uses 275, and the server reads at least 69 of these as well.
Another 102 are used only by the server, and the rest by the check-in, the booking site and other programs, or by nobody.
So the short way above fits 275 switches, for what the app itself shows and allows. For at least 69 of them, the server can come to another result.

## Which ones to test

- **The normal store first.** Most cases run with the settings that most salons have. [Martin Fowler](https://martinfowler.com/articles/feature-toggles.html) says the same about feature toggles: test what is live, and not every combination, because most toggles do not touch each other.
- **Then one switch at a time**, on and off, with everything else normal. [NIST](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=913242) looked at real bugs in many kinds of software, and about 70% or more came from one value alone or from two together.
- **A journey aims for one switch too.** The owner made this advice and not a limit on 2027-01-01, because some journeys [need several at the same time](../journeys.md#switches).
- **Pairs only inside one calculation:** turns, tips, discounts and payroll. There the switches do touch each other, so a table of `Examples` has the pairs that matter.
- **Order by harm:** money first, then what stops a salon from working, then what customers see. How the book looks comes last, and a switch that only hides an icon may never need a test.
- **One case for each page of the portal** that changes a real switch and sees it in the app. It proves that the way from the portal to the app works, so the others may take the short way.

## How a case says it

The owner suggested tags on 2026-12-30, and they fit better than a step at the start:

```gherkin
@APT-12 @web @toggle-on:add-edit-past-appts
Scenario: Book on a past day when the store allows it

@APT-99 @web @toggle-on:add-edit-past-appts,allow-quick-create-appt @toggle-off:go-back-to-current-date
Scenario: Book quickly on a past day
```

- **`@toggle-on:` and `@toggle-off:`, each with one switch or several.** Put a comma between them and no space, because a space ends the tag. The owner chose the list on 2027-01-01.
- **All tags of a case stay on [one line](../writing-tests.md#tags)**, also with a long list, because our code reads only the line above the scenario.
- **The same switch on and off in one case** is a mistake, and the check in `mise run check` refuses it.
- **The name is the label of the portal** in small letters with `-`, such as `add-edit-past-appts`. Two labels are there twice, `check-perform-unassign-tech` and `show-service-price`, and get the tab of the portal in front, such as `online-appointment-check-perform-unassign-tech`. The weekdays are there twice on one page, and get the group in front: `business-hours-monday` and `online-hours-monday`. The check in `mise run check` also refuses a tag that fits two switches.
- **A check in `mise run check`** compares each tag with [default-switches.json](../../apps/galaxy-access/default-switches.json), so a misspelled one fails at once and never runs with the wrong store.
- **The tags are known before the app opens.** A step comes too late, because the `Background` has opened the app already.
- **On the web**, a fixture changes these values in the answer with [`page.route()`](https://playwright.dev/docs/mock#modify-api-responses). The rest of the answer stays real. When the app never asks for its switches, the case fails, because it would have run with the wrong store.
- **On Android**, a fixture stops the app, puts a trigger into its database as described above, and starts the app again. After the case it stops the app, takes the trigger away and puts the old value back, also when the case failed. Otherwise the next case on the same phone would run with it. It also looks whether the app still had our values. A run that was killed cannot clean up, so the next one takes its trigger away before it starts. Without admin rights, the case stops with a message that names the right image for the emulator.
- **A case without these tags** runs with the store as it is.
- **`--only toggle-on:add-edit-past-appts`** runs all cases of one switch, also when it stands in a list.
- **To find all cases of a switch in the files**, search for its name alone, such as `add-edit-past-appts`.
- **In the report**, each switch is a tag of its own, also when the case has them in a list. Otherwise nobody could show all cases of one switch.
- **Each case names what it depends on**, also when the store has it already. Otherwise it breaks when somebody moves a switch in the portal, and nobody would see why.

Our rule is to [never mock our own server](../writing-tests.md#web-tests-with-playwright), except for an error that staging cannot give.
This is a second exception, and the owner agreed to it on 2026-12-31: only the switches are changed, and the data and every save stay real.

## What is the default

**What PINK TESTING NATIVE has.** The owner chose it on 2026-12-31, because it started as a new store.
The list is [default-switches.json](../../apps/galaxy-access/default-switches.json), saved on 2026-12-31: 469 switches with their label, their name inside, and whether they are on. 96 are on.
So the default stays the same when somebody changes the store.
Change the list only when the owner says that the default itself has changed.
On that day we compared the portal with the answer that the web app gets, and all switches agreed.
Three things in it need care:

- `"opposite": true` means that the name inside says the opposite of the label. There is one, **Require Deposit To Link Appointment**, which is `isNotRequireDeposit`. Turning it on means `false` inside.
- Three switches have two labels in the portal, such as **Show Customer** and **Show Customer On Ticket**. The list has the first one.
- Texts and numbers are not in it, only what is on or off. Seven switches under **Advanced > Payroll Tab Settings** have no label that our program could read.

The manual of tech support names the default of 18 switches, and 16 of them are the same in our store.
Two are on there, although the manual says off: **Allow Same Tech in Appointment Group** and **Allow Create Ticket When Status Check In**.
Either somebody changed them, or the manual is old.
So give a case that depends on one of these two its tag.

A person can still change a switch in the portal, and then a case without a tag for it fails for no clear reason.
So each run compares the store with the list, and names what is different.
It does not fail, because most cases do not depend on these.
On Android it compares only when a case has a tag for a switch.
On 2027-01-01 two switches were different, **Online Appt OTP Verify** and **Hide Booking Online Header**, from our work on [booking online](booking-without-captcha.md).
The owner had them set back on the same day.
Four about the fee for missed appointments are no longer in the answer of the server, so every run still names these.

## When the short way does not work

Our change reaches only the app, and the server still uses the real value of the store.
[The settings](../../apps/galaxy-access/settings.md#who-uses-a-switch) say for each switch who uses it:

- **Only the server**, such as most of payroll, the times of online booking, messages to customers and the tech app. Changing the answer does nothing there.
- **The app and the server**, such as the fees for cards, turns and points. The app shows one result, and the server may save or calculate another one. A difference can come from our change alone, so it is no proof of a bug. And when both agree, the case has to compare the saved result too, not only the screen.

Such a case needs the real switch in a store that no other test uses at that moment, and has to put it back afterwards.
We have only one test store, so these come later, see [AND-16](https://linear.app/thylia/issue/AND-16).
