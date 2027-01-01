---
title: Settings of a store
type: app
---

# Settings of a store

These switches are in the portal under Settings, and each one counts for one store.
The text comes from the manual of tech support, read on 2026-12-30, and we did not try most of it.
"Blue" and "Pink" are two versions of the look of the app, and we test Pink.
The values of a store are never written here, because they change. Its defaults are in [default-switches.json](default-switches.json).
This page is long, so search it for a label or a name instead of reading all of it.
"Not seen" means that our list of the portal shows no internal name for that row.

## Appointments > POS Appointment Book

| Setting | Name inside | What it does |
| --- | --- | --- |
| Add / Edit Past Appts | `appointments.isAllowAppointmentPriorToCurrentDate` | Appointments on past days can be added and changed. OFF blocks this with "Cannot make appointment prior to today." |
| Hide Time Interval | `appointments.isHideTimeInterval` | Hides the minute labels in the book. |
| Turn on Horizontal Mode | `appointments.isHorizontalMode` | The manual only says that it is for Blue. |
| Enable Zoom In / Zoom Out | `appointments.isEnableZoom` | Shows a magnifier icon that opens "Zoom In / Zoom Out". |
| Alternate Time Box Color | `appointments.isAlternateTimeBoxColor` | The time blocks of the book take two colors in turn. |
| Use Employee Color for Appt Header | `appointments.isUseEmployeeColorForAppointmentHeader` | The column header takes the color of the technician. |
| Use Separate Color for Group Online Appt | `appointments.isUseGroupOnlineColor` | Not in the manual |
| Combine Services | `appointments.isCombineAppointmentServiceOnAppointmentBook` | An appointment with several services shows as one block. OFF shows one block per service. |
| Hide Appt Time | `appointments.isHideApptTime` | The manual says it hides the start time on the tile. Its picture shows the whole time range gone, on the tile and in the tooltip. |
| Hide Appointment End Time | `appointments.isHideApptEndTime` | Hides the end time on the tile. The pictures for ON and OFF in the manual look swapped. |
| Hide Event Tooltip | `appointments.isHideEventTooltip` | Hides the tooltip of an appointment. The pictures for ON and OFF in the manual look swapped. |
| Show Created At in Appointment Tooltip | `appointments.isShowCreatedAtInApptTooltip` | Not in the manual |
| Hide Service Name in Appointment Tooltip | `appointments.isHideServiceNameInApptTooltip` | The tooltip does not show service names. |
| Show Online Appt Note on Confirm Dialog | `appointments.isShowOnlineApptNote` | Not in the manual |
| Show Dash Before Service Name | `appointments.isSvDash` | Not in the manual |
| Hide Total Services | `appointments.isHideTotalServices` | Hides the number of services, such as "3)" before the customer name. |
| Hide Star Icon | `appointments.isHideStarIcon` | Hides the star icon on the tile. |
| Hide Service Duration | `appointments.isHideServiceDuration` | The manual says it hides the duration on the tile. Its picture shows it gone from the tooltip too. |
| Hide Confirmed Status | `appointments.isHideConfirmStatus` | Hides the confirmed status on tiles and tooltips. The picture shows that the icon of the confirm method stays. |
| Show Turn Detail | `appointments.isShowTurnDetailInAppt` | Shows an icon that opens the turn details. |
| Go Back to Current Date | `appointments.isBackToCurrentDate` | When you leave the book and open it again, it shows today. OFF keeps the day that you picked last. |
| Turn Off Auto Scroll Appt | `appointments.isTurnOffAutoScrollAppt` | The book does not scroll to the current time. |
| Show Customer Information | `appointments.isShowCustomerInfo` | A tap on an appointment block shows the customer details. |
| Auto Open Customer History | `appointments.isAutoOpenCustomerHistory` | Picking a customer on an appointment opens the customer information form. OFF opens it only from the appointment form. |
| Hide Customer Last Name | `appointments.isHideLastNameCustomer` | The book shows only the first name of a customer. |
| Capitalize Customer Name | `appointments.isCapitalizeCustomerName` | Writes the customer name in capital letters. |
| Highlight Customer Name | `appointments.isHighlightCustomerName` | Highlights the customer name in the book. |
| Hide Customer Icon | `appointments.isHideCustomerIcon` | Hides the customer icon. |
| Show Customer Received | `appointments.isListenCustomerReceived` | The manual only says that it shows a confirm notice. |
| Sort Employees by Order | `appointments.isSortEmployeesByOrderOnAppointmentBook` | Sorts the columns by "Appt Book Order" from the "Basic Info" tab of each employee. |
| Group Technicians With Appointments First | `appointments.isSortEmployeesWithAppointmentsFirst` | Shows a button that moves the technicians with appointments to the front. |
| Hide Column Any Tech | `appointments.isHideAnyTech` | Hides the "Any Tech" column. The pictures for ON and OFF in the manual look swapped, and the column is headed "Unassign". |
| Hide Blocked Technicians | `appointments.isHideBlockedTechnicians` | The manual says an eye button hides blocked technicians, and that this is still being built. Its picture shows no eye button. |
| Hide Hours Technician Not Working | `appointments.isHideHourTechnicianNotWorking` | Cuts the hours off shift out of the book, which OFF shows with stripes. The manual says all of them go, its picture still shows some striped cells. |
| Force Technician Selection At Confirmation/Edit UnAssign | `appointments.isForceTechSelection` | To confirm or edit an online appointment, each service needs a technician. The picture shows "Please select a technician for your service NAME!". |
| Allow Same Tech in Appointment Group | `appointments.isAllowSameTechInApptGroup` | One technician can take several services of a group appointment. OFF shows "Cannot book appointments for the same time with the same technician". |
| Check Perform Unassign Tech | `appointments.isCheckPerformUnassignTech` | The manual says it asks before a technician is removed from an appointment. Its picture shows "CONFIRM VALIDATE TIME" with "The time slot you selected is not available." |
| Use Select Unassign Holder | `appointments.isUseSelectUnassignHolder` | The manual only says that assigning uses the "selected unassign holder" window. |
| Allow Change Technician When Not Clock In | `appointments.isAllowChangeTechWhenNotClockIn` | Check in of a technician who has not clocked in asks "The technicians NAME have not clocked in yet. Do you want to create ticket under another technician?". OFF blocks it with "NAME has not clocked in yet. Please clock in and try again." |
| Show Only Clocked-In Technicians | `appointments.isShowOnlyClockedInTech` | Offers only technicians who are clocked in. |
| Use Appointment Start Time For Any Tech Assignment | `appointments.isUseApptStartTimeForAnyTechAssignment` | Assigning an "Any Tech" appointment keeps its start time. |
| Click for Creating New Appointment (Off will double click) | `appointments.isClickToCreateAppt` | One click starts a new appointment. OFF needs a double click. |
| Allow Quick Create Appt | `appointments.isAllowQuickAppt` | Pink only: a button creates an appointment from only a category. The manual says the button is in the left sidebar, its picture shows it in the top bar. |
| Resize Appt | `appointments.isShowResize` | Shows arrows on a block, to drag its duration longer or shorter. |
| Hide Move Button | `appointments.isHideButtonMove` | Hides the Move button. The manual says it is in the right sidebar, its picture shows the buttons above the calendar. |
| Hold Slot to Create Blocked Time | `appointments.isHoldSlotToCreateBlockedTime` | Not in the manual |
| Allow UnBlock Appt | `appointments.isAllowUnBlockAppt` | Shows the "UnBlock" tab, to remove blocked time of a technician. |
| Edit Appt Before Confirm (Online Appointment Only) | `appointments.isEditApptBeforeConfirmOnline` | Approving an online appointment first opens its details. The manual says OFF confirms at once, its picture shows "Are you sure you want to approve appointment?". |
| Require Price Before Adding Item | `appointments.isRequirePriceBeforeAddingItem` | Opens "REQUEST PRICE" before an item goes on a ticket. OFF allows a price of zero or none yet. |
| Auto Assign Technician to Combo Services | `appointments.isAutoAssignComboTech` | Not in the manual |
| Keep Appointment Start Time on Service Removal | `appointments.isKeepApptStartTimeOnServiceRemoval` | Removing a service keeps the start time of the appointment. OFF calculates it again. |
| Auto Cascade Start Time | `appointments.isAutoCascadeStartTime` | Not in the manual |
| Auto Cascade Duration | `appointments.isAutoCasDur` | Not in the manual |
| Warn Existing Appt on Select Customer | `appointments.isWarnExistingApptOnSelectCustomer` | Not in the manual |
| Allow Appt After Tech Hours | `appointments.allowAfterHours` | Allows bookings outside the hours of a technician, which OFF refuses. The manual says "This technician is not working on the selected time", its picture shows "This technician is not working at the selected time". |
| Allow Threshold | `appointments.isAllowApptNextAvailableThreshold` | The POS limits bookings without a technician to the threshold of the Online Appointment tab. The picture shows "There are NUMBER appointments already scheduled at the same start time under 'Any Technician'." |
| Show Appt No Show Status | `appointments.isShowNoShowAppt` | Appointments with status No Show stay in the book. OFF hides them. |
| Allow Confirm Status None | `appointments.isAllowConfirmStatusNone` | With "Auto Confirm Appt" on, staff can set the confirm status back to "None". Confirming again sends a new confirmation SMS. |
| Keep Status New When CheckIn | `appointments.isKeepStatusNewWhenCheckIn` | An appointment stays "New" when the customer checks in from the app. |
| Enable New Button | `appointments.isEnableButtonNew` | Blue only: the "New" status button is always active. It sets the confirm status back to unconfirmed. |
| Show No Answer Button | `appointments.isShowBtnNoAnswer` | Not in the manual |
| Sort Confirm Online Appt By Date & Time | `appointments.isSortConfirmOnlineApptByApptDate` | The manual says it sorts the list to approve by appointment time, not booking time. Its ON text and pictures show the same order as OFF. |
| Show Appointment Cancel Popup | `appointments.isShowAppointmentCancelPopup` | Shows a button for a popup of cancelled appointments, to book them again. The manual also says the popup shows "no-show" details. |
| Hide Unconfirmed Online Appointments | `appointments.isHideUnconfirmedOnlineAppt` | An online appointment shows in the book only after staff confirm it. |
| Update Visit Count When Appointment Completed | `appointments.isUpdateVisitCountWhenAppointmentCompleted` | Not in the manual |
| Check Conflict on Move | `appointments.isCheckConflictOnMove` | A move onto a taken time opens a popup. The manual says "Time slot is not available", its picture shows "The time slot you selected is not available." and "Do you want to book anyway?". |
| Show Confirm When Action | `appointments.isCheckConflictAction` | Actions such as Move and Copy ask first, for example "Confirm moving this appointment". |
| Update Appt When Ticket Changes | `appointments.syncTicketToAppointment` | Services added to or removed from the ticket also change the appointment and its start time. |
| Allow Update Waiting From Appt | `appointments.isAllowUpdateApptCheckIn` | A checked-in appointment can get more services, and the Waiting List follows. |
| Allow Create Ticket When Status Check In | `appointments.isAllowCreateTicketStatusCheckIn` | Staff can create a ticket from an appointment in status Check In. The picture for OFF shows "Cannot check in to this appointment because the appointment status is not New." |
| Keep Appt Complete After Ticket Combine | `appointments.isKeepApptWhenTicketChanges` | A completed appointment stays in the book after its ticket is combined with another. OFF removes it. |
| Keep Time Appointment Sync | `appointments.isKeepTimeAppointmentSync` | Not in the manual |
| Retention Type For Each Item | `appointments.isRetentionTypeMode` | Shows a retention type for each service item. |
| Auto Change Item Retention Type for All Items | `appointments.autoChangeRetentionTypeForAllItems` | Keeps the retention type of the appointment and of all its items the same. OFF sets each item alone. |
| Unused Override Schedule (Only POS) | `appointments.isApptUseOverrideSchedulePOS` | The manual repeats the text of "Allow Threshold" here, so the effect is not clear. |
| Use Mouse Drag On Android | `appointments.useMouseDragOnAndroid` | A mouse can drag and drop on Android. |
| Use Right Mouse Drag Scroll | `appointments.useMouseDragScroll` | A connected mouse can scroll with the right button. |
| View Appt Prior Days | not seen | A number: how many past days the book can show. |
| Type | not seen | The type that a new POS appointment starts with: Chosen Tech, Any Tech, Walk In, Online, New Customer or Misc. |
| Time Interval | not seen | The minutes of one time slot in the book. |
| Max Technicians Per Frame | not seen | How many technician columns fit on the screen before you must scroll. |
| Fill Color Type | not seen | Blue only: "Full" colors the whole block, "Edge" only its border. The picture of "Edge" shows color on the left and bottom only. |

