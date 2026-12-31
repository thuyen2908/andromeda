Feature: Tickets

  # Merged from:
  # - TKT-1: Create a blank ticket from the waiting list
  # - TKT-2: Create a blank ticket from an appointment
  @TKT-1 @todo
  Scenario: Blank tickets

    Part TKT-1: Create a blank ticket from the waiting list
    The blank ticket has the technician of the waiting, takes a service, a product and a gift card, and is paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Doris is clocked in

    Steps:
    1. Open the HOME page
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0000009876" customer
    4. Add the "Manicure" service to the cart
    5. Click on the "Doris" text inside the content section of the opening dialog
    6. Click on the "SAVE" button
    7. Click on the first row for customer "Blank Ticket" to expand details
    8. Select the "Create Blank Ticket" on the Daily Task (wait until the page is loaded)
    9. Add the "Manicure" service to the cart
    10. Select the "GIFT CARD" category
    11. Add the "Shampoo" service to the cart
    12. Activate the "Gift card $100" gift card with the number "2222"
    13. Click on the "OK" button in the popup dialog
    14. Click on the "ADD ON" button in the popup dialog
    15. Add tip amount "10"
    16. Click on the "Pay" button
    17. Close the "Reward" dialog if it appears
    18. Select the "Credit" payment type
    19. Fill the last 4 digits of card number "1234"
    20. Select the "VISA" on the menu
    21. Click on the "Close Ticket" button
    22. Select the "CLOSED TICKET" tab
    23. Search for the current ticket id
    24. Reopen to void the current ticket
    25. Select the "WAITING LIST" tab
    26. Click on the first row for customer "Blank Ticket" to expand details
    27. Select the "Delete" on the Daily Task
    28. Click on the "confirm" button in the popup dialog
    29. Clock out the timesheet with PIN "<PIN: Doris>"

    Data:
    Technician: Doris
    Customer: 0000009876, Blank Ticket
    Service / product: Manicure, Shampoo
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222

    Expected, with the number of the step:
    [1] See the employee "Doris" in the employee list
    [2] See the text "Create Waiting" visible
    [2] See the categories displayed correctly in check-in
    [2] See the services displayed correctly in check-in
    [2] See the "Next Available Service" service
    [3] See a new customer "Blank Ticket" on ticket
    [4] See a popup dialog with title "Pick Technician"
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 mins" in the cart
    [6] See the selected "WAITING LIST" tab on the Home page
    [8] See the "Ticket View" screen
    [8] See the user info "Doris" in the ticket
    [8] See the "Manicure" service
    [13] See the number card "2222" visible
    [14] See the service "Gift card $100 (2222)" in the cart
    [14] See the cart showing 3 item added
    [20] See the payment history "VISA (1234)$157.68 + $10.00" visible
    [21] See the selected "SERVICE" tab on the Home page
    [23] See the current ticket in closed tickets
    [24] See the selected "SERVICE" tab on the Home page
    [27] See a popup dialog with title "Remove Confirmation"
    [28] Do NOT see the customer "Blank Ticket" in the waiting list

    Part TKT-2: Create a blank ticket from an appointment
    The blank ticket has the technician of the appointment, takes a service, a product and a gift card, and is paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jerry is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jerry>"
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Delete leftover "Blank Ticket Appt" bookings on the current date
    5. Double click on the time slot at "07:00 AM" for "Jerry"
    6. Add the "Blank Ticket Appt" customer
    7. Add the "Manicure" service to the cart
    8. Click on the "SAVE" button
    9. Handle the Confirm Validate Time dialog if it appears
    10. Select the booked of "Blank Ticket Appt"
    11. Click on the "Check In" button
    12. Click on "Blank Ticket" button in check in popup
    13. Add the "Manicure" service to the cart
    14. Select the "GIFT CARD" category
    15. Add the "Shampoo" service to the cart
    16. Activate the "Gift card $100" gift card with the number "2222"
    17. Click on the "OK" button in the popup dialog
    18. Click on the "ADD ON" button in the popup dialog
    19. Add tip amount "10"
    20. Click on the "Pay" button
    21. Close the "Reward" dialog if it appears
    22. Select the "Credit" payment type
    23. Fill the last 4 digits of card number "1234"
    24. Select the "VISA" on the menu
    25. Click on the "Close Ticket" button
    26. Select the "CLOSED TICKET" tab
    27. Search for the current ticket id
    28. Reopen to void the current ticket
    29. Clock out the timesheet with PIN "<PIN: Jerry>"
    30. Navigate to "APPT BOOK" on the navigation bar
    31. Select the booked of "Blank Ticket Appt"
    32. Click on the "Delete" button
    33. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jerry
    Customer: Blank Ticket Appt
    Service / product: Manicure, Shampoo
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Time: 07:00 AM

    Expected, with the number of the step:
    [2] See the employee "Jerry" in the employee list
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See a new customer "Blank Ticket Appt" on ticket
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 minutes"
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] The APPOINTMENT page opens
    [11] See a popup dialog with title "Checkin"
    [11] See a popup dialog with content "Choose how to create the ticket for this appointment"
    [12] See the "Ticket View From Appointment" screen
    [12] See the user info "Jerry" in the ticket
    [12] See the "Manicure" service
    [17] See the number card "2222" visible
    [18] See the service "Gift card $100 (2222)" in the cart
    [18] See the cart showing 3 item added
    [24] See the payment history "VISA (1234)$157.68 + $10.00" visible
    [25] See the selected "SERVICE" tab on the Home page
    [27] See the current ticket in closed tickets
    [28] See the selected "SERVICE" tab on the Home page
    [30] The APPOINTMENT page opens
    [30] See the title "Any Technician"
    [32] See a popup dialog with title "Confirm Delete"
    [32] See a popup dialog with content "Are you sure you want to delete?"
    [33] See the toast message "Successfully deleted appointment for Blank Ticket Appt !" visible
    [33] Do NOT see the customer "Blank Ticket Appt" booked

  # Merged from:
  # - TKT-3: Ticket screen shows the right services in every category
  # - TKT-5: Ticket with two technicians
  # - TKT-6: Change the price and add a request note to a service
  # - TKT-7: Change the technician of one service in a combo
  # - TKT-8: Ticket owner changes when the first technician's service is voided
  # - TKT-9: Services are displayed in the configured order
  @TKT-3 @todo
  Scenario: Services and technicians on a ticket

    Part TKT-3: Ticket screen shows the right services in every category
    The services of the four categories are correct

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Select the "MANI & PEDI" category
    4. Select the "FULL SET & FILL IN" category
    5. Select the "ADDITIONAL SERVICE" category
    6. Select the "GIFT CARD" category
    7. Click on the "Void Ticket" button
    8. Select the reason "Mistake"
    9. Click on the "confirm" button in the popup dialog
    10. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [2] See the categories displayed correctly in ticket view
    [3] See all services in the first category displayed correctly
    [4] See all services in the second category displayed correctly
    [5] See all services in the third category displayed correctly
    [6] See all services in the fourth category displayed correctly
    [8] See a popup dialog with title "Confirm Void"
    [9] See the selected "SERVICE" tab on the Home page

    Part TKT-5: Ticket with two technicians
    The second service is given to another technician and the ticket is paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tina is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Tina>" by UI
    3. Select the "Tina" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Select the service "Pedicure" in the cart
    7. Select the "Anna" employee in the list item employee
    8. Select the group "Nails"
    9. Pay the exact amount by "Cash"
    10. Clock out the timesheet with PIN "<PIN: Tina>"

    Data:
    Technician: Tina
    Service / product: Manicure, Pedicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Tina" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [6] See the ticket function menu
    [7] See a popup dialog with title "SELECT TURN GROUP"
    [8] See the "Anna" employee in the cart
    [9] See the selected "SERVICE" tab on the Home page

    Part TKT-6: Change the price and add a request note to a service
    The new price and the note are shown on the ticket before payment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Harry is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Harry>" by UI
    3. Select the "Harry" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "20"
    7. Select the service "Manicure" in the cart
    8. Select the "REQUEST" on the menu
    9. Enter a note "Lorem Ipsum"
    10. Click on the "OK" button
    11. Pay the exact amount by "Cash"
    12. Clock out the timesheet with PIN "<PIN: Harry>"

    Data:
    Technician: Harry
    Service / product: Manicure
    Price: 20
    Payment type: Cash
    Note: Lorem Ipsum

    Expected, with the number of the step:
    [2] See the employee "Harry" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [10] See the note "Lorem Ipsum" visible
    [11] See the selected "SERVICE" tab on the Home page

    Part TKT-7: Change the technician of one service in a combo
    One service of the package is given to another technician

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Sophia is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Sophia>" by UI
    3. Select the "Sophia" employee
    4. Add the "Combo 1" service to the cart
    5. Select the service "Manicure" in the cart
    6. Select the "Anna" employee in the list item employee
    7. Select the change charge action "Nails"
    8. Pay the exact amount by "Cash"
    9. Clock out the timesheet with PIN "<PIN: Sophia>"

    Data:
    Technician: Sophia
    Service / product: Combo 1
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Sophia" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Combo 1" service
    [4] See the cart showing 1 item added
    [4] See the service "Manicure" in the cart
    [4] See the service "Pedicure" in the cart
    [4] See multiple "Sophia" employees in the cart
    [4] See the employee "Sophia" for all items in a package in the cart
    [6] See a popup dialog with title "SELECT TURN GROUP"
    [8] See the selected "SERVICE" tab on the Home page

    Part TKT-8: Ticket owner changes when the first technician's service is voided
    The ticket goes to the technician of the remaining service

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Madison is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Madison>" by UI
    3. Select the "Madison" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Select the service "Pedicure" in the cart
    7. Select the "Anna" employee in the list item employee
    8. Select the group "Nails"
    9. Select the service "Manicure" in the cart
    10. Select the "VOID ITEM" on the menu
    11. Pay the exact amount by "Cash"
    12. Clock out the timesheet with PIN "<PIN: Madison>"

    Data:
    Technician: Madison, Anna
    Service / product: Manicure, Pedicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Madison" in the employee list
    [3] See the "Ticket View" screen
    [3] See the user info "Madison" in the ticket
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [5] See the service "Pedicure" in the cart
    [7] See a popup dialog with title "SELECT TURN GROUP"
    [8] See the "Anna" employee in the cart
    [10] Do NOT see the service "Manicure" in the cart
    [10] See the user info "Anna" in the ticket
    [11] See the selected "SERVICE" tab on the Home page

    Part TKT-9: Services are displayed in the configured order
    The order of the services on the ticket screen follows the setting

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Service Order is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Service Order>" by UI (wait until the page is loaded)
    3. Select the "Service Order" employee
    4. Void the current open ticket with reason "System Test"
    5. Clock out the timesheet with PIN "<PIN: Service Order>"

    Data:
    Technician: Service Order
    Reason: System Test

    Expected, with the number of the step:
    [2] See the employee "Service Order" in the employee list
    [3] See the "Ticket View" screen
    [3] See the services displayed correctly in ticket view

  # Merged from:
  # - TKT-4: Create a customer from the ticket
  # - TKT-10: Warning for a customer with an unpaid balance
  # - TKT-11: Find a customer by the last 4 digits of the phone
  @TKT-4 @todo
  Scenario: Customers on a ticket

    Part TKT-4: Create a customer from the ticket
    A customer added while the ticket is open is used on the paid ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Click on the Select customer
    6. Click on the "Click Here To Add Customers" button
    7. Fill the new customer name "Guest"
    8. Fill the new customer phone
    9. Click on the "SAVE" button in the create new customer dialog
    10. Pay the exact amount by "Cash"
    11. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Guest
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [4] See the cart showing 1 item added
    [6] See a popup dialog with title "Create New Customer"
    [6] See the loyalty program "2 Points = $1" visible
    [9] See a new customer "Guest" on ticket
    [10] See the selected "SERVICE" tab on the Home page

    Part TKT-10: Warning for a customer with an unpaid balance
    The Unpaid Customer dialog is shown and can be cancelled

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Ruby is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Ruby>" by UI
    3. Select the "Ruby" employee
    4. Add the "Manicure" service to the cart
    5. Add the "0000815891" customer
    6. Click on the "CANCEL" button in the popup dialog
    7. Click on the "Void Ticket" button
    8. Select the reason "Mistake"
    9. Click on the "confirm" button in the popup dialog
    10. Clock out the timesheet with PIN "<PIN: Ruby>"

    Data:
    Technician: Ruby
    Customer: 0000815891
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Ruby" in the employee list
    [3] See the "Ticket View" screen
    [4] See the cart showing 1 item added
    [4] See the service "Manicure" in the cart
    [5] See a popup dialog with title "Unpaid Customer"
    [5] See a popup dialog with content "This customer has an unpaid balance from previous visits. Do you want to continue?"
    [8] See a popup dialog with title "Confirm Void"
    [9] See the selected "SERVICE" tab on the Home page

    Part TKT-11: Find a customer by the last 4 digits of the phone
    The customer found by 4 digits is used on the paid ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Brielle is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Brielle>" by UI
    3. Select the "Brielle" employee
    4. Add the "Manicure" service to the cart
    5. Click on the Select customer
    6. Search "8903" phone number in the ticket view
    7. Click on the "Pay" button
    8. Select the "Credit" payment type
    9. Fill the last 4 digits of card number "1234"
    10. Select the "VISA" on the menu
    11. Click on the "Close Ticket" button
    12. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    13. Search for the current ticket id
    14. Reopen to void the current ticket
    15. Clock out the timesheet with PIN "<PIN: Brielle>"

    Data:
    Technician: Brielle
    Service / product: Manicure
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Brielle" in the employee list
    [3] See the "Ticket View" screen
    [4] See the cart showing 1 item added
    [10] See the payment history "VISA (1234)$6.18" visible
    [11] See the selected "SERVICE" tab on the Home page
    [13] See the current ticket in closed tickets
    [14] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-12: Fast Sale with two technicians, tip and equal split
  # - TKT-21: Split the tip by Percent after a Credit payment
  # - TKT-22: Split the tip between selected technicians only
  @TKT-12 @todo
  Scenario: Share the tip

    Part TKT-12: Fast Sale with two technicians, tip and equal split
    A fast sale ticket is paid by card and the tip is shared equally

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "FAST SALE" on the navigation bar
    3. Add the "Manicure" service to the cart
    4. Add the "Pedicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Select the "Kelley" employee in the list item employee
    7. Click on the adding "Tip" button
    8. Fill "10" from the numpad
    9. Click on the "Pay" button
    10. Select the "Credit" payment type
    11. Fill the last 4 digits of card number "1234"
    12. Select the "VISA" on the menu
    13. Click on the "SPLIT TIP" button
    14. Click on the "Equal Split" button in the split tip screen
    15. Click on the "OK" button

    Data:
    Technician: Christ, Kelley
    Service / product: Manicure, Pedicure
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the "Ticket View" screen
    [2] See the "Manicure" service
    [2] See the user info "Christ" in the ticket
    [4] See the cart showing 2 item added
    [6] See the employee "Kelley" in the cart
    [8] See "Tip $10.00" in the cart
    [12] See the payment history "VISA (1234)$14.42 + $10.00" visible
    [13] See the employee "Christ" visible in the split tip screen
    [13] See the employee "Kelley" visible in the split tip screen
    [13] See the total tip "10" visible in the split tip screen
    [14] See all split tips non-zero
    [15] See the selected "SERVICE" tab on the Home page

    Part TKT-21: Split the tip by Percent after a Credit payment
    The tip is shared between the two technicians of the ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Brian is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Brian>" by UI
    3. Select the "Brian" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Select the service "Manicure" in the cart
    7. Select the "Kelley" employee in the list item employee
    8. Add tip amount "5"
    9. Click on the "Pay" button
    10. Select the "Credit" payment type
    11. Fill the last 4 digits of card number "1234"
    12. Select the "VISA" on the menu
    13. Click on the "SPLIT TIP" button
    14. Click on the "Percent Split" button in the split tip screen
    15. Click on the "OK" button
    16. Clock out the timesheet with PIN "<PIN: Brian>"

    Data:
    Technician: Brian, Kelley
    Service / product: Manicure, Pedicure
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Brian" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [7] See the "Kelley" employee in the cart
    [12] See the payment history "VISA (1234)$14.42 + $5.00" visible
    [13] See the employee "Brian" visible in the split tip screen
    [13] See the employee "Kelley" visible in the split tip screen
    [13] See the total tip "5" visible in the split tip screen
    [14] See all split tips non-zero
    [15] See the selected "SERVICE" tab on the Home page

    Part TKT-22: Split the tip between selected technicians only
    Only the technicians chosen in Select Techs receive a share

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Kayla is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Kayla>" by UI
    3. Select the "Kayla" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Add the "Cut cuticle" service to the cart
    7. Select the service "Manicure" in the cart
    8. Select the "Kelley" employee in the list item employee
    9. Select the service "Pedicure" in the cart
    10. Select the "Savannah" employee in the list item employee
    11. Add tip amount "5"
    12. Click on the "Pay" button
    13. Select the "Credit" payment type
    14. Fill the last 4 digits of card number "1234"
    15. Select the "VISA" on the menu
    16. Click on the "SPLIT TIP" button
    17. Click on the "Select Techs" button in the split tip screen
    18. Select the employee "Kayla" in the split tip screen
    19. Select the employee "Savannah" in the split tip screen
    20. Click on the "Percent Split" button in the split tip screen
    21. Click on the "OK" button
    22. Clock out the timesheet with PIN "<PIN: Kayla>"

    Data:
    Technician: Kayla, Kelley, Savannah
    Service / product: Manicure, Pedicure, Cut cuticle
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Kayla" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [6] See the cart showing 3 item added
    [10] See the "Kelley" employee in the cart
    [10] See the "Savannah" employee in the cart
    [15] See the payment history "VISA (1234)$24.72 + $5.00" visible
    [16] See the employee "Kayla" visible in the split tip screen
    [16] See the employee "Kelley" visible in the split tip screen
    [16] See the employee "Savannah" visible in the split tip screen
    [16] See the total tip "5" visible in the split tip screen
    [20] See the split tips amount for employee "Kayla" is non-zero
    [20] See the split tips amount for employee "Savannah" is non-zero
    [20] See the split tips amount for employee "Kelley" is zero
    [21] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-13: Pay a ticket by Cash and find it by its total
  # - TKT-16: Pay by Cash with change
  # - TKT-19: Close a $0.00 ticket
  @TKT-13 @todo
  Scenario: Pay by cash, and close a ticket of $0.00

    Part TKT-13: Pay a ticket by Cash and find it by its total
    The price is changed so that the total can be searched in Closed Ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Owner is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Owner>" by UI
    3. Select the "Owner" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "6.11"
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    9. Search for "6.11" (wait until the page is loaded)
    10. Reopen to void ticket with payment amount "$6.11"

    Data:
    Technician: Owner
    Service / product: Manicure
    Price: 6.11
    Payment type: Cash
    Search value: 6.11

    Expected, with the number of the step:
    [2] See the employee "Owner" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [9] See the first ticket of payment "$6.11"
    [10] See the selected "SERVICE" tab on the Home page

    Part TKT-16: Pay by Cash with change
    The Change Due dialog shows the right change for $100

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Kim is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Kim>" by UI
    3. Select the "Kim" employee
    4. Add the "Gel removal" service to the cart
    5. Click on the "Pay" button
    6. Enter the amount "100"
    7. Select the "Cash" payment type
    8. Click on the "Close Ticket" button in the popup dialog
    9. Clock out the timesheet with PIN "<PIN: Kim>"

    Data:
    Service / product: Gel removal
    Payment type: Cash
    Amount entered: 100

    Expected, with the number of the step:
    [3] See the "Ticket View" screen
    [3] See the "Gel removal" service
    [4] See the cart showing 1 item added
    [7] See a popup dialog with title "Change Due"
    [7] See a popup dialog with content "CHANGE$60.00"
    [8] See the selected "SERVICE" tab on the Home page

    Part TKT-19: Close a $0.00 ticket
    A ticket with a total of zero is closed without payment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Freya is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Freya" employee
    3. Add the "Supper combo" service to the cart
    4. Click on the "Pay" button
    5. Click on the "Close Ticket" button
    6. Clock out the timesheet with PIN "<PIN: Freya>"

    Data:
    Technician: Freya
    Service / product: Supper combo

    Expected, with the number of the step:
    [1] See the employee "Freya" in the employee list
    [2] See the "Ticket View" screen
    [2] See the categories displayed correctly in ticket view
    [2] See the "Manicure" service
    [3] See the cart showing 1 item added
    [5] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-14: Pay by Credit with a tip
  # - TKT-15: Pay by Debit
  # - TKT-61: Pay by Zelle
  @TKT-14 @todo
  Scenario: Pay by card, debit and Zelle

    Part TKT-14: Pay by Credit with a tip
    The payment history shows the card price and the tip

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Laura is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Laura>" by UI
    3. Select the "Laura" employee
    4. Add the "Manicure" service to the cart
    5. Add tip amount "5"
    6. Click on the "Pay" button
    7. Select the "Credit" payment type
    8. Fill the last 4 digits of card number "1234"
    9. Select the "VISA" on the menu
    10. Click on the "Close Ticket" button
    11. Clock out the timesheet with PIN "<PIN: Laura>"

    Data:
    Technician: Laura
    Service / product: Manicure
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Laura" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [9] See the payment history "VISA (1234)$6.18 + $5.00" visible
    [10] See the selected "SERVICE" tab on the Home page

    Part TKT-15: Pay by Debit
    The debit payment is recorded without card fee

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Hanna is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Hanna>" by UI
    3. Select the "Hanna" employee
    4. Add the "Manicure" service to the cart
    5. Click on the "Pay" button
    6. Select the "Debit" payment type
    7. Fill the last 4 digits of card number "1234"
    8. Click on the "OK" button
    9. Click on the "Close Ticket" button
    10. Clock out the timesheet with PIN "<PIN: Hanna>"

    Data:
    Technician: Hanna
    Service / product: Manicure
    Payment type: Debit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Hanna" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [8] See the payment history "DEBIT (1234)$6.00" visible
    [9] See the selected "SERVICE" tab on the Home page

    Part TKT-61: Pay by Zelle
    A ticket can be closed with the payment type Zelle
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Hanna>"
    3. Select the "Hanna" employee
    4. Add the "Manicure" service to the cart
    5. Click on the "PAY" button
    6. Select the "Zelle" payment type
    7. Confirm the payment
    8. Clock out the timesheet with PIN "<PIN: Hanna>"

    Expected, with the number of the step:
    [2] See the employee "Hanna" in the employee list
    [3] See the "Ticket View" screen
    [4] See 1 item in the cart
    [5] See the texts "PAYMENT TICKET" and "PAYMENT HISTORY"
    [7] The HOME page opens

  # Merged from:
  # - TKT-17: Pay part by gift card and the rest by Credit
  # - TKT-18: Remove a payment and use other payment types
  @TKT-17 @todo
  Scenario: Several payment types on one ticket

    Part TKT-17: Pay part by gift card and the rest by Credit
    Both payments are recorded on one ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Lisa is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Lisa>" by UI
    3. Select the "Lisa" employee
    4. Add the "Acrylic removal" service to the cart
    5. Click on the "Pay" button
    6. Enter the amount "10"
    7. Select the "Gift" payment type
    8. Fill the last 4 digits of card number "1111"
    9. Click on search (wait until the page is loaded)
    10. Click on the "OK" button
    11. Select the "Credit" payment type
    12. Fill the last 4 digits of card number "1234"
    13. Select the "VISA" on the menu
    14. Click on the "Close Ticket" button
    15. Clock out the timesheet with PIN "<PIN: Lisa>"

    Data:
    Technician: Lisa
    Service / product: Acrylic removal
    Payment type: Gift, Credit
    Card last 4 digits: 1111, 1234
    Gift card: 1111
    Amount entered: 10

    Expected, with the number of the step:
    [2] See the employee "Lisa" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Acrylic removal" service
    [4] See the cart showing 1 item added
    [10] See the payment Gift history "Gift (1111) $10.00" visible
    [13] See the payment history "VISA (1234)$20.60" visible
    [14] See the selected "SERVICE" tab on the Home page

    Part TKT-18: Remove a payment and use other payment types
    The cash payment is removed and replaced by gift card and credit

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Mia is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Mia" employee
    3. Add the "Combo 1" service to the cart
    4. Click on the "Pay" button
    5. Enter the amount "10"
    6. Select the "Cash" payment type
    7. Select the payment history "Cash $10.00"
    8. Click on the "Remove" button in the popup dialog
    9. Enter the amount "10"
    10. Select the "Gift" payment type
    11. Enter the amount "1111"
    12. Click on search (wait until the page is loaded)
    13. Click on the "OK" button
    14. Select the "Credit" payment type
    15. Fill the last 4 digits of card number "1234"
    16. Select the "VISA" on the menu
    17. Click on the "Close Ticket" button

    Data:
    Technician: Mia
    Service / product: Combo 1
    Payment type: Cash, Gift, Credit
    Card last 4 digits: 1234
    Gift card: 1111
    Amount entered: 10, 1111

    Expected, with the number of the step:
    [1] See the employee "Mia" in the employee list
    [2] See the "Ticket View" screen
    [2] See the categories displayed correctly in ticket view
    [2] See the "Combo 1" service
    [3] See the cart showing 1 item added
    [3] See the service "Manicure" in the cart
    [3] See the service "Pedicure" in the cart
    [3] See multiple "Mia" employees in the cart
    [3] See the employee "Mia" for all items in a package in the cart
    [6] See the payment history "Cash $10.00" visible
    [7] See a popup dialog with title "Cash  - $10.00"
    [13] See processing payment
    [13] See the payment Gift history "Gift (1111) $10.00" visible
    [16] See the payment history "VISA (1234)$36.05" visible
    [17] See the selected "SERVICE" tab on the Home page

  @TKT-20 @todo
  Scenario: Create a refund ticket and pay by Cash
    The refund amount and the service are paid back in cash

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the functions
    3. Select the "Refund" on the Daily Task
    4. Enter the amount "10"
    5. Click on the "OK" button
    6. Add the "Manicure" service to the cart
    7. Click on the "Pay" button
    8. Select the "Cash" payment type
    9. Click on the "Close Ticket" button

    Data:
    Technician: Christ
    Service / product: Manicure
    Payment type: Cash
    Amount entered: 10

    Expected, with the number of the step:
    [3] See a popup dialog with title "Create Ticket Refund"
    [3] See the employee "Christ" in the popup dialog
    [3] See the "Add Commission" option is checked
    [5] See the text "Ticket View" visible
    [5] See the user info "Christ" in the ticket
    [5] See the "Manicure" service
    [6] See the cart showing 2 item added
    [8] See the payment history "Cash ($16.00)" visible
    [9] See the selected "SERVICE" tab on the Home page

  @TKT-23 @todo
  Scenario: Tip Input By Cent ON
    The tip numpad types cents

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Tip Input By Cent = ON

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Open the tip numpad
    6. Press "5" on the tip numpad
    7. Press "25" on the tip numpad
    8. Confirm the tip
    9. Click on the "Void Ticket" button
    10. Select the reason "Mistake"
    11. Click on the "confirm" button in the popup dialog
    12. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [6] See the tip numpad showing "$0.05"
    [7] See the tip numpad showing "$5.25"
    [8] See the ticket tip "$5.25"
    [10] See a popup dialog with title "Confirm Void"
    [11] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-24: Tip Input By Cent OFF
  # - TKT-26: Prefill Current Tip OFF
  # - TKT-28: Allow Tip On Product OFF
  # - TKT-30: Tip By Original Price OFF
  @TKT-24 @todo
  Scenario: Tips with the normal switches

    Part TKT-24: Tip Input By Cent OFF
    The tip numpad types dollars

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Tip Input By Cent = OFF

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Open the tip numpad
    6. Press "5" on the tip numpad
    7. Confirm the tip
    8. Click on the "Void Ticket" button
    9. Select the reason "Mistake"
    10. Click on the "confirm" button in the popup dialog
    11. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [6] See the tip numpad showing "$5.00"
    [7] See the ticket tip "$5.00"
    [9] See a popup dialog with title "Confirm Void"
    [10] See the selected "SERVICE" tab on the Home page

    Part TKT-26: Prefill Current Tip OFF
    The tip numpad opens empty

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Prefill Current Tip = OFF

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Add tip amount "5"
    6. Open the tip numpad
    7. Press "5" on the tip numpad
    8. Confirm the tip
    9. Click on the "Void Ticket" button
    10. Select the reason "Mistake"
    11. Click on the "confirm" button in the popup dialog
    12. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Tip: 5
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [6] See the tip numpad showing "$0.00"
    [8] See the ticket tip "$5.00"
    [10] See a popup dialog with title "Confirm Void"
    [11] See the selected "SERVICE" tab on the Home page

    Part TKT-28: Allow Tip On Product OFF
    The whole tip goes to the technician of the service
    Note: Not clear in the old text. Dylan clocks in twice and Laura never, although step 9 needs Laura. Steps 3 and 22 are probably for Laura.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Allow Tip On Product = OFF
    - Setting: Default tip split = Percent

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Clock in the timesheet with PIN "<PIN: Dylan>"
    4. Select the "Dylan" employee
    5. Add the "Manicure" service to the cart
    6. Select the "GIFT CARD" category
    7. Add the "Shampoo" service to the cart
    8. Select the service "Manicure" in the cart
    9. Select the "Laura" employee in the list item employee
    10. Select the turn group "Nails" if it is asked
    11. Add tip amount "10"
    12. Click on the "Pay" button
    13. Select the "Credit" payment type
    14. Fill the last 4 digits of card number "1234"
    15. Select the "VISA" on the menu
    16. Click on the "SPLIT TIP" button
    17. Confirm the split tip where "Dylan" gets nothing
    18. Select the "CLOSED TICKET" tab
    19. Search for the current ticket id
    20. Reopen to void the current ticket
    21. Clock out the timesheet with PIN "<PIN: Dylan>"
    22. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan, Laura
    Service / product: Manicure, Shampoo
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [3] See the employee "Dylan" in the employee list
    [3] See the employee "Laura" in the employee list
    [4] See the "Ticket View" screen
    [7] See the cart showing 2 item added
    [10] See the "Laura" employee in the cart
    [16] See the split tip "$10.00" for the employee "Laura"
    [16] See the split tip "$0.00" for the employee "Dylan"
    [17] See the selected "SERVICE" tab on the Home page
    [19] See the current ticket in closed tickets
    [20] See the selected "SERVICE" tab on the Home page

    Part TKT-30: Tip By Original Price OFF
    A percent tip is taken on the discounted price

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Tip By Original Price = OFF

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "20"
    7. Select the service "Manicure" in the cart
    8. Select the "DISCOUNT ITEM" on the menu
    9. Select the discount "$5 Off"
    10. Open the tip numpad
    11. Choose the "Percent" tip type
    12. Press "10" on the tip numpad
    13. Confirm the tip
    14. Click on the "Void Ticket" button
    15. Select the reason "Mistake"
    16. Click on the "confirm" button in the popup dialog
    17. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Discount: $5 Off
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [9] See discount "($5.00)" in the cart
    [13] See the ticket tip "$1.50"
    [15] See a popup dialog with title "Confirm Void"
    [16] See the selected "SERVICE" tab on the Home page

  @TKT-25 @todo
  Scenario: Prefill Current Tip ON
    The tip numpad opens with the current tip

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Prefill Current Tip = ON

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Add tip amount "5"
    6. Open the tip numpad
    7. Confirm the tip
    8. Click on the "Void Ticket" button
    9. Select the reason "Mistake"
    10. Click on the "confirm" button in the popup dialog
    11. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Tip: 5
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [6] See the tip numpad showing "$5.00"
    [7] See the ticket tip "$5.00"
    [9] See a popup dialog with title "Confirm Void"
    [10] See the selected "SERVICE" tab on the Home page

  @TKT-27 @todo
  Scenario: Allow Tip On Product ON
    The technician who sold a product shares the tip
    Note: Not clear in the old text. Dylan clocks in twice and Laura never, although step 9 needs Laura. Steps 3 and 22 are probably for Laura.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Allow Tip On Product = ON
    - Setting: Default tip split = Percent

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Clock in the timesheet with PIN "<PIN: Dylan>"
    4. Select the "Dylan" employee
    5. Add the "Manicure" service to the cart
    6. Select the "GIFT CARD" category
    7. Add the "Shampoo" service to the cart
    8. Select the service "Manicure" in the cart
    9. Select the "Laura" employee in the list item employee
    10. Select the turn group "Nails" if it is asked
    11. Add tip amount "10"
    12. Click on the "Pay" button
    13. Select the "Credit" payment type
    14. Fill the last 4 digits of card number "1234"
    15. Select the "VISA" on the menu
    16. Click on the "SPLIT TIP" button
    17. Click on the "OK" button
    18. Select the "CLOSED TICKET" tab
    19. Search for the current ticket id
    20. Reopen to void the current ticket
    21. Clock out the timesheet with PIN "<PIN: Dylan>"
    22. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan, Laura
    Service / product: Manicure, Shampoo
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [3] See the employee "Dylan" in the employee list
    [3] See the employee "Laura" in the employee list
    [4] See the "Ticket View" screen
    [7] See the cart showing 2 item added
    [10] See the "Laura" employee in the cart
    [16] See the split tip "$1.07" for the employee "Laura"
    [16] See the split tip "$8.93" for the employee "Dylan"
    [17] See the selected "SERVICE" tab on the Home page
    [19] See the current ticket in closed tickets
    [20] See the selected "SERVICE" tab on the Home page

  @TKT-29 @todo
  Scenario: Tip By Original Price ON
    A percent tip is taken on the price before the discount

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Tip By Original Price = ON

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "20"
    7. Select the service "Manicure" in the cart
    8. Select the "DISCOUNT ITEM" on the menu
    9. Select the discount "$5 Off"
    10. Open the tip numpad
    11. Choose the "Percent" tip type
    12. Press "10" on the tip numpad
    13. Confirm the tip
    14. Click on the "Void Ticket" button
    15. Select the reason "Mistake"
    16. Click on the "confirm" button in the popup dialog
    17. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Discount: $5 Off
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [9] See discount "($5.00)" in the cart
    [13] See the ticket tip "$2.00"
    [15] See a popup dialog with title "Confirm Void"
    [16] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-31: Open Discount amount on an item (Original Price)
  # - TKT-33: Replace an automatic item discount
  # - TKT-36: Discounts are displayed in the configured order
  # - TKT-37: Several discounts on one item
  @TKT-31 @todo
  Scenario: Discounts on an item

    Part TKT-31: Open Discount amount on an item (Original Price)
    A $3 discount absorbed by the owner is applied to the item

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Bella is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Bella>" by UI
    3. Select the "Bella" employee (wait until the page is loaded)
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Select the "DISCOUNT ITEM" on the menu
    7. Select the discount "Open Discount"
    8. Enter the amount "3"
    9. Click on the "OK" button
    10. Pay the exact amount by "Cash"
    11. Clock out the timesheet with PIN "<PIN: Bella>"

    Data:
    Technician: Bella
    Service / product: Manicure
    Payment type: Cash
    Discount: Open Discount
    Amount entered: 3

    Expected, with the number of the step:
    [2] See the employee "Bella" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [6] See the "Original Price (Owner)" option is active
    [7] See the "Amount" discount type is active
    [9] See the "Open Discount (Original Price)" discount in the cart
    [9] See discount "($3.00)" in the cart
    [10] See the selected "SERVICE" tab on the Home page

    Part TKT-33: Replace an automatic item discount
    The automatic $3 Off is removed and $5 Off is applied

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Brielle is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Brielle>" by UI (wait until the page is loaded)
    3. Select the "Brielle" employee (wait until the page is loaded)
    4. Select the "ADDITIONAL SERVICE" category
    5. Add the "Ombre" service to the cart
    6. Select the service "Ombre" in the cart
    7. Change price amount "38.4"
    8. Select the service "Ombre" in the cart
    9. Select the "DISCOUNT ITEM" on the menu
    10. Click on the "Remove Discount" text inside the content section of the opening dialog
    11. Select the service "Ombre" in the cart
    12. Select the "DISCOUNT ITEM" on the menu
    13. Select the discount "$5 Off"
    14. Pay the exact amount by "Cash"
    15. Clock out the timesheet with PIN "<PIN: Brielle>"

    Data:
    Technician: Brielle
    Service / product: Ombre
    Price: 38.4
    Payment type: Cash
    Discount: $5 Off

    Expected, with the number of the step:
    [2] See the employee "Brielle" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 1 item added
    [5] See the "$3 Off (Original Price)" discount in the cart
    [5] See discount "($3.00)" in the cart
    [9] See a popup dialog with title "DISCOUNT"
    [13] See the "$5 Off (Original Price)" discount in the cart
    [13] See discount "($5.00)" in the cart
    [14] See the selected "SERVICE" tab on the Home page

    Part TKT-36: Discounts are displayed in the configured order
    The order of the discounts in DISCOUNT ITEM follows the setting

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Discount Order is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Discount Order>" by UI (wait until the page is loaded)
    3. Select the "Discount Order" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Select the "DISCOUNT ITEM" on the menu
    7. Click on the "Cancel" button
    8. Void the current open ticket with reason "System Test" (wait until the page is loaded)
    9. Clock out the timesheet with PIN "<PIN: Discount Order>"

    Data:
    Technician: Discount Order
    Service / product: Manicure
    Reason: System Test

    Expected, with the number of the step:
    [2] See the employee "Discount Order" in the employee list
    [3] See the "Ticket View" screen
    [6] See the discount sorted correctly

    Part TKT-37: Several discounts on one item
    An amount discount and a percent discount are applied to the same item

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Donna is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Donna>" by UI
    3. Select the "Donna" employee (wait until the page is loaded)
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Select the "DISCOUNT ITEM" on the menu
    7. Select the discount "Open Discount"
    8. Enter the amount "3"
    9. Click on the "OK" button
    10. Select the service "Manicure" in the cart
    11. Select the "DISCOUNT ITEM" on the menu
    12. Click on the "Add Discount" text inside the content section of the opening dialog
    13. Select the discount absorb type "Discounted Price (Technician)"
    14. Select the discount "Open Discount"
    15. Select the "Percent" discount type
    16. Enter the amount "10"
    17. Click on the "OK" button
    18. Pay the exact amount by "Cash"
    19. Clock out the timesheet with PIN "<PIN: Donna>"

    Data:
    Technician: Donna
    Service / product: Manicure
    Payment type: Cash
    Discount: Open Discount
    Amount entered: 3, 10

    Expected, with the number of the step:
    [2] See the employee "Donna" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [6] See the "Original Price (Owner)" option is active
    [7] See the "Amount" discount type is active
    [9] See the "Open Discount (Original Price)" discount in the cart
    [9] See discount "($3.00)" in the cart
    [12] See the "Original Price (Owner)" option is active
    [13] See the "Discounted Price (Technician)" option is active
    [15] See the "Percent" discount type is active
    [17] See the "Open Discount 10% (Discounted Price)" discount in the cart
    [17] See discount "($0.30)" in the cart
    [18] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-32: Open Discount percent on a ticket (Discounted Price)
  # - TKT-34: Remove the tax from a ticket
  # - TKT-35: Add a ticket discount on the payment screen
  @TKT-32 @todo
  Scenario: Discounts and tax on a ticket

    Part TKT-32: Open Discount percent on a ticket (Discounted Price)
    A 10% discount absorbed by the technician is applied to the ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Ruby is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Ruby>" by UI
    3. Select the "Ruby" employee
    4. Add the "Manicure" service to the cart
    5. Click on the adding "Discount" button
    6. Select the discount absorb type "Discounted Price (Technician)"
    7. Select the discount "Open Discount"
    8. Select the "Percent" discount type
    9. Enter the amount "10"
    10. Click on the "OK" button
    11. Pay the exact amount by "Cash"
    12. Clock out the timesheet with PIN "<PIN: Ruby>"

    Data:
    Technician: Ruby
    Service / product: Manicure
    Payment type: Cash
    Discount: Open Discount
    Amount entered: 10

    Expected, with the number of the step:
    [2] See the employee "Ruby" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [5] See the "Original Price (Owner)" option is active
    [6] See the "Discounted Price (Technician)" option is active
    [8] See the "Percent" discount type is active
    [10] See the discount ticket detail "Open Discount 10% (Discounted Price)($0.60)" in the cart
    [10] See "Discount ($0.60)" in the cart
    [11] See the selected "SERVICE" tab on the Home page

    Part TKT-34: Remove the tax from a ticket
    The tax becomes $0.00 and the ticket is paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jack is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jack>" by UI (wait until the page is loaded)
    3. Select the "Jack" employee
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Taxable" service to the cart
    6. Click on the adding "Tax" button
    7. Select the change charge action "Remove Tax"
    8. Pay the exact amount by "Cash"
    9. Clock out the timesheet with PIN "<PIN: Jack>"

    Data:
    Technician: Jack
    Service / product: Taxable
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Jack" in the employee list
    [5] See the cart showing 1 item added
    [5] See "Tax $0.96" in the cart
    [6] See a popup dialog with title "TAX"
    [7] See "Tax $0.00" in the cart
    [8] See the selected "SERVICE" tab on the Home page

    Part TKT-35: Add a ticket discount on the payment screen
    10% Off is applied from the DISCOUNT function while paying

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jasmine is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jasmine>" by UI
    3. Select the "Jasmine" employee
    4. Add the "Manicure" service to the cart
    5. Click on the "Pay" button
    6. Click on the function "DISCOUNT" payment
    7. Select the discount "10% Off"
    8. Select the "Cash" payment type
    9. Click on the "Close Ticket" button in the popup dialog
    10. Clock out the timesheet with PIN "<PIN: Jasmine>"

    Data:
    Technician: Jasmine
    Service / product: Manicure
    Payment type: Cash
    Discount: 10% Off

    Expected, with the number of the step:
    [2] See the employee "Jasmine" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [6] See the "Original Price (Owner)" option is active
    [7] See the discount ticket detail "10% Off (Original Price)($0.60)" in the cart
    [8] See a popup dialog with title "Change Due"
    [9] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-38: Void an empty ticket
  # - TKT-39: Void a ticket whose service is Done
  # - TKT-40: Void a ticket whose service is Wait
  # - TKT-41: Void an item of an open ticket
  @TKT-38 @todo
  Scenario: Void a ticket and an item

    Part TKT-38: Void an empty ticket
    A ticket without items can be voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Kelley is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Kelley>" by UI
    3. Select the "Kelley" employee (wait until the page is loaded)
    4. Click on the "Void Ticket" button
    5. Select the reason "Mistake"
    6. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Kelley
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Kelley" in the employee list
    [3] See the "Ticket View" screen
    [6] See the selected "SERVICE" tab on the Home page

    Part TKT-39: Void a ticket whose service is Done
    A ticket with a service in Done status can be voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Kelley is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Kelley>" by UI (wait until the page is loaded)
    3. Select the "Kelley" employee
    4. Add the "Manicure" service to the cart
    5. Click the status of "Manicure" to change done
    6. Click on the "Void Ticket" button
    7. Select the reason "Mistake"
    8. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Kelley
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Kelley" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [4] See the "Manicure" service with status wait
    [5] See the "Manicure" service with status done
    [8] See the selected "SERVICE" tab on the Home page

    Part TKT-40: Void a ticket whose service is Wait
    A ticket with a service in Wait status can be voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Kelley is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Kelley>" by UI
    3. Select the "Kelley" employee (wait until the page is loaded)
    4. Add the "Manicure" service to the cart
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Kelley
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Kelley" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [4] See the "Manicure" service with status wait
    [7] See the selected "SERVICE" tab on the Home page

    Part TKT-41: Void an item of an open ticket
    A Done service is voided, another service is added and the ticket is paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Sam is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Sam>" by UI
    3. Select the "Sam" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Cut cuticle" service to the cart
    6. Click the status of "Manicure" to change done
    7. Select the service "Manicure" in the cart
    8. Select the "Void Item" on the menu
    9. Select the reason "Mistake"
    10. Add the "Pedicure" service to the cart
    11. Pay the exact amount by "Cash"
    12. Clock out the timesheet with PIN "<PIN: Sam>"

    Data:
    Technician: Sam
    Service / product: Manicure, Cut cuticle, Pedicure
    Payment type: Cash
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Sam" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [5] See the service "Manicure" in the cart
    [5] See the service "Cut cuticle" in the cart
    [6] See the "Manicure" service with status done
    [9] Do NOT see the service "Manicure" in the cart
    [9] See the cart showing 1 item added
    [10] See the cart showing 2 item added
    [10] See the service "Pedicure" in the cart
    [11] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-42: Combine the tickets of two technicians and pay
  # - TKT-47: Uncombine OFF
  @TKT-42 @todo
  Scenario: Combine two tickets when uncombine is off

    Part TKT-42: Combine the tickets of two technicians and pay
    The combined ticket has both services and both tickets leave the list after payment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Eira is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Eira>" by UI
    3. Select the "Eira" employee
    4. Add the "Manicure" service to the cart
    5. Go back to the HOME page (wait until the page is loaded)
    6. Select the "Maya" employee
    7. Add the "Pedicure" service to the cart
    8. Click on the "Combine" button on the header
    9. Select the "Eira" employee in the list item employee
    10. Click on the "OK" button
    11. Click on the "Pay" button
    12. Select the "Cash" payment type
    13. Click on the "Close Ticket" button in the popup dialog (wait until the page is loaded)
    14. Clock out the timesheet with PIN "<PIN: Eira>"

    Data:
    Technician: Eira, Maya
    Service / product: Manicure, Pedicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Eira" in the employee list
    [3] See the "Ticket View" screen
    [4] See the service "Manicure" in the cart
    [5] See the employee "Maya" in the employee list
    [6] See the "Ticket View" screen
    [7] See the service "Pedicure" in the cart
    [10] See the cart showing 2 item added
    [10] See the service "Manicure" in the cart
    [10] See the employee "Eira" in the cart
    [12] See a popup dialog with title "Change Due"
    [12] See a popup dialog with content "CHANGE$0.00"
    [13] See the selected "SERVICE" tab on the Home page
    [13] Do NOT see the employee "Eira" in the ticket list
    [13] Do NOT see the employee "Maya" in the ticket list

    Part TKT-47: Uncombine OFF
    Combine works as before and there is no UNCOMBINE button

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = OFF
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Click on the "Combine" button on the header
    12. Select the "Jen" employee in the list item employee
    13. Click on the "OK" button
    14. Void the ticket on screen
    15. Open the HOME page
    16. Clock out the timesheet with PIN "<PIN: Jen>"
    17. Open the HOME page
    18. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [10] Do NOT see the UNCOMBINE button
    [13] See the service "Manicure" in the cart
    [13] See the service "Pedicure" in the cart
    [13] Do NOT see the UNCOMBINE button
    [14] Do NOT see the ticket "TICKET_A" on the Home page

  # Merged from:
  # - TKT-43: Combine keeps start times; Uncombine restores ticket A
  # - TKT-45: Combine, uncombine, then combine again
  @TKT-43 @todo
  Scenario: Combine, uncombine and combine again

    Part TKT-43: Combine keeps start times; Uncombine restores ticket A
    Cancelling the uncombine changes nothing

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: The start times are compared, so TICKET_B is started a minute after TICKET_A

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page (wait until the clock passes to the next minute)
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Start the service "Pedicure" in the cart
    12. Go back to the HOME page
    13. Remember the start time of the ticket "TICKET_B" on the Home page (wait until the clock passes to the next minute)
    14. Open the ticket "TICKET_B" from the Home page
    15. Click on the "Combine" button on the header
    16. Select the "Jen" employee in the list item employee
    17. Click on the "OK" button
      Note: Cancel in the picker: nothing moves
    18. Click on the UNCOMBINE button
    19. Pick the ticket of "Jen" to uncombine
    20. Cancel the uncombine
    21. Click on the UNCOMBINE button
    22. Pick the ticket of "Jen" to uncombine
    23. Confirm the uncombine
    24. Go back to the HOME page
    25. Open the ticket "TICKET_A" from the Home page
    26. Void the ticket on screen
    27. Open the ticket "TICKET_B" from the Home page
    28. Void the ticket on screen
    29. Open the HOME page
    30. Clock out the timesheet with PIN "<PIN: Jen>"
    31. Open the HOME page
    32. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [11] Do NOT see the UNCOMBINE button
    [17] The service "Manicure" should start at the remembered time of the ticket "TICKET_A"
    [17] The service "Pedicure" should start at the remembered time of the ticket "TICKET_B"
    [17] See the UNCOMBINE button
    [19] The service "Manicure" should be marked to leave the ticket
    [19] The service "Pedicure" should not be marked to leave the ticket
    [20] See the service "Manicure" in the cart
    [20] See the service "Pedicure" in the cart
    [20] See the UNCOMBINE button
    [23] Do NOT see the service "Manicure" in the cart
    [23] See the service "Pedicure" in the cart
    [23] The service "Pedicure" should start at the remembered time of the ticket "TICKET_B"
    [23] Do NOT see the UNCOMBINE button
    [24] See the ticket "TICKET_A" of "Jen" on the Home page
    [24] See the ticket "TICKET_B" of "Paige" on the Home page
    [24] The ticket "TICKET_A" should show its remembered start time on the Home page
    [24] The ticket "TICKET_B" should show its remembered start time on the Home page
    [25] See the service "Manicure" in the cart
    [25] Do NOT see the service "Pedicure" in the cart
    [25] The service "Manicure" should start at the remembered time of the ticket "TICKET_A"
    [25] Do NOT see the UNCOMBINE button

    Part TKT-45: Combine, uncombine, then combine again
    The original start time is still kept

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Setting: Service order after combine = In Order
    - Technician Jen is clocked in
    - Context: The start times are compared, so TICKET_B is started a minute after TICKET_A

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page (wait until the clock passes to the next minute)
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Start the service "Pedicure" in the cart
    12. Click on the "Combine" button on the header
    13. Select the "Jen" employee in the list item employee
    14. Click on the "OK" button
    15. Click on the UNCOMBINE button
    16. Pick the ticket of "Jen" to uncombine
    17. Confirm the uncombine (wait until the clock passes to the next minute)
    18. Click on the "Combine" button on the header
    19. Select the "Jen" employee in the list item employee
    20. Click on the "OK" button
    21. Void the ticket on screen
    22. Open the HOME page
    23. Clock out the timesheet with PIN "<PIN: Jen>"
    24. Open the HOME page
    25. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [20] The service "Manicure" should start at the remembered time of the ticket "TICKET_A"
    [20] See the UNCOMBINE button

  # Merged from:
  # - TKT-44: Combine three tickets, then uncombine all
  # - TKT-51: Ticket numbers after Uncombine
  @TKT-44 @todo
  Scenario: Three tickets, combined and restored

    Part TKT-44: Combine three tickets, then uncombine all
    The three start times are kept and all tickets are restored

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: The start times are compared, so TICKET_B is started a minute after TICKET_A

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page (wait until the clock passes to the next minute)
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Start the service "Pedicure" in the cart
    12. Go back to the HOME page
    13. Remember the start time of the ticket "TICKET_B" on the Home page (wait until the clock passes to the next minute)
    14. Clock in the timesheet with PIN "<PIN: thanh>"
    15. Select the "thanh" employee
    16. Remember the current ticket as "TICKET_C"
    17. Select the "FULL SET & FILL IN" category
    18. Add the "Gel polish" service to the cart
    19. Go back to the HOME page
    20. Remember the start time of the ticket "TICKET_C" on the Home page
    21. Open the ticket "TICKET_B" from the Home page
    22. Click on the "Combine" button on the header
    23. Select the "Jen" employee in the list item employee
    24. Select the "thanh" employee in the list item employee
    25. Click on the "OK" button
    26. Click on the UNCOMBINE button
    27. Pick the ticket of "Jen" to uncombine
    28. Pick the ticket of "thanh" to uncombine
    29. Confirm the uncombine
    30. Go back to the HOME page
    31. Open the ticket "TICKET_A" from the Home page
    32. Void the ticket on screen
    33. Open the ticket "TICKET_B" from the Home page
    34. Void the ticket on screen
    35. Open the ticket "TICKET_C" from the Home page
    36. Void the ticket on screen
    37. Open the HOME page
    38. Clock out the timesheet with PIN "<PIN: thanh>"
    39. Open the HOME page
    40. Clock out the timesheet with PIN "<PIN: Jen>"
    41. Open the HOME page
    42. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige, thanh
    Service / product: Manicure, Pedicure, Gel polish

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [14] See the employee "thanh" in the employee list
    [15] See the "Ticket View" screen
    [18] See the service "Gel polish" in the cart
    [25] The service "Manicure" should start at the remembered time of the ticket "TICKET_A"
    [25] The service "Pedicure" should start at the remembered time of the ticket "TICKET_B"
    [25] The service "Gel polish" should start at the remembered time of the ticket "TICKET_C"
    [29] Do NOT see the service "Manicure" in the cart
    [29] Do NOT see the service "Gel polish" in the cart
    [30] See the ticket "TICKET_A" of "Jen" on the Home page
    [30] See the ticket "TICKET_C" of "thanh" on the Home page
    [30] The ticket "TICKET_A" should show its remembered start time on the Home page
    [30] The ticket "TICKET_B" should show its remembered start time on the Home page
    [30] The ticket "TICKET_C" should show its remembered start time on the Home page

    Part TKT-51: Ticket numbers after Uncombine
    A ticket opened later keeps its number and the uncombined ticket gets its own back

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Click on the "Combine" button on the header
    12. Select the "Jen" employee in the list item employee
    13. Click on the "OK" button
    14. Go back to the HOME page
    15. Clock in the timesheet with PIN "<PIN: thanh>"
    16. Select the "thanh" employee
    17. Remember the current ticket as "TICKET_C"
    18. Select the "FULL SET & FILL IN" category
    19. Add the "Gel polish" service to the cart
    20. Go back to the HOME page
    21. Open the ticket "TICKET_B" from the Home page
    22. Click on the UNCOMBINE button
    23. Pick the ticket of "Jen" to uncombine
    24. Confirm the uncombine
    25. Go back to the HOME page
    26. Open the ticket "TICKET_A" from the Home page
    27. Void the ticket on screen
    28. Open the ticket "TICKET_B" from the Home page
    29. Void the ticket on screen
    30. Open the ticket "TICKET_C" from the Home page
    31. Void the ticket on screen
    32. Open the HOME page
    33. Clock out the timesheet with PIN "<PIN: thanh>"
    34. Open the HOME page
    35. Clock out the timesheet with PIN "<PIN: Jen>"
    36. Open the HOME page
    37. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige, thanh
    Service / product: Manicure, Pedicure, Gel polish

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [15] See the employee "thanh" in the employee list
    [16] See the "Ticket View" screen
    [25] See the ticket "TICKET_A" of "Jen" on the Home page
    [25] See the ticket "TICKET_B" of "Paige" on the Home page
    [25] See the ticket "TICKET_C" of "thanh" on the Home page

  @TKT-46 @todo
  Scenario: Start times are kept for every service order setting
    The order of services after the combine does not change their time

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Setting: Service order after combine = In Order
    - Setting: Service order after combine = Alphabet
    - Context: The start times are compared, so TICKET_B is started a minute after TICKET_A

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page (wait until the clock passes to the next minute)
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Start the service "Pedicure" in the cart
    12. Go back to the HOME page
    13. Remember the start time of the ticket "TICKET_B" on the Home page
    14. Open the ticket "TICKET_B" from the Home page (wait until the service "Pedicure" is in service)
      Note: Combine only once its service is in service (the time shows only then)
    15. Click on the "Combine" button on the header
    16. Select the "Jen" employee in the list item employee
    17. Click on the "OK" button
    18. Void the ticket on screen
    19. Open the HOME page
    20. Clock out the timesheet with PIN "<PIN: Jen>"
    21. Open the HOME page
    22. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure
    Run once for each row:
      - sort
      - InOrder
    Run once for each row:
      - sort
      - Alphabet

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [14] The service "Pedicure" should start at the remembered time of the ticket "TICKET_B"
    [17] The service "Manicure" should start at the remembered time of the ticket "TICKET_A"
    [17] The service "Pedicure" should start at the remembered time of the ticket "TICKET_B"

  # Merged from:
  # - TKT-48: Uncombine restores customers and totals; each ticket is paid
  # - TKT-50: Changes after the combine stay on the open ticket
  @TKT-48 @todo
  Scenario: Uncombine with customers and totals

    Part TKT-48: Uncombine restores customers and totals; each ticket is paid
    Both tickets are paid on their own

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Add the "0000099402" customer
    12. Remember the ticket total of "TICKET_B"
    13. Go back to the HOME page
    14. Open the ticket "TICKET_A" from the Home page
    15. Add the "0000099401" customer
    16. Remember the ticket total of "TICKET_A"
    17. Go back to the HOME page
    18. Open the ticket "TICKET_B" from the Home page
    19. Click on the "Combine" button on the header
    20. Select the "Jen" employee in the list item employee
    21. Click on the "OK" button
    22. Click on the UNCOMBINE button
    23. Pick the ticket of "Jen" to uncombine
    24. Confirm the uncombine
    25. Pay the exact amount by "Cash"
    26. Open the ticket "TICKET_A" from the Home page
    27. Pay the exact amount by "Cash"
    28. Void the ticket "TICKET_A" in closed tickets
    29. Void the ticket "TICKET_B" in closed tickets
    30. Open the HOME page
    31. Clock out the timesheet with PIN "<PIN: Jen>"
    32. Open the HOME page
    33. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Customer: 0000099402, Uncombine Cus Y, 0000099401, Uncombine Cus X
    Service / product: Manicure, Pedicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [11] See a new customer "Uncombine Cus Y" on ticket
    [15] See a new customer "Uncombine Cus X" on ticket
    [21] The ticket total should be the remembered total of "TICKET_A + TICKET_B"
    [24] The ticket total should be the remembered total of "TICKET_B"
    [24] See a new customer "Uncombine Cus Y" on ticket
    [25] See the selected "SERVICE" tab on the Home page
    [26] The ticket total should be the remembered total of "TICKET_A"
    [26] See a new customer "Uncombine Cus X" on ticket
    [27] See the selected "SERVICE" tab on the Home page

    Part TKT-50: Changes after the combine stay on the open ticket
    A service added and a customer changed are kept after Uncombine

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Add the "0000099402" customer
    12. Go back to the HOME page
    13. Open the ticket "TICKET_A" from the Home page
    14. Add the "0000099401" customer
    15. Go back to the HOME page
    16. Open the ticket "TICKET_B" from the Home page
    17. Click on the "Combine" button on the header
    18. Select the "Jen" employee in the list item employee
    19. Click on the "OK" button
    20. Remove the customer from the ticket
    21. Add the "0000099403" customer
    22. Select the "FULL SET & FILL IN" category
    23. Add the "Gel polish" service to the cart
    24. Click on the UNCOMBINE button
    25. Pick the ticket of "Jen" to uncombine
    26. Confirm the uncombine
    27. Void the ticket on screen
    28. Open the ticket "TICKET_A" from the Home page
    29. Void the ticket on screen
    30. Open the HOME page
    31. Clock out the timesheet with PIN "<PIN: Jen>"
    32. Open the HOME page
    33. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Customer: 0000099402, Uncombine Cus Y, 0000099401, Uncombine Cus X, 0000099403, Uncombine Cus Z
    Service / product: Manicure, Pedicure, Gel polish

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [11] See a new customer "Uncombine Cus Y" on ticket
    [14] See a new customer "Uncombine Cus X" on ticket
    [21] See a new customer "Uncombine Cus Z" on ticket
    [23] See the service "Gel polish" in the cart
    [26] See the service "Gel polish" in the cart
    [26] See the service "Pedicure" in the cart
    [26] Do NOT see the service "Manicure" in the cart
    [26] See a new customer "Uncombine Cus Z" on ticket
    [28] See a new customer "Uncombine Cus X" on ticket
    [28] Do NOT see the service "Gel polish" in the cart

  @TKT-49 @todo
  Scenario: Payment after the combine blocks Uncombine
    Uncombine is possible again once the payment is removed

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Click on the "Combine" button on the header
    12. Select the "Jen" employee in the list item employee
    13. Click on the "OK" button
    14. Click on the "Pay" button
    15. Enter the amount "1"
    16. Select the "Cash" payment type
    17. Click on the UNCOMBINE button
    18. Select the payment history "Cash $1.00"
    19. Click on the "Remove" button in the popup dialog
    20. Click on the UNCOMBINE button
    21. Pick the ticket of "Jen" to uncombine
    22. Confirm the uncombine
    23. Void the ticket on screen
    24. Open the ticket "TICKET_A" from the Home page
    25. Void the ticket on screen
    26. Open the HOME page
    27. Clock out the timesheet with PIN "<PIN: Jen>"
    28. Open the HOME page
    29. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure
    Payment type: Cash
    Amount entered: 1

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [16] See the payment history "Cash $1.00" visible
    [17] See the toast message "Payments were added after combining. Void them before uncombining." visible
    [18] See a popup dialog with title "Cash  - $1.00"
    [22] Do NOT see the service "Manicure" in the cart
    [23] See the ticket "TICKET_A" of "Jen" on the Home page

  @TKT-52 @todo
  Scenario: Uncombine while offline
    The change is sent when the POS is back online
    Note: The network has to go off in the middle, which is hard on Android.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Click on the "Combine" button on the header
    12. Select the "Jen" employee in the list item employee
    13. Click on the "OK" button
      Note: Offline the POS treats a ticket whose lock is held under another station number as
      Note: locked and hides COMBINE/UNCOMBINE, so the network drops while the picker is open.
    14. Click on the UNCOMBINE button
    15. Go offline
    16. Pick the ticket of "Jen" to uncombine
    17. Confirm the uncombine
    18. Go back online
    19. Void the ticket on screen
    20. Open the ticket "TICKET_A" from the Home page
    21. Void the ticket on screen
    22. Open the HOME page
    23. Clock out the timesheet with PIN "<PIN: Jen>"
    24. Open the HOME page
    25. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [17] Do NOT see the service "Manicure" in the cart
    [18] The uncombine should reach the server
    [19] See the ticket "TICKET_A" of "Jen" on the Home page

  @TKT-53 @todo
  Scenario: Split view: one tile per technician
    Uncombine gives the first technician's ticket back

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Uncombine Ticket = ON
    - Setting: Split ticket view = ON
    - Technician Jen is clocked in
    - Context: No start time is compared, so TICKET_B may start in the same minute

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jen>"
    3. Select the "Jen" employee
    4. Remember the current ticket as "TICKET_A"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Remember the start time of the ticket "TICKET_A" on the Home page
    8. Select the "Paige" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
      Note: a technician gets a tile of their own only while their service is in service
    11. Go back to the HOME page
    12. Remember the start time of the ticket "TICKET_B" on the Home page
    13. Open the ticket "TICKET_B" from the Home page (wait until the service "Pedicure" is in service)
      Note: Combine only once its service is in service (the time shows only then)
    14. Click on the "Combine" button on the header
    15. Select the "Jen" employee in the list item employee
    16. Click on the "OK" button
    17. Go back to the HOME page
    18. Open the ticket "TICKET_B" from the Home page
    19. Click on the UNCOMBINE button
    20. Pick the ticket of "Jen" to uncombine
    21. Confirm the uncombine
    22. Go back to the HOME page
    23. Open the ticket "TICKET_A" from the Home page
    24. Void the ticket on screen
    25. Open the ticket "TICKET_B" from the Home page
    26. Void the ticket on screen
    27. Open the HOME page
    28. Clock out the timesheet with PIN "<PIN: Jen>"
    29. Open the HOME page
    30. Clock out the timesheet with PIN "<PIN: Jen>"

    Data:
    Technician: Jen, Paige
    Service / product: Manicure, Pedicure

    Expected, with the number of the step:
    [2] See the employee "Jen" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [7] See the employee "Paige" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [13] The service "Pedicure" should start at the remembered time of the ticket "TICKET_B"
    [17] See 2 tiles of the ticket "TICKET_B" on the Home page
    [17] See the ticket "TICKET_B" of "Jen" on the Home page
    [17] See the ticket "TICKET_B" of "Paige" on the Home page
    [22] See 1 tile of the ticket "TICKET_B" on the Home page
    [22] See the ticket "TICKET_A" of "Jen" on the Home page

  @TKT-54 @todo
  Scenario: Max Refund Allow
    The refund amount cannot go over the maximum

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Max Refund Allow = $5

    Steps:
    1. Open the HOME page
    2. Click on the functions
    3. Select the "Refund" on the Daily Task
    4. Enter the amount "9"

    Data:
    Amount entered: 9

    Expected, with the number of the step:
    [3] See a popup dialog with title "Create Ticket Refund"
    [4] See the toast message "Refunds are limited to a maximum of $5.00." visible
    [4] See the numpad showing "$5.00"

  @TKT-55 @todo
  Scenario: Override Default Technician OFF
    A waiting for Any Technician becomes a ticket of the default Quick Sale technician

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Override Default Technician = OFF

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Any Technician" text inside the content section of the opening dialog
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
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the "Ticket View" screen
    [10] See a new customer "Blank Ticket" on ticket
    [10] See the service "Manicure" in the cart
    [10] See the "Christ" employee in the cart
    [12] See a popup dialog with title "Confirm Void"
    [13] See the selected "SERVICE" tab on the Home page

  @TKT-56 @todo
  Scenario: Override Default Technician ON
    A waiting for Any Technician asks for the technician when the ticket is created

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Laura is clocked in
    - Setting: Override Default Technician = ON

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Any Technician" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "Blank Ticket" to expand details
    10. Select the "Create Ticket" on the Daily Task
    11. Click on the "Laura" text inside the content section of the opening dialog
    12. Click on the "Void Ticket" button
    13. Select the reason "Mistake"
    14. Click on the "confirm" button in the popup dialog
    15. Select the "WAITING LIST" tab
    16. Remove every waiting of the customer "Blank Ticket"
    17. Clock out the timesheet with PIN "<PIN: Laura>"
    18. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Laura
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Laura" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [11] See the "Ticket View" screen
    [11] See a new customer "Blank Ticket" on ticket
    [11] See the service "Manicure" in the cart
    [11] See the "Laura" employee in the cart
    [13] See a popup dialog with title "Confirm Void"
    [14] See the selected "SERVICE" tab on the Home page

  @TKT-57 @todo
  Scenario: Auto Prompt Wait List Number ON
    The waiting customers dialog opens with the wait number numpad

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = ON
    - Setting: Auto Prompt Wait List Number = ON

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
    11. Click on the "CANCEL" button in the popup dialog
    12. Click on the "SKIP" button
    13. Click on the "Void Ticket" button
    14. Select the reason "Mistake"
    15. Click on the "confirm" button in the popup dialog
    16. Select the "WAITING LIST" tab
    17. Remove every waiting of the customer "Blank Ticket"
    18. Clock out the timesheet with PIN "<PIN: Dylan>"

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
    [10] See a popup dialog with title "ENTER WAIT #"
    [11] See the waiting customers dialog
    [12] See the "Ticket View" screen
    [14] See a popup dialog with title "Confirm Void"
    [15] See the selected "SERVICE" tab on the Home page

  @TKT-58 @todo
  Scenario: Auto Prompt Wait List Number OFF
    The waiting customers dialog opens without the numpad

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = ON
    - Setting: Auto Prompt Wait List Number = OFF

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
    11. Click on the "SKIP" button
    12. Click on the "Void Ticket" button
    13. Select the reason "Mistake"
    14. Click on the "confirm" button in the popup dialog
    15. Select the "WAITING LIST" tab
    16. Remove every waiting of the customer "Blank Ticket"
    17. Clock out the timesheet with PIN "<PIN: Dylan>"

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
    [10] See the waiting customers dialog
    [10] Do NOT see a popup dialog with title "ENTER WAIT #"
    [11] See the "Ticket View" screen
    [13] See a popup dialog with title "Confirm Void"
    [14] See the selected "SERVICE" tab on the Home page

  @TKT-59 @todo
  Scenario: Tech Sort On Ticket Screen: Clock In
    Technicians are listed by clock-in time

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Tech Sort On Ticket Screen = Clock In

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
      Note: Dylan is on the ticket, so not in the list: two technicians always
      Note: clocked in. Zoey clocked in before Leah (by name Leah comes first).
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan, Zoey
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [4] See the technician "Zoey" before "Leah" in the technician list
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - TKT-60: Tech Sort On Ticket Screen: Alphabet
  # - QUEUE-8: Hide Tech On Blank Ticket OFF
  @TKT-60 @todo
  Scenario: Technicians by name, and one with a blank ticket stays

    Part TKT-60: Tech Sort On Ticket Screen: Alphabet
    Technicians are listed by name

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Tech Sort On Ticket Screen = Alphabet

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
      Note: Dylan is on the ticket, so not in the list: check the whole list A-Z
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [4] See the technician list sorted by name
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page

    Part QUEUE-8: Hide Tech On Blank Ticket OFF
    A technician with a blank ticket stays in the queue

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Hide Tech On Blank Ticket = OFF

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
    [3] See a ticket of "Dylan" on the Home page
    [3] See the employee "Dylan" in the employee list
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page

  @TKT-62 @todo
  Scenario: Earnings of today are shown for a technician
    The amounts of today match the closed ticket
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available
    - The technician has no other ticket today

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Paige>"
    3. Select the "Paige" employee
    4. Add the services "Gel removal" and "Cut cuticle" to the cart
    5. Add a tip of $5.00
    6. Click on the "PAY" button
    7. Pay by "Credit" with the last 4 digits "1234"
    8. Open the earnings of today
    9. Enter the PIN "<PIN: Paige>"
    10. Close the dialog
    11. Reopen the ticket to void it
    12. Clock out the timesheet with PIN "<PIN: Paige>"

    Expected, with the number of the step:
    [4] See 2 items in the cart
    [5] See a tip of "$5.00" in the cart
    [6] See the card price "$56.50" and the cash price "$55.00"
    [9] See a popup dialog with title "Paige Earnings Today"
    [9] See "COMMISSION $29.40", "TOTAL SALES $50.00", "TOTAL NON-CASH TIPS $5.00" and "NET TOTAL SALES $49.00"
