Feature: Ticket drafts

  # Merged from:
  # - DRAFT-1: Ticket Draft OFF: waiting list creates a real ticket
  # - DRAFT-7: Blank Ticket Draft OFF: Back keeps the empty ticket
  # - DRAFT-10: Blank Ticket Draft OFF: Cancel keeps the empty ticket
  @DRAFT-1 @todo
  Scenario: Tickets without drafts

    Part DRAFT-1: Ticket Draft OFF: waiting list creates a real ticket
    The ticket is started at once

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Ticket Draft = OFF
    - Notes from the old test: Ticket Draft =====================

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "Blank Ticket" to expand details
    10. Select the "Create Ticket" on the Daily Task
    11. Click on the "Void Ticket" button
    12. Select the reason "Mistake"
    13. Click on the "confirm" button in the popup dialog
    14. Select the "WAITING LIST" tab
    15. Remove every waiting of the customer "Blank Ticket"
    16. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the "Ticket View" screen
    [10] See the service "Manicure" in the cart
    [10] See the "Void Ticket" button on the ticket
    [10] Do NOT see the "Start Ticket" button on the ticket
    [12] See a popup dialog with title "Confirm Void"
    [13] See the selected "SERVICE" tab on the Home page

    Part DRAFT-7: Blank Ticket Draft OFF: Back keeps the empty ticket
    The empty ticket stays on the SERVICE tab

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = OFF
    - Notes from the old test: Blank Ticket Draft =====================

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Go back to the HOME page
    4. Open the ticket of "Dylan" from the Home page
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [3] See a ticket of "Dylan" on the Home page
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page

    Part DRAFT-10: Blank Ticket Draft OFF: Cancel keeps the empty ticket
    The empty ticket stays on the SERVICE tab

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = OFF

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Click on the "Cancel" button
    4. Open the ticket of "Dylan" from the Home page
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [3] See the selected "SERVICE" tab on the Home page
    [3] See a ticket of "Dylan" on the Home page
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - DRAFT-2: Ticket Draft ON: draft from the waiting list
  # - DRAFT-5: Ticket Draft ON: starting a waiting list draft starts only the first service
  # - DRAFT-6: Ticket Draft ON: starting an appointment draft starts only the first service
  @DRAFT-2 @todo
  Scenario: A draft from the waiting list and an appointment

    Part DRAFT-2: Ticket Draft ON: draft from the waiting list
    The waiting creates a draft that is started afterwards

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Ticket Draft = ON
    - Notes from the old test: Create a ticket draft from the Waiting List; leaving it keeps nothing.

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "Blank Ticket" to expand details
    10. Select the "Create Ticket" on the Daily Task
    11. Go back to the HOME page
    12. Select the "WAITING LIST" tab
    13. Click on the first row for customer "Blank Ticket" to expand details
    14. Select the "Create Ticket" on the Daily Task
    15. Click on the "Start Ticket" button
    16. Click on the "confirm" button in the popup dialog
    17. Click on the "Void Ticket" button
    18. Select the reason "Mistake"
    19. Click on the "confirm" button in the popup dialog
    20. Select the "WAITING LIST" tab
    21. Remove every waiting of the customer "Blank Ticket"
    22. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the "Ticket View" screen
    [10] See the service "Manicure" in the cart
    [10] See the ticket without a ticket number
    [10] See the "Start Ticket" button on the ticket
    [10] Do NOT see the "Void Ticket" button on the ticket
    [11] Do NOT see a ticket of "Dylan" on the Home page
    [12] See the customer "Blank Ticket" in the waiting list
    [14] See the "Ticket View" screen
    [15] See a popup dialog with title "Start Ticket"
    [16] See the "Void Ticket" button on the ticket
    [16] See a ticket number on the ticket and remember it as "STARTED"
    [18] See a popup dialog with title "Confirm Void"
    [19] See the selected "SERVICE" tab on the Home page

    Part DRAFT-5: Ticket Draft ON: starting a waiting list draft starts only the first service
    The other services keep waiting

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Ticket Draft = ON
    - Notes from the old test: US 8626 from the waiting list: starting the draft starts only the first service.

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Add the "Pedicure" service to the cart
    9. Click on the "Dylan" text inside the content section of the opening dialog
    10. Click on the "SAVE" button
    11. Click on the first row for customer "Blank Ticket" to expand details
    12. Select the "Create Ticket" on the Daily Task
    13. Click on the "Start Ticket" button
    14. Click on the "confirm" button in the popup dialog
    15. Click on the "Void Ticket" button
    16. Select the reason "Mistake"
    17. Click on the "confirm" button in the popup dialog
    18. Select the "WAITING LIST" tab
    19. Remove every waiting of the customer "Blank Ticket"
    20. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure, Pedicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See a popup dialog with title "Pick Technician"
    [10] See the selected "WAITING LIST" tab on the Home page
    [12] See the "Ticket View" screen
    [12] See the "Start Ticket" button on the ticket
    [13] See a popup dialog with title "Start Ticket"
    [14] See the "Void Ticket" button on the ticket
    [14] See the service "Manicure" with the status "InService" in the cart
    [14] See the service "Pedicure" with the status "Wait" in the cart
    [16] See a popup dialog with title "Confirm Void"
    [17] See the selected "SERVICE" tab on the Home page

    Part DRAFT-6: Ticket Draft ON: starting an appointment draft starts only the first service
    The other services keep waiting (US 8626)

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jerry is clocked in
    - Setting: Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "05:20 AM" for "Jerry"
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Add the "0000009876" customer
    7. Click on the "SAVE" button
    8. Select the booked of "Blank Ticket"
    9. Click on the "Check In" span
    10. Click on the "Start Ticket" button
    11. Click on the "confirm" button in the popup dialog
    12. Click on the "Void Ticket" button
    13. Select the reason "Mistake"
    14. Click on the "confirm" button in the popup dialog
    15. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    16. Select the booked of "Blank Ticket"
    17. Click on the "Delete" button
    18. Click on the "confirm" button in the popup dialog
    19. Go back to the HOME page
    20. Clock out the timesheet with PIN "<PIN: Jerry>"

    Data:
    Technician: Jerry
    Customer: 0000009876, Blank Ticket
    Service / product: Manicure, Pedicure
    Reason: Mistake
    Time: 05:20 AM

    Expected, with the number of the step:
    [1] See the employee "Jerry" in the employee list
    [2] The APPOINTMENT page opens
    [3] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [5] See the service "Pedicure" in the cart
    [6] See a new customer "Blank Ticket" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [9] See the "Ticket View From Appointment" screen
    [9] See the ticket without a ticket number
    [9] See the "Start Ticket" button on the ticket
    [10] See a popup dialog with title "Start Ticket"
    [11] See the "Void Ticket" button on the ticket
    [11] See the service "Manicure" with the status "InService" in the cart
    [11] See the service "Pedicure" with the status "Wait" in the cart
    [13] See a popup dialog with title "Confirm Void"
    [14] See the selected "SERVICE" tab on the Home page
    [15] The APPOINTMENT page opens
    [17] See a popup dialog with title "Confirm Delete"
    [18] Do NOT see the customer "Blank Ticket" booked

  # Merged from:
  # - DRAFT-3: Ticket Draft ON: draft from the Check-In popup
  # - DRAFT-4: Ticket Draft ON: draft from a Wait number
  @DRAFT-3 @todo
  Scenario: A draft from the popup and a wait number

    Part DRAFT-3: Ticket Draft ON: draft from the Check-In popup
    A waiting chosen in the popup creates a draft

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Ticket Draft = ON
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = ON
    - Notes from the old test: Create a ticket draft from the Check-In popup (tap the technician, pick the waiting, CREATE TICKET).

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Select the "SERVICE" tab
    10. Tap the technician "Dylan" once in the queue
    11. Select the waiting of the customer "Blank Ticket" in the waiting customers dialog
    12. Create the ticket from the waiting customers dialog
    13. Go back to the HOME page
    14. Select the "WAITING LIST" tab
    15. Remove every waiting of the customer "Blank Ticket"
    16. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the waiting customers dialog
    [12] See the "Ticket View" screen
    [12] See a new customer "Blank Ticket" on ticket
    [12] See the service "Manicure" in the cart
    [12] See the ticket without a ticket number
    [12] See the "Start Ticket" button on the ticket
    [13] Do NOT see a ticket of "Dylan" on the Home page

    Part DRAFT-4: Ticket Draft ON: draft from a Wait number
    Entering the wait number creates a draft

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Ticket Draft = ON
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = ON
    - Setting: Auto Prompt Wait List Number = ON
    - Notes from the old test: Create a ticket draft by entering a Wait # (Auto Prompt Wait List Number).

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Select the "SERVICE" tab
    10. Tap the technician "Dylan" once in the queue
    11. Enter the wait number of the customer "Blank Ticket"
    12. Go back to the HOME page
    13. Select the "WAITING LIST" tab
    14. Remove every waiting of the customer "Blank Ticket"
    15. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See a popup dialog with title "ENTER WAIT #"
    [11] See the "Ticket View" screen
    [11] See a new customer "Blank Ticket" on ticket
    [11] See the service "Manicure" in the cart
    [11] See the ticket without a ticket number
    [11] See the "Start Ticket" button on the ticket
    [12] Do NOT see a ticket of "Dylan" on the Home page

  # Merged from:
  # - DRAFT-8: Blank Ticket Draft ON: Back creates nothing
  # - DRAFT-9: Blank Ticket Draft ON: Cancel creates nothing
  # - DRAFT-11: Blank Ticket Draft ON: first item creates one ticket
  # - DRAFT-12: Blank Ticket Draft ON: HOLD creates the empty ticket
  # - DRAFT-15: Blank Ticket Draft ON: ticket created by an item is paid normally
  @DRAFT-8 @todo
  Scenario: Blank ticket draft

    Part DRAFT-8: Blank Ticket Draft ON: Back creates nothing
    No ticket is created and no turn is counted

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Remember the turn of "Dylan"
    3. Select the "Dylan" employee
    4. Go back to the HOME page
    5. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [3] See the ticket without a ticket number
    [4] Do NOT see a ticket of "Dylan" on the Home page
    [4] See the employee "Dylan" in the employee list
    [4] See the turn of "Dylan" unchanged

    Part DRAFT-9: Blank Ticket Draft ON: Cancel creates nothing
    No ticket is created and no turn is counted

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Remember the turn of "Dylan"
    3. Select the "Dylan" employee
    4. Click on the "Cancel" button
    5. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [4] See the selected "SERVICE" tab on the Home page
    [4] Do NOT see a ticket of "Dylan" on the Home page
    [4] See the employee "Dylan" in the employee list
    [4] See the turn of "Dylan" unchanged

    Part DRAFT-11: Blank Ticket Draft ON: first item creates one ticket
    Exactly one ticket is created with its number at once

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Add the "Pedicure" service to the cart
    5. Add the "Combo 1" service to the cart
    6. Go back to the HOME page
    7. Open the ticket of "Dylan" from the Home page
    8. Click on the "Void Ticket" button
    9. Select the reason "Mistake"
    10. Click on the "confirm" button in the popup dialog
    11. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure, Pedicure, Combo 1
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [2] See the ticket without a ticket number
    [5] See a ticket number on the ticket and remember it as "QUICK"
    [6] See exactly 1 ticket of "Dylan" on the Home page
    [9] See a popup dialog with title "Confirm Void"
    [10] See the selected "SERVICE" tab on the Home page

    Part DRAFT-12: Blank Ticket Draft ON: HOLD creates the empty ticket
    HOLD saves a ticket without items

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Click on the "Hold" button on the header
    4. Open the ticket of "Dylan" from the Home page
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [2] See the ticket without a ticket number
    [3] See a ticket of "Dylan" on the Home page
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page

    Part DRAFT-15: Blank Ticket Draft ON: ticket created by an item is paid normally
    The payment works as for a normal ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Pay the exact amount by "Cash"
    5. Select the "CLOSED TICKET" tab
    6. Search for the current ticket id
    7. Reopen to void the current ticket
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [3] See a ticket number on the ticket and remember it as "PAID"
    [4] See the selected "SERVICE" tab on the Home page
    [6] See the current ticket in closed tickets
    [7] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - DRAFT-13: Blank Ticket Draft ON: Fast Sale creates the ticket with the first item
  # - DRAFT-14: Blank Ticket Draft ON: Go Again is kept until an item is added
  @DRAFT-13 @todo
  Scenario: Blank draft with Fast Sale and Go Again

    Part DRAFT-13: Blank Ticket Draft ON: Fast Sale creates the ticket with the first item
    No ticket exists before an item is added

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Navigate to "FAST SALE" on the navigation bar
    3. Go back to the HOME page
    4. Navigate to "FAST SALE" on the navigation bar
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Open the ticket "FAST" from the Home page
    8. Click on the "Void Ticket" button
    9. Select the reason "Mistake"
    10. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Christ
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the "Ticket View" screen
    [2] See the user info "Christ" in the ticket
    [2] See the ticket without a ticket number
    [3] Do NOT see a ticket of "Christ" on the Home page
    [4] See the "Ticket View" screen
    [5] See a ticket number on the ticket and remember it as "FAST"
    [6] See a ticket of "Christ" on the Home page
    [9] See a popup dialog with title "Confirm Void"
    [10] See the selected "SERVICE" tab on the Home page

    Part DRAFT-14: Blank Ticket Draft ON: Go Again is kept until an item is added
    Leaving the empty ticket does not use Go Again

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Hold the "Dylan" employee two seconds
    3. Click on the "Add Go Again" in turn adjustment (wait until the page is loaded)
    4. Remember the queue position of "Dylan"
    5. Select the "Dylan" employee
    6. Go back to the HOME page
    7. Select the "Dylan" employee
    8. Add the "Manicure" service to the cart
    9. Go back to the HOME page
    10. Open the ticket "GOAGAIN" from the Home page
    11. Click on the "Void Ticket" button
    12. Select the reason "Mistake"
    13. Click on the "confirm" button in the popup dialog
    14. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "TURN" Adjustment
    [5] See the "Ticket View" screen
    [6] Do NOT see a ticket of "Dylan" on the Home page
    [6] See "Dylan" still at the remembered queue position
    [7] See the "Ticket View" screen
    [8] See a ticket number on the ticket and remember it as "GOAGAIN"
    [9] See a ticket of "Dylan" on the Home page
    [9] Do NOT see "Dylan" at a queue position
    [12] See a popup dialog with title "Confirm Void"
    [13] See the selected "SERVICE" tab on the Home page

  @DRAFT-16 @todo
  Scenario: Both draft settings ON: waiting list ticket still shows Start Ticket
    The two settings work together

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Blank Ticket Draft = ON
    - Setting: Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "Blank Ticket" to expand details
    10. Select the "Create Ticket" on the Daily Task
    11. Go back to the HOME page
    12. Select the "WAITING LIST" tab
    13. Remove every waiting of the customer "Blank Ticket"
    14. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the "Ticket View" screen
    [10] See the "Start Ticket" button on the ticket
    [10] Do NOT see the "Void Ticket" button on the ticket
    [11] Do NOT see a ticket of "Dylan" on the Home page
