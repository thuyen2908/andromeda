Feature: Check in

  # Merged from:
  # - CHECKIN-1: Create Waiting shows the right categories and services
  # - CHECKIN-2: Combo for Any Technician creates a ticket of the default waiting list technician
  # - CHECKIN-4: "Next Available Service" shows a service hint on the ticket
  @CHECKIN-1 @todo
  Scenario: Waiting without a chosen technician

    Part CHECKIN-1: Create Waiting shows the right categories and services
    Categories, services and "Next Available Service" are displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Navigate to "WAIT" on the navigation bar

    Expected, with the number of the step:
    [2] See the text "Create Waiting" visible
    [2] See the categories displayed correctly in check-in
    [2] See the services displayed correctly in check-in
    [2] See the "Next Available Service" service

    Part CHECKIN-2: Combo for Any Technician creates a ticket of the default waiting list technician
    The ticket of an Any Technician waiting goes to the default technician

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0000990331" customer
    4. Add the "Combo 1" service to the cart
    5. Click on the "Any Technician" text inside the content section of the opening dialog
    6. Click on the "SAVE" button (wait until the page is loaded)
    7. Click on the first row for customer "Check-in" to expand details
    8. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    9. Pay the exact amount by "Cash"

    Data:
    Technician: Any Technician, Christ
    Customer: 0000990331, Check-in
    Service / product: Combo 1
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the text "Create Waiting" visible
    [3] See a new customer "Check-in" on ticket
    [4] See a popup dialog with title "Pick Technician"
    [5] See the service "Combo 1" in the cart
    [5] See the duration "14 mins" in the cart
    [5] See the service "Manicure" in the cart
    [5] See the service "Pedicure" in the cart
    [5] See multiple "Any Technician" employees in the cart
    [5] See the employee "Any Technician" for all items in a package in the cart
    [6] See the selected "WAITING LIST" tab on the Home page
    [6] See the customer "Check-in" in the waiting list
    [6] See the service "Combo 1" in the waiting list
    [6] See the technician "Any Technician" in the waiting list
    [8] See the "Ticket View" screen
    [8] See the user info "Christ" in the ticket
    [9] See the selected "SERVICE" tab on the Home page

    Part CHECKIN-4: "Next Available Service" shows a service hint on the ticket
    The waiting creates a ticket of the default quick sale technician with the requested category as hint

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Waiting"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000069125" customer
    6. Add the "Next Available Service" service to the cart
    7. Click on the "Next Available" text inside the content section of the opening dialog
    8. Click on the "SAVE" button (wait until the page is loaded)
    9. Click on the first row for customer "Waiting" to expand details
    10. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    11. Add the "Acrylic removal" service to the cart
    12. Pay the exact amount by "Cash"

    Data:
    Technician: Next Available, Christ
    Customer: Waiting, 0000069125
    Service / product: Next Available Service, Acrylic removal
    Payment type: Cash

    Expected, with the number of the step:
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Waiting" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [7] See the service "MANI & PEDI" in the cart
    [7] See the employee "Next Available" in the cart
    [8] See the selected "WAITING LIST" tab on the Home page
    [8] See the customer "Waiting" in the waiting list
    [8] See the service "MANI & PEDI" in the waiting list
    [10] See the "Ticket View" screen
    [10] See the user info "Christ" in the ticket
    [10] See the service hint
    [10] See the hint details "MANI & PEDI (Next Available)"
    [11] See the cart showing 1 item added
    [11] See the "Christ" employee in the cart
    [12] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - CHECKIN-3: Waiting with two technicians creates a paid ticket and issues loyalty points
  # - CHECKIN-6: Make an appointment from a waiting and enter its duration
  @CHECKIN-3 @todo
  Scenario: Waiting with points and with an appointment

    Part CHECKIN-3: Waiting with two technicians creates a paid ticket and issues loyalty points
    The points of the ticket are added to the existing customer as Issuance

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0003281961" customer
    4. Add the "Manicure" service to the cart
    5. Click on the "Emily" text inside the content section of the opening dialog
    6. Add the "Pedicure" service to the cart
    7. Click on the "Claire" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "Alicu" to expand details
    10. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    11. Click on the "Pay" button
    12. Select the "Credit" payment type
    13. Fill the last 4 digits of card number "1234"
    14. Select the "VISA" on the menu
    15. Click on the "Close Ticket" button
    16. Open the GIFT_CARD_BALANCE page
    17. Click on the "LOYALTY" button
    18. Search gift card "0003281961"

    Data:
    Technician: Emily, Claire
    Customer: 0003281961, Alicu
    Service / product: Manicure, Pedicure
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 0003281961

    Expected, with the number of the step:
    [2] See the text "Create Waiting" visible
    [3] See a new customer "Alicu" on ticket
    [4] See a popup dialog with title "Pick Technician"
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 mins" in the cart
    [7] See the service "Pedicure" in the cart
    [7] See the duration "25 mins" in the cart
    [7] See the employee "Emily" in the cart
    [7] See the employee "Claire" in the cart
    [8] See the selected "WAITING LIST" tab on the Home page
    [8] See the customer "Alicu" in the waiting list
    [8] See the service "Manicure" in the waiting list
    [8] See the service "Pedicure" in the waiting list
    [8] See the technician "Emily" in the waiting list
    [8] See the technician "Claire" in the waiting list
    [10] See the "Ticket View" screen
    [10] See the user info "Emily" in the ticket
    [10] See the cart showing 2 item added
    [10] See the service "Manicure" in the cart
    [10] See the service "Pedicure" in the cart
    [10] See the employee "Emily" in the cart
    [10] See the employee "Claire" in the cart
    [14] See the payment history "VISA (1234)$14.42" visible
    [15] See the selected "SERVICE" tab on the Home page
    [18] See the first date is today in the loyalty detail list
    [18] See the first type "Issuance" in the loyalty detail list
    [18] See the first amount "28" in the gift card detail list

    Part CHECKIN-6: Make an appointment from a waiting and enter its duration
    Make Appt pins the waiting with a 10-minute duration, then the ticket is created and paid

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0000518691" customer
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Next Available Service" service to the cart
    6. Click on the "Next Available" text inside the content section of the opening dialog
    7. Click on the "SAVE" button (wait until the page is loaded)
    8. Click on the first row for customer "Duration" to expand details
    9. Select the "Make Appt" on the Daily Task
    10. Enter the amount "10"
    11. Click on the "OK" button in the popup dialog (wait until the page is loaded)
    12. Click on the first row for customer "Duration" to expand details
    13. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    14. Add the "Fill gel" service to the cart
    15. Pay the exact amount by "Cash"

    Data:
    Technician: Next Available, Christ
    Customer: 0000518691, Duration
    Service / product: Next Available Service, Fill gel
    Payment type: Cash
    Amount entered: 10

    Expected, with the number of the step:
    [2] See the text "Create Waiting" visible
    [3] See a new customer "Duration" on ticket
    [5] See a popup dialog with title "Pick Technician"
    [6] See the service "FULL SET & FILL IN" in the cart
    [6] See the employee "Next Available" in the cart
    [7] See the selected "WAITING LIST" tab on the Home page
    [7] See the customer "Duration" in the waiting list
    [7] See the service "FULL SET & FILL IN" in the waiting list
    [9] See a popup dialog with title "ENTER DURATION"
    [11] See the pin appointment
    [13] See the "Ticket View" screen
    [13] See the user info "Christ" in the ticket
    [13] See the service hint
    [13] See the hint details "FULL SET & FILL IN (Next Available)"
    [14] See the cart showing 1 item added
    [14] See the "Christ" employee in the cart
    [15] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - CHECKIN-5: Edit a waiting to add a service, then create the ticket
  # - CHECKIN-7: Delete a waiting
  # - LOG-2: Waiting Log records each change of a waiting
  @CHECKIN-5 @todo
  Scenario: Waiting list: add, edit, log and delete

    Part CHECKIN-5: Edit a waiting to add a service, then create the ticket
    The added service is saved in the waiting list and the ticket is created and paid

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Aloha>" by UI
    3. Navigate to "WAIT" on the navigation bar
    4. Add the "0000067001" customer
    5. Add the "Gel X" service to the cart
    6. Click on the "Aloha" text inside the content section of the opening dialog
    7. Click on the "SAVE" button (wait until the page is loaded)
    8. Click on the first row for customer "Editing" to expand details
    9. Select the "Edit" on the Daily Task
    10. Add the "Cut cuticle" service to the cart
    11. Click on the "Aloha" text inside the content section of the opening dialog
    12. Click on the "SAVE" button (wait until the page is loaded)
    13. Click on the first row for customer "Editing" to expand details
    14. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    15. Pay the exact amount by "Cash"

    Data:
    Technician: Aloha
    Customer: 0000067001, Editing
    Service / product: Gel X, Cut cuticle
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Aloha" in the employee list
    [3] See the text "Create Waiting" visible
    [4] See a new customer "Editing" on ticket
    [5] See a popup dialog with title "Pick Technician"
    [6] See the service "Gel X" in the cart
    [6] See the duration "30 mins" in the cart
    [6] See the employee "Aloha" in the cart
    [7] See the selected "WAITING LIST" tab on the Home page
    [7] See the customer "Editing" in the waiting list
    [7] See the service "Gel X" in the waiting list
    [7] See the technician "Aloha" in the waiting list
    [9] See the "Edit Waiting" screen
    [9] See a new customer "Editing" on ticket
    [9] See the service "Gel X" in the cart
    [9] See the employee "Aloha" in the cart
    [10] See a popup dialog with title "Pick Technician"
    [11] See the service "Cut cuticle" in the cart
    [11] See the duration "25 mins" in the cart
    [11] See multiple "Aloha" employees in the cart
    [12] See the selected "WAITING LIST" tab on the Home page
    [12] See the customer "Editing" in the waiting list
    [12] See the service "Gel X" in the waiting list
    [12] See the service "Cut cuticle" in the waiting list
    [14] See the "Ticket View" screen
    [14] See the user info "Aloha" in the ticket
    [15] See the selected "SERVICE" tab on the Home page

    Part CHECKIN-7: Delete a waiting
    The waiting is removed from the list after the confirmation

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0000697027" customer
    4. Select the "ADDITIONAL SERVICE" category
    5. Add the "Next Available Service" service to the cart
    6. Click on the "Next Available" text inside the content section of the opening dialog
    7. Click on the "SAVE" button (wait until the page is loaded)
    8. Click on the first row for customer "Delete" to expand details
    9. Select the "Delete" on the Daily Task
    10. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Next Available
    Customer: 0000697027, Delete
    Service / product: Next Available Service

    Expected, with the number of the step:
    [2] See the text "Create Waiting" visible
    [3] See a new customer "Delete" on ticket
    [5] See a popup dialog with title "Pick Technician"
    [6] See the service "ADDITIONAL SERVICE" in the cart
    [6] See the employee "Next Available" in the cart
    [7] See the selected "WAITING LIST" tab on the Home page
    [7] See the customer "Delete" in the waiting list
    [7] See the service "ADDITIONAL SERVICE" in the waiting list
    [9] See a popup dialog with title "Remove Confirmation"
    [10] Do NOT see the customer "Delete" in the waiting list

    Part LOG-2: Waiting Log records each change of a waiting
    The actions made on a waiting are written to the log with the right data
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip
    - Notes from the old test: Need to check again

    Steps:
    1. Open the HOME page
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0003281961" customer
    4. Add the "Manicure" service to the cart
    5. Click on the "Emily" text inside the content section of the opening dialog
    6. Click on the "SAVE" button
    7. Click on the header menu
    8. Select the "Logging" label in the menu list
    9. Select the "Waiting Log" label in the expanded list
    10. Go back to the HOME page
    11. Select the "WAITING LIST" tab (wait until the page is loaded)
    12. Click on the first row for customer "Alicu" to expand details
    13. Select the "Edit" on the Daily Task
    14. Click to change technician of the "Manicure" service in the cart
    15. Click on the "Addison" text inside the content section of the opening dialog
    16. Click on the "SAVE" button
    17. Click on the header menu
    18. Select the "Logging" label in the menu list
    19. Select the "Waiting Log" label in the expanded list
    20. Go back to the HOME page
    21. Select the "WAITING LIST" tab
    22. Click on the first row for customer "Alicu" to expand details
    23. Select the "Create Ticket" on the Daily Task
    24. Go back to the HOME page
    25. Click on the header menu
    26. Select the "Logging" label in the menu list
    27. Select the "Waiting Log" label in the expanded list
    28. Go back to the HOME page
    29. Select "Addison" employee at queue
    30. Click on the "Void Ticket" button
    31. Select the reason "Mistake"
    32. Click on the "confirm" button in the popup dialog
    33. Select the "WAITING LIST" tab
    34. Click on the first row for customer "Alicu" to expand details
    35. Select the "Delete" on the Daily Task
    36. Click on the "confirm" button in the popup dialog

    Data:
    Customer: 0003281961, Alicu
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] The CREATE_WAITING page opens
    [2] See the text "Create Waiting" visible
    [2] See the categories displayed correctly in check-in
    [2] See the services displayed correctly in check-in
    [2] See the "Next Available Service" service
    [3] See a new customer "Alicu" on ticket
    [4] See a popup dialog with title "Pick Technician"
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 mins" in the cart
    [6] Toast message "Your information has been successfully added to the waiting list!" is shown, then disappears
    [6] See the selected "WAITING LIST" tab on the Home page
    [6] See the customer "Alicu" in the waiting list
    [6] See the service "Manicure" in the waiting list
    [9] The WAIT_LOG page opens
    [9] See the "Waiting List Log" screen
    [9] The first activity history row should show the "ticket number" "0"
    [9] The first activity history row should show the "action" "Create"
    [9] The first activity history row should show the "phone number" "(000) 328-1961"
    [9] The first activity history row should show the "customer" "Alicu"
    [9] The first activity history row should show the "service" "Manicure"
    [9] The first activity history row should show the "technician" "Emily"
    [13] See the "Edit Waiting" screen
    [14] See a popup dialog with title "Change Technician"
    [15] See the "Addison" employee in the cart
    [16] Toast message "Your information has been successfully added to the waiting list!" is shown, then disappears
    [16] See the selected "WAITING LIST" tab on the Home page
    [16] See the customer "Alicu" in the waiting list
    [16] See the service "Manicure" in the waiting list
    [19] The WAIT_LOG page opens
    [19] See the "Waiting List Log" screen
    [19] The first activity history row should show the "ticket number" "0"
    [19] The first activity history row should show the "action" "Edit"
    [19] The first activity history row should show the "phone number" "(000) 328-1961"
    [19] The first activity history row should show the "customer" "Alicu"
    [19] The first activity history row should show the "service" "Manicure"
    [19] The first activity history row should show the "technician" "Addison"
    [23] See the "Ticket View" screen
    [27] The WAIT_LOG page opens
    [27] See the "Waiting List Log" screen
    [27] The first activity history row should show the "action" "Edit"
    [27] The first activity history row should show the "phone number" "(000) 328-1961"
    [27] The first activity history row should show the "customer" "Alicu"
    [27] The first activity history row should show the "service" "Manicure"
    [27] The first activity history row should show the "technician" "Addison"
    [29] See the "Ticket View" screen
    [31] See a popup dialog with title "Confirm Void"
    [32] See the selected "SERVICE" tab on the Home page
    [35] See a popup dialog with title "Remove Confirmation"
    [36] Do NOT see the customer "Alicu" in the waiting list

  # Merged from:
  # - CHECKIN-8: Check-in ticket changes owner when the first technician's service is voided
  # - CHECKIN-9: Create the ticket again after voiding it
  # - CHECKIN-13: Warning for a No Show customer in check-in and ticket creation
  @CHECKIN-8 @todo
  Scenario: Waiting: void, create again, No Show warning

    Part CHECKIN-8: Check-in ticket changes owner when the first technician's service is voided
    A check-in ticket goes to the technician of the remaining service

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Victoria is clocked in

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0000251689" customer
    4. Add the "Acrylic removal" service to the cart
    5. Click on the "Victoria" text inside the content section of the opening dialog
    6. Click on the "SAVE" button (wait until the page is loaded)
    7. Click on the first row for customer "Update-user" to expand details
    8. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    9. Add the "Pedicure" service to the cart
    10. Select the service "Pedicure" in the cart
    11. Select the "Anna" employee in the list item employee
    12. Select the group "Nails"
    13. Select the service "Acrylic removal" in the cart
    14. Select the function "VOID ITEM" on the menu
    15. Select the reason "Wrong Item"
    16. Pay the exact amount by "Cash"

    Data:
    Technician: Victoria, Anna
    Customer: 0000251689, Update-user
    Service / product: Acrylic removal, Pedicure
    Payment type: Cash
    Reason: Wrong Item

    Expected, with the number of the step:
    [1] See the employee "Victoria" in the employee list
    [2] See the text "Create Waiting" visible
    [3] See a new customer "Update-user" on ticket
    [4] See a popup dialog with title "Pick Technician"
    [5] See the service "Acrylic removal" in the cart
    [5] See the duration "30 mins" in the cart
    [5] See the employee "Victoria" in the cart
    [6] See the selected "WAITING LIST" tab on the Home page
    [6] See the customer "Update-user" in the waiting list
    [6] See the service "Acrylic removal" in the waiting list
    [6] See the technician "Victoria" in the waiting list
    [8] See the "Ticket View" screen
    [8] See the user info "Victoria" in the ticket
    [8] See the "Pedicure" service
    [9] See the service "Pedicure" in the cart
    [10] See the ticket function menu
    [11] See a popup dialog with title "SELECT TURN GROUP"
    [12] See the "Anna" employee in the cart
    [15] Do NOT see the service "Acrylic removal" in the cart
    [15] See the user info "Anna" in the ticket
    [16] See the selected "SERVICE" tab on the Home page

    Part CHECKIN-9: Create the ticket again after voiding it
    A waiting whose ticket was voided can create a new ticket that is paid

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0000592071" customer
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Full set" service to the cart
    6. Click on the "Anna" text inside the content section of the opening dialog
    7. Click on the "SAVE" button (wait until the page is loaded)
    8. Click on the first row for customer "Recreate" to expand details
    9. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    10. Click on the "Void Ticket" button
    11. Select the reason "Mistake"
    12. Click on the "confirm" button in the popup dialog
    13. Select the "WAITING LIST" tab (wait until the page is loaded)
    14. Click on the first row for customer "Recreate" to expand details
    15. Select the "Create Ticket" on the Daily Task
    16. Pay the exact amount by "Cash"

    Data:
    Technician: Anna
    Customer: 0000592071, Recreate
    Service / product: Full set
    Payment type: Cash
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the text "Create Waiting" visible
    [3] See a new customer "Recreate" on ticket
    [5] See a popup dialog with title "Pick Technician"
    [6] See the service "Full set" in the cart
    [6] See the duration "25 mins" in the cart
    [7] See the selected "WAITING LIST" tab on the Home page
    [7] See the customer "Recreate" in the waiting list
    [7] See the service "Full set" in the waiting list
    [7] See the technician "Anna" in the waiting list
    [9] See the "Ticket View" screen
    [9] See the "Manicure" service
    [9] See the user info "Anna" in the ticket
    [12] See the selected "SERVICE" tab on the Home page
    [15] See the "Ticket View" screen
    [16] See the selected "SERVICE" tab on the Home page

    Part CHECKIN-13: Warning for a No Show customer in check-in and ticket creation
    The warning is shown when the waiting is created and when its ticket is created

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Sam is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Sam>" by UI
    3. Navigate to "WAIT" on the navigation bar
    4. Add the "0009998887" customer
    5. Click on the "Continue" button in the popup dialog
    6. Add the "Manicure" service to the cart
    7. Click on the "Sam" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "No Show" to expand details
    10. Select the "Create Ticket" on the Daily Task
    11. Click on the "Continue" button in the popup dialog
    12. Pay the exact amount by "Cash"
    13. Clock out the timesheet with PIN "<PIN: Sam>"

    Data:
    Technician: Sam
    Customer: 0009998887, No Show
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Sam" in the employee list
    [3] See the text "Create Waiting" visible
    [4] See a popup dialog with title "No Show Customer"
    [4] See a popup dialog with content "no-show appointment(s). Do you want to continue?"
    [5] See a new customer "No Show" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 mins" in the cart
    [8] See the selected "WAITING LIST" tab on the Home page
    [8] See the customer "No Show" in the waiting list
    [8] See the technician "Sam" in the waiting list
    [10] See a popup dialog with title "No Show Customer"
    [10] See a popup dialog with content "no-show appointment(s). Do you want to continue?"
    [11] See the "Ticket View" screen
    [11] See the "Manicure" service
    [11] See a new customer "No Show" on ticket
    [12] See the selected "SERVICE" tab on the Home page

  @CHECKIN-10 @todo
  Scenario: Confirm Ticket Creation From Check-Ins
    Creating a ticket asks for confirmation: CANCEL keeps the waiting, confirm creates the ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Emma is clocked in
    - Setting: Confirm Ticket Creation From Check-Ins = ON

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Liana"
    4. Clock in the timesheet with PIN "<PIN: Emma>" by UI (wait until the page is loaded)
    5. Navigate to "WAIT" on the navigation bar
    6. Add the "0000261796" customer
    7. Add the "Manicure" service to the cart
    8. Click on the "Emma" text inside the content section of the opening dialog
    9. Click on the "SAVE" button (wait until the page is loaded)
    10. Click on the first row for customer "Liana" to expand details
    11. Select the "Create Ticket" on the Daily Task
    12. Click on the "CANCEL" button in the popup dialog
    13. Click on the first row for customer "Liana" to expand details
    14. Select the "Create Ticket" on the Daily Task
    15. Click on the "confirm" button in the popup dialog (wait until the page is loaded)
    16. Pay the exact amount by "Cash"
    17. Select the "CLOSED TICKET" tab
    18. Search for the current ticket id
    19. Reopen to void the current ticket
    20. Select the "WAITING LIST" tab
    21. Click on the first row for customer "Liana" to expand details
    22. Select the "Delete" on the Daily Task
    23. Click on the "confirm" button in the popup dialog
    24. Clock out the timesheet with PIN "<PIN: Emma>"

    Data:
    Technician: Emma
    Customer: Liana, 0000261796
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [5] See the text "Create Waiting" visible
    [6] See a new customer "Liana" on ticket
    [7] See a popup dialog with title "Pick Technician"
    [8] See the service "Manicure" in the cart
    [8] See the duration "20 mins" in the cart
    [9] See the selected "WAITING LIST" tab on the Home page
    [9] See the customer "Liana" in the waiting list
    [9] See the service "Manicure" in the waiting list
    [9] See the technician "Emma" in the waiting list
    [11] See a popup dialog with title "Create Ticket"
    [11] See a popup dialog with content "Are you sure you want to create ticket?"
    [12] Do NOT see a popup dialog with title "Create Ticket"
    [12] See the selected "WAITING LIST" tab on the Home page
    [12] See the customer "Liana" in the waiting list
    [14] See a popup dialog with title "Create Ticket"
    [14] See a popup dialog with content "Are you sure you want to create ticket?"
    [15] See the "Ticket View" screen
    [15] See the "Manicure" service
    [15] See a new customer "Liana" on ticket
    [16] See the selected "SERVICE" tab on the Home page
    [18] See the current ticket in closed tickets
    [19] See the selected "SERVICE" tab on the Home page
    [22] See a popup dialog with title "Remove Confirmation"
    [23] Do NOT see the customer "Liana" in the waiting list

  @CHECKIN-11 @todo
  Scenario: Same service can be selected twice in one waiting
    The same service is added for two technicians when the setting allows it

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Emma is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Emma>" by UI (wait until the page is loaded)
    3. Navigate to "WAIT" on the navigation bar
    4. Add the "0000261796" customer
    5. Add the "Manicure" service to the cart
    6. Click on the "Emma" text inside the content section of the opening dialog
    7. Add the "Manicure" service to the cart
    8. Click on the "Addison" text inside the content section of the opening dialog
    9. Click on the "SAVE" button (wait until the page is loaded)
    10. Click on the first row for customer "Liana" to expand details
    11. Select the "Create Ticket" on the Daily Task (wait until the page is loaded)
    12. Pay the exact amount by "Cash"

    Data:
    Technician: Emma
    Customer: 0000261796, Liana
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Emma" in the employee list
    [3] See the text "Create Waiting" visible
    [4] See a new customer "Liana" on ticket
    [5] See a popup dialog with title "Pick Technician"
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 mins" in the cart
    [7] See a popup dialog with title "Pick Technician"
    [9] See the selected "WAITING LIST" tab on the Home page
    [9] See the customer "Liana" in the waiting list
    [9] See the technician "Emma" in the waiting list
    [11] See the "Ticket View" screen
    [11] See the "Manicure" service
    [11] See a new customer "Liana" on ticket
    [12] See the selected "SERVICE" tab on the Home page

  # Not now: the old case is empty (2027-01-02). See AND-90.
  @CHECKIN-12 @blocked
  Scenario: Keep last selected technician (empty in the old suite)
    To be defined: the old scenario only opens HOME
    Note: Some steps are missing. Ask a QA before you start.

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)

    Expected, with the number of the step:
    N/A - no check in the old test