## Appointments > Online Appointment

Our list of the portal shows most of these switches twice, and each has one row here.

| Setting | Name inside | What it does |
| --- | --- | --- |
| Disable Next Available | `appointments.isDisableNextAvailableOnlineAppt` | The manual and its pictures say ON shows "Any Technician" and OFF hides it. The label says the opposite, so check it first. |
| Limit Online Booking Window | `appointments.isLimitFutureOnlineAppt` | Customers can book only a set number of days ahead. OFF allows any day. |
| Allow Early Booking Before Online Hours | `appointments.isAllowBookingAtBusinessTime` | The booking page offers times before the online hours start. |
| Allow Overtime | `appointments.isOvertimeAllowed` | A booking can end after the shift of the technician. OFF needs every service to finish inside the shift. |
| Use Override Schedule (Unscheduled, yet Clocked In Today) | `appointments.isOnlineApptUseOverrideSchedule` | Technicians without a schedule that day can be booked online when they clocked in. Their own switch in the employee schedule must be on too. |
| Book Multi Services Same Tech | `appointments.isBookMultiServiceSameTech` | Not in the manual |
| Turn Off Group Booking Online | `appointments.isTurnOffGroupBookingOnline` | Hides group booking on the booking page. The manual calls it a button, its picture shows a "Group Appointment" checkbox. |
| Always Show Add Service Button | `appointments.isAlwaysShowAddService` | The booking page shows the "Add Service" button. OFF hides it. |
| Show Add Service Button On Left | `appointments.isShowAddServiceOnLeft` | Moves the "Add Service" button from the right to the left. |
| Block Booking Same Service On Same Day | `appointments.isBlockSameServiceSameDayOnlineBooking` | A customer cannot book one service twice on one day. The picture shows "You have already booked this service for the selected date." |
| Check Employee Available | `appointments.isCheckEmpAvailable` | The booking page offers only the free times of the technician. The manual says it works against "Allow Booking All Technicians At The Same Time". |
| Allow Booking All Technicians At The Same Time | `appointments.allowAllTechSameTimeOnline` | The time that you pick is set for all technicians. OFF picks a time for each one. |
| Not Allow Same Tech At The Same Time For Group Appointments | `appointments.isAllowGroupBookingForSameTech` | One technician cannot get overlapping times in a group booking. The page changes the time by itself. |
| Restrict Any Technician When No Tech Available For Service | `appointments.isCheckAnyTechServiceAvailability` | "Any Technician" shows only times when someone can do the service. |
| Check Perform Unassign Tech | `appointments.isCheckPerformUnassignTechOnline` | "Any Technician - Unassign" must be allowed to do each booked service. Set that on its "Service/Product" tab as an employee. |
| Block No-Show | `appointments.isBlockNoShowCustomers` | Refuses a customer who reached the limit of no-shows. The picture shows "Please call the store to make appointment." |
| Show Required Field DOB And Last Name | `appointments.isRequireDOBAndLastNameBooking` | The booking form requires date of birth and last name. |
| Show Store Policy Modal | `appointments.isShowStoreBookingPolicyModal` | Shows the policy of the store in a popup, titled "Salon Policy" in the picture. |
| Show SMS Consent On Online Booking | `appointments.isShowSmsConsentOnlineBooking` | Not in the manual |
| Display Confirmation When Confirming The Online Appointment | `appointments.isDisplayConfirmOnlineAppt` | The manual only names it. Its picture shows the online booking block time instead. |
| Set Default Retention Type After Confirming Online Appt | `appointments.isSetDefaultRetentionTypeAfterConfirmOnlineAppt` | After confirming, the type becomes the default "Type" of the POS Appointment Book tab. The manual says so, its picture shows the item still "Online". |
| Set Retention Type For Any Tech Online | `appointments.isSetRetentionTypeForAnyTechOnline` | Not in the manual |
| Set Retention Type For Select Technician | `appointments.isSetRetentionTypeForSelectedTechOnlineV2` | Not in the manual |
| Hide Online Appt Price | `appointments.isHideOnlineApptPrice` | The booking page hides prices of services and products. |
| Hide Online Duration | `appointments.isHideOnlineDuration` | The booking page hides durations. |
| Hide Booking Online Header | `appointments.isHideOnlineHeader` | Hides the header of the booking page. |
| Hide Technician Avatar On Online Booking | `appointments.isHideEmployeeAvatarOnlineBooking` | The booking page hides the photos of technicians. |
| Block Online Booking Time | `appointments.isBlockOnlineBookingTime` | Sets times when customers cannot book online. The picture shows a message that starts "Online booking is closed from". |
| Enable Employee Online Booking Extension | `appointments.isEmployeeOnlineBookingExtensionEnabled` | Not in the manual |
| Require Email | `appointments.isRequireEmail` | Not in the manual |
| Online booking acceptance timeframe | not seen | The hours when customers can book. They come from the online hours in "Company Profile". |
| Online Appt Next Available Threshold | not seen | Limits how many "Any Technician" bookings can share a time. The manual says "within the same hour", its picture shows "at the same start time". |
| Online app min minute from current time | not seen | How many minutes ahead of now a booking must be. |
| Online Appt Min Day From Current Date | not seen | How many days ahead a booking must be. |
| Online Booking Step Order | not seen | The order of the steps on the booking page. |
| Employee Display name (Online Booking) | not seen | Which name of a technician the booking page shows. The names are on the "Basic Info" tab of the employee. |
| Online time Interval | not seen | The minutes between two offered times. |
| Online Booking Gap Minutes | not seen | The break between two online appointments. |

