---
title: Back office
type: feature
---

# Back office

Pages where the owner sets up the store: the menu, the discounts, the taxes, the positions and more.
Open them with the menu at the top left of the home page, then **Back Office** or **Manager**.
**Customers** and **Cash In/Out** are under **FUNCTIONS** on the home page.
The app asks for the [PIN of an employee](../rules/employee-pin.md), except for **Customize** and **Synchronize**.
The cases are in [specs/back-office.feature](../specs/back-office.feature).

## What our test store can do

Seen on the web on 2027-01-01, with the login of our tests.

| Page | Add | Delete |
| --- | --- | --- |
| Customers, Menu Categories, Menu Items, Positions | Yes | Yes |
| Departments, Discounts, Void Reasons | Yes | No |
| Tax | No, and the list is empty | No |

The missing buttons are a bug of the store PINK TESTING NATIVE: other stores show them to the same role.
Departments and Tax miss the same buttons on Android. Nobody has checked Discounts and Void Reasons there.
Until it is fixed, the cases only open those four pages, because a test could not remove its own record.

## Theme

- The old cases say "Change Theme". The menu now calls it **Customize**, with the themes Pink, Glow and Burgundy.
- A theme counts for the whole store: a new sign-in in another browser gets it too. Our store has Pink, and the case puts it back, also after a failure.
- Android has the page too. The case runs only on the web, because two cases that change the theme at the same time would disturb each other.
- After a reload, **Customize** can mark Pink although the store has another theme. Then **Apply change** is off. So the cleanup applies Burgundy first, then Pink.

## Good to know for a test

- After saving a customer, the app goes back to the list. When the customer was changed, the web also shows a message, and Android does not.
- After deleting a menu item, the message is another one on the web than on Android.
- On Android, the menu needs a swipe to reach **Appointment Colors**, **Appointment Types** and what is below. The swipe must start in the list, because the part with the name of the store does not move.
- On Android, the buttons in a row of a list have no names. The last one deletes, and the one before it edits.
- An empty list says "No rows" on some pages, and "No results found." on others.
- The search for customers takes many digits in a name for a phone number. So the names of test records end with letters only.
- **Customize** shows a preview of the home page. So some things are there twice, such as the logo.
- The web keeps a copy of the lists in the browser. A page that had been open for two hours still showed ten menu categories that were deleted on Android, and a new sign-in did not. So look for leftovers only after a new sign-in.
