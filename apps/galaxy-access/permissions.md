---
title: Permissions of a role
type: app
---

# Permissions of a role

A role is set up in the portal, under **Employees > Employee Settings > Permissions**, with one page per role.
The app asks for [the PIN of an employee](rules/employee-pin.md) and looks at the role of that employee.

A role with **Is Admin** on, on the tab **Details**, may do everything.
The manual calls this switch "Owner".
The app does not read the single switches of such a role.

For some actions the PIN window only opens when the action is switched on under **Settings > Required Passwords**.
The table calls this the "PIN switch".
Where it says "matched by name", no source links the switch to the permission, only the two names fit.

"The message" in the table is the text for a role without the permission.
The manual writes "Technician not found or does not have permission".
Its screenshot shows "Technician not found or not have permission".

All of this comes from a manual of tech support, read on 2026-12-30.
We tried almost none of it.

## What works

"Ticket view, item" means: open a ticket and choose a service or product in it.
"Menu" is the menu at the top left of the home page.

| Permission | Where in the app | Without it |
| --- | --- | --- |
| Access Other Employees | Ticket view, add a service, click the technician on it | The message |
| Activate Gift Card (BOH) | **BALANCE**, search a card number that does not exist, window **ACTIVATE GIFT CARD** | "You don't have permission to activate gift cards." |
| Activate Gift & Membership Card (FOH) | Ticket view, category **GIFT CARD**, choose a gift card | The message |
| Activities Log | Menu > **Logging** > **Activity Log** | The message |
| Add/Remove Discount | Ticket view, item, **DISCOUNT ITEM** | The message |
| Add/Remove Go Again | Press and hold a technician, window **TURN**, **Add Go Again** or **Remove Go Again** | The message |
| Add/Remove Late Turns | Press and hold a technician, window **TURN**, **Add Late Turn** or **Remove Late Turn**. PIN switch, matched by name: **Add/Remove Late Turn** | The message |
| Add/Remove Tax & Tips | Ticket view, **TIP** and **TAX** in the totals | The message |
| Add/Remove Ticket Discount | Ticket view, **DISCOUNT** in the totals | The message |
| Add Waiting | **WAIT** in the top bar. PIN switch: **Add Waiting** | The message |
| Adjust Gift Card Amount | **BALANCE** > **GIFT CARD**, search a card, **-$/PTS** or **+$/PTS** | The message |
| Adjust Loyalty Points | **BALANCE** > **LOYALTY**, search a phone number, **-$/PTS** or **+$/PTS** | The message |
| Adjust Turn | Press and hold a technician, window **TURN**, **Move** or **Remove Move**. PIN switch, matched by name: **Adjust Turn** | The message |
| Appointment Log | Menu > **Logging** > **Appointment Log** | The message |
| Cash Drawer | **FUNCTIONS** > **Cash Drawer**, or ticket view, **PAY**, **CASH DRAWER**. PIN switch, matched by name: **Manual Cash Drawer**. For a cash payment, see the last point of this page | The message |
| Change Commission Type For Discounts | Ticket view, **DISCOUNT** in the totals, window **ADD DISCOUNT**, **DISCOUNTED PRICE (TECHNICIAN)**, **ORIGINAL PRICE (OWNER)** or **PERCENT 50/50**. PIN switch, matched by name: **Change Discount Commission Type** | The message |
| Change Price | Ticket view, item, **CHANGE PRICE** | The message |
| Clock In Others | **FUNCTIONS** > **Clock In Others** | The message |
| Close Out | **FUNCTIONS** > **Close Out** | The message |
| Delete Appointment | **APPT BOOK**, choose an appointment, **Delete** | The message |
| Delete Payments | Ticket view, **PAY**, tap a payment in **PAYMENT HISTORY**, **REMOVE** | The message |
| Quick Sale | **FAST SALE** in the top bar. PIN switch, matched by name: **Quick Sale** | The role cannot use it. The manual gives no message |
| Gift Card Balance | **BALANCE** in the top bar, for gift cards and loyalty | The message |
| Make Appointments | **APPT BOOK**, click an empty time slot | The message |
| Make Cash Payment | Ticket view, **PAY**, **CASH**. PIN switch: **Cash Payment** | The message |
| Move/Edit Appointment | **APPT BOOK**, choose an appointment, **Edit** or **Move** | The message |
| Move/Edit Request Appointment | The same, on an appointment of the type **Chosen Tech** | The message |
| Open Any Ticket | Tab **SERVICE**, choose the open ticket of another employee. PIN switch: **Open Ticket** | The message |
| Open My Ticket | Tab **SERVICE**, choose your own open ticket. PIN switch: **Open Ticket** | The message |
| Payroll | Menu > **Manager** > **Payroll** | The message |
| Refund | **FUNCTIONS** > **Refund**. PIN switch, matched by name: **Refund** | The message |
| Reopen Ticket | Tab **CLOSED TICKET**, choose a ticket, **Reopen ticket**. PIN switch: **Reopen Ticket** | The message |
| Request Price | Ticket view, "Request Service" (the words of the manual), window **REQUEST PRICE** | Not sure. The manual describes reopening a ticket there |
| Retrieve Closed Ticket | Tab **CLOSED TICKET**, round arrow button at the bottom. PIN switch: **Closed Ticket** | The message |
| Setup Customer | **FUNCTIONS** > **Customers** | The message |
| Tickets & Payments | **FUNCTIONS** > **Ticket Payments** | The role cannot open it. The manual gives no message |
| Time sheet | Menu > **Manager** > **Timesheet** | The message |
| View Appointment | **APPT BOOK** in the top bar. PIN switch: **Appointment** | The role cannot see appointments. The manual gives no message |
| View Phone Number/Email | **APPT BOOK**, tab **WAITING LIST**, and editing a customer in the ticket view | No message. Customer data is hidden. A screenshot shows only the last four digits of each phone number |
| View Turn Details | Tab **TURN DETAILS**, round arrow button at the bottom. PIN switch: **Turn Detail** | The message |
| Void Item | Ticket view, item, **VOID ITEM**. PIN switch, matched by name: **Void Items** | The message |
| Void Ticket | Ticket view, **VOID TICKET**. PIN switch, matched by name: **Void Ticket** | The message |
| Void Ticket With Payment | Tab **CLOSED TICKET**, **Reopen ticket**, then void the paid ticket | The message |
| Waiting List | Tab **WAITING LIST**, round arrow button at the bottom. PIN switch: **Waiting List** | The message |
| Waiting List Log | Menu > **Logging** > **Waiting Log** | The message |