## Appointments > Deposit

| Setting | Name inside | What it does |
| --- | --- | --- |
| Request Pre Deposit | `appointments.isRequestPreDeposit` | Online booking asks for a deposit. The picture shows "Your deposit will be deducted from the total service cost." |
| Show Pre Deposit | `appointments.isShowPreDeposit` | Not in the manual |
| Not Required Visit Count | `appointments.isNotRequiredVisitCount` | Not in the manual |
| Deposit Required for Specific Customers | `appointments.isDepositRequiredForSpecificCustomers` | Requires a deposit from customers who did not show or cancelled before. |
| Enable Missed Appointment Fee | `appointments.isEnableMissedApptFee` | Not in the manual |
| Collect Unpaid Fee On Online Booking | `appointments.isEnforceMissedApptFeeOnlineBooking` | Not in the manual |
| Block Check-In While Fee Unpaid | `appointments.isEnforceMissedApptFeeCheckIn` | Not in the manual |
| Block New POS Appointment While Fee Unpaid | `appointments.isEnforceMissedApptFeePosAppt` | Not in the manual |
| Pre Deposit type | not seen | The deposit is a percentage of the total or a fixed amount. |
| Pre Deposit amount | not seen | The amount or percentage of the deposit. |
| Deposit min amount | not seen | The smallest amount or percentage of the deposit. |

