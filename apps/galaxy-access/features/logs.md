---
title: Logs
type: feature
---

# Logs

Pages that show what happened in the store, such as each change of a waiting customer.
Open them with the menu at the top left of the home page, then **Logging**.
The app then asks for the [PIN of an employee](../rules/employee-pin.md).
The cases are in [specs/logs.feature](../specs/logs.feature).

## The pages

| In the menu | Title of the page | What it lists |
| --- | --- | --- |
| Waiting Log | Waiting List Log | Changes of the waiting list, with the customer, the service and the technician |
| Appointment Log | Appointment Log | Changes of appointments, with the customer, the service, the technician, the deposit, the station and the login |
| Activity Log | Activity Log | What was done on each station, by which login |
| Promotion Log | Promotion Log | Promotions that were used, with the code, the customer, the ticket, the amount and the total sale |
| Inbound SMS | Inbound SMS | Messages that customers sent to the salon |
| Run Log | Run Logs | Messages that the app sent, with the receiver, the text, the error, the credit used and the status |

Each page starts with the entries of today, and can be empty.

## Good to know for a test

- The menu entry can have the same text as the title of its page, so look for the title in the header.
- The Activity Log shows the login of the store in its column **User**. It is a secret, and everyone can see our videos. So the steps hide that column.
- The Appointment Log shows the login in its column **Account**, and the Run Log shows receivers and texts in **Email / Phone** and **Message**. The steps hide those too.
- The menu stays unfolded. When you open it again from inside a log, "Logging" is open already, and another click closes it. Seen on the web on 2027-01-01.
- The menu has no "Connection Log" any more, on the web and on Android. So the owner removed its case LOG-7 on 2027-01-01.
- On Android, the entries below **Inbound SMS** are partly outside the menu. Scroll before you tap them.
