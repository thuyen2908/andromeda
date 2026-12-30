---
title: Check-in and the waiting list
type: feature
---

# Check-in and the waiting list

Customers who are in the salon and wait for a service.
The text comes from the manual of tech support, read on 2026-12-30, with its pictures. We tried only what the page says we tried.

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