## Advanced > General

| Setting | Name inside | What it does |
| --- | --- | --- |
| Enable Filter By Customer Group | `miscellaneous.isEnableFilterByCustomerGroup` | The customer list gets a dropdown to filter by group. |
| Enable Ticket Item Commission Deduction | `miscellaneous.enableTicketItemCommissionDeduction` | Not in the manual |
| Default | not seen | Queue choice: a technician leaves the queue when a ticket is created, and returns when all tickets are paid and closed. The manual also says they "stay" until then, which reads the other way. |
| Dequeue Employee On Create | not seen | Queue choice: a technician leaves the queue as soon as a ticket is created for them. |
| Tech Wait/Done In Queue | not seen | Queue choice: a technician stays while the ticket is Wait or Done, and leaves while it is In-Service. |
| Tech Always In Queue (Incl. In-Service) | not seen | Queue choice: a technician never leaves the queue. |
| Dequeue On Blank Ticket | not seen | Not in the manual |
| Item Prices on Menu | `miscellaneous.isShowPriceOnMenu` | The manual says it does not work yet, and the author does not know more. |
| Tip on Service | `miscellaneous.isAllowTipOnService` | The tip percentage counts only services, not products. Only the technician of a service gets a share. |
| Tip On Service Package | `miscellaneous.isAllowTipOnServicePackage` | The manual says it does not work yet, and the author does not know more. |
| Tip on Product | `miscellaneous.isAllowTipOnProduct` | The manual says it does not work yet, and the author does not know more. |
| Tip By Original Price | `miscellaneous.isTipByOriginalPrice` | The tip percentage counts from the price before discounts, and OFF from the price after. The amount in the picture for OFF does not match this. |
| Show Negative Sign | `miscellaneous.isShowNegativeSign` | The manual says it does not work yet, and the author does not know more. |
| No Tip on Gift Card | `miscellaneous.isNoTipOnGiftCard` | Not in the manual |
| Enforce Service Duration | `miscellaneous.isEnforceServiceDurationBeforePay` | Asks to confirm when a service is marked done before its time is over. The manual says it does not work on Pink. |
| Override Default Technician | `miscellaneous.isOverrideDefaultTechnician` | You pick the technician for an "Any Technician" check-in yourself. OFF gives it to the employee set as default to "Quick Sale". |
| Hide Waiting List In Dashboard | `miscellaneous.isHideWaitingListDashboard` | Hides the Check-Ins section on the home page. The manual says it does not work on Pink. |
| Show Deduction | `waitingList.isShowDeduction` | The technician report on "Close Out" shows deductions. |
| Show Payroll Formula | `miscellaneous.isShowPayrollFormula` | The payroll page shows its formulas. |
| Allow Modify Turn | `miscellaneous.isAllowModifyTurn` | Lets you change the turn value of an item when you pick the service. Turn Count Type must be "Turn Credit". |
| Show Overtime Ticket Item | `miscellaneous.isShowOvertimeOnTicketItem` | The author does not know. "Show Overtime On Ticket Item" under Ticket has the same name inside. |
| Use Numeric Keyboard | `miscellaneous.isUseNumericKeyboard` | Customer search takes a phone number. OFF takes a phone number or a name. |
| Show Virtual Keyboard (Only Windows) | `miscellaneous.isShowVirtualKeyboard` | Windows only: shows a keyboard on the screen. |
| Enable Search Last 4 Digits Phone | `miscellaneous.isEnableLast4PhoneSearch` | Search finds phone numbers by their last four digits. OFF finds the digits anywhere in the number. |
| Enable Swiper Password | `miscellaneous.isEnableSwiperPassword` | A password can be swiped. The author does not know more. |
| Allow Alpha In Gift Card | `companySalon.isAllowAlphaInGiftCard` | Gift card numbers can contain letters. OFF allows digits only. |
| Allow Edit Customer Without Click | `miscellaneous.allowEditCustomerWithOutClick` | Customer details can be changed without tapping "Edit" first. |
| Warning No Show Customer | `miscellaneous.isWarnNoShowCustomer` | Picking a customer with no-shows shows "This customer has NUMBER no-show appointment(s). Do you want to continue?". |
| Show Earnings Today | `miscellaneous.isShowSummarySales` | Shows a button for the commission of today. The manual says it does not work on Pink. |
| Show Incoming SMS | `miscellaneous.isShowIncomingSMS` | Shows the button for incoming SMS. |
| Use Full Background For Menu Items | `miscellaneous.isMenuItemFullBackground` | Menu items get a full background color. |
| Hide Birthday Pop-up Notification | `miscellaneous.isHideBirthdayNotification` | Hides the "HAPPY BIRTHDAY" popup for a customer. |
| Auto Hide Sales Report On Transactions | `miscellaneous.isAutoHideSalesReportOnTransactions` | The "Transactions" tab of "Close Out" hides the sales report. It is meant for stores without the new close out flow, which hides it already. |
| Hide Main Layout Buttons | `miscellaneous.isHideMainLayoutButtons` | Hides buttons of the main screen. The picture shows that these are the arrow buttons, and refresh stays. |
| Allow Check/Cash Recalculation | `miscPrinting.allowCheckCashRecalculation` | Payroll recalculation offers "Check/Cash". |
| Use New Close Out Flow | `miscellaneous.useNewCloseOutFlow` | "Close Out" uses the new flow, with a number keypad on the right. |
| Week Starts On | not seen | The first day of the week in calendars. The example in the manual, that Monday starts on Wednesday, is wrong. |
| Ticket Start Number | not seen | The number of the first ticket of each day. |
| Rounding Digits | not seen | The decimals for commission, percentages and tip splits. |
| Max Refund Allow | not seen | The largest refund of one ticket. The picture shows "Refunds are limited to a maximum of $AMOUNT." |
| View Dashboard Prior Days | not seen | How many past days the Dashboard can show. The author also writes "don't know" here. |
| Notify DOB Prior Days | not seen | How many days before a birthday the app tells you. The author also writes "don't know" here. |
| Tech Sort On Ticket Screen | not seen | The order of technicians in ticket screens: "Alphabet", "Clock In" (earliest first) or "Queue". |
| Closed Ticket Number Sort | not seen | Closed tickets sort by number, ascending or descending. |
| Split Tip Options | not seen | How a tip is split at first: "None", "Percent Split" by service amount, or "Even Split" in equal parts. |
| Customer Sort Order | not seen | Sorts customers by name or last visit, ascending or descending. |
| Default Tab On POS | not seen | The tab that opens first: services, waiting list, closed tickets or turn details. |
| Customer Name Search Mode | not seen | A search matches any part of a name, or only its start. |
| Survey Review Target | not seen | A customer who rates 4 stars or more goes straight to Facebook or Google. Empty keeps the screen where the customer chooses. |
| Main Font Size | not seen | The manual repeats the text of other settings here. Its picture shows it sizes the top buttons, such as "BALANCE". |
| Queue Font Size | not seen | The manual repeats the text of other settings here. Its picture shows it sizes the technician names in the queue. |

