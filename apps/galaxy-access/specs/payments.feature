Feature: Payments

  @PAY-1 @todo
  Scenario: Ticket Payments: Services/Products tab amounts
    Net price, commission and discounts are right for a discounted service

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Valerie is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Valerie>" by UI
    3. Select the "Valerie" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "69.7"
    7. Add tip amount "10"
      Note: Add discount item
    8. Select the service "Manicure" in the cart
    9. Select the "DISCOUNT ITEM" on the menu
    10. Select the discount "Open Discount"
    11. Enter the amount "3"
    12. Click on the "OK" button
      Note: Add discount ticket
    13. Click on the adding "Discount" button
    14. Select the discount absorb type "Discounted Price (Technician)"
    15. Select the discount "Open Discount"
    16. Select the "Percent" discount type
    17. Enter the amount "10"
    18. Click on the "OK" button
    19. Click on the "Pay" button
    20. Select the "Credit" payment type
    21. Fill the last 4 digits of card number "1234"
    22. Select the "VISA" on the menu
    23. Click on the "Close Ticket" button
    24. Click on the functions
    25. Select the "Ticket Payments" on the Daily Task (wait until the loading spinner disappears)
    26. Click on the "SERVICES/PRODUCTS" tab
    27. Search for "Valerie"
    28. Click on the first row for technician "Valerie" to expand details
    29. Go back to the HOME page
    30. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    31. Search for the current ticket id
    32. Reopen to void the current ticket
    33. Clock out the timesheet with PIN "<PIN: Valerie>"

    Data:
    Technician: Valerie
    Service / product: Manicure
    Price: 69.7
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Discount: Open Discount
    Search value: Valerie
    Amount entered: 3, 10

    Expected, with the number of the step:
    [2] See the employee "Valerie" in the employee list
    [3] See the "Ticket View" screen
    [4] See the cart showing 1 item added
    [9] See the "Original Price (Owner)" option is active
    [10] See the "Amount" discount type is active
    [12] See the "Open Discount (Original Price)" discount in the cart
    [12] See discount "($3.00)" in the cart
    [13] See the "Original Price (Owner)" option is active
    [14] See the "Discounted Price (Technician)" option is active
    [16] See the "Percent" discount type is active
    [18] See the discount ticket detail "Open Discount 10% (Discounted Price)($6.67)" in the cart
    [18] See "Discount ($6.67)" in the cart
    [23] See the selected "SERVICE" tab on the Home page
    [25] See the "Ticket Payments" screen
    [27] See the "Total Net Price" has value "$60.03" in the ticket payment
    [27] See the "Total Commission" has value "$36.02" in the ticket payment
    [28] See the "Type" has value "Service" in the ticket payment
    [28] See the "Item Name" has value "Manicure" in the ticket payment
    [28] See the "Item Price" has value "$69.70" in the ticket payment
    [28] See the "Net Price" has value "$60.03" in the ticket payment
    [28] See the "Commission" has value "$36.02" in the ticket payment
    [28] See the "Non-Cash Tip" has value "$10.00" in the ticket payment
    [28] See the "Credit Card Fee" has value "($0.50)" in the ticket payment
    [28] See the "Total Ticket Discount" has value "($9.67)" in the ticket payment
    [28] See the "Discounts (Employee Absorbs)" has value "($6.67)" in the ticket payment
    [28] See the "Loyalty (Employee Absorbs)" has value "$0.00" in the ticket payment
    [28] See the "Loyalty Comm Type" has value "OriginalPrice" in the ticket payment
    [28] See the "Item Supply Fee" has value "($2.00)" in the ticket payment
    [28] See the "Ticket Supply Fee" has value "($1.00)" in the ticket payment
    [28] See the "Item Disc $" has value "$0.00" in the ticket payment
    [28] See the "Item Disc %" has value "$0.00" in the ticket payment
    [28] See the "Ticket Disc $" has value "($6.67)" in the ticket payment
    [28] See the "Ticket Disc %" has value "$0.00" in the ticket payment
    [31] See the current ticket in closed tickets
    [32] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - PAY-2: Ticket Payments: Tickets tab amounts
  # - PAY-3: Ticket Payments: title, tabs and tables
  @PAY-2 @todo
  Scenario: One paid ticket in Ticket Payments

    Part PAY-2: Ticket Payments: Tickets tab amounts
    Total sale, payment, card fee, tip and tax are right for a ticket paid by cash and card

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Hilary is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Hilary" employee
    3. Add the "Manicure" service to the cart
    4. Select the "GIFT CARD" category
    5. Add the "Shampoo" service to the cart
    6. Add the "Gift card $100" service to the cart
    7. Enter the amount "2222"
    8. Click on the "OK" button in the popup dialog
    9. Click on the "ADD ON" button in the popup dialog
    10. Select the service "Manicure" in the cart
    11. Change price amount "68.7"
    12. Add tip amount "10"
    13. Click on the "Pay" button
    14. Enter the amount "50"
    15. Select the "Cash" payment type
    16. Select the "Credit" payment type
    17. Fill the last 4 digits of card number "1234"
    18. Select the "VISA" on the menu
    19. Click on the "Close Ticket" button
    20. Open the TICKET_PAYMENTS page (wait until the page is loaded)
    21. Search for "Hilary" (wait until the page is loaded)
    22. Go back to the HOME page
    23. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    24. Search for the current ticket id
    25. Reopen to void the current ticket
    26. Clock out the timesheet with PIN "<PIN: Hilary>"

    Data:
    Technician: Hilary
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 68.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Hilary
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [1] See the employee "Hilary" in the employee list
    [2] See the "Ticket View" screen
    [2] See the "Manicure" service
    [6] See a popup dialog with title "Activate Gift Card $100.00"
    [8] See the number card "2222" visible
    [9] See the service "Gift card $100 (2222)" in the cart
    [9] See the cart showing 3 item added
    [18] See the payment history "VISA (1234)$172.26 + $10.00" visible
    [19] See the selected "SERVICE" tab on the Home page
    [20] See the "Ticket Payments" screen
    [21] See the "Total Sale" has value "$218.70" in the ticket payment
    [21] See the "Payment" has value "$232.26" in the ticket payment
    [21] See the "Surcharge" has value "$0.00" in the ticket payment
    [21] See the "Card Fee" has value "$3.56" in the ticket payment
    [21] See the "Tip" has value "$10.00" in the ticket payment
    [21] See the "Tax" has value "$0.00" in the ticket payment
    [24] See the current ticket in closed tickets
    [25] See the selected "SERVICE" tab on the Home page

    Part PAY-3: Ticket Payments: title, tabs and tables
    Every tab opens with its table and the date defaults to today
    Note: Not clear in the old text. It expects no results for an invalid search, but no step searches. Add the search.

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the functions
    3. Select the "Ticket Payments" on the Daily Task (wait until the page is loaded)
    4. Select the "SERVICES/PRODUCTS" tab
    5. Select the "PAYMENTS" tab
    6. Select the "TRANSACTIONS" tab
    7. Select the "BATCH HISTORY" tab

    Expected, with the number of the step:
    [3] The TICKET_PAYMENTS page opens
    [3] See the "Ticket Payments" screen
    [3] See the Ticket table displayed correctly
    [3] See both date pickers default to today
    [3] See no results for invalid search
    [4] See the first Services-Products table displayed correctly
    [5] See the fist Payments table displayed correctly
    [6] See the "Batch Out" button visible in the payroll
    [6] See the Transaction table displayed correctly
    [7] See the Batch history table displayed correctly
