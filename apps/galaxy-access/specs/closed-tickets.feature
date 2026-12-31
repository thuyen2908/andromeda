Feature: Closed tickets

  # Merged from:
  # - CLOSED-1: Reopen a ticket and close it again
  # - CLOSED-8: Reopen to void the ticket
  # - CLOSED-10: Closed tickets are sorted by number, newest first
  # - CLOSED-11: Ticket of a previous day cannot be reopened
  # - CLOSED-12: Filter closed tickets by Void
  # - CLOSED-13: Filter closed tickets by technician
  @CLOSED-1 @todo
  Scenario: Closed tickets: list, filters and reopen

    Part CLOSED-1: Reopen a ticket and close it again
    The payment is kept when the ticket is closed again

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Chloe is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Chloe>" by UI (wait until the page is loaded)
    3. Select the "Chloe" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "11.5"
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab
    9. Search for the current ticket id
    10. Reopen the current ticket
    11. Click on the "Pay" button
    12. Click on the "Close Ticket" button
    13. Clock out the timesheet with PIN "<PIN: Chloe>"

    Data:
    Technician: Chloe
    Service / product: Manicure
    Price: 11.5
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Chloe" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [9] See the current ticket in closed tickets
    [10] See the "Ticket View" screen
    [10] See the user info "Chloe" in the ticket
    [11] See the "Cash" payment history with current total visible
    [12] See the selected "SERVICE" tab on the Home page

    Part CLOSED-8: Reopen to void the ticket
    A ticket paid by card is reopened and voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Daisy is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Daisy>" by UI (wait until the page is loaded)
    3. Select the "Daisy" employee
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "16"
    7. Click on the "Pay" button
    8. Select the "Credit" payment type
    9. Fill the last 4 digits of card number "1234"
    10. Select the "VISA" on the menu
    11. Click on the "Close Ticket" button
    12. Select the "CLOSED TICKET" tab
    13. Search for the current ticket id
    14. Reopen to void the current ticket
    15. Clock out the timesheet with PIN "<PIN: Daisy>"

    Data:
    Technician: Daisy
    Service / product: Manicure
    Price: 16
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Daisy" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [10] See the payment history "VISA (1234)$16.48" visible
    [11] See the selected "SERVICE" tab on the Home page
    [13] See the current ticket in closed tickets
    [14] See the selected "SERVICE" tab on the Home page

    Part CLOSED-10: Closed tickets are sorted by number, newest first
    The ticket numbers are in descending order

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Select the "CLOSED TICKET" tab
    3. Click on refresh

    Expected, with the number of the step:
    [3] See ticket number sort by descending

    Part CLOSED-11: Ticket of a previous day cannot be reopened
    The reopen action is not allowed on a past date

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    3. Click on the button date calender
    4. Select the previous date (wait until the page is loaded)

    Expected, with the number of the step:
    [4] It is NOT allowed to reopen the ticket

    Part CLOSED-12: Filter closed tickets by Void
    Only voided tickets are displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    3. Select Ticket Type as "Void"

    Expected, with the number of the step:
    [3] See all voided tickets displayed

    Part CLOSED-13: Filter closed tickets by technician
    Only the tickets of the selected technician are displayed

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Owner is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Owner>" by UI (wait until the page is loaded)
    3. Select the "Owner" employee
    4. Add the "Manicure" service to the cart
    5. Pay the exact amount by "Cash"
    6. Select the "CLOSED TICKET" tab
    7. Select Technician Type as "Owner"

    Data:
    Technician: Owner
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Owner" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [5] See the selected "SERVICE" tab on the Home page
    [7] See all filtered technicians displayed

  # Merged from:
  # - CLOSED-2: Reopen to change the technician of a combo service
  # - CLOSED-3: Reopen to change the technician and split the tip
  # - CLOSED-6: Reopen to change the tip split from Percent to Equal
  @CLOSED-2 @todo
  Scenario: Reopen: technician and shared tip

    Part CLOSED-2: Reopen to change the technician of a combo service
    One service of the package is given to another technician and the payment is kept

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Ethan>" (wait until the page is loaded)
    3. Select the "Ethan" employee
    4. Add the "Combo 1" service to the cart
    5. Select the service "Combo 1" in the cart
    6. Change price amount "47"
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab
    9. Search for the current ticket id
    10. Reopen the current ticket
    11. Select the service "Manicure" in the cart
    12. Select the "Anna" employee in the list item employee
    13. Select the group "Nails"
    14. Click on the "Pay" button
    15. Click on the "Close Ticket" button
    16. Clock out the timesheet with PIN "<PIN: Ethan>"

    Data:
    Technician: Ethan
    Service / product: Combo 1
    Price: 47
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Ethan" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Combo 1" service
    [4] See the cart showing 1 item added
    [4] See the package item "Manicure" in the cart
    [4] See the package item "Pedicure" in the cart
    [4] See the service "Manicure" in the cart
    [4] See the service "Pedicure" in the cart
    [7] See the selected "SERVICE" tab on the Home page
    [9] See the current ticket in closed tickets
    [10] See the "Ticket View" screen
    [10] See the user info "Ethan" in the ticket
    [12] See a popup dialog with title "SELECT TURN GROUP"
    [13] See the "Anna" employee in the cart
    [14] See the "Cash" payment history with current total visible
    [15] See the selected "SERVICE" tab on the Home page

    Part CLOSED-3: Reopen to change the technician and split the tip
    The tip is shared by percent between both technicians

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Mia is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Mia>" by UI (wait until the page is loaded)
    3. Select the "Mia" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Select the service "Manicure" in the cart
    7. Change price amount "11"
    8. Add tip amount "5"
    9. Click on the "Pay" button
    10. Select the "Credit" payment type
    11. Fill the last 4 digits of card number "1234"
    12. Select the "VISA" on the menu
    13. Click on the "Close Ticket" button
    14. Select the "CLOSED TICKET" tab
    15. Search for the current ticket id
    16. Reopen the current ticket
    17. Select the service "Manicure" in the cart
    18. Select the "Anna" employee in the list item employee
    19. Select the group "Nails"
    20. Click on the "Pay" button
    21. Click on the "SPLIT TIP" button
    22. Click on the "Percent Split" button in the split tip screen
    23. Click on the "OK" button

    Data:
    Technician: Mia, Anna
    Service / product: Manicure, Pedicure
    Price: 11
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Mia" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [12] See the payment history "VISA (1234)$19.57 + $5.00" visible
    [13] See the selected "SERVICE" tab on the Home page
    [15] See the current ticket in closed tickets
    [16] See the "Ticket View" screen
    [16] See the user info "Mia" in the ticket
    [18] See a popup dialog with title "SELECT TURN GROUP"
    [19] See the "Anna" employee in the cart
    [21] See the employee "Mia" visible in the split tip screen
    [21] See the employee "Anna" visible in the split tip screen
    [21] See the total tip "5" visible in the split tip screen
    [22] See all split tips non-zero
    [23] See the selected "SERVICE" tab on the Home page

    Part CLOSED-6: Reopen to change the tip split from Percent to Equal
    The split saved first by percent is changed to equal

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Daniel is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Daniel>" by UI (wait until the page is loaded)
    3. Select the "Daniel" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Click on the total price of "Manicure"
    7. Change price amount "14"
    8. Select the service "Manicure" in the cart
    9. Select the "Kelley" employee in the list item employee
    10. Add tip amount "5"
    11. Click on the "Pay" button
    12. Select the "Credit" payment type
    13. Fill the last 4 digits of card number "1234"
    14. Select the "VISA" on the menu
    15. Click on the "SPLIT TIP" button
    16. Click on the "Percent Split" button in the split tip screen
    17. Click on the "OK" button
    18. Select the "CLOSED TICKET" tab
    19. Search for the current ticket id
    20. Reopen the current ticket
    21. Click on the "Pay" button
    22. Click on the "SPLIT TIP" button
    23. Click on the "EQUAL SPLIT" button in the split tip screen
    24. Click on the "OK" button
    25. Clock out the timesheet with PIN "<PIN: Daniel>"

    Data:
    Technician: Daniel, Kelley
    Service / product: Manicure, Pedicure
    Price: 14
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Daniel" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [9] See the "Kelley" employee in the cart
    [14] See the payment history "VISA (1234)$22.66 + $5.00" visible
    [15] See the employee "Daniel" visible in the split tip screen
    [15] See the employee "Kelley" visible in the split tip screen
    [15] See the total tip "5" visible in the split tip screen
    [16] See all split tips non-zero
    [17] See the selected "SERVICE" tab on the Home page
    [19] See the current ticket in closed tickets
    [20] See the "Ticket View" screen
    [20] See the user info "Kelley" in the ticket
    [23] See all split tips non-zero
    [24] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - CLOSED-4: Reopen to adjust the tip of a Credit payment
  # - CLOSED-5: Reopen to replace a Cash payment by Credit
  @CLOSED-4 @todo
  Scenario: Reopen a ticket: tip and type of payment

    Part CLOSED-4: Reopen to adjust the tip of a Credit payment
    The tip is added to the card payment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Angie is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Angie>" by UI (wait until the page is loaded)
    3. Select the "Angie" employee
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "12"
    7. Click on the "Pay" button
    8. Select the "Credit" payment type
    9. Fill the last 4 digits of card number "1234"
    10. Select the "VISA" on the menu
    11. Click on the "Close Ticket" button
    12. Select the "CLOSED TICKET" tab
    13. Search for the current ticket id
    14. Reopen the current ticket
    15. Click on the "Pay" button
    16. Select the payment history "VISA (1234)$12.36"
    17. Click on the action button "Adjust Tip" of the opening dialog
    18. Enter the amount "10"
    19. Click on the "Adjust" button
    20. Click on the "Close Ticket" button
    21. Clock out the timesheet with PIN "<PIN: Angie>"

    Data:
    Technician: Angie
    Service / product: Manicure
    Price: 12
    Payment type: Credit
    Card last 4 digits: 1234
    Amount entered: 10

    Expected, with the number of the step:
    [2] See the employee "Angie" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [10] See the payment history "VISA (1234)$12.36" visible
    [11] See the selected "SERVICE" tab on the Home page
    [13] See the current ticket in closed tickets
    [14] See the "Ticket View" screen
    [14] See the user info "Angie" in the ticket
    [15] See the payment history "VISA (1234)$12.36" visible
    [16] See a popup dialog with title "CONFIRM ADJUST TIP "
    [19] See the payment history "VISA (1234)$12.36 + $10.00" visible
    [20] See the selected "SERVICE" tab on the Home page

    Part CLOSED-5: Reopen to replace a Cash payment by Credit
    The cash payment is removed and the card price is charged

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Samantha is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Samantha>" by UI (wait until the page is loaded)
    3. Select the "Samantha" employee
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "23.5"
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab
    9. Search for the current ticket id
    10. Reopen the current ticket
    11. Click on the "Pay" button
    12. Select the payment history "Cash $23.50"
    13. Click on the "Remove" button in the popup dialog
    14. Select the "Credit" payment type
    15. Fill the last 4 digits of card number "1234"
    16. Select the "VISA" on the menu
    17. Click on the "Close Ticket" button
    18. Clock out the timesheet with PIN "<PIN: Samantha>"

    Data:
    Technician: Samantha
    Service / product: Manicure
    Price: 23.5
    Payment type: Cash, Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Samantha" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [9] See the current ticket in closed tickets
    [10] See the "Ticket View" screen
    [10] See the user info "Samantha" in the ticket
    [11] See the payment history "Cash $23.50" visible
    [12] See a popup dialog with title "Cash  - $23.50"
    [16] See the payment history "VISA (1234)$24.21" visible
    [17] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - CLOSED-7: Reopen to add a service and pay the difference by Credit
  # - CLOSED-9: Reopen to void an item and replace the card payment
  @CLOSED-7 @todo
  Scenario: Reopen a ticket: add or void a service

    Part CLOSED-7: Reopen to add a service and pay the difference by Credit
    The first payment is kept and the rest is charged to the card

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Julia is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Julia>" by UI (wait until the page is loaded)
    3. Select the "Julia" employee
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "15.5"
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab
    9. Search for the current ticket id
    10. Reopen the current ticket
    11. Add the "Pedicure" service to the cart
    12. Click on the "Pay" button
    13. Select the "Credit" payment type
    14. Fill the last 4 digits of card number "1234"
    15. Select the "VISA" on the menu
    16. Click on the "Close Ticket" button
    17. Clock out the timesheet with PIN "<PIN: Julia>"

    Data:
    Technician: Julia
    Service / product: Manicure, Pedicure
    Price: 15.5
    Payment type: Cash, Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Julia" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [9] See the current ticket in closed tickets
    [10] See the "Ticket View" screen
    [10] See the user info "Julia" in the ticket
    [11] See the cart showing 2 item added
    [12] See the payment history "Cash $15.50" visible
    [15] See the payment history "VISA (1234)$8.24" visible
    [16] See the selected "SERVICE" tab on the Home page

    Part CLOSED-9: Reopen to void an item and replace the card payment
    The old payment is voided and the new total is charged

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Fiona is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Fiona>" by UI (wait until the page is loaded)
    3. Select the "Fiona" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Click on the total price of "Manicure"
    7. Change price amount "17"
    8. Click on the "Pay" button
    9. Select the "Credit" payment type
    10. Fill the last 4 digits of card number "1234"
    11. Select the "VISA" on the menu
    12. Click on the "Close Ticket" button
    13. Select the "CLOSED TICKET" tab
    14. Search for the current ticket id
    15. Reopen the current ticket
    16. Select the service "Manicure" in the cart
    17. Select the "VOID ITEM" on the menu
    18. Select the reason "Wrong Item"
    19. Click on the "Pay" button
    20. Select the payment history "VISA (1234)$25.75"
    21. Click on the action button "Adjust Tip" of the opening dialog
    22. Click on the "VOID" button
    23. Click on the "Remove" button in the popup dialog
    24. Select the "Credit" payment type
    25. Fill the last 4 digits of card number "4321"
    26. Select the "VISA" on the menu
    27. Click on the "Close Ticket" button
    28. Clock out the timesheet with PIN "<PIN: Fiona>"

    Data:
    Technician: Fiona
    Service / product: Manicure, Pedicure
    Price: 17
    Payment type: Credit
    Card last 4 digits: 1234, 4321
    Reason: Wrong Item

    Expected, with the number of the step:
    [2] See the employee "Fiona" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [11] See the payment history "VISA (1234)$25.75" visible
    [12] See the selected "SERVICE" tab on the Home page
    [14] See the current ticket in closed tickets
    [15] See the "Ticket View" screen
    [15] See the user info "Fiona" in the ticket
    [18] Do NOT see the service "Manicure" in the cart
    [18] See the cart showing 1 item added
    [19] See the payment history "VISA (1234)$25.75" visible
    [20] See a popup dialog with title "CONFIRM ADJUST TIP "
    [22] See a popup dialog with title "VISA  - $25.75"
    [26] See the payment history "VISA (4321)$8.24" visible
    [27] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - CLOSED-14: Receipt shows customer, points, discounts, payment and tip guide
  # - CLOSED-17: Work Slip details
  @CLOSED-14 @todo
  Scenario: Receipt and Work Slip

    Part CLOSED-14: Receipt shows customer, points, discounts, payment and tip guide
    Every line of the receipt matches the closed ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Gabriella is clocked in

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Select the "Gabriella" employee
    3. Add the "Manicure" service to the cart
    4. Click on the total price of "Manicure"
    5. Change price amount "35.5"
      Note: Add discount item - Open Discount ($3) Owner absorb
    6. Select the service "Manicure" in the cart
    7. Select the "DISCOUNT ITEM" on the menu
    8. Select the discount "Open Discount"
    9. Enter the amount "3"
    10. Click on the "OK" button
      Note: Add discount ticket - Open discount (10%) Technician absorb
    11. Click on the adding "Discount" button
    12. Select the discount absorb type "Discounted Price (Technician)"
    13. Select the discount "Open Discount"
    14. Select the "Percent" discount type
    15. Enter the amount "10"
    16. Click on the "OK" button
    17. Click to create new customer with the default loyalty program "2 Points = $1"
    18. Create the new customer name "Loyalty"
    19. Click on the "Pay" button
    20. Enter the amount "100"
    21. Select the "Cash" payment type
    22. Click on the "Close Ticket" button in the popup dialog
    23. Select the "CLOSED TICKET" tab
    24. Click on refresh
    25. Search for the current ticket id
    26. Select the current ticket in closed tickets
    27. Clock out the timesheet with PIN "<PIN: Gabriella>"

    Data:
    Technician: Gabriella
    Service / product: Manicure
    Price: 35.5
    Tip: $0.00
    Payment type: Cash
    Discount: Open Discount
    Amount entered: 3, 10, 100

    Expected, with the number of the step:
    [1] See the employee "Gabriella" in the employee list
    [2] See the "Ticket View" screen
    [3] See the cart showing 1 item added
    [7] See the "Original Price (Owner)" option is active
    [8] See the "Amount" discount type is active
    [10] See the "Open Discount (Original Price)" discount in the cart
    [10] See discount "($3.00)" in the cart
    [11] See the "Original Price (Owner)" option is active
    [12] See the "Discounted Price (Technician)" option is active
    [14] See the "Percent" discount type is active
    [16] See the discount ticket detail "Open Discount 10% (Discounted Price)($3.25)" in the cart
    [16] See "Discount ($3.25)" in the cart
    [21] See a popup dialog with title "Change Due"
    [21] See a popup dialog with content "CHANGE$70.75"
    [22] See the selected "SERVICE" tab on the Home page
    [24] See the toast message "Refresh data successfully" visible
    [25] See the current ticket in closed tickets
    [26] See the store logo on the receipt
    [26] See the business info "PINK TESTING V3 - DO NOT TOUCH <address of the store> <SALON_PHONE>" on the receipt
    [26] See the date is today on the receipt
    [26] See the customer name "Loyalty" on the receipt
    [26] See the point "58 = $0.58" on the receipt
    [26] See the service quantity "1" on the receipt
    [26] See the service name "Manicure" on the receipt
    [26] See the technician name "Gabriella" on the receipt
    [26] See the service price "$35.50" on the receipt
    [26] See the discount item name "Open Discount" on the receipt
    [26] See the discount item amount "($3.00)" on the receipt
    [26] See the discount ticket name "Open Discount" on the receipt
    [26] See the discount ticket amount "($3.25)" on the receipt
    [26] See the TIP amount "$0.00" on the receipt
    [26] See the SUBTOTAL "$29.25" on the receipt
    [26] See the TAX "$0.00" on the receipt
    [26] See the TOTAL "$29.25" on the receipt
    [26] See the CHANGE amount "$70.75" on the receipt
    [26] See the payment label "PAYMENT DETAILS" on the receipt
    [26] See the payment method "Cash - $100.00" on the receipt
    [26] See the cash payment amount "$29.25" on the receipt
    [26] See the message "Come back again soon..." on the receipt
    [26] See the message "Thank you <3" on the receipt
    [26] See the tip guide "10% TIP = $2.93" on the receipt
    [26] See the tip guide "15% TIP = $4.39" on the receipt
    [26] See the tip guide "20% TIP = $5.85" on the receipt
    [26] See the QR code on the receipt

    Part CLOSED-17: Work Slip details
    Technician, price, tip, tax, total and payment are right on the slip

    Before:
    - Logged in to the salon; HOME page is available
    - Technician WorkSlip is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: WorkSlip>" by UI (wait until the page is loaded)
    3. Select the "WorkSlip" employee
    4. Add the "Manicure" service to the cart
    5. Select the "FULL SET & FILL IN" category
    6. Add the "Taxable 1" service to the cart
    7. Select the "GIFT CARD" category
    8. Add the "Shampoo" service to the cart
    9. Add the "Gift card $100" service to the cart
    10. Enter the amount "2222"
    11. Click on the "OK" button in the popup dialog
    12. Click on the "ADD ON" button in the popup dialog
    13. Select the service "Manicure" in the cart
    14. Change price amount "73.4"
    15. Add tip amount "10"
    16. Click on the "Pay" button
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button
    21. Select the "CLOSED TICKET" tab
    22. Click on refresh
    23. Search for the current ticket id
    24. Select the current ticket in closed tickets
    25. Click on item button "Work Slip"
    26. Reopen to void the current ticket
    27. Clock out the timesheet with PIN "<PIN: WorkSlip>"

    Data:
    Technician: WorkSlip
    Service / product: Manicure, Taxable 1, Shampoo, Gift card $100
    Price: 73.4
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Amount entered: 2222

    Expected, with the number of the step:
    [2] See the employee "WorkSlip" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [6] See the tax amount non-zero
    [9] See a popup dialog with title "Activate Gift Card $100.00"
    [11] See the number card "2222" visible
    [12] See the service "Gift card $100 (2222)" in the cart
    [12] See the cart showing 4 item added
    [20] See the selected "SERVICE" tab on the Home page
    [23] See the current ticket in closed tickets
    [25] See the Employee, Price, Tip as "WorkSlip $239.40 $10.00" on the work slip
    [25] See the "Sub Total: $239.40" on the work slip
    [25] See the "Tax: $0.96" on the work slip
    [25] See the "Ticket Tip: $10.00" on the work slip
    [25] See the "TOTAL: $250.36" on the work slip
    [25] See the "Visa #1234 $250.36" on the work slip
    [26] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - CLOSED-15: CC Slip after a tip adjustment
  # - CLOSED-16: CC Slip without a tip
  @CLOSED-15 @todo
  Scenario: CC Slip

    Part CLOSED-15: CC Slip after a tip adjustment
    Card price, cash price, tip and total are updated on the slip

    Before:
    - Logged in to the salon; HOME page is available
    - Technician CC_Slip is clocked in

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Select the "CC_Slip" employee
    3. Add the "Manicure" service to the cart
    4. Select the "GIFT CARD" category
    5. Add the "Shampoo" service to the cart
    6. Add the "Gift card $100" service to the cart
    7. Enter the amount "2222"
    8. Click on the "OK" button in the popup dialog
    9. Click on the "ADD ON" button in the popup dialog
    10. Select the service "Manicure" in the cart
    11. Change price amount "70.6"
    12. Click on the "Pay" button
    13. Select the "Credit" payment type
    14. Fill the last 4 digits of card number "1234"
    15. Select the "VISA" on the menu
    16. Click on the "Close Ticket" button
    17. Select the "CLOSED TICKET" tab
    18. Search for the current ticket id
    19. Reopen the current ticket
    20. Click on the "Pay" button
    21. Select the payment history "VISA (1234)$224.22"
    22. Click on the action button "Adjust Tip" of the opening dialog
    23. Enter the amount "10"
    24. Click on the "Adjust" button
    25. Click on the "Close Ticket" button
    26. Select the "CLOSED TICKET" tab
    27. Click on refresh
    28. Search for the current ticket id
    29. Select the current ticket in closed tickets
    30. Click on item button "CCSlip"
    31. Reopen to void the current ticket
    32. Clock out the timesheet with PIN "<PIN: CC_Slip>"

    Data:
    Technician: CC_Slip
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 70.6
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Amount entered: 2222, 10

    Expected, with the number of the step:
    [1] See the employee "CC_Slip" in the employee list
    [2] See the "Ticket View" screen
    [2] See the "Manicure" service
    [6] See a popup dialog with title "Activate Gift Card $100.00"
    [8] See the number card "2222" visible
    [9] See the service "Gift card $100 (2222)" in the cart
    [9] See the cart showing 3 item added
    [16] See the selected "SERVICE" tab on the Home page
    [18] See the current ticket in closed tickets
    [19] See the "Ticket View" screen
    [19] See the user info "CC_Slip" in the ticket
    [20] See the payment history "VISA (1234)$224.22" visible
    [21] See a popup dialog with title "CONFIRM ADJUST TIP "
    [24] See the payment history "VISA (1234)$224.22 + $10.00" visible
    [25] See the selected "SERVICE" tab on the Home page
    [28] See the current ticket in closed tickets
    [30] See the detail "CARD PRICE: $224.22" on the CC slip
    [30] See the detail "CASH PRICE: $220.60" on the CC slip
    [30] See the detail "SUBTOTAL: $224.22" on the CC slip
    [30] See the detail "TAX: $0.00" on the CC slip
    [30] See the detail "TIP: $10.00" on the CC slip
    [30] See the detail "TOTAL: $234.22" on the CC slip
    [31] See the selected "SERVICE" tab on the Home page

    Part CLOSED-16: CC Slip without a tip
    Tax and prices are right and the tip and total lines are left blank

    Before:
    - Logged in to the salon; HOME page is available
    - Technician CCSlipNoTip is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: CCSlipNoTip>" by UI (wait until the page is loaded)
    3. Select the "CCSlipNoTip" employee
    4. Add the "Manicure" service to the cart
    5. Select the "FULL SET & FILL IN" category
    6. Add the "Taxable" service to the cart
    7. Select the "GIFT CARD" category
    8. Add the "Shampoo" service to the cart
    9. Add the "Gift card $100" service to the cart
    10. Enter the amount "2222"
    11. Click on the "OK" button in the popup dialog
    12. Click on the "ADD ON" button in the popup dialog
    13. Select the service "Manicure" in the cart
    14. Change price amount "70.4"
    15. Click on the "Pay" button
    16. Select the "Credit" payment type
    17. Fill the last 4 digits of card number "1234"
    18. Select the "VISA" on the menu
    19. Click on the "Close Ticket" button
    20. Select the "CLOSED TICKET" tab
    21. Click on refresh
    22. Search for the current ticket id
    23. Select the current ticket in closed tickets
    24. Click on item button "CCSlip"
    25. Reopen to void the current ticket
    26. Clock out the timesheet with PIN "<PIN: CCSlipNoTip>"

    Data:
    Technician: CCSlipNoTip
    Service / product: Manicure, Taxable, Shampoo, Gift card $100
    Price: 70.4
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Amount entered: 2222

    Expected, with the number of the step:
    [2] See the employee "CCSlipNoTip" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [6] See the tax amount non-zero
    [9] See a popup dialog with title "Activate Gift Card $100.00"
    [11] See the number card "2222" visible
    [12] See the service "Gift card $100 (2222)" in the cart
    [12] See the cart showing 4 item added
    [19] See the selected "SERVICE" tab on the Home page
    [22] See the current ticket in closed tickets
    [24] See the detail "CARD TYPE: Visa" on the CC slip
    [24] See the detail "CARD PRICE: $241.48" on the CC slip
    [24] See the detail "CASH PRICE: $237.36" on the CC slip
    [24] See the detail "SUBTOTAL: $240.52" on the CC slip
    [24] See the detail "TAX: $0.96" on the CC slip
    [24] See the detail "TIP: $__________" on the CC slip
    [24] See the detail "TOTAL: $__________" on the CC slip
    [25] See the selected "SERVICE" tab on the Home page

  @CLOSED-18 @todo
  Scenario: Work Slip after a tip adjustment and split
    Each technician's price and share of the tip are right on the slip

    Before:
    - Logged in to the salon; HOME page is available
    - Technician WorkSlipAdjustTip is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: WorkSlipAdjustTip>" by UI (wait until the page is loaded)
    3. Select the "WorkSlipAdjustTip" employee
    4. Add the "Manicure" service to the cart
    5. Select the "FULL SET & FILL IN" category
    6. Add the "Taxable 1" service to the cart
    7. Select the "GIFT CARD" category
    8. Add the "Shampoo" service to the cart
    9. Add the "Gift card $100" service to the cart
    10. Enter the amount "2222"
    11. Click on the "OK" button in the popup dialog
    12. Click on the "ADD ON" button in the popup dialog
    13. Select the service "Manicure" in the cart
    14. Change price amount "63.4"
    15. Select the service "Manicure" in the cart
    16. Select the "WorkSlipAdjustTip2" employee in the list item employee
    17. Click on the "Pay" button
    18. Select the "Credit" payment type
    19. Fill the last 4 digits of card number "1234"
    20. Select the "VISA" on the menu
    21. Select the payment history "VISA (1234)$234.27"
    22. Click on the action button "Adjust Tip" of the opening dialog
    23. Enter the amount "10"
    24. Click on the "Adjust" button
    25. Click on the "SPLIT TIP" button
    26. Click on the "Percent Split" button in the split tip screen
    27. Click on the "OK" button (wait until the page is loaded)
    28. Select the "CLOSED TICKET" tab
    29. Click on refresh (wait until the page is loaded)
    30. Search for the current ticket id (wait until the page is loaded)
    31. Select the current ticket in closed tickets
    32. Click on item button "Work Slip"
    33. Click on the "SERVICE" tab
    34. Clock out the timesheet with PIN "<PIN: WorkSlipAdjustTip>"

    Data:
    Technician: WorkSlipAdjustTip, WorkSlipAdjustTip2
    Service / product: Manicure, Taxable 1, Shampoo, Gift card $100
    Price: 63.4
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Amount entered: 2222, 10

    Expected, with the number of the step:
    [2] See the employee "WorkSlipAdjustTip" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [6] See the tax amount non-zero
    [9] See a popup dialog with title "Activate Gift Card $100.00"
    [11] See the number card "2222" visible
    [12] See the service "Gift card $100 (2222)" in the cart
    [12] See the cart showing 4 item added
    [21] See a popup dialog with title "CONFIRM ADJUST TIP "
    [24] See the payment history "VISA (1234)$234.27 + $10.00" visible
    [25] See the employee "WorkSlipAdjustTip2" visible in the split tip screen
    [25] See the employee "WorkSlipAdjustTip" visible in the split tip screen
    [25] See the total tip "10" visible in the split tip screen
    [26] See all split tips non-zero
    [27] See the selected "SERVICE" tab on the Home page
    [30] See the current ticket in closed tickets
    [32] See the Employee, Price, Tip as "WorkSlipAdjustTip $166.00 $6.47" on the work slip
    [32] See the Employee, Price, Tip as "WorkSlipAdjustTip2 $63.40 $3.53" on the work slip
    [32] See the "Sub Total: $229.40" on the work slip
    [32] See the "Tax: $0.96" on the work slip
    [32] See the "Ticket Tip: $10.00" on the work slip
    [32] See the "TOTAL: $240.36" on the work slip
    [32] See the "Visa #1234 $240.36" on the work slip
    [33] See the selected "SERVICE" tab on the Home page
