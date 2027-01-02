---
title: Settings of a store
type: app
---

# Settings of a store

These switches are in the portal under Settings, and each one counts for one store.
"Blue" and "Pink" are two versions of the look of the app, and we test Pink.
The values of a store are never written here, because they change. Its defaults are in [default-switches.json](default-switches.json).
This page is long, so search it for a label or a name instead of reading all of it.

## Who uses a switch

A test gives a switch to the POS only, with a [tag](../../docs/writing-tests.md#switches-of-the-store).
The server and the other programs still use the real one of the store.
So look at **Used by** before you write such a test:

| Used by | How many | Does a tag work? |
| --- | --- | --- |
| POS | 206 | Yes, for what the app shows and allows |
| POS, server | 69 | For what the app shows and allows. Not for what the server sends, saves or calculates. Compare the screen with the saved result before you rely on it |
| Server | 102 | No. Most of them are about payroll, online booking, messages, receipts and the tech app |
| Check-in | 29 | No. The check-in page and the check-in device use them |
| Booking site, Customer page | 17 | No. Online booking, and the page behind the link in a message |
| Tech app | 10 | No. It is another app, and only the label says so |
| Blue | 6 | No. Pink does not have them |
| Nobody | 22 | No. The switch is in the portal, but no program reads it |
| Not found | 8 | Nobody knows yet |

- **"POS on the web"** means that the Android app does not know the name, so a tag does nothing there. These 20 count as POS above.
- **"POS" is no proof that the server ignores a switch.** The list names at most two places for each one, and for 141 of the 206 both are in the app, so a third one could be missing. When a case checks something that was saved, compare the saved result, and not only the screen.
- **A question mark** means that the code of that program was not there to read.
- **A switch that needs the real store** has to be changed in the portal, and we have [only one store](../../docs/decisions/settings-in-tests.md#when-the-short-way-does-not-work).

## Where this comes from

- **The manual of tech support**, read on 2026-12-30. Its text has no mark.
- **The code**, in a list that a developer of XSofts made on 2026-12-30. It is not public, so ask the owner for it. In a table with text from the manual, its text begins with "Code:". The pages from [Email & SMS](#email--sms) on have only this source.
- **Our own look** at the web app on staging and at version 0.1.6 of the Android app, on 2027-01-02. We searched both for the name of every switch. The web app reads all that the list gives to the POS.

The list describes the production version, and staging is newer. Where the two differ, this page follows staging.
Nobody has tried most of these switches, neither the developer nor we.
So when the app does something else, do not change the test to fit it. It may be a bug, so ask first.

## Appointments > POS Appointment Book

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Add / Edit Past Appts | `appointments.isAllowAppointmentPriorToCurrentDate` | POS | Appointments on past days can be added and changed. OFF blocks this with "Cannot make appointment prior to today." Code: It reaches back only as many days as "View Appt Prior Days". |
| Hide Time Interval | `appointments.isHideTimeInterval` | POS | Hides the minute labels in the book. Code: The full hours stay. |
| Turn on Horizontal Mode | `appointments.isHorizontalMode` | Nobody | The manual only says that it is for Blue. Code: The book on the web stays the same, only a preview changes. |
| Enable Zoom In / Zoom Out | `appointments.isEnableZoom` | POS | Shows a magnifier icon that opens "Zoom In / Zoom Out". |
| Alternate Time Box Color | `appointments.isAlternateTimeBoxColor` | POS | The time blocks of the book take two colors in turn. |
| Use Employee Color for Appt Header | `appointments.isUseEmployeeColorForAppointmentHeader` | POS | The column header takes the color of the technician. |
| Use Separate Color for Group Online Appt | `appointments.isUseGroupOnlineColor` | POS | Code: New group bookings from the website get a color of their own. Cannot be on together with "Retention Type For Each Item". |
| Combine Services | `appointments.isCombineAppointmentServiceOnAppointmentBook` | POS, server | An appointment with several services shows as one block. OFF shows one block per service. |
| Hide Appt Time | `appointments.isHideApptTime` | POS | The manual says it hides the start time on the tile. Its picture shows the whole time range gone, on the tile and in the tooltip. |
| Hide Appointment End Time | `appointments.isHideApptEndTime` | POS | Hides the end time on the tile. The pictures for ON and OFF in the manual look swapped. |
| Hide Event Tooltip | `appointments.isHideEventTooltip` | POS | Hides the tooltip of an appointment. The pictures for ON and OFF in the manual look swapped. |
| Show Created At in Appointment Tooltip | `appointments.isShowCreatedAtInApptTooltip` | POS | Code: The tooltip also shows the day when the appointment was made. |
| Hide Service Name in Appointment Tooltip | `appointments.isHideServiceNameInApptTooltip` | POS | The tooltip does not show service names. |
| Show Online Appt Note on Confirm Dialog | `appointments.isShowOnlineApptNote` | POS on the web | Code: The list of online appointments to confirm gets a column with the notes. |
| Show Dash Before Service Name | `appointments.isSvDash` | POS on the web | Not in the manual |
| Hide Total Services | `appointments.isHideTotalServices` | POS | Hides the number of services, such as "3)" before the customer name. |
| Hide Star Icon | `appointments.isHideStarIcon` | POS | Hides the star icon on the tile. |
| Hide Service Duration | `appointments.isHideServiceDuration` | POS | The manual says it hides the duration on the tile. Its picture shows it gone from the tooltip too. |
| Hide Confirmed Status | `appointments.isHideConfirmStatus` | POS | Hides the confirmed status on tiles and tooltips. The picture shows that the icon of the confirm method stays. |
| Show Turn Detail | `appointments.isShowTurnDetailInAppt` | POS | Shows an icon that opens the turn details. Code: The icon floats and can be moved. |
| Go Back to Current Date | `appointments.isBackToCurrentDate` | POS | When you leave the book and open it again, it shows today. OFF keeps the day that you picked last. |
| Turn Off Auto Scroll Appt | `appointments.isTurnOffAutoScrollAppt` | POS | The book does not scroll to the current time. Code: It is about saving: the book does not move to the appointment that was just saved. |
| Show Customer Information | `appointments.isShowCustomerInfo` | POS | A tap on an appointment block shows the customer details. Code: It shows the note of the customer on the block, and the customer in the tooltip. The name on the block stays with OFF. |
| Auto Open Customer History | `appointments.isAutoOpenCustomerHistory` | POS on the web | Picking a customer on an appointment opens the customer information form. OFF opens it only from the appointment form. |
| Hide Customer Last Name | `appointments.isHideLastNameCustomer` | POS | The book shows only the first name of a customer. |
| Capitalize Customer Name | `appointments.isCapitalizeCustomerName` | POS | Writes the customer name in capital letters. |
| Highlight Customer Name | `appointments.isHighlightCustomerName` | POS | Highlights the customer name in the book. |
| Hide Customer Icon | `appointments.isHideCustomerIcon` | POS | Hides the customer icon. |
| Show Customer Received | `appointments.isListenCustomerReceived` | POS on the web, server | The manual only says that it shows a confirm notice. Code: The app asks whether a text message arrived, and marks the appointment. |
| Sort Employees by Order | `appointments.isSortEmployeesByOrderOnAppointmentBook` | POS, server | Sorts the columns by "Appt Book Order" from the "Basic Info" tab of each employee. Code: OFF sorts by nickname. |
| Group Technicians With Appointments First | `appointments.isSortEmployeesWithAppointmentsFirst` | POS | Shows a button that moves the technicians with appointments to the front. Code: It moves them by itself, and only in the day view. |
| Hide Column Any Tech | `appointments.isHideAnyTech` | POS | Hides the "Any Tech" column. The pictures for ON and OFF in the manual look swapped, and the column is headed "Unassign". Code: Online customers can still choose Any Technician, and those bookings then have no column. |
| Hide Blocked Technicians | `appointments.isHideBlockedTechnicians` | Blue | The manual says an eye button hides blocked technicians, and that this is still being built. Its picture shows no eye button. Code: Only the Blue version knows it. |
| Hide Hours Technician Not Working | `appointments.isHideHourTechnicianNotWorking` | POS | Cuts the hours off shift out of the book, which OFF shows with stripes. The manual says all of them go, its picture still shows some striped cells. |
| Force Technician Selection At Confirmation/Edit UnAssign | `appointments.isForceTechSelection` | POS | To confirm or edit an online appointment, each service needs a technician. The picture shows "Please select a technician for your service NAME!". |
| Allow Same Tech in Appointment Group | `appointments.isAllowSameTechInApptGroup` | POS | One technician can take several services of a group appointment. OFF shows "Cannot book appointments for the same time with the same technician". |
| Check Perform Unassign Tech | `appointments.isCheckPerformUnassignTech` | POS, server | The manual says it asks before a technician is removed from an appointment. Its picture shows "CONFIRM VALIDATE TIME" with "The time slot you selected is not available." Code: It checks whether the column Unassign may do a service, when a service is added or moved there. |
| Use Select Unassign Holder | `appointments.isUseSelectUnassignHolder` | POS | The manual only says that assigning uses the "selected unassign holder" window. Code: Only with two or more Unassign columns. |
| Allow Change Technician When Not Clock In | `appointments.isAllowChangeTechWhenNotClockIn` | POS | Check in of a technician who has not clocked in asks "The technicians NAME have not clocked in yet. Do you want to create ticket under another technician?". OFF blocks it with "NAME has not clocked in yet. Please clock in and try again." |
| Show Only Clocked-In Technicians | `appointments.isShowOnlyClockedInTech` | POS | Offers only technicians who are clocked in. Code: Only in the day view of today. Appointments of the others then have no column. |
| Use Appointment Start Time For Any Tech Assignment | `appointments.isUseApptStartTimeForAnyTechAssignment` | POS | Assigning an "Any Tech" appointment keeps its start time. |
| Click for Creating New Appointment (Off will double click) | `appointments.isClickToCreateAppt` | POS | One click starts a new appointment. OFF needs a double click. |
| Allow Quick Create Appt | `appointments.isAllowQuickAppt` | POS | Pink only: a button creates an appointment from only a category. The manual says the button is in the left sidebar, its picture shows it in the top bar. |
| Resize Appt | `appointments.isShowResize` | POS | Shows arrows on a block, to drag its duration longer or shorter. |
| Hide Move Button | `appointments.isHideButtonMove` | POS | Hides the Move button. The manual says it is in the right sidebar, its picture shows the buttons above the calendar. |
| Hold Slot to Create Blocked Time | `appointments.isHoldSlotToCreateBlockedTime` | POS | Code: Holding an empty slot for about a second opens the form for blocked time. Not in the column Unassign. |
| Allow UnBlock Appt | `appointments.isAllowUnBlockAppt` | POS | Shows the "UnBlock" tab, to remove blocked time of a technician. |
| Edit Appt Before Confirm (Online Appointment Only) | `appointments.isEditApptBeforeConfirmOnline` | POS | Approving an online appointment first opens its details. The manual says OFF confirms at once, its picture shows "Are you sure you want to approve appointment?". |
| Require Price Before Adding Item | `appointments.isRequirePriceBeforeAddingItem` | POS | Opens "REQUEST PRICE" before an item goes on a ticket. OFF allows a price of zero or none yet. |
| Auto Assign Technician to Combo Services | `appointments.isAutoAssignComboTech` | POS | Code: A combo on an appointment gives its services to the technician of the appointment, as far as that one may do them. OFF leaves them with the default technician. |
| Keep Appointment Start Time on Service Removal | `appointments.isKeepApptStartTimeOnServiceRemoval` | POS | Removing a service keeps the start time of the appointment. OFF calculates it again. |
| Auto Cascade Start Time | `appointments.isAutoCascadeStartTime` | POS | Code: Changing the start of one service moves the services after it. The switch is hidden in the portal. |
| Auto Cascade Duration | `appointments.isAutoCasDur` | POS | Code: Changing the duration of one service moves the services after it. Not for groups. The switch is hidden in the portal. |
| Warn Existing Appt on Select Customer | `appointments.isWarnExistingApptOnSelectCustomer` | POS | Code: Choosing a customer who already has an appointment warns, and offers to go on or to open the old one. |
| Allow Appt After Tech Hours | `appointments.allowAfterHours` | POS | Allows bookings outside the hours of a technician, which OFF refuses. The manual says "This technician is not working on the selected time", its picture shows "This technician is not working at the selected time". |
| Allow Threshold | `appointments.isAllowApptNextAvailableThreshold` | POS | The POS limits bookings without a technician to the threshold of the Online Appointment tab. The picture shows "There are NUMBER appointments already scheduled at the same start time under 'Any Technician'." |
| Show Appt No Show Status | `appointments.isShowNoShowAppt` | POS | Appointments with status No Show stay in the book. OFF hides them. |
| Allow Confirm Status None | `appointments.isAllowConfirmStatusNone` | POS, server | With "Auto Confirm Appt" on, staff can set the confirm status back to "None". Confirming again sends a new confirmation SMS. |
| Keep Status New When CheckIn | `appointments.isKeepStatusNewWhenCheckIn` | POS on the web, server | An appointment stays "New" when the customer checks in from the app. |
| Enable New Button | `appointments.isEnableButtonNew` | POS, server | Blue only: the "New" status button is always active. It sets the confirm status back to unconfirmed. Code: The switch is not only for Blue. Moving a confirmed appointment to another day also makes it unconfirmed. |
| Show No Answer Button | `appointments.isShowBtnNoAnswer` | POS | Code: The confirm status gets "No Answer" next to Phone. |
| Sort Confirm Online Appt By Date & Time | `appointments.isSortConfirmOnlineApptByApptDate` | POS on the web | The manual says it sorts the list to approve by appointment time, not booking time. Its ON text and pictures show the same order as OFF. Code: Only the version on staging uses it so far. |
| Show Appointment Cancel Popup | `appointments.isShowAppointmentCancelPopup` | POS | Shows a button for a popup of cancelled appointments, to book them again. The manual also says the popup shows "no-show" details. |
| Hide Unconfirmed Online Appointments | `appointments.isHideUnconfirmedOnlineAppt` | POS | An online appointment shows in the book only after staff confirm it. |
| Update Visit Count When Appointment Completed | `appointments.isUpdateVisitCountWhenAppointmentCompleted` | POS, server | Code: A completed appointment without a ticket counts as a visit of the customer. |
| Check Conflict on Move | `appointments.isCheckConflictOnMove` | POS | A move onto a taken time opens a popup. The manual says "Time slot is not available", its picture shows "The time slot you selected is not available." and "Do you want to book anyway?". |
| Show Confirm When Action | `appointments.isCheckConflictAction` | POS | Actions such as Move and Copy ask first, for example "Confirm moving this appointment". Code: It also checks for conflicts, like "Check Conflict on Move". |
| Update Appt When Ticket Changes | `appointments.syncTicketToAppointment` | POS, server | Services added to or removed from the ticket also change the appointment and its start time. |
| Allow Update Waiting From Appt | `appointments.isAllowUpdateApptCheckIn` | POS | A checked-in appointment can get more services, and the Waiting List follows. |
| Allow Create Ticket When Status Check In | `appointments.isAllowCreateTicketStatusCheckIn` | POS | Staff can create a ticket from an appointment in status Check In. The picture for OFF shows "Cannot check in to this appointment because the appointment status is not New." |
| Keep Appt Complete After Ticket Combine | `appointments.isKeepApptWhenTicketChanges` | POS, server | A completed appointment stays in the book after its ticket is combined with another. OFF removes it. Code: OFF also removes the customer from the waiting list. |
| Keep Time Appointment Sync | `appointments.isKeepTimeAppointmentSync` | POS on the web, server | Code: The appointment keeps its start time when its ticket changes it. Needs "Update Appt When Ticket Changes". |
| Retention Type For Each Item | `appointments.isRetentionTypeMode` | POS | Shows a retention type for each service item. |
| Auto Change Item Retention Type for All Items | `appointments.autoChangeRetentionTypeForAllItems` | POS | Keeps the retention type of the appointment and of all its items the same. OFF sets each item alone. |
| Unused Override Schedule (Only POS) | `appointments.isApptUseOverrideSchedulePOS` | POS | Code: ON ignores the override schedules, so a technician without a shift that day is not in the book. OFF shows them today. The name inside is misleading, but on is still `true` there. |
| Use Mouse Drag On Android | `appointments.useMouseDragOnAndroid` | POS on the web | A mouse can drag and drop on Android. |
| Use Right Mouse Drag Scroll | `appointments.useMouseDragScroll` | POS on the web | A connected mouse can scroll with the right button. |
| View Appt Prior Days | `appointments.viewApptPriorDays` | POS | A number: how many past days the book can show. |
| Type | `appointments.defaultRetentionType` | POS, server | The type that a new POS appointment starts with: Chosen Tech, Any Tech, Walk In, Online, New Customer or Misc. |
| Time Interval | `appointments.timeInterval` | POS, server | The minutes of one time slot in the book. Code: Online booking uses it too, when its own one is 0. |
| Max Technicians Per Frame | `appointments.maxTechniciansPerFrame` | POS | How many technician columns fit on the screen before you must scroll. Code: Only in the day view. |
| Fill Color Type | `appointments.fillColorType` | POS | Blue only: "Full" colors the whole block, "Edge" only its border. The picture of "Edge" shows color on the left and bottom only. Code: Pink has it too. |

## Appointments > Online Appointment

Our list of the portal shows most of these switches twice, and each has one row here.

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Disable Next Available | `appointments.isDisableNextAvailableOnlineAppt` | Server | The manual and its pictures say ON shows "Any Technician" and OFF hides it. The label says the opposite, so check it first. Code: ON takes Any Technician away, as the label says. |
| Limit Online Booking Window | `appointments.isLimitFutureOnlineAppt` | Booking site | Customers can book only a set number of days ahead. OFF allows any day. |
| Allow Early Booking Before Online Hours | `appointments.isAllowBookingAtBusinessTime` | Server | The booking page offers times before the online hours start. Code: It also offers times after the online hours, inside the business hours. |
| Allow Overtime | `appointments.isOvertimeAllowed` | Server | A booking can end after the shift of the technician. OFF needs every service to finish inside the shift. Code: Only online. The app has "Allow Appt After Tech Hours". |
| Use Override Schedule (Unscheduled, yet Clocked In Today) | `appointments.isOnlineApptUseOverrideSchedule` | Server | Technicians without a schedule that day can be booked online when they clocked in. Their own switch in the employee schedule must be on too. |
| Book Multi Services Same Tech | `appointments.isBookMultiServiceSameTech` | Server | Code: The website asks for service, technician and then time. OFF follows "Online Booking Step Order". |
| Turn Off Group Booking Online | `appointments.isTurnOffGroupBookingOnline` | Booking site | Hides group booking on the booking page. The manual calls it a button, its picture shows a "Group Appointment" checkbox. |
| Always Show Add Service Button | `appointments.isAlwaysShowAddService` | Booking site? | The booking page shows the "Add Service" button. OFF hides it. Code: By its label, OFF shows the button only after the service is filled in. |
| Show Add Service Button On Left | `appointments.isShowAddServiceOnLeft` | Booking site | Moves the "Add Service" button from the right to the left. |
| Block Booking Same Service On Same Day | `appointments.isBlockSameServiceSameDayOnlineBooking` | Server | A customer cannot book one service twice on one day. The picture shows "You have already booked this service for the selected date." |
| Check Employee Available | `appointments.isCheckEmpAvailable` | Server | The booking page offers only the free times of the technician. The manual says it works against "Allow Booking All Technicians At The Same Time". Code: The server also uses it when the app saves an appointment. |
| Allow Booking All Technicians At The Same Time | `appointments.allowAllTechSameTimeOnline` | Server | The time that you pick is set for all technicians. OFF picks a time for each one. Code: ON lets customers book a time that is already taken. |
| Not Allow Same Tech At The Same Time For Group Appointments | `appointments.isAllowGroupBookingForSameTech` | Server | One technician cannot get overlapping times in a group booking. The page changes the time by itself. Code: The name inside is misleading, but on is still `true` there. |
| Restrict Any Technician When No Tech Available For Service | `appointments.isCheckAnyTechServiceAvailability` | Server | "Any Technician" shows only times when someone can do the service. |
| Check Perform Unassign Tech | `appointments.isCheckPerformUnassignTechOnline` | Server | "Any Technician - Unassign" must be allowed to do each booked service. Set that on its "Service/Product" tab as an employee. |
| Block No-Show | `appointments.isBlockNoShowCustomers` | Server | Refuses a customer who reached the limit of no-shows. The picture shows "Please call the store to make appointment." |
| Show Required Field DOB And Last Name | `appointments.isRequireDOBAndLastNameBooking` | Server | The booking form requires date of birth and last name. |
| Show Store Policy Modal | `appointments.isShowStoreBookingPolicyModal` | Booking site | Shows the policy of the store in a popup, titled "Salon Policy" in the picture. |
| Show SMS Consent On Online Booking | `appointments.isShowSmsConsentOnlineBooking` | Booking site? | Code: The website asks for permission to send text messages. |
| Display Confirmation When Confirming The Online Appointment | `appointments.isDisplayConfirmOnlineAppt` | POS | The manual only names it. Its picture shows the online booking block time instead. Code: "Approve" first asks. Not with "Edit Appt Before Confirm" on. |
| Set Default Retention Type After Confirming Online Appt | `appointments.isSetDefaultRetentionTypeAfterConfirmOnlineAppt` | Server | After confirming, the type becomes the default "Type" of the POS Appointment Book tab. The manual says so, its picture shows the item still "Online". |
| Set Retention Type For Any Tech Online | `appointments.isSetRetentionTypeForAnyTechOnline` | Server | Code: An online booking with only Any Technician gets the type of "Any Tech Online Retention Type". OFF keeps Online. |
| Set Retention Type For Select Technician | `appointments.isSetRetentionTypeForSelectedTechOnlineV2` | Server | Code: An online booking with a chosen technician gets the type of "Select Technician Retention Type". OFF keeps Online. |
| Hide Online Appt Price | `appointments.isHideOnlineApptPrice` | Booking site | The booking page hides prices of services and products. |
| Hide Online Duration | `appointments.isHideOnlineDuration` | Booking site | The booking page hides durations. |
| Hide Booking Online Header | `appointments.isHideOnlineHeader` | Booking site | Hides the header of the booking page. |
| Hide Technician Avatar On Online Booking | `appointments.isHideEmployeeAvatarOnlineBooking` | Server | The booking page hides the photos of technicians. |
| Block Online Booking Time | `appointments.isBlockOnlineBookingTime` | Booking site? | Sets times when customers cannot book online. The picture shows a message that starts "Online booking is closed from". |
| Enable Employee Online Booking Extension | `appointments.isEmployeeOnlineBookingExtensionEnabled` | POS on the web | Not in the manual |
| Require Email | `appointments.isRequireEmail` | Server | Code: An online booking needs a valid email address, and the server refuses it otherwise. |
| Online booking acceptance timeframe | not seen | Not found | The hours when customers can book. They come from the online hours in "Company Profile". |
| Online Appt Next Available Threshold | `appointments.onlineApptMon` to `onlineApptSun` | POS on the web, server | Limits how many "Any Technician" bookings can share a time. The manual says "within the same hour", its picture shows "at the same start time". Code: One number for each weekday. The app uses it only with "Allow Threshold", and counts the same start time. |
| Online app min minute from current time | `appointments.onlineApptMinMinuteFromCurrentTime` | Server | How many minutes ahead of now a booking must be. |
| Online Appt Min Day From Current Date | `appointments.onlineApptMinDayFromCurrentDate` | Booking site | How many days ahead a booking must be. |
| Online Booking Step Order | `appointments.onlineBookingFlow` | Server | The order of the steps on the booking page. Code: Service then time, service, technician and time, or service, time and technician. |
| Employee Display name (Online Booking) | `appointments.onlineBookingEmployeeDisplayName` | Server | Which name of a technician the booking page shows. The names are on the "Basic Info" tab of the employee. |
| Online time Interval | `appointments.onlineTimeInterval` | Server | The minutes between two offered times. Code: 0 takes "Time Interval" of the book. |
| Online Booking Gap Minutes | `appointments.onlineBookingGapMinutes` | Server | The break between two online appointments. Code: Only the times that the website offers follow it, and the book does not. |

## Appointments > Deposit

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Request Pre Deposit | `appointments.isRequestPreDeposit` | POS | Online booking asks for a deposit. The picture shows "Your deposit will be deducted from the total service cost." Code: Only for new customers and those with few online bookings. |
| Show Pre Deposit | `appointments.isShowPreDeposit` | POS | Code: The book shows the amount of a deposit. Needs "Request Pre Deposit". |
| Not Required Visit Count | `appointments.isNotRequiredVisitCount` | Booking site? | Code: The number of visits no longer decides who pays a deposit. |
| Deposit Required for Specific Customers | `appointments.isDepositRequiredForSpecificCustomers` | Booking site? | Requires a deposit from customers who did not show or cancelled before. |
| Enable Missed Appointment Fee | `appointments.isEnableMissedApptFee` | Not found | Not in the manual |
| Collect Unpaid Fee On Online Booking | `appointments.isEnforceMissedApptFeeOnlineBooking` | Not found | Not in the manual |
| Block Check-In While Fee Unpaid | `appointments.isEnforceMissedApptFeeCheckIn` | Not found | Not in the manual |
| Block New POS Appointment While Fee Unpaid | `appointments.isEnforceMissedApptFeePosAppt` | Not found | Not in the manual |
| Pre Deposit type | `appointments.preDepositType` | Booking site | The deposit is a percentage of the total or a fixed amount. |
| Pre Deposit amount | `appointments.preDepositAmount` | Booking site | The amount or percentage of the deposit. |
| Deposit min amount | `appointments.depositMinAmount` | Booking site | The smallest amount or percentage of the deposit. Code: It is an amount in dollars. |

## Advanced > General

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Enable Filter By Customer Group | `miscellaneous.isEnableFilterByCustomerGroup` | POS | The customer list gets a dropdown to filter by group. |
| Enable Ticket Item Commission Deduction | `miscellaneous.enableTicketItemCommissionDeduction` | POS on the web | Not in the manual |
| Default | not seen | Not found | Queue choice: a technician leaves the queue when a ticket is created, and returns when all tickets are paid and closed. The manual also says they "stay" until then, which reads the other way. |
| Dequeue Employee On Create | not seen | Not found | Queue choice: a technician leaves the queue as soon as a ticket is created for them. |
| Tech Wait/Done In Queue | not seen | Not found | Queue choice: a technician stays while the ticket is Wait or Done, and leaves while it is In-Service. |
| Tech Always In Queue (Incl. In-Service) | not seen | Not found | Queue choice: a technician never leaves the queue. |
| Dequeue On Blank Ticket | not seen | Not found | Not in the manual |
| Item Prices on Menu | `miscellaneous.isShowPriceOnMenu` | Nobody | Code: Does nothing: the menu always shows the prices. |
| Tip on Service | `miscellaneous.isAllowTipOnService` | Nobody | The tip percentage counts only services, not products. Only the technician of a service gets a share. Code: Does nothing: services always count. |
| Tip On Service Package | `miscellaneous.isAllowTipOnServicePackage` | Nobody | Code: Does nothing: a package is always split over its services. |
| Tip on Product | `miscellaneous.isAllowTipOnProduct` | POS, server | Code: Products count when a tip is split between technicians. It does not stop a customer from giving a tip. |
| Tip By Original Price | `miscellaneous.isTipByOriginalPrice` | POS | The tip percentage counts from the price before discounts, and OFF from the price after. The amount in the picture for OFF does not match this. Code: A ticket keeps the value from the moment it was created. |
| Show Negative Sign | `miscellaneous.isShowNegativeSign` | Nobody | Code: Does nothing: a negative amount is always in brackets. |
| No Tip on Gift Card | `miscellaneous.isNoTipOnGiftCard` | POS, server | Code: Selling a gift card gets no share of the tip, except when nothing else is on the ticket. |
| Enforce Service Duration | `miscellaneous.isEnforceServiceDurationBeforePay` | POS | Asks to confirm when a service is marked done before its time is over. The manual says it does not work on Pink. Code: Pink has it. The service needs "Enforce Duration" too. |
| Override Default Technician | `miscellaneous.isOverrideDefaultTechnician` | POS, server | You pick the technician for an "Any Technician" check-in yourself. OFF gives it to the employee set as default to "Quick Sale". |
| Hide Waiting List In Dashboard | `miscellaneous.isHideWaitingListDashboard` | Blue | Hides the Check-Ins section on the home page. The manual says it does not work on Pink. Code: Only the Blue version knows it. |
| Show Deduction | `waitingList.isShowDeduction` | POS, server | The technician report on "Close Out" shows deductions. |
| Show Payroll Formula | `miscellaneous.isShowPayrollFormula` | Server | The payroll page shows its formulas. |
| Allow Modify Turn | `miscellaneous.isAllowModifyTurn` | POS | Lets you change the turn value of an item when you pick the service. Turn Count Type must be "Turn Credit". |
| Show Overtime Ticket Item | `miscellaneous.isShowOvertimeOnTicketItem` | POS | Code: The same switch as "Show Overtime On Ticket Item" under Ticket. Changing one changes both. |
| Use Numeric Keyboard | `miscellaneous.isUseNumericKeyboard` | POS | Customer search takes a phone number. OFF takes a phone number or a name. |
| Show Virtual Keyboard (Only Windows) | `miscellaneous.isShowVirtualKeyboard` | POS | Windows only: shows a keyboard on the screen. Code: Only a number pad for the customer search. |
| Enable Search Last 4 Digits Phone | `miscellaneous.isEnableLast4PhoneSearch` | POS | Search finds phone numbers by their last four digits. OFF finds the digits anywhere in the number. |
| Enable Swiper Password | `miscellaneous.isEnableSwiperPassword` | Nobody | Code: Does nothing: a card can always be swiped instead of a PIN. |
| Allow Alpha In Gift Card | `companySalon.isAllowAlphaInGiftCard` | POS | Gift card numbers can contain letters. OFF allows digits only. |
| Allow Edit Customer Without Click | `miscellaneous.allowEditCustomerWithOutClick` | POS | Customer details can be changed without tapping "Edit" first. |
| Warning No Show Customer | `miscellaneous.isWarnNoShowCustomer` | POS | Picking a customer with no-shows shows "This customer has NUMBER no-show appointment(s). Do you want to continue?". |
| Show Earnings Today | `miscellaneous.isShowSummarySales` | Server | Shows a button for the commission of today. The manual says it does not work on Pink. Code: Only Blue shows it. |
| Show Incoming SMS | `miscellaneous.isShowIncomingSMS` | POS | Shows the button for incoming SMS. |
| Use Full Background For Menu Items | `miscellaneous.isMenuItemFullBackground` | POS | Menu items get a full background color. |
| Hide Birthday Pop-up Notification | `miscellaneous.isHideBirthdayNotification` | POS | Hides the "HAPPY BIRTHDAY" popup for a customer. |
| Auto Hide Sales Report On Transactions | `miscellaneous.isAutoHideSalesReportOnTransactions` | POS | The "Transactions" tab of "Close Out" hides the sales report. It is meant for stores without the new close out flow, which hides it already. |
| Hide Main Layout Buttons | `miscellaneous.isHideMainLayoutButtons` | POS | Hides buttons of the main screen. The picture shows that these are the arrow buttons, and refresh stays. |
| Allow Check/Cash Recalculation | `miscPrinting.allowCheckCashRecalculation` | POS, server | Payroll recalculation offers "Check/Cash". Code: ON also changes how payroll splits check and cash, so it changes money. |
| Use New Close Out Flow | `miscellaneous.useNewCloseOutFlow` | POS | "Close Out" uses the new flow, with a number keypad on the right. |
| Week Starts On | `weekStartsOn` | POS, server | The first day of the week in calendars. The example in the manual, that Monday starts on Wednesday, is wrong. Code: The server takes its own one for the weeks of payroll and for weekly overtime. In the app, changing it in the answer works, tried on the web and on Android. |
| Ticket Start Number | `miscellaneous.ticketStartNumber` | POS | The number of the first ticket of each day. Code: With 100, the first ticket is 101. Each station counts alone. |
| Rounding Digits | `miscellaneous.roundingDigits` | Nobody | The decimals for commission, percentages and tip splits. Code: Does nothing. |
| Max Refund Allow | `miscellaneous.maxRefundAllow` | POS | The largest refund of one ticket. The picture shows "Refunds are limited to a maximum of $AMOUNT." Code: It includes tip and tax, and 0 refuses every refund. |
| View Dashboard Prior Days | `miscellaneous.viewDashboardPriorDays` | Nobody | How many past days the Dashboard can show. The author also writes "don't know" here. Code: Does nothing. |
| Notify DOB Prior Days | `miscellaneous.notifyDOBpriorDays` | Nobody | How many days before a birthday the app tells you. The author also writes "don't know" here. Code: Does nothing. |
| Tech Sort On Ticket Screen | `miscellaneous.techSortOnTicketScreen` | POS | The order of technicians in ticket screens: "Alphabet", "Clock In" (earliest first) or "Queue". |
| Closed Ticket Number Sort | `miscellaneous.closedTicketNumberSort` | POS, server | Closed tickets sort by number, ascending or descending. |
| Split Tip Options | `miscellaneous.splitTipOptions` | POS | How a tip is split at first: "None", "Percent Split" by service amount, or "Even Split" in equal parts. Code: A tip that is given for each service wins. |
| Customer Sort Order | `miscellaneous.customerSortOrder` | POS | Sorts customers by name or last visit, ascending or descending. |
| Default Tab On POS | `miscellaneous.defaultTabOnPOS` | POS | The tab that opens first: services, waiting list, closed tickets or turn details. |
| Customer Name Search Mode | `miscellaneous.customerNameSearchMode` | POS | A search matches any part of a name, or only its start. |
| Survey Review Target | `miscellaneous.surveyReviewTargets` | Server | A customer who rates 4 stars or more goes straight to Facebook or Google. Empty keeps the screen where the customer chooses. |
| Main Font Size | `companySalon.mainFontSize` | POS | The manual repeats the text of other settings here. Its picture shows it sizes the top buttons, such as "BALANCE". Code: The size of the main menu. **Customize** in the app changes it for the whole store. |
| Queue Font Size | `companySalon.queueFontSize` | POS | The manual repeats the text of other settings here. Its picture shows it sizes the technician names in the queue. Code: **Customize** in the app changes it for the whole store. |

## Advanced > Ticket

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Scan QR Code Open Ticket | `miscellaneous.isAllowScanQrOpenTicket` | POS | The ticket screen shows a QR icon, and a scanner can open a ticket by its code. The popup says "Scan the QR code on the ticket to process payment." |
| Enable Swipe Tab | `miscellaneous.isEnableSwipeTab` | POS on the web | Code: A swipe to the side changes the tab of the main screen. |
| Confirm Ticket Creation From Check-Ins | `miscellaneous.isConfirmTicketCreationFromCheckIn` | POS | A ticket from Check-In first asks "Are you sure you want to create ticket?". |
| Require Tech Before Work | `miscellaneous.isRequireTechBeforeWork` | POS | A technician must be picked before the second service starts. Code: The first service of a ticket does not ask. |
| Auto Start Timing On Ticket Create | `miscellaneous.autoStartTimingOnTicketCreate` | POS | A ticket without services starts timing when it is created. The manual says OFF waits for "Start", its picture still shows a time up to "Now". Code: Only as long as the ticket has no service. |
| Keep Last Selected Technician | `miscellaneous.useLastSelectedTech` | POS | A technician that you change for the second service is used for the next ones too. |
| Keep Assigned Tech | `miscellaneous.isKeepAssignedTech` | POS | A ticket from a check-in keeps the booked technicians, even when you pick another from the queue. Turn on "Show Check In Popup" of the Waiting List too. |
| Disable Back To Home On Print | `miscellaneous.isBackToHomeDisabledOnPrint` | POS | The screen stays after printing a work order. OFF goes back to the home page. |
| Show Next Appt | `employeeQueue.isShowNextAppt` | POS | Technician cards in the queue show the next appointment. |
| Show Next Appt Type | `employeeQueue.isShowNextApptType` | POS | The cards also show the type of that appointment. The manual lists Chosen Tech, Online and Any Tech, its picture shows "Misc". |
| Overtime Ticket Status | `miscellaneous.isShowOvertimeStatus` | POS | Needed, with "Show Overtime On Ticket Item", for the overtime mark. |
| Vertical Technician Queue Layout | `employeeQueue.useVerticalQueueLayout` | POS | The technician queue is vertical. |
| Split Ticket View by Technician | `miscellaneous.isShowSingleTicket` | POS | A ticket with several technicians shows once per technician, with the same number. |
| Skip Change Due Dialog | `miscellaneous.isSkipChangeDueDialog` | POS | Skips the "CHANGE DUE" popup. It still shows when the customer gave more than the total. |
| Restrict Employee Discount | `miscellaneous.isRestrictEmployeeDiscount` | Nobody | Code: Does nothing. |
| Auto Return to Queue | `miscellaneous.isAutoDoneOnDuration` | POS | A ticket from an appointment or waiting list starts by itself. After its duration a service is done, the technician returns to the queue, and the next one starts. Code: The app looks every 30 seconds while the ticket is open. |
| Show Overtime On Ticket Item | `miscellaneous.isShowOvertimeOnTicketItem` | POS | Code: The same switch as "Show Overtime On Ticket Item" under Ticket. Changing one changes both. |
| Sum Service Duration | `miscellaneous.isSumDuration` | POS | Two services that start together count down the sum of their durations. Code: OFF takes the service that started first. |
| Keep Create Time | `miscellaneous.isKeepCreateTime` | POS | A done ticket shows when it was created and when its last service ended. Inside, each service shows when it was added and done. |
| Enable Referral Program | `miscellaneous.isReferralProgramEnabled` | Not found | Not in the manual |
| Ticket Draft | `miscellaneous.isTicketDraft` | POS | Starting a ticket starts only its first service. Also set "Auto Set After Save/Hold Ticket" to Waiting. Code: Opening a waiting customer or an appointment makes only a draft. START or PAY makes the ticket. |
| Allow Uncombine Ticket | `miscellaneous.isAllowUncombineTicket` | POS | Combined tickets can be split again with "UNCOMBINE", if they have no payment. |
| Blank Ticket Draft | `miscellaneous.isBlankTicketDraft` | POS | A new ticket without services is removed when you cancel it. Code: An empty ticket gets its number only when it is saved. |
| Auto Clock In On Ticket | `miscellaneous.isAutoClockInOnTicket` | POS | Code: A ticket from the waiting list clocks its technician in. OFF shows an error for a technician who is not clocked in. |
| Tip Guide Based On Subtotal | `miscellaneous.tipGuideBasedOnTotalTicket` | POS, server | The tip guide of the Check Out app counts from price minus discounts, without tax. OFF counts from the total on the terminal. |
| Split Tip With Zero Amount | `miscellaneous.splitTipForceZero` | POS | An equal tip split also includes services with a price of zero. Code: Only for an equal split. |
| Skip Confirm Adjust Tip | `miscellaneous.skipConfirmAdjustTip` | POS | Adjusting a tip opens the tip screen at once. OFF first shows "The current tip amount is:" with "ADJUST TIP". |
| Skip Adjust Tip Screen | `miscellaneous.skipScreenAdjust` | POS | Skips the tip adjust screen when the terminal has tips off and no tip prompt. The author also writes "don't know" here. |
| Prefill Tip | `miscellaneous.isPrefillTip` | POS | Meant to stop staff from losing the first tip by adjusting it to zero. |
| Multiple Discounts | `isEnableMultiDiscount` | POS | A ticket or item takes several discounts, counted from top to bottom. OFF takes one. |
| Hide Discount Commission | `isHideDiscountCommission` | POS | The discount list does not ask who absorbs the discount. |
| Allow Manual Cash Discount Changes | `miscellaneous.allowManualCashDiscountChange` | POS | A trash icon removes or adds the cash discount fee. |
| Auto Apply Discount Commission | `miscellaneous.isAutoApplyDiscountCommission` | POS | Each discount item gets a default for who absorbs it: technician, owner or a percentage. The ticket applies it by itself, and you can still change it. |
| Apply Discount After Loyalty | `miscellaneous.isDiscountAfterLoyalty` | POS, server | A percentage discount on the ticket counts after the loyalty points are used. Code: A ticket keeps the value from the moment it was created. |
| Tip Input By Cent | `miscellaneous.isTipInputByCent` | POS | Code: The number pad for a tip counts in cents: 12 is $0.12. OFF: 12 is $12. |
| Show Notes In Ticket | `miscellaneous.isShowNotesInTicket` | POS, server | Shows the service note under the service name. The manual says on the Tickets screen, its picture shows the receipt preview. Code: It is for the receipt, not for the screen of the ticket. |
| Show Service Note | `miscellaneous.isShowServiceNote` | POS | The customer history shows service notes. |
| Horizontal Ticket Layout | `miscellaneous.isTicketViewHorizontal` | Blue | Blue only: the categories are horizontal, not vertical. |
| Show Closed Ticket Summary | `companySalon.isShowClosedTicketSummary` | POS | A row of totals shows under the closed tickets. Code: "Show Checked Out Summary" is the same switch. |
| Show Paid Ticket Summary | `companySalon.isShowPaidTicketSummary` | POS | A row of totals shows under the ticket payments. |
| Hold To View Ticket Details | `miscellaneous.enableHoldViewTicketDetails` | POS | Press and hold a ticket to see its details. |
| Hide Card Value Gift Card | `miscellaneous.isHideCardValueGiftCard` | POS | Hides "CARD VALUE" of a gift card. |
| Show Technician Color Indicator | `miscellaneous.isShowTechnicianColor` | POS | The ticket view shows a color for each technician. |
| Show Link Appointment | `miscellaneous.isEnableLinkApptDeposit` | POS | Picking a customer on a new ticket offers their appointments to link. |
| Require Deposit To Link Appointment | `miscellaneous.isNotRequireDeposit` | POS | With "Show Link Appointment" on, only appointments with a deposit can be linked. |
| Disable Skip CheckOut Process | `miscellaneous.isAllowSkipCheckOutProcess` | POS | The signature pad cannot skip any checkout step. Code: It is the cashier who cannot leave the checkout while the signature pad works. The name inside is misleading, but on is still `true` there. |
| Manual Close Ticket (Only Blue Version) | `miscellaneous.isManualCloseTicket` | Blue | Blue only: a paid ticket stays open until you close it. |
| Disable Drawer Permission On Cash | `miscellaneous.disableDrawerOnCash` | POS | The manual says the drawer opens only if the main technician has that permission, and OFF opens it without a check. The label says the opposite. Code: ON checks the permission, as the manual says. |
| Hide Unlock Station | `miscellaneous.isHideUnlockStation` | POS | A ticket locked by another station shows "Ticket Is Locked By Station #NUMBER." and cannot be viewed. OFF greys it out, with a button to unlock it. |
| Show Notification When No Tip | `miscellaneous.isSkipPaymentWhenNoTip` | POS | Checkout shows "No tip has been added." or "The customer has already tipped in cash." The manual ties this to the signature pad. |
| Show Enter Link Customer | `miscellaneous.isShowEnterLinkCustomer` | POS | Checkout shows an Enter button to link a customer. The "Link Customer To Ticket" feature must be on. Code: The button is on the signature pad. |
| Require Tender Amount For Cash Payments | `miscellaneous.isRequireCashTender` | POS | A cash payment needs the tender amount first. The picture shows "Please input tender amount." Code: Also for Cash App, Venmo, Zelle and Check. |
| Group Ticket Items By Technician | `miscellaneous.isGroupItemsByTechnician` | POS | Code: A ticket with several technicians groups its services by technician. |
| Signature Pad Auto Process | `miscellaneous.isSignatureAutoProcess` | POS | The ticket closes after signing, without "VERIFY SIGNATURE". The manual says it closes, its picture shows the ticket still open. |
| Show Survey Confirm | `miscellaneous.isConfirmSendSurvey` | Blue | Blue only: closing a ticket asks whether to send a survey. |
| Hide All Ticket Status In Ticket View | `miscellaneous.hideAllStatusTicket` | POS | Code: Hides the marks W, S and D next to the services of a ticket. The status itself stays. |
| Apply Sort By Status | `miscellaneous.applySortByStatus` | POS | Tickets sort by the set order of statuses. |
| Allow Tip Receptionist | `miscellaneous.isAllowNonCashTipOther` | POS on the web | Code: "Split Tip" can give a part of a tip by card to a receptionist who is clocked in. |
| Sort Tickets After Combine | `miscellaneous.sortCombineTicketOption` | POS, server | Sorts tickets after a combine, by ticket number or alphabet. The main ticket is last. Code: It sorts the services of the combined ticket, by nickname of the technician or as they were. |
| Font Size in Ticket | `companySalon.fontSizeInTicket` | Blue | The manual says it sizes the technician name on tickets, like the next row. Item names are 3px bigger than this value. |
| Technician Font Size | `companySalon.technicianFontSize` | POS | The size of technician names on tickets. Code: **Customize** in the app changes it for the whole store. |
| Auto Set After Save/Hold Ticket | `miscellaneous.autoSetStatusTicket` | POS | The status that a ticket gets on save or hold: Done, Waiting or In Service. Code: Only services that are still waiting get it. |
| Hide Ticket Status On Main Screen | `miscellaneous.hideStatusOnMain` | POS | Picks statuses that the main screen does not show: None, Done, Waiting or In Service. |

## Advanced > Tech App

The tech app is the app for technicians, which the manual calls Galaxy Me.

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Show Customer On Ticket | `miscPrinting.isShowCustomerOnPaid` | POS | Code: The slip "Service Paid" shows the customer. It is the same switch as "Show Customer" under Printing. |
| Show Service Paid Deductions | `miscPrinting.isShowServicePadDeductions` | Nobody | Tickets in the tech app show service deductions. Code: Does nothing. |
| Show Work Order In Service | `miscellaneous.isShowWorkOrderInservice` | Server | The tech app shows tickets that are still in service. |
| Receive Notify When Check-In Appointment | `miscellaneous.isReceiveNotifyWhenCheckInAppt` | Server | The manual only names it. Its picture shows a "Check-in Appointment" notification. Code: Needs "Notify New Appt to TECH APP" under Email & SMS. |
| Show Cash Received Work Order | `miscellaneous.isShowCashReceivedWorkOrder` | Server | Tickets in the tech app show "Cash Received". |
| Hide Service Commission | `miscellaneous.techAppHideServiceCommission` | Server | Payroll in the tech app hides the service commission. |
| Hide Net Non-Cash Tip | `miscellaneous.techAppHideNetNonCashTip` | Server | Payroll in the tech app hides the net non-cash tip. |
| Hide Pay 1 | `miscellaneous.techAppHidePay1` | Server | Hides Pay 1 in the payroll of the tech app, the part by check, see [payroll](features/payroll.md#pay-1-and-pay-2). |
| Hide Pay 2 | `miscellaneous.techAppHidePay2` | Server | Hides Pay 2 in the payroll of the tech app, the part in cash, see [payroll](features/payroll.md#pay-1-and-pay-2). |
| Hide Daily Net Comm | `miscellaneous.techAppHideDailyNetComm` | Server | Code: Payroll in the tech app hides the daily net commission. |
| Hide Daily NC Tip | `miscellaneous.techAppHideDailyNcTip` | Server | Payroll in the tech app hides the daily non-cash tip. |
| Hide Customer Detail For Tech | `miscellaneous.hideCustomerDetailForTech` | Tech app? | Hides customer history, so a technician does not see the appointments of others. Hidden parts show "***". |
| Receive Notify When Cancel Appointment | `miscellaneous.isReceiveNotifyWhenCancelAppt` | Server | A cancel on the POS or online notifies the technician. The picture titles it "Updated - Appointment". |
| Pin Switch Store To Top | `miscellaneous.isMoveIconSwitchStoreToTop` | Tech app? | The button to switch stores is at the top, and OFF puts it at the bottom. The technician needs access to the stores. |
| Hide Bell Icon | `miscellaneous.isHideBellIcon` | Tech app? | Hides the bell icon at the top right of the home screen. |
| View All Services in Appointments | `miscellaneous.isViewAllServicesInAppt` | Server | A technician also sees the services of other technicians on a shared appointment. |
| Combine Services By Appointment In List View | `miscellaneous.isCombineApptServicesInListView` | Tech app? | The list joins appointments that follow each other, start together or are one group. |
| Hide Customer Phone | `miscellaneous.isHideCustomerPhoneTechApp` | Tech app? | Hides the phone number of the customer. |
| Hide Clock In/Out Close Out | `miscellaneous.isHideClockInOutCloseOut` | Server | The technician report hides clock in and clock out. |
| Hide Earnings Today | `miscellaneous.isHideEarningTodayTechApp` | Tech app? | Hides the earnings of today. |
| Allow Tech Receive Notify Review | `miscellaneous.isTechReceiveNotifyReview` | Server | The manual only names it. Code: Technicians get a notification for a new review. |
| Tech Receive Review Notify Only For Own Tickets | `miscellaneous.isTechReceiveOwnTicketReviewOnly` | Server | The manual only names it. Code: Technicians see only reviews of their own tickets. |
| Allow technician to view receipt on Review | `miscellaneous.isAllowTechViewReceiptOnReview` | Not found | Not in the manual |
| Allow Owner Receive Notify Review | `miscellaneous.isTurnOnNotifyReviewForOwner` | Server | The manual only names it. Code: The owner gets a notification for a new review. |
| Hide Confirm Email/SMS | `miscellaneous.hideConfirmEmailSMS` | Tech app? | The manual only names it. Its pictures show a status menu without "SMS Confirmed" and "Email Confirmed" at ON. |
| Manual Send Notify Tech | `miscellaneous.isManualSendNotifyTech` | Server | An appointment gets a "Notify Tech" action to tell the technician. Code: Saving an appointment then notifies no technician by itself. |
| Prevent Sending Notification When Editing Appointment | `miscellaneous.isPreventSendNotifyEditAppt` | Server | Editing an appointment sends no notification. |
| Hide Appointment Notes | `miscellaneous.isHideApptNoteTechApp` | Tech app? | Code: By its label, hides the notes of an appointment. |
| Hide Customer Notes | `miscellaneous.isHideCustomerNoteTechApp` | Tech app? | Code: By its label, hides the notes about a customer. |
| Allow Tech to Receive Ticket Notifications | `miscellaneous.isTechReceiveNotifyTicket` | Server | A technician is notified when the POS creates a ticket for them. The picture shows "New Service Assigned". |
| Hide Non-Request Appointments | `miscellaneous.isHideNonRequestAppointment` | Server | With the next switch also on, the app does not show "any tech" appointments. Code: It works alone, and hides only the appointments. |
| Turn Off Notifications For Non-Request Appointments | `miscellaneous.isTurnOffNotifyForNonRequestAppt` | Server | With the switch above also on, the app sends no notifications for "any tech" appointments. Code: It works alone, and also stops a notification that somebody sends by hand. |
| Show Daily Professional Fee Label On Payroll | `miscPrinting.isLabelDailyServicesFee` | Server | Payroll shows the daily professional fee. Code: Only the words change, from "Daily Maintenance Fee" to "Daily Professional Fee". |
| Show Tip & Cash Received On Payroll Preview | `miscellaneous.isShowTipCashReceivedPayrollPreview` | Server | Code: The payroll summary in the tech app gets the columns Tip and Cash. |
| Hide Summary | `miscellaneous.isHideSummary` | Tech app? | Code: By its label, hides the summary. |
| Show Payment Details On Tickets | `miscellaneous.isShowPaymentDetailsTechApp` | Server | Code: A closed ticket in the tech app shows how it was paid. |
| Show Ticket Tip | not seen | Not found | Shows the tip of each ticket, and the manual says it moved to the "Mobile Access" tab of an employee. Its pictures highlight the customer name, not the tip. |
| Hide Products Commission | `miscellaneous.hideTechAppProductCommission` | Server | Hides the product commission on payroll. Code: Only in the tech app, for nobody, all, technicians or the owner. |
| Hide Tax Withheld On Cash | `miscellaneous.hideTechAppTaxWithheldOnCash` | Server | Hides the tax withheld on cash on payroll. Code: Only in the tech app, for nobody, all, technicians or the owner. |

## Required Passwords

The manual explains only some of these, on its page about permissions and on its page about creating tickets.
When the switch is on, the POS asks for a password, and the technician of that password needs the permission.
Without the permission, the manual says the app shows "Technician not found or does not have permission".
Its picture shows "Technician not found or not have permission".

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Cancel Appointment | `requiredLogon.isEnforceLogonCancelAppt` | Nobody | Code: Does nothing. |
| Quick Sale | `requiredLogon.isEnforceLogonForFastSale` | POS | The manual only says: with no password here, the default "Quick Sale" employee must be clocked in to create a ticket. Code: ON asks for a PIN. |
| Refund | `requiredLogon.isEnforceLogonForRefund` | POS, server | Code: A refund always asks for a PIN with the permission for it. OFF uses the default employee for refunds. |
| Appointment | `requiredLogon.isEnforceLogonForAppointment` | POS | Opening the appointment book asks for a password. |
| Waiting List | `requiredLogon.isEnforceLogonForWaitingList` | POS | Opening the waiting list asks for a password. The manual calls this switch "Waiting". |
| Add Waiting | `requiredLogon.isEnforceLogonForAddWaiting` | POS | Adding a customer with "WAIT" asks for a password. |
| Open Ticket | `requiredLogon.isEnforceLogonToOpenTicket` | POS | Opening a ticket in progress asks for a password. |
| Void Ticket | `requiredLogon.isEnforceLogonForVoidTicketOrItems` | POS | Code: Voiding a ticket, or several items at once, always asks for a PIN. OFF asks only when the employee of the ticket may not do it. |
| Void Items | `requiredLogon.isEnforceLogonForVoidItems` | POS | Code: Voiding one item always asks for a PIN. OFF asks only when the employee of the ticket may not do it. |
| Turn Detail | `requiredLogon.isEnforceLogonForTurnDetail` | POS | Opening the turn details asks for a password. |
| View Turn Receipt | `requiredLogon.isEnforceViewTurnReceipt` | POS | Code: In the turn details, technicians open only their own receipts, and admins all of them. |
| Manual Cash Drawer | `requiredLogon.isEnforceLogonForManualCashDrawer` | POS | Code: Opening the cash drawer by hand asks for a PIN. |
| Adjust Turn | `requiredLogon.isEnforceAdjustTurn` | Nobody | Code: Does nothing: Adjust Turn in the menu always asks for a PIN. |
| Add/Remove Late Turn | `requiredLogon.isEnforceAddRemoveLateTurn` | POS | Code: Adding or removing a late turn in the turn details asks for a PIN. The menu always asks. |
| Change Discount Commission Type | `requiredLogon.isEnforceChangeDiscountCommissionType` | POS | Code: Changing who pays for a discount always asks for a PIN. OFF asks only when the employee of the ticket may not do it. |
| Closed Ticket | `requiredLogon.isEnforceCloseTicket` | POS | Opening the closed tickets asks for a password. The manual calls this switch "Close Ticket". Code: It is about seeing the list, not about closing a ticket. |
| Cash Payment | `requiredLogon.isEnforceForCashPayment` | POS | A cash payment asks for a password. |
| Reopen Ticket | `requiredLogon.isEnforceForReopenTicket` | POS | Reopening a closed ticket asks for a password. |
| Create Ticket | `requiredLogon.isEnforceForCreateTicket` | POS | Code: Creating a ticket asks for a PIN, also from an appointment, the waiting list and a QR code. |
| Skip Link Customer | `requiredLogon.isSkipLinkCustomer` | POS | Code: ON asks for a PIN before somebody skips linking a customer. It does not skip the step by itself. |
| Skip Link Appt | `requiredLogon.isSkipLinkDepositAppt` | POS | Code: ON asks for a PIN before somebody skips linking an appointment with a deposit. |
| Technician View Report | `requiredLogon.isEnforceViewTechnicianReport` | POS | Code: The report of a technician asks for a PIN, when that employee has this set too. |
| Skip Waiting Customer | `requiredLogon.isSkipWaitingCustomer` | POS | Code: ON asks for a PIN before SKIP in the window with the waiting customers. Needs "Show Check In Popup". |
| View Customer Detail | `requiredLogon.isEnforceLogonForCustomerDetail` | POS on the web | Code: The details of a customer need the permission, and ask for a PIN without it. |

## Waiting List

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Select Checked-in Customer | `waitingList.isUseRequestedTech` | Nobody | Code: Does nothing. |
| Service Hint | `waitingList.isShowServiceHint` | POS | Code: A ticket from a waiting customer gets a button "?" with the categories that the customer chose. |
| Ticket Number | `waitingList.isShowTicketNumber` | POS | Code: The list shows the column Ticket Number. |
| Technician | `waitingList.isShowTechnician` | POS | Code: The list shows the column Technician. |
| Remove Paid Customers | `waitingList.isRemovePaidItems` | POS, server | Code: Customers who paid leave the list. |
| Appt Time | `waitingList.isShowApptTime` | POS | Code: The column Time also shows the time of the appointment. |
| Show Status# on CHECK-INS | `waitingList.isShowQueueNumber` | Blue | Code: Blue only: shows the number of the customer. |
| Show Check In Popup | `waitingList.isShowCheckInPopup` | POS | The manual only says to turn it on together with "Keep Assigned Tech". Code: A tap on a technician shows the waiting customers first, as long as one has no ticket. |
| Show Customer Note | `waitingList.isShowCustomerNote` | POS | Code: A customer with a note gets an icon that opens it. |
| Show Phone | `waitingList.isShowPhone` | POS, server | Code: The list shows phone numbers, masked for people without the permission. |
| Enable Check In Reward | `waitingList.isEnableCheckInReward` | POS, server | Code: The list gets "Check In Reward", and the server gives points for a check-in without a ticket. |
| Highlight Paid Waiting | `waitingList.isHighlightPaidWaiting` | POS | Code: Marks customers who paid. Needs "Remove Paid Customers" off. |
| Create Ticket By QR | `waitingList.isCreateTicketByQR` | POS | Code: The check-in slip gets a QR code that creates the ticket. |
| Show Phone On Print | `waitingList.isShowCustomerOnPrinting` | POS | Code: The check-in slip shows the phone number. Needs "Show Phone". |
| Display Appt Type (Technician Name) | `waitingList.isDisplayApptType` | POS | Code: The list shows the type of the appointment, and "Next Available" for a customer with an Any Tech one. |
| Allow Select Same Category/Service Items | `waitingList.allowSelectSameCategory` | POS | Code: A customer can have the same service twice. OFF changes the technician of the first one. |
| Allow Edit Waiting Status | `waitingList.allowEditWaitingStatus` | POS | Code: The actions of a row can change its status by hand. |
| Allow View Waiting | `waitingList.allowViewWaiting` | Nobody | Code: Does nothing. |
| Allow Edit Service Duration (BLUE Version) | `waitingList.allowEditServiceDuration` | Server | Code: The server keeps a changed duration. OFF sets it back to the one of the service. |
| Change Waiting List Allow Update Ticket | `waitingList.isUpdateTicketWhenWaitingListChange` | POS | Code: A customer with a ticket can still be changed in the list, and the ticket follows. Turns "Update Appt When Ticket Changes" off in the portal. |
| Open Create Appt Page When Making an Appt | `waitingList.openCreateApptFromMaking` | POS | Code: "Make Appt" opens the full form for an appointment. OFF uses the quick one. |
| Create Ticket Blank | `waitingList.isDontCreateItems` | POS | Code: Adds "Create Blank Ticket", a ticket without the booked services. |
| Highlight Done Waiting | `waitingList.isHighlightDoneWaiting` | POS | Code: Marks customers with the status Done. |
| Keep Any Tech On Waiting List | `waitingList.isKeepTechnicianNextAvailable` | POS, server | Code: The list keeps "Any Tech" after the ticket is made. OFF shows the technician of the ticket. |
| Hide Customer Name For Any Tech Appt | `waitingList.isHideCustomerNameNonRequest` | POS | Code: Name and phone of a customer from an Any Tech appointment show as "********". |
| Business Policy | `waitingList.isShowPolicy` | Check-in | Code: The check-in device shows the policy of the store after the phone number. |
| Waitlist # (Auto Prompt Wait List Number) | `waitingList.isAutoPromptWaitListNumber` | POS | Code: The check-in window opens the number pad. OFF shows the list of customers. Needs "Show Check In Popup". |
| Ask Customer for Phone# When Pay Ticket | `waitingList.isAskCustomerForPhone` | POS | The manual only names its group, "Link Customer To Ticket", which "Show Enter Link Customer" needs. Code: PAY on a ticket without a customer opens "Link Customer". The portal turns "Show Check In Popup" off then. |

## Email & SMS

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Notify New Appt to TECH APP | `emailSMS.isNotifyNewApptToGalaxyme` | Server | The tech app tells the technician and the owner about new and changed appointments. Check-ins need it too. |
| Allow multi-store owners to receive appointment notifications | `emailSMS.isNotifyMultiStoreOwnerAppt` | Server | Owners of linked stores get these notifications too. |
| Notify New Online Appt On POS Dashboard | `emailSMS.isNotifyNewOnlineApptOnPOS` | POS | The app counts online appointments that wait for a yes, and opens their list with the book. Turns "Auto-Confirm Online Appt" off in the portal. |
| Online Appt OTP Verify | `emailSMS.isVerifyOnlinePhone` | Server | Online customers prove their phone with a code, see [the captcha](features/booking-online.md#the-captcha). |
| Hide Service Duration On Confirmation | `emailSMS.isServiceDurationHiddenOnConfirm` | Customer page | The page behind the link in the message hides the minutes of a service. |
| Mark Edited Appt As Updated On TECH APP | `emailSMS.isNotifyEditApptToGalaxyme` | Server | The notification for a changed appointment says "was updated". OFF still sends one, with the words for a new appointment. |
| Show Next Available Instead Of Technician Name On Confirmation | `emailSMS.isShowNextAvailableOnConfirm` | Customer page | That page says "Next Available" instead of a name, for online bookings and Any Tech. |
| Notify New Appt to Owner's Phone | `emailSMS.isNotifyOwnerNewAppt` | Server | The owner gets a text message for a new appointment. "Notify Owner For" chooses all or only online ones. |
| Notify New Appt to Tech's Phone | `emailSMS.isNotifyTechNewAppt` | Server | Each technician of a new appointment gets a text message. |
| Hide Service Price On Confirmation | `emailSMS.isServicePriceHiddenOnConfirm` | Customer page | That page hides the prices. |
| Hide Technician Name On Confirmation | `emailSMS.isTechnicianNameHiddenOnConfirm` | Customer page | That page hides the technicians. |
| SMS Customer After Received Appt | `emailSMS.isTextCustomerAfterMaking` | Server | A new appointment in the app sends the text message "received". |
| Email Customer After Making Appt | `emailSMS.isEmailCustomerAfterMaking` | Server | The same by email. |
| Auto Confirm Appt | `emailSMS.isAutoConfirm` | POS | A new appointment in the app gets the confirm status SMS, or Email. It sends nothing by itself. |
| SMS Customer After Auto Confirm Appt | `emailSMS.isSmsAfterAutoConfirm` | POS, server | A new appointment in the app that confirms itself sends the text message "confirmed". |
| Email Customer After Auto Confirm Appt | `emailSMS.isEmailAfterAutoConfirm` | POS, server | The same by email. The confirm status is then Email. |
| SMS Customer For Received Appt | `emailSMS.isTextCustomerOnlineAfterMaking` | Server | A new online booking sends the text message "received". |
| Email Customer After Making Online Appt | `emailSMS.isEmailCustomerOnlineAfterMaking` | Server | The same by email. |
| Auto-Confirm Online Appt | `emailSMS.isAutoConfirmOnline` | Server | An online booking is confirmed at once. OFF waits for the staff. |
| SMS Customer After Auto-Confirm Online Appt | `emailSMS.isTextCustomerAfterAutoConfirm` | Server | An online booking that confirms itself sends the text message "confirmed". |
| Email Customer After Auto-Confirm Online Appt | `emailSMS.isEmailCustomerAfterAutoConfirm` | Server | The same by email. |
| Send Reminder for Online Appt Without Confirmation | `emailSMS.isIncludeOnlineAppts` | Server | The reminder also goes out for online bookings that nobody has confirmed. |
| SMS Customer After Confirmed Appt | `emailSMS.isTextCustomerAfterConfirm` | Server | Confirming an appointment by hand sends the text message "confirmed", also for one from the app. |
| SMS Customer After Canceled Appt | `emailSMS.isTextCustomerAfterCancel` | Server | A cancelled appointment sends a text message, also one from the app. |
| Email Customer After Confirm Appointment | `emailSMS.isEmailCustomerAfterConfirm` | Server | Confirming by hand sends the email "confirmed". |
| Email Customer After Cancel Appointment | `emailSMS.isEmailCustomerAfterCancel` | Server | A cancelled appointment sends an email. |
| Show Opt to Cancel/Confirm Appointment | `emailSMS.isShowApptReminderOnlineOptions` | Customer page | The page behind the link lets the customer confirm or cancel. |
| Notify On POS Dashboard | `emailSMS.isNotifyOnlineGiftCardOnPOS` | Server | The server tells the app that somebody bought a gift card online. The code of the app seems to ignore it. |
| SMS Owner After GC Purchased | `emailSMS.isNotifyOnlineGiftCardBySMS` | Server | The owner gets a text message for it. |
| Email Owner After GC Purchased | `emailSMS.isNotifyOnlineGiftCardByEmail` | Server | The owner gets an email for it. |

## Company Profile

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Auto Reset | `isAutoReset` | Nobody | Does nothing. The business day always changes at "Reset Time". |
| Allow Payroll Payment Via Paya ACH | `companySalon.allowPayrollPaymentViaPayaAch` | POS, server | Payroll can pay wages through Paya ACH. OFF hides the button, and the server refuses it. |
| Business hours, Monday to Sunday | `businessHours.isMon` to `isSun` | POS, server | The store is open that day. OFF refuses a check-in, and the book says outside the hours. Online booking has its own hours. |
| Online hours, Monday to Sunday | `onlineHours.isMon` to `isSun` | Server | Customers can book online for that day. |
| Block NoShow Customer Check In | `checkInProfile.isBlockNoShowCustomerCheckIn` | Check-in | Refuses a check-in after too many missed appointments, "Limit NoShow Check In". |
| Show Customer BirthDay | `checkInProfile.isShowBirthDay` | Check-in | "Happy Birthday" at the check-in. "BirthDay Mode" says when. |
| Check-in Audio Announcement | `checkInProfile.isCheckInAudioEnabled` | Nobody | Does nothing. |

## Check In Online > Workstation

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Attached | `checkInProfile.isPrintAttached` | Check-in | Prints a slip after a check-in. |
| Full Name | `checkInProfile.isGetFirstName` | Check-in | A new customer is asked for the name. Only the first name is required. |
| DOB | `checkInProfile.isGetDob` | Check-in | A new customer is asked for the birthday. |
| Email Address | `checkInProfile.isGetEmail` | Check-in | A new customer is asked for the email. With this one, Full Name and DOB off, a phone number is enough. |
| Points Balance | `checkInProfile.isShowPointBalance` | Check-in | The last screen shows the loyalty points. |
| Choose Category | `checkInProfile.isCategory` | Check-in | The customer chooses a category. OFF also skips service and technician. |
| Choose Service(s) | `checkInProfile.isShowService` | Check-in | The customer chooses a service in the category. Not with "Select Multiple Categories". |
| Choose Technician | `checkInProfile.isTech` | Check-in | The customer chooses a technician. OFF takes Next Available. Needs "Choose Category". |
| Get Log | `checkInProfile.isGetLog` | Nobody | Does nothing. |
| Show Store Name | `checkInProfile.isShowStoreName` | Check-in | The first screen shows the name of the store. |
| Show Company Logo | `checkInProfile.isShowCompanyLogo` | Check-in | The first screen shows a logo. It is the one of the software, not of the store. |
| Show Service Price | `checkInProfile.isShowServicePrice` | Check-in | Shows prices when the customer chooses a service. |
| Show Service Duration | `checkInProfile.isShowServiceDuration` | Check-in | Shows minutes when the customer chooses a service. |
| Select Multiple Categories | `checkInProfile.isSelectMultiCategory` | Check-in | The customer can choose several categories. |
| Select Multiple Technicians | `checkInProfile.isSelectMultiTech` | Check-in | One technician for each category. OFF takes one for all. |
| All In One | `checkInProfile.isAllInOne` | Check-in | The app is not told about the check-in, so it prints no slip, and its list follows later. |
| Confirm Existing Appt Only | `checkInProfile.isConfirmExistingApptOnly` | Check-in | The screen with the appointment offers only OK. OFF offers Yes and No. |
| New Customer Any Tech Only | `checkInProfile.isNewCustomerAnyTechOnly` | Check-in | A new customer cannot choose a technician. |
| Hide Reward Value | `checkInProfile.isHideRewardValue` | Check-in | The last screen shows the points without their value in money. |
| Hide Technician Name | `checkInProfile.isHideTechnicianName` | Check-in | The screen with the appointment hides the technicians. |
| Require Enter Address | `checkInProfile.isRequireEnterAddress` | Check-in | A new customer is asked for the address. |
| Allow Skip Enter Address | `checkInProfile.isAllowSkipEnterAddress` | Check-in | That question can be skipped. |
| Hide Skip Button | `checkInProfile.isHideSkipButton` | Check-in | No SKIP when choosing category, service and technician. |
| Show Ask First Name | `checkInProfile.isShowEnterFirstName` | Check-in | Asks a known customer without a name for it. |
| Show Membership | `checkInProfile.isShowMembership` | Check-in | The last screen shows the memberships. |
| Hide Sign Up Loyalty Title | `checkInProfile.isHideSignUpLoyaltyTitle` | Check-in | Hides the invitation to the loyalty program in the form for a new customer. |
| Auto Done After Select Service | `checkInProfile.isAutoDoneAfterSelectService` | Check-in | Goes on by itself after the choice of a service. |

## Gift Setup

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Keyboard for Gift Card | `giftCardInfo.isKeyboardForGiftCard` | Nobody | Does nothing. |
| Manual Entry | `giftCardInfo.isManualEntry` | Nobody | Does nothing: a number can always be typed. |
| Track 1 | `giftCardInfo.isTrack1` | POS | A swiped card takes its number from track 1. One track must be on. Membership cards use it too. |
| Track 2 | `giftCardInfo.isTrack2` | POS | The same for track 2. |
| Track 3 | `giftCardInfo.isTrack3` | POS | The same for track 3. |

## Printing > Appointment

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Print Customer | `miscPrinting.isPrintCustomerInAppointment` | POS, server | The slip of an appointment shows the customer. |
| Print Phone | `miscPrinting.isPrintPhoneInAppointment` | POS, server | It shows the phone number. |
| Appointment Receipt Other View | `miscPrinting.isApptReceiptAltView` | POS, server | Another layout, one line for each detail. |

## Printing > Customer

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Disable Print Before Payment | `miscPrinting.isDisablePrintBeforePayment` | POS | PRINT RECEIPT is off until something is paid. |
| Show Original Price For Item | `miscPrinting.showOriginalPriceForItem` | POS on the web | Each line shows the price without the cash discount. |
| Show Total Original Price | `miscPrinting.isShowTotalOriginalPrice` | Server | The receipt gets "Total S&P (Original)". |
| Hide Tip In Itemized Receipt | `miscPrinting.hideTipInItemizedReceipt` | Server | The receipt hides the tip. |
| Hide Tip Guide Itemized Receipt | `miscPrinting.hideTipGuideInItemizedReceipt` | Server | The receipt hides the tip guide. |
| Use Same Tip Guide For Receipts | `miscPrinting.useSameTipGuideForReceipts` | POS | The tip guide of the card slip counts from the whole ticket. OFF counts from this payment. |
| Loyalty Balance | `miscPrinting.isPrintLoyaltyBalance` | POS on the web | The receipt shows the points. |
| Show Signature Box In Itemized Receipt | `miscPrinting.showSignatureBoxInItemizedReceipt` | POS | One more receipt with a box to sign, for a payment by card. |
| CC Payment with Itemized Receipt | `miscPrinting.isPrintCCSlipOnReceipt` | POS | Receipt and card slip on one paper. |
| Show Tip Guide On CCSlips Receipt | `miscPrinting.showTipOnCCSlipsReceipt` | POS, server | The card slip shows the tip guide, only for credit cards. |
| Show Employee On CC Slips | `miscPrinting.isShowEmployeeOnCCSlips` | POS | The card slip shows the technician. |
| Hide Cash Price On CC Slips Receipt | `miscPrinting.isHideCashPriceOnCCSlipsReceipt` | Server | The card slip hides CASH PRICE. |
| Expand Row Spacing On CC Slips Receipt | `miscPrinting.isExpandRowSpacingOnCCSlipsReceipt` | Server | The card slip has more room to write tip and total. |
| Consolidate Amount On CCSlips | `miscPrinting.consolidateAmountOnCCSlips` | Server | The card slip shows one AMOUNT, without subtotal, tax and cash price. |
| Send Receipt When Close Ticket | `miscPrinting.sendReceiptWhenCloseTicket` | POS | The window CHANGE DUE offers to send the receipt. The POS profile must be set to ask about printing. |
| Show Retention Type Customer | `miscPrinting.isShowRetentionTypeCustomer` | Server | The receipt shows the type of the appointment behind the customer. |

## Printing > Employees

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Individual Employee Slips | `miscPrinting.isPrintSeparateSlip` | POS, server | One service order for each technician. OFF prints one for all. |
| Hide QR Code On The Receipt | `miscPrinting.isHideQRCodeReceipt` | POS, server | The service order has no QR code. It is not about the receipt. |
| Hide Ticket Total Tip | `miscPrinting.isHideTicketTotalTip` | POS, server | "Service Paid" hides the tip of the whole ticket. |
| Show Customer | `miscPrinting.isShowCustomerOnPaid` | POS | "Service Paid" shows the customer. |
| Show Payment Details | `miscPrinting.isShowPaymentOnPaid` | POS | "Service Paid" shows the payments. |
| Show Service Deductions | `miscPrinting.isShowServiceDeductions` | POS | "Service Paid" shows the deductions. |
| Print Gift Card | `miscPrinting.shouldPrintGiftCards` | POS | Closing a ticket with a new gift card prints it. |
| Hide Last Used Amount | `miscPrinting.isHideLastUsedAmount` | POS | The balance slip of a gift card hides the last amount. |
| Technician Report (Auto Print After Clock Out) | `miscPrinting.isPrintEmployeeSaleOnClockOut` | POS | A clock-out prints the report of the technician. |
| Timesheet | `miscPrinting.isPrintClockInOutTime` | Nobody | Does nothing. |
| Sales by Payment Type | `miscPrinting.isPrintSalesByType` | Nobody | Does nothing. "Show Sales by Type on Technician Report" does it. |
| Show Cash Received | `miscPrinting.isShowCashReceived` | POS | The technician report shows "CASH RECEIVED". |
| Check/Cash Payments | `miscPrinting.isPrintCashCheckPayments` | Server | The payslip shows Pay 1 and Pay 2. |
| Daily Details | `miscPrinting.isPrintDetails` | Server | The payslip shows each day. |
| Mode Summary Other View | `miscellaneous.isModeSummaryOther` | Server | The summary of all payslips has one line for each employee. OFF has a block for each. |
| Show Days Off In Daily Details | `miscPrinting.isShowTechnicianOffDays` | Server | The payslip also shows days off, with zeros. |
| Show Net Total Payout Daily Detail | `miscPrinting.isShowNetTotalPayoutDailyDetail` | Server | The days show "Net Total Payout" instead of "Total Payout". |
| Show Net Non Cash Tip Daily Detail | `miscPrinting.isShowNetNCTipDailyDetail` | Server | The days show the non-cash tip after its fees. |
| Hide Daily Details | `miscPrinting.isHideDailyDetailQuickPayroll` | Server | Quick Payroll hides the days. |
| Hide Commission Details | `miscPrinting.isHideCommissionDetailQuickPayroll` | Server | Quick Payroll hides the commission details. |
| Show Total Payout Percent | `miscPrinting.isShowPayoutPercent` | Server | Shows the percentage next to Pay 1 and Pay 2. Needs "Check/Cash Payments". |
| Show Employee Deductions | `miscPrinting.isShowEmployeeDeductions` | Server | The payslip shows "Service Deductions". |
| Show Total Sale In Employee Report | `miscPrinting.isShowEmployeeTotalSale` | POS, server | The technician report shows sales before deductions, and the payslip "Total Sale". |
| Show Daily Maintenance In Employee Report | `miscPrinting.isShowEmployeeDailyMaintenance` | Server | The payslip shows the daily maintenance fee. The fee itself stays. |
| Show Commission Hourly | `miscPrinting.showCommissionHourly` | Server | **Changes money:** employees paid by the hour also get product commission and non-cash tips. |
| Hide Product Commission | `miscPrinting.isHideProductCommission` | Server | The payslip hides the product commission. |
| Hide Employee Product Total Sale | `miscPrinting.hideEmployeeProductTotalSale` | Server | The payslip hides the sales of products. |
| Hide Employee Service Total Sale | `miscPrinting.hideEmployeeServiceTotalSale` | Server | The payslip hides the sales of services. |
| Show Summary Daily Details | `miscPrinting.isShowSummaryDailyDetails` | Server | A line with the sums below the days. Needs "Daily Details". |
| Show Company Name on Payroll | `miscPrinting.isDBANameShownOnPayroll` | Server | The payslip shows the name of the store. |
| Hide Total Pay Out on Daily Details | `miscPrinting.isHideTotalPayout` | Server | The days hide the total payout. |
| Hide Tax With Held On Cash | `miscPrinting.isHideTaxWithHeldOnCash` | Server | The payslip hides the tax withheld on cash. |
| Show Legal and Nick Name | `miscPrinting.isShowLegalAndNickName` | POS, server | The payslip shows the legal name too. |
| Show Net Service/Product Total Sale | `miscPrinting.isShowNetServiceProductTotalSale` | Server | The payslip gets two lines with the net sales. |
| Show Service Charge Label | `miscPrinting.isLabelServiceCharge` | POS, server | Only the words change, from "Item Supply Fee" to "Service Charge". |
| View Detail Pay 1 | `miscPrinting.isShowPay1Breakdown` | POS, server | Pay 1 is shown in parts: check, net non-cash tip, daily maintenance fee. |
| Show Commission Details | `miscPrinting.isShowEmployeeCommissionDetails` | POS, server | The payslip has a block "Commission Details" instead of single lines. |
| Hide Check Owner | `miscPrinting.isHideCheckOwner` | Server | The Owner View hides the line Check. |
| Hide Cash Owner | `miscPrinting.isHideCashOwner` | Server | The Owner View hides the line Cash. |
| Show Cash Received Report | `miscPrinting.isShowCashReceivedReport` | POS, server | Close Out lists the cash that each technician received. |
| Cash Reconciliation Report | `miscPrinting.isCashReconciliation` | POS, server | Close Out gets the block "Cash Reconciliation". |
| Show Full Date Time on Close Out Report | `miscPrinting.showFullDateTime` | POS, server | Close Out shows day and time for voids, discounts and gift cards. OFF shows only the time. |
| Show Total & Discount on Close Out Report | `miscPrinting.isShowTotalAndDiscount` | POS | Close Out shows "Total & Discount". |
| Show Total & GiftCard Sale on Close Out Report | `miscPrinting.isShowTotalAndGiftCardSale` | POS | Close Out shows "Total & GiftCard Sale". |
| Show Cash Payment By Technician Report | `miscPrinting.isShowCashPaymentByTechReport` | POS, server | Close Out lists the cash payments by the technician who took them. |
| Show Credit details | `miscPrinting.isShowCreditDetail` | POS, server | Close Out gets the block "Credit Details". |
| Group Service By Ticket | `miscPrinting.isGroupServiceByTicket` | POS, server | The technician report has one line for each ticket. OFF has one for each service. |
| Show Payment/Employee on Technician Report | `miscPrinting.isShowPaymentAndEmployee` | POS on the web, server | The technician report gets the column Pay/Emp and sums by payment type. |
| Show Customer on Technician Report | `miscPrinting.isShowCustomerOnTechReport` | POS, server | The technician report shows the customers. |
| Show Type of Ticket | `miscPrinting.isShowTypeOfTicket` | POS, server | It marks tickets from an appointment. Needs the switch for customers. |
| Hide Drop Cash Note on Close Out Report | `miscPrinting.isHideDropCashNote` | POS | The technician report hides "I OWE SALON" and "SALON OWES ME". |
| Hide Commission on Close Out Report | `miscPrinting.isHideCommissionOnCloseOut` | POS | The technician report hides the commission. |
| Hide Ticket Column on Technician Report | `miscPrinting.hideTicketColumnOnTechReport` | POS on the web, server | The technician report hides the column Ticket. |
| Hide Quantity Column on Technician Report | `miscPrinting.hideQtyColumnOnTechReport` | POS on the web, server | It hides the column Qty. |
| Hide Tip Column on Technician Report | `miscPrinting.hideTipColumnOnTechReport` | POS on the web, server | It hides the column Tip. |
| Show Service Fee | `miscPrinting.isShowServiceFee` | POS, server | The column for deductions shows only the service fee. |
| Disable Print Clock Out In Closeout | `miscPrinting.isDisablePrintClockOutInCloseout` | POS | A clock-out from Close Out prints nothing. |
| Show Sales by Type on Technician Report | `miscPrinting.isShowSalesByType` | POS, server | It gets the block "Sales by Type". |
| Show Total Turn on Technician Report | `miscPrinting.isShowTotalTurnOnTechReport` | POS | The technician report shows "Total Turns". |

## Printing > Transactions

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Merchant Copy | `miscPrinting.isPrintOwnerCCSlip` | Nobody | Does nothing. The POS profile says how many slips are printed. |
| Disable Tip Line | `miscPrinting.isHideTipLine` | POS, server | A card slip without a tip has no empty line for it. |
| EMV Details | `miscPrinting.isPrintEMVInfo` | POS, server | The card slip shows details of the chip. |
| CC Settlement Report | `miscPrinting.isPrintAfterBatchOut` | Server | A batch out on the server prints its report. One that the app does itself always prints. |
| Print Batch Out Detail | `miscPrinting.isPrintBatchOutDetail` | Nobody | Does nothing. |
| Void Summary | `miscPrinting.isVoidSummary` | POS, server | Close Out shows the sum of the voids. |
| Void Details | `miscPrinting.isVoidDetails` | POS, server | Close Out lists each void. |
| Discount Summary | `miscPrinting.isDiscountSummary` | POS, server | Close Out shows the sum of the discounts. |
| Discount Details | `miscPrinting.isDiscountDetails` | POS, server | Close Out lists each discount. |
| Payment Type Details | `miscPrinting.isPaymentTypeDetails` | POS, server | Close Out shows the sum of each payment type. |
| Activated Gift Cards | `miscPrinting.isActivatedGiftcards` | POS, server | Close Out lists the gift cards that were sold. |
| Deposit Details | `miscPrinting.isShowDepositDetails` | POS, server | Close Out lists each deposit. |
| Report Drawer | `miscPrinting.isShowReportDrawer` | POS | Close Out shows the cash of each drawer, and the app gets "Drawer Report". |
| Show Deposit Summary | `miscPrinting.isShowDepositSummary` | POS | Close Out shows the sum of the deposits. |
| Show Return Amount on Batch Out | `miscPrinting.isShowReturnAmountBatchOut` | Not found | Not in the manual, and not in the code that we know |
| Show Void Amount on Batch Out | `miscPrinting.isShowVoidAmountBatchOut` | Not found | Not in the manual, and not in the code that we know |
| Hide Total Tax Amount | `miscellaneous.isHideTotalTaxBatchOut` | POS | The batch out of a Pax terminal hides the tax. |
| Show Total Cash Discount | `miscellaneous.isShowTotalCashDiscountBatchOut` | POS | The batch out shows the cash discount. |

## Printing > Sale Report, and Advanced > AIO

| Setting | Name inside | Used by | What it does |
| --- | --- | --- | --- |
| Hide Tickets/Item Void Tab | `miscellaneous.isHideTicketItemVoidOnSaleReport` | POS | The sales report hides the tab for voids. |
| Show Service Price | `allInOne.showServicePrice` | Nobody | Does nothing. |

## Money, turns and points

Most of these are amounts and choices, so no tag can set them yet, see [AND-47](https://linear.app/thylia/issue/AND-47).
Other amounts are in the tables above.
All of this comes from the code.

| Setting | Name inside | Used by | What to know |
| --- | --- | --- | --- |
| Overtime Calculation Type, Overtime Threshold | `overtimeCalculationType`, `overtimeThreshold` | Server | By day, each clock-in counts alone: twice 5 hours with a threshold of 8 is no overtime. A threshold of 0 makes every hour overtime |
| Daily Maintenance Fee, the days | `miscellaneous.dailySurchargeWeekdays` | Server | It is taken from the pay of an employee, and no customer pays it |
| Surcharge | `surcharge` | POS, server | Only for credit cards. Rounded down to cents. The portal turns cash discount off |
| Cash Discount | `cashDiscount` | POS, server | Credit and debit cards pay **more**, and cash pays the normal price. Rounded to cents |
| Surcharge on Tax, Cash Discount on Tax | `surcharge.isIgnoreTax`, `cashDiscount.isIgnoreTax` | POS, server | The name inside says the opposite: on in the portal is `false` |
| Discount Commission Type | `calculateCommissionOn`, `employeePercent` | POS, server | Who pays for a discount. Memberships have their own percentage |
| Subtract Surcharge After Commission | `isSubtractSurcharge` | POS, server | The fee of a service, not the one for cards, see [payroll](features/payroll.md#what-changes-the-amount) |
| Ticket Supply Fee | `isEnableSupplyCharges`, `supplyChargeMatrix` | POS, server | One fee for each technician and ticket, split over the services |
| Queue Order | `employeeQueue.queueOrder` | POS | See [the queue](features/queue.md#how-the-order-is-made) |
| Turn Count Type, Calculate Turn Method, Rollover | `employeeQueue` | POS, server | The app calculates for its queue, and the server for the tech app |
| Loyalty, earning points | `loyaltyIssuance` | POS, server | A weekday that is off still gives points, without its factor |
| Loyalty, paying with points | `loyaltyRedemption` | POS, server | "Points Shown to Customer" changes only a text |
| Auto Reset Points | `loyaltySignUp.isAutoResetPoints` | POS, server | At the threshold, the customer loses all points |
| Referral | `referral` | POS, server | A reward keeps the value from the moment it was given |
| Enable Membership, Apply Mode | `membership.isActive`, `membership.applyMode` | POS | The server knows the programs, and a card keeps the benefits from the moment it was sold |
| Reset Time | `resetTime` | Server | When the next business day begins, 2 in the morning by default |

**A ticket keeps some values from the moment it was created:** surcharge, cash discount, "Include Gift Card", "Tip By Original Price", "Apply Discount After Loyalty" and "Earn Loyalty Points Before Discount".
So a test has to set them before it creates the ticket.

**Some settings belong to one POS profile**, and not to the store, such as which slips are printed, when the tip is asked, and the numbers on the card of a technician.

## Probably bugs

These are about settings that do not do what the portal says. They come from the code, nobody has tried them, and no test relies on them.

| What we read | How sure |
| --- | --- |
| **Show Total Deposit** is in the portal, but the server has no place to save it | Only read |
| **Calculate Commission On** of the referral program counts in the app. The server takes the one of the store, so the commission can differ | Only read |
| On the signature pad, **Show Customize Tip** without **Tip Guide** leaves no way to give a tip | Only read |
| With all seven days of the **Lucky Wheel** off, the check-in never shows it, and the server takes it as every day | Only read |

## Which of our cases need which setting

- `APT-11` needs "Add / Edit Past Appts" off, "Hide Column Any Tech" off, and at least one day in "View Appt Prior Days".
- `APT-1` needs "Go Back to Current Date" on, and "Hide Column Any Tech" off. Its part about the zoom, which nobody has automated yet, needs "Enable Zoom In / Zoom Out" on.