## Advanced > Ticket

| Setting | Name inside | What it does |
| --- | --- | --- |
| Scan QR Code Open Ticket | `miscellaneous.isAllowScanQrOpenTicket` | The ticket screen shows a QR icon, and a scanner can open a ticket by its code. The popup says "Scan the QR code on the ticket to process payment." |
| Enable Swipe Tab | `miscellaneous.isEnableSwipeTab` | The author does not know. |
| Confirm Ticket Creation From Check-Ins | `miscellaneous.isConfirmTicketCreationFromCheckIn` | A ticket from Check-In first asks "Are you sure you want to create ticket?". |
| Require Tech Before Work | `miscellaneous.isRequireTechBeforeWork` | A technician must be picked before the second service starts. |
| Auto Start Timing On Ticket Create | `miscellaneous.autoStartTimingOnTicketCreate` | A ticket without services starts timing when it is created. The manual says OFF waits for "Start", its picture still shows a time up to "Now". |
| Keep Last Selected Technician | `miscellaneous.useLastSelectedTech` | A technician that you change for the second service is used for the next ones too. |
| Keep Assigned Tech | `miscellaneous.isKeepAssignedTech` | A ticket from a check-in keeps the booked technicians, even when you pick another from the queue. Turn on "Show Check In Popup" of the Waiting List too. |
| Disable Back To Home On Print | `miscellaneous.isBackToHomeDisabledOnPrint` | The screen stays after printing a work order. OFF goes back to the home page. |
| Show Next Appt | `employeeQueue.isShowNextAppt` | Technician cards in the queue show the next appointment. |
| Show Next Appt Type | `employeeQueue.isShowNextApptType` | The cards also show the type of that appointment. The manual lists Chosen Tech, Online and Any Tech, its picture shows "Misc". |
| Overtime Ticket Status | `miscellaneous.isShowOvertimeStatus` | Needed, with "Show Overtime On Ticket Item", for the overtime mark. |
| Vertical Technician Queue Layout | `employeeQueue.useVerticalQueueLayout` | The technician queue is vertical. |
| Split Ticket View by Technician | `miscellaneous.isShowSingleTicket` | A ticket with several technicians shows once per technician, with the same number. |
| Skip Change Due Dialog | `miscellaneous.isSkipChangeDueDialog` | Skips the "CHANGE DUE" popup. It still shows when the customer gave more than the total. |
| Restrict Employee Discount | `miscellaneous.isRestrictEmployeeDiscount` | The author does not know. |
| Auto Return to Queue | `miscellaneous.isAutoDoneOnDuration` | A ticket from an appointment or waiting list starts by itself. After its duration a service is done, the technician returns to the queue, and the next one starts. |
| Show Overtime On Ticket Item | `miscellaneous.isShowOvertimeOnTicketItem` | Shows a red "O" for a technician who works overtime, also after the ticket is done. "Overtime Ticket Status" must be on too. |
| Sum Service Duration | `miscellaneous.isSumDuration` | Two services that start together count down the sum of their durations. |
| Keep Create Time | `miscellaneous.isKeepCreateTime` | A done ticket shows when it was created and when its last service ended. Inside, each service shows when it was added and done. |
| Enable Referral Program | `miscellaneous.isReferralProgramEnabled` | Not in the manual |
| Ticket Draft | `miscellaneous.isTicketDraft` | Starting a ticket starts only its first service. Also set "Auto Set After Save/Hold Ticket" to Waiting. |
| Allow Uncombine Ticket | `miscellaneous.isAllowUncombineTicket` | Combined tickets can be split again with "UNCOMBINE", if they have no payment. |
| Blank Ticket Draft | `miscellaneous.isBlankTicketDraft` | A new ticket without services is removed when you cancel it. |
| Auto Clock In On Ticket | `miscellaneous.isAutoClockInOnTicket` | Not in the manual |
| Tip Guide Based On Subtotal | `miscellaneous.tipGuideBasedOnTotalTicket` | The tip guide of the Check Out app counts from price minus discounts, without tax. OFF counts from the total on the terminal. |
| Split Tip With Zero Amount | `miscellaneous.splitTipForceZero` | An equal tip split also includes services with a price of zero. |
| Skip Confirm Adjust Tip | `miscellaneous.skipConfirmAdjustTip` | Adjusting a tip opens the tip screen at once. OFF first shows "The current tip amount is:" with "ADJUST TIP". |
| Skip Adjust Tip Screen | `miscellaneous.skipScreenAdjust` | Skips the tip adjust screen when the terminal has tips off and no tip prompt. The author also writes "don't know" here. |
| Prefill Tip | `miscellaneous.isPrefillTip` | Meant to stop staff from losing the first tip by adjusting it to zero. |
| Multiple Discounts | `isEnableMultiDiscount` | A ticket or item takes several discounts, counted from top to bottom. OFF takes one. |
| Hide Discount Commission | `isHideDiscountCommission` | The discount list does not ask who absorbs the discount. |
| Allow Manual Cash Discount Changes | `miscellaneous.allowManualCashDiscountChange` | A trash icon removes or adds the cash discount fee. |
| Auto Apply Discount Commission | `miscellaneous.isAutoApplyDiscountCommission` | Each discount item gets a default for who absorbs it: technician, owner or a percentage. The ticket applies it by itself, and you can still change it. |
| Apply Discount After Loyalty | `miscellaneous.isDiscountAfterLoyalty` | A percentage discount on the ticket counts after the loyalty points are used. |
| Tip Input By Cent | `miscellaneous.isTipInputByCent` | Not in the manual |
| Show Notes In Ticket | `miscellaneous.isShowNotesInTicket` | Shows the service note under the service name. The manual says on the Tickets screen, its picture shows the receipt preview. |
| Show Service Note | `miscellaneous.isShowServiceNote` | The customer history shows service notes. |
| Horizontal Ticket Layout | `miscellaneous.isTicketViewHorizontal` | Blue only: the categories are horizontal, not vertical. |
| Show Closed Ticket Summary | `companySalon.isShowClosedTicketSummary` | A row of totals shows under the closed tickets. |
| Show Paid Ticket Summary | `companySalon.isShowPaidTicketSummary` | A row of totals shows under the ticket payments. |
| Hold To View Ticket Details | `miscellaneous.enableHoldViewTicketDetails` | Press and hold a ticket to see its details. |
| Hide Card Value Gift Card | `miscellaneous.isHideCardValueGiftCard` | Hides "CARD VALUE" of a gift card. |
| Show Technician Color Indicator | `miscellaneous.isShowTechnicianColor` | The ticket view shows a color for each technician. |
| Show Link Appointment | `miscellaneous.isEnableLinkApptDeposit` | Picking a customer on a new ticket offers their appointments to link. |
| Require Deposit To Link Appointment | `miscellaneous.isNotRequireDeposit` | With "Show Link Appointment" on, only appointments with a deposit can be linked. |
| Disable Skip CheckOut Process | `miscellaneous.isAllowSkipCheckOutProcess` | The signature pad cannot skip any checkout step. |
| Manual Close Ticket (Only Blue Version) | `miscellaneous.isManualCloseTicket` | Blue only: a paid ticket stays open until you close it. |
| Disable Drawer Permission On Cash | `miscellaneous.disableDrawerOnCash` | The manual says the drawer opens only if the main technician has that permission, and OFF opens it without a check. The label says the opposite. |
| Hide Unlock Station | `miscellaneous.isHideUnlockStation` | A ticket locked by another station shows "Ticket Is Locked By Station #NUMBER." and cannot be viewed. OFF greys it out, with a button to unlock it. |
| Show Notification When No Tip | `miscellaneous.isSkipPaymentWhenNoTip` | Checkout shows "No tip has been added." or "The customer has already tipped in cash." The manual ties this to the signature pad. |
| Show Enter Link Customer | `miscellaneous.isShowEnterLinkCustomer` | Checkout shows an Enter button to link a customer. The "Link Customer To Ticket" feature must be on. |
| Require Tender Amount For Cash Payments | `miscellaneous.isRequireCashTender` | A cash payment needs the tender amount first. The picture shows "Please input tender amount." |
| Group Ticket Items By Technician | `miscellaneous.isGroupItemsByTechnician` | Not in the manual |
| Signature Pad Auto Process | `miscellaneous.isSignatureAutoProcess` | The ticket closes after signing, without "VERIFY SIGNATURE". The manual says it closes, its picture shows the ticket still open. |
| Show Survey Confirm | `miscellaneous.isConfirmSendSurvey` | Blue only: closing a ticket asks whether to send a survey. |
| Hide All Ticket Status In Ticket View | `miscellaneous.hideAllStatusTicket` | The author does not know. |
| Apply Sort By Status | `miscellaneous.applySortByStatus` | Tickets sort by the set order of statuses. |
| Allow Tip Receptionist | `miscellaneous.isAllowNonCashTipOther` | Not in the manual |
| Sort Tickets After Combine | not seen | Sorts tickets after a combine, by ticket number or alphabet. The main ticket is last. |
| Font Size in Ticket | not seen | The manual says it sizes the technician name on tickets, like the next row. Item names are 3px bigger than this value. |
| Technician Font Size | not seen | The size of technician names on tickets. |
| Auto Set After Save/Hold Ticket | not seen | The status that a ticket gets on save or hold: Done, Waiting or In Service. |
| Hide Ticket Status On Main Screen | not seen | Picks statuses that the main screen does not show: None, Done, Waiting or In Service. |