## Not built, or only for the Blue look

The manual calls these in developing, in processing, not in use, or only for the Blue version.

- Adjust Service Start & End Time
- Allow Out Of Turn
- Approve Promotion
- Change QTY (only Blue)
- Change Store
- Customer Package Maintenance
- Fix Tickets (not in use)
- Force Unlock Ticket
- Modify Service Duration
- Override Service Duration for Payment
- Paid In/Out
- Print Employee Passwords
- Recalculate Turn
- Reset Business Day
- Select Date Range for EOD Report
- Send Survey
- Split Item
- Split Tips
- View All Service Details
- View Customer Name

## What does not fit together

- **Is Admin:** the manual calls the switch "Owner". In the screenshot "Owner" is the name of the role.
- **Quick Sale:** the app calls the button **FAST SALE**.
- **Other names:** Setup Customer opens **Customers**, Tickets & Payments opens **Ticket Payments**, Activities Log opens **Activity Log**, and Waiting List Log opens **Waiting Log**.
- **Split Item:** the manual calls it in developing, but the ticket view has the button **SPLIT ITEM**.
- **On but not built:** screenshots show Split Item, Approve Promotion, Recalculate Turn and View Customer Name switched on. So a switch that is on does not prove that the action exists.
- **Access Other Employees:** one line of the manual says a technician gives a service to another employee, another says an employee takes it for themselves.
- **Open My Ticket:** the manual first says "any ticket", then only the tickets of the employee.
- **Make Cash Payment:** the manual says "if Open Ticket requires Passwords", but the switch it names is **Cash Payment**.
- **Move/Edit Appointment:** its screenshot shows a **Chosen Tech** appointment, which belongs to Move/Edit Request Appointment.
- **Request Price:** the manual says to start in Closed Ticket, its screenshot shows the ticket view. Its text for a role without it is about reopening tickets.
- **Retrieve Closed Ticket:** the manual describes reopening a ticket, but the screenshot and the home page describe loading the list.
- **Void Ticket With Payment:** the screenshot shows a ticket that is not paid.
- **WAIT:** the manual uses this name for the button that Add Waiting guards, and also for the Waiting List.
- **View Appointment:** the Appt Book page of the manual calls the permission "Appointment".
- **Gift Card Balance:** the manual says it lets a role change amounts, but two other permissions, Adjust Gift Card Amount and Adjust Loyalty Points, do that.
- **Disable Drawer Permission On Cash**, in **Settings > Advanced > Ticket**: when it is on, a cash payment opens the drawer only if the role of the main technician of the ticket may open it. So "on" checks the permission, although the name says "disable".
