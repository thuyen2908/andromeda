---
title: Tests that need a setting
type: decision
date: 2026-12-30
---

# Tests that need a setting

A store has more than 500 switches in the portal, see [the settings](../../apps/galaxy-access/settings.md).
All combinations of only 20 switches are already a million.
So we suggest a way to choose, and a way to set them.
**It is not built yet**, and the owner has not decided it.

## How the switches work

Tried on 2026-12-30 with PINK TESTING NATIVE, without the code of the app:

- After the sign-in, the web app asks for `/company-profile/get-company-profile` once. The answer holds about 1000 switches, and the app itself decides with them what to show and what to allow.
- Each switch in the portal has the same name inside as in that answer, such as `appointments.isAllowAppointmentPriorToCurrentDate` for **Add / Edit Past Appts**.
- We changed two of them only in the answer, on its way to the browser. The book then kept yesterday when we opened it again, and a slot on a past day opened **Create Appointment** instead of "Cannot make appointment prior to today". Nothing changed in the portal.

So a web test can have its own settings, without touching the store, and at the same time as other tests.

Not known yet: whether the server checks some of them again when something is saved, and how the Android app gets them.

## Which ones to test

- **The normal store first.** Most cases run with the settings that most salons have. [Martin Fowler](https://martinfowler.com/articles/feature-toggles.html) says the same about feature toggles: test what is live, and not every combination, because most toggles do not touch each other.
- **Then one switch at a time**, on and off, with everything else normal. [NIST](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=913242) looked at real bugs in many kinds of software, and about 70% or more came from one value alone or from two together.
- **Pairs only inside one calculation:** turns, tips, discounts and payroll. There the switches do touch each other, so a table of `Examples` has the pairs that matter.
- **Order by harm:** money first, then what stops a salon from working, then what customers see. How the book looks comes last, and a switch that only hides an icon may never need a test.
- **One case for each page of the portal** that changes a real switch and sees it in the app. It proves that the way from the portal to the app works, so the others may take the short way.

## How a case says it

A step at the start, with the label of the portal:

```gherkin
@APT-12 @web
Scenario: Book on a past day when the store allows it
  Given the setting "Add / Edit Past Appts" is on
  When I open the appointment book
```

- **On the web**, the step changes that one value in the answer with [`page.route()`](https://playwright.dev/docs/mock#modify-api-responses), before the page opens. The rest of the answer stays real. A `Background` that signs in has opened the page already, so the step then has to load it again. We have not tried that yet.
- **On Android**, it can only look whether the store has the value, and stop with a clear message when not.
- **Each case names what it depends on**, also when the store has it already. Today APT-11 and APT-7 break when somebody moves a switch in the portal, and nobody would see why.

Our rule is to [never mock our own server](../writing-tests.md#web-tests-with-playwright), except for an error that staging cannot give.
This would be a second exception, and the owner has to agree: only the switches are changed, and the data and every save stay real.

## Why not a tag

A tag such as `@toggle:feature-1,feature-2` cannot say on or off well, gets long, and hides in the first line what is a condition of the case.
A step stands in the report and in the video, and AI can read it.
`--grep` looks only at titles and tags, and not at steps.
To find all cases of one switch, search for its label in `specs/`.
For one big topic, such as `@deposit`, a tag is still fine.

## When the short way does not work

Some switches work on the server, such as the limits of online booking, messages to customers and reports.
Changing the answer does nothing there.
Such a case needs the real switch in a store that no other test uses at that moment, and has to put it back afterwards.
We have only one test store, so these come later, see [AND-16](https://linear.app/thylia/issue/AND-16).