## Advanced > Tech App

The tech app is the app for technicians, which the manual calls Galaxy Me.

| Setting | Name inside | What it does |
| --- | --- | --- |
| Show Customer On Ticket | `miscPrinting.isShowCustomerOnPaid` | Not in the manual |
| Show Service Paid Deductions | `miscPrinting.isShowServicePadDeductions` | Tickets in the tech app show service deductions. |
| Show Work Order In Service | `miscellaneous.isShowWorkOrderInservice` | The tech app shows tickets that are still in service. |
| Receive Notify When Check-In Appointment | `miscellaneous.isReceiveNotifyWhenCheckInAppt` | The manual only names it. Its picture shows a "Check-in Appointment" notification. |
| Show Cash Received Work Order | `miscellaneous.isShowCashReceivedWorkOrder` | Tickets in the tech app show "Cash Received". |
| Hide Service Commission | `miscellaneous.techAppHideServiceCommission` | Payroll in the tech app hides the service commission. |
| Hide Net Non-Cash Tip | `miscellaneous.techAppHideNetNonCashTip` | Payroll in the tech app hides the net non-cash tip. |
| Hide Pay 1 | `miscellaneous.techAppHidePay1` | Hides Pay 1 in the payroll of the tech app. Whether that is cash or check is [not clear](features/payroll.md#ask-a-person-first). |
| Hide Pay 2 | `miscellaneous.techAppHidePay2` | Hides Pay 2 in the payroll of the tech app. Whether that is cash or check is [not clear](features/payroll.md#ask-a-person-first). |
| Hide Daily Net Comm | `miscellaneous.techAppHideDailyNetComm` | Not in the manual |
| Hide Daily NC Tip | `miscellaneous.techAppHideDailyNcTip` | Payroll in the tech app hides the daily non-cash tip. |
| Hide Customer Detail For Tech | `miscellaneous.hideCustomerDetailForTech` | Hides customer history, so a technician does not see the appointments of others. Hidden parts show "***". |
| Receive Notify When Cancel Appointment | `miscellaneous.isReceiveNotifyWhenCancelAppt` | A cancel on the POS or online notifies the technician. The picture titles it "Updated - Appointment". |
| Pin Switch Store To Top | `miscellaneous.isMoveIconSwitchStoreToTop` | The button to switch stores is at the top, and OFF puts it at the bottom. The technician needs access to the stores. |
| Hide Bell Icon | `miscellaneous.isHideBellIcon` | Hides the bell icon at the top right of the home screen. |
| View All Services in Appointments | `miscellaneous.isViewAllServicesInAppt` | A technician also sees the services of other technicians on a shared appointment. |
| Combine Services By Appointment In List View | `miscellaneous.isCombineApptServicesInListView` | The list joins appointments that follow each other, start together or are one group. |
| Hide Customer Phone | `miscellaneous.isHideCustomerPhoneTechApp` | Hides the phone number of the customer. |
| Hide Clock In/Out Close Out | `miscellaneous.isHideClockInOutCloseOut` | The technician report hides clock in and clock out. |
| Hide Earnings Today | `miscellaneous.isHideEarningTodayTechApp` | Hides the earnings of today. |
| Allow Tech Receive Notify Review | `miscellaneous.isTechReceiveNotifyReview` | The manual only names it. |
| Tech Receive Review Notify Only For Own Tickets | `miscellaneous.isTechReceiveOwnTicketReviewOnly` | The manual only names it. |
| Allow technician to view receipt on Review | `miscellaneous.isAllowTechViewReceiptOnReview` | Not in the manual |
| Allow Owner Receive Notify Review | `miscellaneous.isTurnOnNotifyReviewForOwner` | The manual only names it. |
| Hide Confirm Email/SMS | `miscellaneous.hideConfirmEmailSMS` | The manual only names it. Its pictures show a status menu without "SMS Confirmed" and "Email Confirmed" at ON. |
| Manual Send Notify Tech | `miscellaneous.isManualSendNotifyTech` | An appointment gets a "Notify Tech" action to tell the technician. |
| Prevent Sending Notification When Editing Appointment | `miscellaneous.isPreventSendNotifyEditAppt` | Editing an appointment sends no notification. |
| Hide Appointment Notes | `miscellaneous.isHideApptNoteTechApp` | Not in the manual |
| Hide Customer Notes | `miscellaneous.isHideCustomerNoteTechApp` | Not in the manual |
| Allow Tech to Receive Ticket Notifications | `miscellaneous.isTechReceiveNotifyTicket` | A technician is notified when the POS creates a ticket for them. The picture shows "New Service Assigned". |
| Hide Non-Request Appointments | `miscellaneous.isHideNonRequestAppointment` | With the next switch also on, the app does not show "any tech" appointments. |
| Turn Off Notifications For Non-Request Appointments | `miscellaneous.isTurnOffNotifyForNonRequestAppt` | With the switch above also on, the app sends no notifications for "any tech" appointments. |
| Show Daily Professional Fee Label On Payroll | `miscPrinting.isLabelDailyServicesFee` | Payroll shows the daily professional fee. |
| Show Tip & Cash Received On Payroll Preview | `miscellaneous.isShowTipCashReceivedPayrollPreview` | The author does not know. |
| Hide Summary | `miscellaneous.isHideSummary` | The author does not know. |
| Show Payment Details On Tickets | `miscellaneous.isShowPaymentDetailsTechApp` | Not in the manual |
| Show Ticket Tip | not seen | Shows the tip of each ticket, and the manual says it moved to the "Mobile Access" tab of an employee. Its pictures highlight the customer name, not the tip. |
| Hide Products Commission | not seen | Hides the product commission on payroll. |
| Hide Tax Withheld On Cash | not seen | Hides the tax withheld on cash on payroll. |

## Required Passwords

The manual explains only some of these, on its page about permissions and on its page about creating tickets.
When the switch is on, the POS asks for a password, and the technician of that password needs the permission.
Without the permission, the manual says the app shows "Technician not found or does not have permission".
Its picture shows "Technician not found or not have permission".

| Setting | Name inside | What it does |
| --- | --- | --- |
| Cancel Appointment | `requiredLogon.isEnforceLogonCancelAppt` | Not in the manual |
| Quick Sale | `requiredLogon.isEnforceLogonForFastSale` | The manual only says: with no password here, the default "Quick Sale" employee must be clocked in to create a ticket. |
| Refund | `requiredLogon.isEnforceLogonForRefund` | Not in the manual |
| Appointment | `requiredLogon.isEnforceLogonForAppointment` | Opening the appointment book asks for a password. |
| Waiting List | `requiredLogon.isEnforceLogonForWaitingList` | Opening the waiting list asks for a password. The manual calls this switch "Waiting". |
| Add Waiting | `requiredLogon.isEnforceLogonForAddWaiting` | Adding a customer with "WAIT" asks for a password. |
| Open Ticket | `requiredLogon.isEnforceLogonToOpenTicket` | Opening a ticket in progress asks for a password. |
| Void Ticket | `requiredLogon.isEnforceLogonForVoidTicketOrItems` | Not in the manual |
| Void Items | `requiredLogon.isEnforceLogonForVoidItems` | Not in the manual |
| Turn Detail | `requiredLogon.isEnforceLogonForTurnDetail` | Opening the turn details asks for a password. |
| View Turn Receipt | `requiredLogon.isEnforceViewTurnReceipt` | Not in the manual |
| Manual Cash Drawer | `requiredLogon.isEnforceLogonForManualCashDrawer` | Not in the manual |
| Adjust Turn | `requiredLogon.isEnforceAdjustTurn` | Not in the manual |
| Add/Remove Late Turn | `requiredLogon.isEnforceAddRemoveLateTurn` | Not in the manual |
| Change Discount Commission Type | `requiredLogon.isEnforceChangeDiscountCommissionType` | Not in the manual |
| Closed Ticket | `requiredLogon.isEnforceCloseTicket` | Opening the closed tickets asks for a password. The manual calls this switch "Close Ticket". |
| Cash Payment | `requiredLogon.isEnforceForCashPayment` | A cash payment asks for a password. |
| Reopen Ticket | `requiredLogon.isEnforceForReopenTicket` | Reopening a closed ticket asks for a password. |
| Create Ticket | `requiredLogon.isEnforceForCreateTicket` | Not in the manual |
| Skip Link Customer | `requiredLogon.isSkipLinkCustomer` | Not in the manual |
| Skip Link Appt | `requiredLogon.isSkipLinkDepositAppt` | Not in the manual |
| Technician View Report | `requiredLogon.isEnforceViewTechnicianReport` | Not in the manual |
| Skip Waiting Customer | `requiredLogon.isSkipWaitingCustomer` | Not in the manual |
| View Customer Detail | `requiredLogon.isEnforceLogonForCustomerDetail` | Not in the manual |

## Waiting List

| Setting | Name inside | What it does |
| --- | --- | --- |
| Select Checked-in Customer | `waitingList.isUseRequestedTech` | Not in the manual |
| Service Hint | `waitingList.isShowServiceHint` | Not in the manual |
| Ticket Number | `waitingList.isShowTicketNumber` | Not in the manual |
| Technician | `waitingList.isShowTechnician` | Not in the manual |
| Remove Paid Customers | `waitingList.isRemovePaidItems` | Not in the manual |
| Appt Time | `waitingList.isShowApptTime` | Not in the manual |
| Show Status# on CHECK-INS | `waitingList.isShowQueueNumber` | Not in the manual |
| Show Check In Popup | `waitingList.isShowCheckInPopup` | The manual only says to turn it on together with "Keep Assigned Tech". |
| Show Customer Note | `waitingList.isShowCustomerNote` | Not in the manual |
| Show Phone | `waitingList.isShowPhone` | Not in the manual |
| Enable Check In Reward | `waitingList.isEnableCheckInReward` | Not in the manual |
| Highlight Paid Waiting | `waitingList.isHighlightPaidWaiting` | Not in the manual |
| Create Ticket By QR | `waitingList.isCreateTicketByQR` | Not in the manual |
| Show Phone On Print | `waitingList.isShowCustomerOnPrinting` | Not in the manual |
| Display Appt Type (Technician Name) | `waitingList.isDisplayApptType` | Not in the manual |
| Allow Select Same Category/Service Items | `waitingList.allowSelectSameCategory` | Not in the manual |
| Allow Edit Waiting Status | `waitingList.allowEditWaitingStatus` | Not in the manual |
| Allow View Waiting | `waitingList.allowViewWaiting` | Not in the manual |
| Allow Edit Service Duration (BLUE Version) | `waitingList.allowEditServiceDuration` | Not in the manual |
| Change Waiting List Allow Update Ticket | `waitingList.isUpdateTicketWhenWaitingListChange` | Not in the manual |
| Open Create Appt Page When Making an Appt | `waitingList.openCreateApptFromMaking` | Not in the manual |
| Create Ticket Blank | `waitingList.isDontCreateItems` | Not in the manual |
| Highlight Done Waiting | `waitingList.isHighlightDoneWaiting` | Not in the manual |
| Keep Any Tech On Waiting List | `waitingList.isKeepTechnicianNextAvailable` | Not in the manual |
| Hide Customer Name For Any Tech Appt | `waitingList.isHideCustomerNameNonRequest` | Not in the manual |
| Business Policy | `waitingList.isShowPolicy` | Not in the manual |
| Waitlist # (Auto Prompt Wait List Number) | `waitingList.isAutoPromptWaitListNumber` | Not in the manual |
| Ask Customer for Phone# When Pay Ticket | `waitingList.isAskCustomerForPhone` | The manual only names its group, "Link Customer To Ticket", which "Show Enter Link Customer" needs. |

## Other pages with switches

These pages of the portal have switches too, without rows here:

- Email & SMS: 30
- Company Profile: 19
- Check In Online > Workstation: 27
- Gift Setup: 5
- Printing > Appointment: 3
- Printing > Customer: 16
- Printing > Employees: 60
- Printing > Transactions: 18
- Printing > Sale Report: 1
- Advanced > AIO: 2

Our list shows no switch on Check In Online > Customer Display, Printing > Receipt Footer Message, Advanced > Payroll Tab Settings, Advanced > Overtime Calculation, Online Block Dates and Payment Types.
A picture in the manual shows a switch for each tab on Payroll Tab Settings.
For Overtime Calculation, the manual explains the choices "None", "Daily" and "Weekly", and "Overtime Threshold (Hours)".

## Which of our cases need which setting

- `APT-11` needs "Add / Edit Past Appts" off, "Hide Column Any Tech" off, and at least one day in "View Appt Prior Days".
- `APT-1` needs "Go Back to Current Date" on, and "Hide Column Any Tech" off. Its part about the zoom, which nobody has automated yet, needs "Enable Zoom In / Zoom Out" on.
