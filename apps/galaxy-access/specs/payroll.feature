Feature: Payroll

  # Merged from:
  # - PAYROLL-1: Open Single Payroll of an employee
  # - PAYROLL-2: Open Summary Payroll
  # - PAYROLL-3: Open Payroll Details of an employee
  # - PAYROLL-4: Open the Timesheet tab of an employee
  # - PAYROLL-9: Payroll formulas are displayed
  # - PAYROLL-13: Quick Payroll: preview the summary and open Send Email
  @PAYROLL-1 @todo
  Scenario: Payroll pages

    Part PAYROLL-1: Open Single Payroll of an employee
    The date, buttons, payroll type and Employee View sections are displayed
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip
    - Notes from the old test: Payroll converted from data to image, so we cannot verify the content of the payroll

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Payroll" label in the expanded list (wait until the page is loaded)
    5. Search for "Anna"
    6. Select the employee "Anna"
    7. Select the type "Employee View"

    Data:
    Technician: Anna
    Search value: Anna

    Expected, with the number of the step:
    [4] The PAYROLL page opens
    [4] See the "Payroll" screen
    [4] See both date pickers default to today
    [4] See the "Recalculation" button disable
    [4] See the "Save" button disable
    [4] See the print button "Print" visible
    [6] See the technician name "Anna"
    [6] See the payroll type "Commission"
    [7] See the text "Technician Pay" visible
    [7] See the text "Daily Details" visible

    Part PAYROLL-2: Open Summary Payroll
    The summary table and Print are displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Payroll" label in the expanded list
    5. Click on the "SUMMARY PAYROLL" tab

    Expected, with the number of the step:
    [4] The PAYROLL page opens
    [4] See the "Payroll" screen
    [5] See the "Print" button visible in the payroll
    [5] See the text "Technician Name" visible
    [5] See the text "Payroll Type" visible
    [5] See the text "Total Sales" visible

    Part PAYROLL-3: Open Payroll Details of an employee
    The details table is displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Payroll" label in the expanded list (wait until the page is loaded)
    5. Search for "Anna"
    6. Select the employee "Anna"
    7. Click on the element with id "simple-tab-2"

    Data:
    Technician: Anna
    Search value: Anna

    Expected, with the number of the step:
    [4] The PAYROLL page opens
    [4] See the "Payroll" screen
    [7] See the text "Date" visible
    [7] See the text "Ticket#" visible
    [7] See the text "Item Name" visible

    Part PAYROLL-4: Open the Timesheet tab of an employee
    The timesheet table is displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Payroll" label in the expanded list (wait until the page is loaded)
    5. Search for "Anna"
    6. Select the employee "Anna"
    7. Click on the element with id "simple-tab-3"

    Data:
    Technician: Anna
    Search value: Anna

    Expected, with the number of the step:
    [4] The PAYROLL page opens
    [4] See the "Payroll" screen
    [7] See the text "Date" visible
    [7] See the text "Hours" visible
    [7] See the text "Maintenance Fee" visible

    Part PAYROLL-9: Payroll formulas are displayed
    Each amount of the Owner View shows the right formula

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Owner is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Owner>" by UI
    3. Click on the header menu
    4. Select the "Manager" label in the menu list
    5. Select the "Payroll" label in the expanded list (wait until the page is loaded)
    6. Search for "Addison"
    7. Select the employee "Addison"

    Data:
    Technician: Owner, Addison
    Search value: Addison

    Expected, with the number of the step:
    [2] See the employee "Owner" in the employee list
    [2] See the employee "Owner" in the employee list
    [5] The PAYROLL page opens
    [5] See the "Payroll" screen
    [7] See the Payroll Date default to today
    [7] See the technician name "Addison" in the employee view
    [7] See the payroll type "Commission" in the employee view
    [7] See the formula "Total: Product Sale + Service Sale" in the single payroll view
    [7] See the formula "Tax Withheld on Cash: Cash X Tax Withheld on Cash %" in the single payroll view
    [7] See the formula "Net Total Sale: Total Sales - Service Deductions" in the single payroll view
    [7] See the formula "Net Commission: (Product Commission + Service Commission) - Daily Maintenance Fee" in the single payroll view
    [7] See the formula "Pay 1: Net Non-Cash Tip + Check (50.00%)" in the single payroll view
    [7] See the formula "Pay 2: Cash (50.00%) - Tax Withheld on Cash" in the single payroll view
    [7] See the formula "Gross Profit: Total Sales W Tip - Total Discount - Total Payout" in the single payroll view

    Part PAYROLL-13: Quick Payroll: preview the summary and open Send Email
    The page, its buttons, the preview and the email dialog are displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Quick Payroll" label in the expanded list
    5. Click on the "Today" button (wait until the page is loaded)
    6. Click on the "PREVIEW SUMMARY" button
    7. Click on the "SEND EMAIL" button

    Expected, with the number of the step:
    [4] The QUICK_PAYROLL page opens
    [4] See the "Quick Payroll" screen
    [4] See the default filter set to Today
    [4] See the "SEND EMAIL" button visible on the header
    [4] See the "PREVIEW SUMMARY" button visible on the header
    [4] See the "PRINT SUMMARY" button visible on the header
    [4] See the "PRINT PAYROLL" button visible on the header
    [7] See a popup dialog with title "Send Email"
    [7] See a popup dialog with content "Exclude employees with total = $0.00"

  # Merged from:
  # - PAYROLL-5: Commission payroll: Employee View amounts
  # - PAYROLL-6: Commission payroll: Owner View amounts
  @PAYROLL-5 @todo
  Scenario: Commission payroll of one paid ticket

    Part PAYROLL-5: Commission payroll: Employee View amounts
    From the ticket to the last total: sale, commission, tip, tax, payout, Pay 1 and Pay 2
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Sydney is clocked in
    - Old test is currently marked @skip
    - Notes from the old test: Payroll converted from data to image, so we cannot verify the content of the payroll

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Sydney>" by UI
    3. Select the "Sydney" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "55.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button
    21. Open the PAYROLL page (wait until the page is loaded)
    22. Search for "Sydney"
    23. Select the employee "Sydney"
    24. Select the type "Employee View"
    25. Go back to the HOME page
    26. Select the "CLOSED TICKET" tab
    27. Search for the current ticket id
    28. Reopen to void the current ticket
    29. Clock out the timesheet with PIN "<PIN: Sydney>"

    Data:
    Technician: Sydney
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 55.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Sydney
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Sydney" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [21] See the "Payroll" screen
    [24] See the Payroll Date default to today
    [24] See the detail "Technician Sydney" in the employee view
    [24] See the detail "Payroll Type Commission" in the employee view
    [24] See the detail "# of Work Days 1" in the employee view
    [24] See the text "Technician Pay" in the employee view
    [24] See the detail "Total Sale $105.70" in the employee view
    [24] See the detail "Net Total Sale $102.70" in the employee view
    [24] See the detail "Service Commission $31.62" in the employee view
    [24] See the detail "Product Commission $5.00" in the employee view
    [24] See the detail "Net Non-Cash Tip $9.50" in the employee view
    [24] See the detail "Tax Withheld on Cash ($0.44)" in the employee view
    [24] See the detail "Total Payout $40.68" in the employee view
    [24] See the detail "Pay 1 $31.47" in the employee view
    [24] See the detail "Pay 2 $9.21" in the employee view
    [24] See the text "Daily Details" in the employee view
    [24] See the Total Sales, Net Comm, NC Tip, Total Payout as "$105.70 $36.62 $9.50 $41.12" in employee view
    [27] See the current ticket in closed tickets
    [28] See the selected "SERVICE" tab on the Home page

    Part PAYROLL-6: Commission payroll: Owner View amounts
    From the ticket to the last total: sales, deductions, fees, commission, check, cash, payout and gross profit

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Venus is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Venus>" by UI
    3. Select the "Venus" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "65.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button
    21. Open the PAYROLL page (wait until the page is loaded)
    22. Search for "Venus"
    23. Select the employee "Venus"
    24. Go back to the HOME page
    25. Select the "CLOSED TICKET" tab
    26. Search for the current ticket id
    27. Reopen to void the current ticket
    28. Clock out the timesheet with PIN "<PIN: Venus>"

    Data:
    Technician: Venus
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 65.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Venus
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Venus" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [21] See the "Payroll" screen
    [23] See the Payroll Date default to today
    [23] See the technician name "Venus" in the employee view
    [23] See the payroll type "Commission" in the employee view
    [23] See the # of Work Days "1" in the employee view
    [23] See the text "Sale Summary" in the single payroll view
    [23] See the first Total "$115.70" in the single payroll view
    [23] See the detail "Product: $50.00" in the single payroll view
    [23] See the detail "Service: $65.70" in the single payroll view
    [23] See the second Total "($3.00)" in the single payroll view
    [23] See the detail "Item Discount: $0.00" in the single payroll view
    [23] See the detail "Ticket Discount: $0.00" in the single payroll view
    [23] See the detail "Item Supply Fee: ($2.00)" in the single payroll view
    [23] See the detail "Ticket Supply Fee: ($1.00)	" in the single payroll view
    [23] See the detail "Loyalty Redemption: $0.00" in the single payroll view
    [23] See the detail "Daily Maintenance Fee: ($5.00)" in the single payroll view
    [23] See the detail "Credit Card Fee: ($0.50)" in the single payroll view
    [23] See the detail "Tax Withheld on Cash: ($0.51)" in the single payroll view
    [23] See the detail "Net Total Sale: $112.70" in the single payroll view
    [23] See the detail "Product Commission: $5.00" in the single payroll view
    [23] See the detail "Service Commission: $37.62" in the single payroll view
    [23] See the detail "Net Commission: $42.62" in the single payroll view
    [23] See the detail "Net Non-Cash Tip (100.00%): $9.50" in the single payroll view
    [23] See the detail "Check (60.00%):  $25.57" in the single payroll view
    [23] See the detail "Cash (40.00%):  $17.05" in the single payroll view
    [23] See the detail "Pay 1: $35.07" in the single payroll view
    [23] See the detail "Pay 2: $11.54" in the single payroll view
    [23] See the detail "Total Payout: $46.61" in the single payroll view
    [23] See the detail "Gross Profit: $79.09" in the single payroll view
    [26] See the current ticket in closed tickets
    [27] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - PAYROLL-7: Hourly payroll: Employee View amounts
  # - PAYROLL-8: Hourly payroll: Owner View amounts
  @PAYROLL-7 @todo
  Scenario: Hourly payroll of one paid ticket

    Part PAYROLL-7: Hourly payroll: Employee View amounts
    From the ticket and clock-out to the last total: commission, tip, total pay, Pay 1 and Pay 2
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jazzie is clocked in
    - Old test is currently marked @skip
    - Notes from the old test: Payroll converted from data to image, so we cannot verify the content of the payroll

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jazzie>" by UI
    3. Select the "Jazzie" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "55.8"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button
    21. Clock out the timesheet with PIN "<PIN: Jazzie>"
    22. Click on the header menu
    23. Select the "Manager" label in the menu list
    24. Select the "Payroll" label in the expanded list (wait until the page is loaded)
    25. Search for "Jazzie"
    26. Select the employee "Jazzie"
    27. Select the type "Employee View"
    28. Go back to the HOME page
    29. Select the "CLOSED TICKET" tab
    30. Search for the current ticket id
    31. Reopen to void the current ticket

    Data:
    Technician: Jazzie
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 55.8
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Jazzie
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Jazzie" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [24] See the "Payroll" screen
    [27] See the Payroll Date default to today
    [27] See the detail "Technician Jazzie" in the employee view
    [27] See the detail "Payroll Type Hourly" in the employee view
    [27] See the detail "# of Work Days 1" in the employee view
    [27] See the detail "Product Commission $5.00" in the employee view
    [27] See the detail "Non-Cash Tips $9.50" in the employee view
    [27] See the detail "Total Pay $14.50" in the employee view
    [27] See the detail "Pay 1 $12.50" in the employee view
    [27] See the detail "Pay 2 $2.00" in the employee view
    [27] See the text "Daily Details" in the employee view
    [27] See the Reg Pay, NC Tip, Commission as "$0.00 $9.50 $5.00" in employee view
    [30] See the current ticket in closed tickets
    [31] See the selected "SERVICE" tab on the Home page

    Part PAYROLL-8: Hourly payroll: Owner View amounts
    From the ticket and clock-out to the hourly line: commission, tip and rate

    Before:
    - Logged in to the salon; HOME page is available
    - Technician June is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: June>" by UI
    3. Select the "June" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "66.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button
    21. Clock out the timesheet with PIN "<PIN: June>"
    22. Open the PAYROLL page (wait until the page is loaded)
    23. Search for "June"
    24. Select the employee "June"
      Note: NC tip incorrect, expected $9.75
    25. Go back to the HOME page
    26. Select the "CLOSED TICKET" tab
    27. Search for the current ticket id
    28. Reopen to void the current ticket

    Data:
    Technician: June
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 66.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: June
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "June" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [22] See the "Payroll" screen
    [24] See the Payroll Date default to today
    [24] See the technician name "June" in the employee view
    [24] See the payroll type "Hourly" in the employee view
    [24] See the # of Work Days "1" in the employee view
    [24] See the text "Pay Calculations" in the single payroll view
    [24] See the detail "Product Commission: $5.00" in the single payroll view
    [24] See the detail "Net Non-Cash Tip: $9.50" in the single payroll view
    [24] See the hourly payroll at "$20.00" per hour with Total Sales W Tip less discount "$126.70" in the single payroll view
    [27] See the current ticket in closed tickets
    [28] See the selected "SERVICE" tab on the Home page

  # Not now: the old test was switched off because of a bug, and nobody has checked since (2027-01-02). See AND-90.
  @PAYROLL-10 @blocked
  Scenario: Recalculate payroll after a commission change (new employee)
    New employee, ticket, payroll, commission change, recalculation, checks, then full cleanup
    Note: It was switched off in the old web tests, because of a bug.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip @bug

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Employees" label in the expanded list
    5. Click on the "Add New" button
    6. Fill a unique employee first name with prefix "AutoEmployee"
    7. Fill the current employee nick name
    8. Select the "Job Title" with value "Nail Tech"
    9. Select the "Role Tech" with value "Employee"
    10. Click on the "Get New Password" button and save generated employee password
    11. Click on the "Same as Business Hours" button
    12. Select the "Compensation Info" tab
    13. Select the "Payroll Type" with value "Commission"
    14. Fill the "Check" field with value "50"
    15. Fill the "Credit card fee" field with value "5"
    16. Fill the "Non-cash tip" field with value "100"
    17. Select the "Non-cash Tip Option" with value "None"
    18. Fill the Commission Services "Massage" with value "60" for the new employee
    19. Fill the Commission Services "Facia" with value "60" for the new employee
    20. Fill the Commission Services "Hair" with value "60" for the new employee
    21. Fill the Commission Services "Nail" with value "60" for the new employee
    22. Fill the Commission Services "Waxing" with value "60" for the new employee
    23. Fill the Commission Services "Eyelash" with value "60" for the new employee
    24. Select the "Service/Product" tab
    25. Switch ON Service,Product select all
    26. Select the "Advanced" tab
    27. Switch OFF "Appointment Book" in the selected tab
    28. Select the "Queue Group" tab
    29. Switch ON Queue group select all
    30. Select the "Default Queue Group For Appt" with value "Nails"
    31. Click on the "Save" button
    32. Go back to the HOME page
    33. Clock in the current employee by UI
    34. Select the "current employee" employee
    35. Add the "Manicure" service to the cart
    36. Add the "Pedicure" service to the cart
    37. Select the "FULL SET & FULL IN" category
    38. Add the "Taxable" service to the cart
    39. Add tip amount "10"
    40. Click on the "Pay" button
    41. Select the "Credit" payment type
    42. Fill the last 4 digits of card number "1234"
    43. Select the "VISA" on the menu
    44. Click on the "Close Ticket" button
    45. Click on the header menu
    46. Select the "Manager" label in the menu list
    47. Select the "Payroll" label in the expanded list
    48. Search for "current employee"
    49. Select the employee "current employee"
    50. Select the type "Employee View"
      Note: Verify net total sale, having an excess of 0.02
    51. Go back to the HOME page
    52. Click on the header menu
    53. Select the "Back Office" label in the menu list
    54. Select the "Employees" label in the expanded list
    55. Search for "current employee"
    56. Open the employee "current employee" edit page (wait until the loading spinner disappears)
    57. Select the "Compensation Info" tab
    58. Change Commission Services "Nails" to 50
    59. Save employee changes
    60. Click on the header menu
    61. Select the "Manager" label in the menu list
    62. Select the "Payroll" label in the expanded list
    63. Search for "current employee"
    64. Select the employee "current employee"
    65. Select the type "Employee View"
    66. Click on the "Recalculation" button
    67. Click on the "OK" button in the popup dialog
    68. Click on the "confirm" button in the popup dialog
    69. Go back to the HOME page
    70. Select the "CLOSED TICKET" tab
    71. Search for the current ticket id
    72. Reopen to void the current ticket
    73. Select the "CLOSED TICKET" tab
    74. Search for the current ticket id
    75. Delete the current ticket in closed tickets
    76. Go back to the HOME page
    77. Clock out the current employee
    78. Click on the header menu
    79. Select the "Manager" label in the menu list
    80. Select the "Timesheet" label in the expanded list
    81. Search for "current employee"
    82. Select the employee "current employee"
    83. Click on the action "Delete" button for item "current employee"
    84. Click on the "Delete" button in the popup dialog
    85. Click on the header menu
    86. Select the "Back Office" label in the menu list
    87. Select the "Employees" label in the expanded list
    88. Search for "current employee"
    89. Click on the action "Delete" button for item "current employee"
    90. Click on the "Delete" button in the popup dialog

    Data:
    Service / product: Manicure, Pedicure, Taxable
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [4] The EMPLOYEES page opens
    [5] The EMPLOYEES_CREATE page opens
    [5] See the "Create Employee" screen
    [31] Toast message "The technician has been saved successfully" is shown, then disappears
    [31] See the "Employees" screen
    [33] See the employee "current employee" in the employee list
    [34] See the "Ticket View" screen
    [34] See the "Manicure" service
    [38] See the service "Manicure" in the cart
    [38] See the service "Pedicure" in the cart
    [38] See the service "Taxable" in the cart
    [43] See the payment history "VISA (1234)$31.89 + $10.00" visible
    [44] See the selected "SERVICE" tab on the Home page
    [47] The PAYROLL page opens
    [47] See the "Payroll" screen
    [50] See the technician name "current employee" in the employee view
    [50] See the payroll type "Commission" in the employee view
    [50] See the detail "# of Work Days 1" in the employee view
    [50] See the text "Technician Pay" in the employee view
    [50] See the detail "Total Sale $30.00" in the employee view
    [50] See the detail "Product Total Sale	$0.00" in the employee view
    [50] See the detail "Service Total Sale	30.00" in the employee view
    [50] See the detail "Net Total Sale $24.02" in the employee view
    [50] See the detail "Service Commission $14.40" in the employee view
    [50] See the detail "Product Commission $0.00" in the employee view
    [50] See the detail "Daily Maintenance Fee $0.00" in the employee view
    [50] See the detail "Net Non-Cash Tip $9.50" in the employee view
    [50] See the detail "Tax Withheld on Cash $0.00" in the employee view
    [50] See the detail "Total Payout $14.40" in the employee view
    [50] See the detail "Pay 1 $7.20" in the employee view
    [50] See the detail "Pay 2 $7.20" in the employee view
    [50] See the text "Daily Details" in the employee view
    [50] See the Total Sales, Net Comm, NC Tip, Total Payout as "$30.00 $14.40 $9.5 $23.90" in employee view
    [54] The EMPLOYEES page opens
    [56] See the "Edit Employee: current employee" screen
    [59] See the toast message "The technician has been saved successfully" visible
    [59] Toast message "The technician has been saved successfully" is shown, then disappears
    [62] The PAYROLL page opens
    [62] See the "Payroll" screen
    [65] See the Payroll Date default to today
    [65] See the technician name "current employee" in the employee view
    [65] See the payroll type "Commission" in the employee view
    [66] See a popup dialog with title "PAYROLL RECALCULATION"
    [67] See a popup dialog with title "Confirmation"
    [67] See a popup dialog with content "Are you sure you want to recalculate the payroll for this employee?"
    [68] See the toast message "Recalculation completed successfully." visible
    [68] See the technician name "current employee" in the employee view
    [68] See the payroll type "Commission" in the employee view
    [68] See the detail "# of Work Days 1" in the employee view
    [68] See the text "Technician Pay" in the employee view
    [68] See the detail "Total Sale $30.00" in the employee view
    [68] See the detail "Product Total Sale	$0.00" in the employee view
    [68] See the detail "Service Total Sale	30.00" in the employee view
    [68] See the detail "Net Total Sale $24.00" in the employee view
    [68] See the detail "Service Commission $14.40" in the employee view
    [68] See the detail "Product Commission $0.00" in the employee view
    [68] See the detail "Daily Maintenance Fee $0.00" in the employee view
    [68] See the detail "Net Non-Cash Tip $9.50" in the employee view
    [68] See the detail "Tax Withheld on Cash $0.00" in the employee view
    [68] See the detail "Total Payout $14.40" in the employee view
    [68] See the detail "Pay 1 $7.20" in the employee view
    [68] See the detail "Pay 2 $7.20" in the employee view
    [68] See the text "Daily Details" in the employee view
    [68] See the Total Sales, Net Comm, NC Tip, Total Payout as "$30.00 $14.40 $9.5 $23.90" in employee view
    [71] See the current ticket in closed tickets
    [72] See the selected "SERVICE" tab on the Home page
    [74] See the current ticket in closed tickets
    [80] The MANAGER_TIMESHEET page opens
    [80] See the "Timesheet" screen
    [83] See a popup dialog with title "Delete Confirmation"
    [84] See the toast message "Item successfully deleted" visible
    [84] Toast message "Item successfully deleted" is shown, then disappears
    [87] The EMPLOYEES page opens
    [89] See a popup dialog with title "Delete Confirmation"
    [90] Do NOT see the Employee "current employee" in the Employees list

  # Not now: the old test was switched off because of a bug, and nobody has checked since (2027-01-02). See AND-90.
  @PAYROLL-11 @blocked
  Scenario: Recalculate payroll after a check percent change (new employee)
    New employee, ticket, payroll, Check change, recalculation, checks, then full cleanup
    Note: It was switched off in the old web tests, because of a bug.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip @bug

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Employees" label in the expanded list
    5. Click on the "Add New" button
    6. Fill a unique employee first name with prefix "AutoEmployee"
    7. Fill the current employee nick name
    8. Select the "Job Title" with value "Nail Tech"
    9. Select the "Role Tech" with value "Employee"
    10. Click on the "Get New Password" button and save generated employee password
    11. Click on the "Same as Business Hours" button
    12. Select the "Compensation Info" tab
    13. Select the "Payroll Type" with value "Commission"
    14. Fill the "Check" field with value "50"
    15. Fill the "Credit card fee" field with value "5"
    16. Fill the "Non-cash tip" field with value "100"
    17. Select the "Non-cash Tip Option" with value "None"
    18. Fill the Commission Services "Massage" with value "60" for the new employee
    19. Fill the Commission Services "Facia" with value "60" for the new employee
    20. Fill the Commission Services "Hair" with value "60" for the new employee
    21. Fill the Commission Services "Nail" with value "60" for the new employee
    22. Fill the Commission Services "Waxing" with value "60" for the new employee
    23. Fill the Commission Services "Eyelash" with value "60" for the new employee
    24. Select the "Service/Product" tab
    25. Switch ON Service,Product select all
    26. Select the "Advanced" tab
    27. Switch OFF "Appointment Book" in the selected tab
    28. Select the "Queue Group" tab
    29. Switch ON Queue group select all
    30. Select the "Default Queue Group For Appt" with value "Nails"
    31. Click on the "Save" button
    32. Go back to the HOME page
    33. Clock in the current employee by UI
    34. Select the "current employee" employee
    35. Add the "Manicure" service to the cart
    36. Add the "Pedicure" service to the cart
    37. Select the "FULL SET & FULL IN" category
    38. Add the "Taxable" service to the cart
    39. Add tip amount "10"
    40. Click on the "Pay" button
    41. Select the "Credit" payment type
    42. Fill the last 4 digits of card number "1234"
    43. Select the "VISA" on the menu
    44. Click on the "Close Ticket" button
    45. Click on the header menu
    46. Select the "Manager" label in the menu list
    47. Select the "Payroll" label in the expanded list
    48. Search for "current employee"
    49. Select the employee "current employee"
    50. Select the type "Employee View"
      Note: Verify net total sale, having an excess of 0.02
    51. Go back to the HOME page
    52. Click on the header menu
    53. Select the "Back Office" label in the menu list
    54. Select the "Employees" label in the expanded list
    55. Search for "current employee"
    56. Open the employee "current employee" edit page (wait until the loading spinner disappears)
    57. Select the "Compensation Info" tab
    58. Fill the "Check" field with value "60"
    59. Save employee changes
    60. Click on the header menu
    61. Select the "Manager" label in the menu list
    62. Select the "Payroll" label in the expanded list
    63. Search for "current employee"
    64. Select the employee "current employee"
    65. Select the type "Employee View"
    66. Click on the "Recalculation" button
    67. Click on the "OK" button in the popup dialog
    68. Click on the "confirm" button in the popup dialog
    69. Go back to the HOME page
    70. Select the "CLOSED TICKET" tab
    71. Search for the current ticket id
    72. Reopen to void the current ticket
    73. Select the "CLOSED TICKET" tab
    74. Search for the current ticket id
    75. Delete the current ticket in closed tickets
    76. Go back to the HOME page
    77. Clock out the current employee
    78. Click on the header menu
    79. Select the "Manager" label in the menu list
    80. Select the "Timesheet" label in the expanded list
    81. Search for "current employee"
    82. Select the employee "current employee"
    83. Click on the action "Delete" button for item "current employee"
    84. Click on the "Delete" button in the popup dialog
    85. Click on the header menu
    86. Select the "Back Office" label in the menu list
    87. Select the "Employees" label in the expanded list
    88. Search for "current employee"
    89. Click on the action "Delete" button for item "current employee"
    90. Click on the "Delete" button in the popup dialog

    Data:
    Service / product: Manicure, Pedicure, Taxable
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [4] The EMPLOYEES page opens
    [5] The EMPLOYEES_CREATE page opens
    [5] See the "Create Employee" screen
    [31] Toast message "The technician has been saved successfully" is shown, then disappears
    [31] See the "Employees" screen
    [33] See the employee "current employee" in the employee list
    [34] See the "Ticket View" screen
    [34] See the "Manicure" service
    [38] See the service "Manicure" in the cart
    [38] See the service "Pedicure" in the cart
    [38] See the service "Taxable" in the cart
    [43] See the payment history "VISA (1234)$31.89 + $10.00" visible
    [44] See the selected "SERVICE" tab on the Home page
    [47] The PAYROLL page opens
    [47] See the "Payroll" screen
    [50] See the technician name "current employee" in the employee view
    [50] See the payroll type "Commission" in the employee view
    [50] See the detail "# of Work Days 1" in the employee view
    [50] See the text "Technician Pay" in the employee view
    [50] See the detail "Total Sale $30.00" in the employee view
    [50] See the detail "Product Total Sale	$0.00" in the employee view
    [50] See the detail "Service Total Sale	30.00" in the employee view
    [50] See the detail "Net Total Sale $24.02" in the employee view
    [50] See the detail "Service Commission $14.40" in the employee view
    [50] See the detail "Product Commission $0.00" in the employee view
    [50] See the detail "Daily Maintenance Fee $0.00" in the employee view
    [50] See the detail "Net Non-Cash Tip $9.50" in the employee view
    [50] See the detail "Tax Withheld on Cash $0.00" in the employee view
    [50] See the detail "Total Payout $14.40" in the employee view
    [50] See the detail "Pay 1 $7.20" in the employee view
    [50] See the detail "Pay 2 $7.20" in the employee view
    [50] See the text "Daily Details" in the employee view
    [50] See the Total Sales, Net Comm, NC Tip, Total Payout as "$30.00 $14.40 $9.5 $23.90" in employee view
    [54] The EMPLOYEES page opens
    [56] See the "Edit Employee: current employee" screen
    [59] See the toast message "The technician has been saved successfully" visible
    [59] Toast message "The technician has been saved successfully" is shown, then disappears
    [62] The PAYROLL page opens
    [62] See the "Payroll" screen
    [65] See the Payroll Date default to today
    [65] See the technician name "current employee" in the employee view
    [65] See the payroll type "Commission" in the employee view
    [66] See a popup dialog with title "PAYROLL RECALCULATION"
    [67] See a popup dialog with title "Confirmation"
    [67] See a popup dialog with content "Are you sure you want to recalculate the payroll for this employee?"
    [68] See the toast message "Recalculation completed successfully." visible
    [68] See the technician name "current employee" in the employee view
    [68] See the payroll type "Commission" in the employee view
    [68] See the detail "# of Work Days 1" in the employee view
    [68] See the text "Technician Pay" in the employee view
    [68] See the detail "Total Sale $30.00" in the employee view
    [68] See the detail "Product Total Sale	$0.00" in the employee view
    [68] See the detail "Service Total Sale	30.00" in the employee view
    [68] See the detail "Net Total Sale $24.00" in the employee view
    [68] See the detail "Service Commission $14.40" in the employee view
    [68] See the detail "Product Commission $0.00" in the employee view
    [68] See the detail "Daily Maintenance Fee $0.00" in the employee view
    [68] See the detail "Net Non-Cash Tip $9.50" in the employee view
    [68] See the detail "Tax Withheld on Cash $0.00" in the employee view
    [68] See the detail "Total Payout $14.40" in the employee view
    [68] See the detail "Pay 1 $7.20" in the employee view
    [68] See the detail "Pay 2 $7.20" in the employee view
    [68] See the text "Daily Details" in the employee view
    [68] See the Total Sales, Net Comm, NC Tip, Total Payout as "$30.00 $14.40 $9.5 $23.90" in employee view
    [71] See the current ticket in closed tickets
    [72] See the selected "SERVICE" tab on the Home page
    [74] See the current ticket in closed tickets
    [80] The MANAGER_TIMESHEET page opens
    [80] See the "Timesheet" screen
    [83] See a popup dialog with title "Delete Confirmation"
    [84] See the toast message "Item successfully deleted" visible
    [84] Toast message "Item successfully deleted" is shown, then disappears
    [87] The EMPLOYEES page opens
    [89] See a popup dialog with title "Delete Confirmation"
    [90] Do NOT see the Employee "current employee" in the Employees list

  # Merged from:
  # - PAYROLL-12: Clock-out time and hours match in Payroll and Timesheet
  # - PAYROLL-15: Quick Payroll: Hourly receipt amounts
  @PAYROLL-12 @todo
  Scenario: Hours in the timesheet and Quick Payroll, Hourly

    Part PAYROLL-12: Clock-out time and hours match in Payroll and Timesheet
    The timesheet of the day has the right times, hours, maintenance fee and total pay

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Goose is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Goose>" by UI
    3. Select the "Goose" employee (wait until loading finishes)
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "30.40"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button
    21. Clock out the timesheet with PIN "<PIN: Goose>" (wait until the page is loaded)
    22. Click on the header menu
    23. Select the "Manager" label in the menu list
    24. Select the "Payroll" label in the expanded list
    25. Search for "Goose"
    26. Select the employee "Goose"
    27. Click on the "TIMESHEET" tab
    28. Go back to the HOME page
    29. Click on the header menu
    30. Select the "Manager" label in the menu list
    31. Select the "Timesheet" label in the expanded list
    32. Search for "Goose"
    33. Select the employee "Goose"
    34. Click on the action "Delete" button for item "Goose"
    35. Click on the "Delete" button in the popup dialog

    Data:
    Technician: Goose
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 30.40
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Goose
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Goose" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [19] See the payment history "VISA (1234)$132.81 + $10.00" visible
    [20] See the selected "SERVICE" tab on the Home page
    [21] Do NOT see the employee "Goose" in the employee list
    [24] The PAYROLL page opens
    [24] See the "Payroll" screen
    [27] See the clock in time match the captured clock-in time in the payroll timesheet tab
    [27] See the clock out time match the captured clock-out time in the payroll timesheet tab
    [27] See the Maintenance Fee "$5.00" in the payroll timesheet tab
    [27] See the Hours calculated from clock in to clock out in the payroll timesheet tab
    [27] See the Date match today's browser date in the payroll timesheet tab
    [31] The MANAGER_TIMESHEET page opens
    [31] See the "Timesheet" screen
    [33] See the clock in time for "Goose" match the captured clock-in time in the manager timesheet grid
    [33] See the clock out time for "Goose" match the captured clock-out time in the manager timesheet grid
    [33] See the Hours match the Reg Hours for "Goose" in the manager timesheet grid
    [33] See the Total Pay equal 20 times the Reg Hours for "Goose" in the manager timesheet grid
    [34] See a popup dialog with title "Delete Confirmation"
    [34] See a popup dialog with content "Are you sure you want to delete this item?"
    [35] See the toast message "Item successfully deleted" visible

    Part PAYROLL-15: Quick Payroll: Hourly receipt amounts
    From the ticket and clock-out to the last line of the payroll receipt
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jenifer2 is clocked in
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jenifer2>" by UI
    3. Select the "Jenifer2" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "86.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button (wait until the page is loaded)
    21. Clock out the timesheet with PIN "<PIN: Jenifer2>"
    22. Click on the header menu
    23. Select the "Manager" label in the menu list
    24. Select the "Quick Payroll" label in the expanded list
    25. Search for "Jenifer2"
    26. Select the employee "Jenifer2"
    27. Go back to the HOME page
    28. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    29. Search for the current ticket id
    30. Reopen to void the current ticket

    Data:
    Technician: Jenifer2
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 86.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Jenifer2
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Jenifer2" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [21] Do NOT see the employee "Jenifer2" in the employee list
    [24] The QUICK_PAYROLL page opens
    [24] See the "Quick Payroll" screen
    [26] See the default filter set to Today
    [26] See the detail "Employee Name: Jenifer2" in the payroll receipt
    [26] See the detail "Payroll Type: Hourly" in the payroll receipt
    [26] See the title "Employee Pay" in the payroll receipt
    [26] See the detail "Regular Pay: $0.00" in the payroll receipt
    [26] See the detail "+Non-Cash Tips: $9.50" in the payroll receipt
    [26] See the detail "Total Pay: $14.50" in the payroll receipt
    [26] See the detail "Check: $3.00" in the payroll receipt
    [26] See the detail "Cash: $2.00" in the payroll receipt
    [26] See the detail "Pay 1: $12.50" in the payroll receipt
    [26] See the detail "Pay 2: $2.00" in the payroll receipt
    [26] See the title "Daily Details" in the payroll receipt
    [26] See the NC Tip as "$9.50" in the payroll receipt
    [29] See the current ticket in closed tickets
    [30] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - PAYROLL-14: Quick Payroll: Commission receipt amounts
  # - TKT-62: Earnings of today are shown for a technician
  @PAYROLL-14 @todo
  Scenario: Quick Payroll and earnings of today, Commission

    Part PAYROLL-14: Quick Payroll: Commission receipt amounts
    From the ticket to the last line of the payroll receipt
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Serena is clocked in
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Serena>" by UI
    3. Select the "Serena" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Select the service "Manicure" in the cart
    12. Change price amount "85.7"
    13. Add tip amount "10"
    14. Click on the "Pay" button
    15. Enter the amount "50"
    16. Select the "Cash" payment type
    17. Select the "Credit" payment type
    18. Fill the last 4 digits of card number "1234"
    19. Select the "VISA" on the menu
    20. Click on the "Close Ticket" button (wait until the page is loaded)
    21. Click on the header menu
    22. Select the "Manager" label in the menu list
    23. Select the "Quick Payroll" label in the expanded list (wait until the loading spinner disappears)
    24. Search for "Serena"
    25. Select the employee "Serena"
    26. Go back to the HOME page
    27. Select the "CLOSED TICKET" tab
    28. Search for the current ticket id
    29. Reopen to void the current ticket
    30. Clock out the timesheet with PIN "<PIN: Serena>"

    Data:
    Technician: Serena
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 85.7
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Serena
    Amount entered: 2222, 50

    Expected, with the number of the step:
    [2] See the employee "Serena" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [20] See the selected "SERVICE" tab on the Home page
    [23] The QUICK_PAYROLL page opens
    [23] See the "Quick Payroll" screen
    [23] See the data row first visible in the page
    [25] See the default filter set to Today
    [25] See the detail "Employee Name: Serena" in the payroll receipt
    [25] See the detail "Payroll Type: Commission" in the payroll receipt
    [25] See the title "Employee Pay" in the payroll receipt
    [25] See the detail "Total Sale: $135.70" in the payroll receipt
    [25] See the first Total Commission "$54.62" in the payroll receipt
    [25] See the detail "+Non-Cash Tips: $9.50" in the payroll receipt
    [25] See the detail "-Daily Maintenance Fee (Deduct From Cash): ($5.00)" in the payroll receipt
    [25] See the detail "-Cash Tax: ($0.66)" in the payroll receipt
    [25] See the detail "Total Pay: $58.46" in the payroll receipt
    [25] See the detail "Check: $32.77" in the payroll receipt
    [25] See the detail "Cash: $21.85" in the payroll receipt
    [25] See the detail "Pay 1: $42.27" in the payroll receipt
    [25] See the detail "Pay 2: $16.19" in the payroll receipt
    [25] See the title "Commission Details" in the payroll receipt
    [25] See the detail "Service Sale: $85.70" in the payroll receipt
    [25] See the detail "Product Sale: $50.00" in the payroll receipt
    [25] See the detail "Service Commission: $49.62" in the payroll receipt
    [25] See the detail "+Product Commission: $5.00" in the payroll receipt
    [25] See the second Total Commission "$54.62" in the payroll receipt
    [25] See the title "Daily Details" in the payroll receipt
    [25] See the Total Sales, Net Comm, NC Tip as "$135.70 $54.62 $9.50" in the payroll receipt
    [28] See the current ticket in closed tickets
    [29] See the selected "SERVICE" tab on the Home page

    Part TKT-62: Earnings of today are shown for a technician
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
