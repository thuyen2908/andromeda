---
title: Check-in and the waiting list
type: feature
---

# Check-in and the waiting list

Customers who are in the salon and wait for a service.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures.
We tried only what the page says we tried.

## Two ways onto the list

- **The customer:** types a phone number or scans a QR code on the check-in device, chooses technician and service, and presses Check-in. With an appointment, the device shows its services.
- **The salon:** **WAIT** in the top bar, choose or create the customer, a service and a technician, then Save.

## The list

It is the tab **WAITING LIST** on the home page.
It can be empty until you tap the round arrow under the list.

| Column | What it shows |
| --- | --- |
| Status | A pink clock: waits, without a ticket. A blue star: is being served |
| Time | The check-in, and the time of the appointment |
| Ticket# | 0 until there is a ticket |
| Customer, Service, Technician | Who, what and by whom |

A double click on a row opens its actions: Create Ticket, Edit, Delete, Print, Make Appt and Send Reminder.
A row with an appointment is highlighted and has a pin with "Appt".

## Two places for its settings

This comes from the [developer's list](../settings.md#where-this-comes-from), and nobody has tried it:

| How the customer checks in | Where the settings are in the portal |
| --- | --- |
| The link or the QR code of the store | **Check In Online**, one for the store |
| A device in the salon, with an activation code | The **Check In** profile of that device |

Both have the same fields, so a change in the wrong place does nothing.
Three things always come from the store, also on a device: the birthday, the block after missed appointments, and **Store Customer Mode**.
A [tag for a switch](../../../docs/writing-tests.md#switches-of-the-store) changes neither of them, because the check-in is a program of its own.

## Probably bugs

From the same list. Nobody has tried them, and no test relies on them.

| What we read | How sure |
| --- | --- |
| The portal saves the pictures of **Check In Online > Customer Display** in a place that the server does not know, so they are probably lost | Only read |
| The check-in device looks for the printer brand in the wrong place, so its slip always has the default width | Only read |

## Way of a customer

```mermaid
flowchart LR
  A["Books online, or walks in"] --> B["Checks in"]
  B --> C["Waiting list"]
  C --> D["Ticket with a technician"]
  D --> E["Service: S"]
  E --> F["Done: D"]
  F --> G["Payment, closed ticket"]
```
