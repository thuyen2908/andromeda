Feature: Close out, not automated yet

  @CLOSEOUT-1 @todo
  Scenario: Close Out

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Charlene is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Charlene>" by UI (wait until the page is loaded)
    3. Click on the functions
    4. Select the "Close Out" on the Daily Task (wait until the loading spinner disappears)
    5. Search for "Charlene" and select the result
    6. Click on the action "Clock Out" button for item "Charlene"
    7. Go back to the HOME page
    8. Click on the header menu
    9. Select the "Manager" label in the menu list
    10. Select the "Timesheet" label in the expanded list (wait until the loading spinner disappears)
    11. Search for "Charlene"
    12. Select the employee "Charlene"
    13. Go back to the HOME page

    Data:
    Technician: Charlene
    Search value: Charlene

    Expected, with the number of the step:
    [2] See the employee "Charlene" in the employee list
    [4] The CLOSE_OUT page opens
    [4] See the "Close Out" screen
    [4] See the data row first visible in the page
    [5] See "Charlene" as the first row in the search result
    [6] See the action "Clock Back In" button for item "Charlene"
    [6] See the clock out time for "Charlene" displayed in the timesheet grid
    [10] The MANAGER_TIMESHEET page opens
    [10] See the "Timesheet" screen
    [10] See the data row first visible in the page
    [12] See the clock out time for "Charlene" matches the Close Out record
    [13] Do NOT see the employee "Charlene" in the employee list

  @CLOSEOUT-2 @todo
  Scenario: Close Out: Technician Report of one technician
    Item sales, tip, commission and cash owed are right for a ticket with service, product and gift card
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Elena is clocked in
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Elena>" by UI (wait until the page is loaded)
    3. Select the "Elena" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "71.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button (wait until the page is loaded)
    21. Click on the Function button then click on the "Close Out" item in the Daily Task (wait until the loading spinner disappears)
    22. Search for "Elena" and select the result
    23. Go back to the HOME page
    24. Select the "CLOSED TICKET" tab
    25. Search for the current ticket id
    26. Reopen to void the current ticket
    27. Clock out the timesheet with PIN "<PIN: Elena>"

    Data:
    Technician: Elena
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 71.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Elena
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Elena" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [21] See the "Close Out" screen
    [21] See the data row first visible in the page
    [22] See the header "Technician Report" in the bill render
    [22] See the detail "Technician Name: Elena" in the bill render
    [22] See the title "Item Sales Details"
    [22] See the "Item Name" with value "Manicure Shampoo Gift card $100" in the sale row detail
    [22] See the "QTY" with value "3" in the sale row detail
    [22] See the "Tip" with value "$10.00" in the sale row detail
    [22] See the "Amount" with value "$221.70" in the sale row detail
    [22] See the title "Summary"
    [22] See the summary detail "Gift Card Sale $100.00" in the bill render
    [22] See the summary detail "Service/Product Sale $121.70" in the bill render
    [22] See the summary detail "Net Total Sale $118.70" in the bill render
    [22] See the summary detail "Commission $46.22" in the bill render
    [22] See the summary detail "Non-Cash Tip $10.00" in the bill render
    [22] See the summary detail "CASH RECEIVED $50.00" in the bill render
    [22] See the summary detail "CASH IN/OUT $0.00" in the bill render
    [22] See the summary detail "I OWE SALON $50.00" in the bill render
    [25] See the current ticket in closed tickets
    [26] See the selected "SERVICE" tab on the Home page

  @CLOSEOUT-3 @todo
  Scenario: Close Out: Technician Report Summary
    Deductions, tip and amount of the technician are right in the summary
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Gemma is clocked in
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Gemma>" by UI (wait until the page is loaded)
    3. Select the "Gemma" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "72.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button (wait until the page is loaded)
    21. Click on the Function button then click on the "Close Out" item in the Daily Task (wait until the loading spinner disappears)
    22. Search for "Gemma" and select the result
    23. Click on the "Technician Report" button
    24. Go back to the HOME page
    25. Select the "CLOSED TICKET" tab
    26. Search for the current ticket id
    27. Reopen to void the current ticket
    28. Clock out the timesheet with PIN "<PIN: Gemma>"

    Data:
    Technician: Gemma
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 72.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Gemma
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Gemma" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [21] See the "Close Out" screen
    [21] See the data row first visible in the page
    [23] See the header "Technician Report Summary" in the bill render
    [23] See the title "Sale By Technicians"
    [23] See the Tech, Deductions, Tip, Amount as "Gemma ($3.00) $10.00 $219.70" in the bill render
    [26] See the current ticket in closed tickets
    [27] See the selected "SERVICE" tab on the Home page
