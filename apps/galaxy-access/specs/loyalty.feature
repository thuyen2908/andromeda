Feature: Loyalty

  # Merged from:
  # - LOY-1: New customer form shows the default loyalty program and the program list
  # - LOY-4: Search a loyalty balance
  # - LOY-5: Adjust a loyalty balance
  @LOY-1 @todo
  Scenario: Loyalty: program and balance

    Part LOY-1: New customer form shows the default loyalty program and the program list
    The default program is preselected and the list is correct

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Calantha is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Calantha>" by UI
    3. Select the "Calantha" employee
    4. Click on the Select customer
    5. Click on the "Click Here To Add Customers" button
    6. Close the popup dialog
    7. Void the current open ticket with reason "System Test"
    8. Clock out the timesheet with PIN "<PIN: Calantha>"

    Data:
    Technician: Calantha
    Reason: System Test

    Expected, with the number of the step:
    [2] See the employee "Calantha" in the employee list
    [5] See a popup dialog with title "Create New Customer"
    [5] See the loyalty program "2 Points = $1" visible
    [5] See the loyalty program list displayed correctly

    Part LOY-4: Search a loyalty balance
    The balance screen shows visits, value, points and history of a customer

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Click on the "LOYALTY" button
    4. Enter the amount "9999999999"
    5. Click on the "SEARCH" button (wait until loading finishes)
    6. Click on the reset key
    7. Enter the amount "1234567891"
    8. Click on the "SEARCH" button (wait until loading finishes)

    Data:
    Amount entered: 9999999999, 1234567891

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [5] See the text "FIRST VISIT" visible
    [5] See the text "LAST VISIT" visible
    [5] See the text "VALUE" visible
    [5] See the text "LAST USED POINTS" visible
    [5] See the text "BALANCE" visible
    [8] See the first type "PosManualIssuance" in the loyal detail list

    Part LOY-5: Adjust a loyalty balance
    The manual issuance is recorded in the loyalty history

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Click on the "LOYALTY" button
    4. Enter the amount "9999999999"
    5. Click on the "SEARCH" button (wait until the page is loaded)
    6. Click on the queue "+$/PTS" button
    7. Enter the amount "1000" on the second numpad
    8. Click on the "OK" button in the popup dialog
    9. Click on the "OK" button in the popup dialog (wait until the page is loaded)

    Data:
    Amount entered: 9999999999, 1000

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [6] See a popup dialog with title "Enter Point"
    [8] See a second popup dialog with title "Enter Reason"
    [9] See the first type "PosManualIssuance" in the loyal detail list

  # Merged from:
  # - LOY-2: Pay a ticket with loyalty points and check the Redemption
  # - LOY-3: Loyalty points are removed when the ticket is voided
  # - LOY-6: Redemption Fixed: 1 point = $0.01
  # - LOY-9: Points come back when the ticket paid with points is voided
  @LOY-2 @todo
  Scenario: Loyalty: pay with points and void

    Part LOY-2: Pay a ticket with loyalty points and check the Redemption
    600 points pay $6.00 and the loyalty history shows the redemption

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tim is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Tim>" by UI
    3. Select the "Tim" employee
    4. Add the "Manicure" service to the cart (wait until the page is loaded)
    5. Add the phone number customer "5555555555"
    6. Click on the "Pay" button
    7. Click on the "OK" button in the popup dialog
    8. Redeem my loyalty points
    9. Click on the "OK" button
    10. Click on the "Close Ticket" button
    11. Open the GIFT_CARD_BALANCE page
    12. Click on the "LOYALTY" button
    13. Enter the amount "5555555555"
    14. Click on the "SEARCH" button (wait until the page is loaded)
    15. Go back to the HOME page
    16. Clock out the timesheet with PIN "<PIN: Tim>"

    Data:
    Technician: Tim
    Customer: 5555555555, Bonnie
    Service / product: Manicure
    Amount entered: 5555555555

    Expected, with the number of the step:
    [2] See the employee "Tim" in the employee list
    [4] See the cart showing 1 item added
    [5] See a new customer "Bonnie" on ticket
    [6] See a popup dialog with title "Reward"
    [7] See the text "BALANCE" visible
    [8] See the text "Current:" visible
    [8] See the text points used "Points Used: (600) pts" visible
    [9] See the payment history "Loyalty (600 pts) $6.00" visible
    [10] See the selected "SERVICE" tab on the Home page
    [14] See the first date is today in the loyalty detail list
    [14] See the first type "Redemption" in the loyalty detail list
    [14] See the first amount "(600)" in the gift card detail list

    Part LOY-3: Loyalty points are removed when the ticket is voided
    The customer has no loyalty record after the void

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Charlotte is clocked in

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Select the "Charlotte" employee
    3. Add the "Acrylic removal" service to the cart
    4. Select the service "Acrylic removal" in the cart
    5. Change price amount "18.11"
    6. Add the "Jenni" customer
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    9. Search for the current ticket id
    10. Reopen to void the current ticket
    11. Open the GIFT_CARD_BALANCE page
    12. Click on the "LOYALTY" button
    13. Enter the amount "4444444444"
    14. Click on the "SEARCH" button (wait until the page is loaded)
    15. Go back to the HOME page
    16. Clock out the timesheet with PIN "<PIN: Charlotte>"

    Data:
    Technician: Charlotte
    Customer: Jenni
    Service / product: Acrylic removal
    Price: 18.11
    Payment type: Cash
    Amount entered: 4444444444

    Expected, with the number of the step:
    [1] See the employee "Charlotte" in the employee list
    [2] See the "Ticket View" screen
    [2] See the "Acrylic removal" service
    [3] See the cart showing 1 item added
    [6] See a new customer "Jenni" on ticket
    [7] See the selected "SERVICE" tab on the Home page
    [9] See the current ticket in closed tickets
    [10] See the selected "SERVICE" tab on the Home page
    [14] See the text "No rows" visible

    Part LOY-6: Redemption Fixed: 1 point = $0.01
    A $6.00 ticket is paid with 600 points

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Fixed, 1 point = $0.01
    - Setting: Reward popup is shown from 500 points
    - Notes from the old test: Redemption type: the points really taken ----

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Click on the "LOYALTY" button
    4. Enter the amount "5555555555"
    5. Click on the "SEARCH" button (wait until the page is loaded)
    6. Remember the loyalty balance
    7. Open the HOME page
    8. Select the "Dylan" employee
    9. Add the "Manicure" service to the cart
    10. Add the phone number customer "5555555555"
    11. Click on the "Pay" button
    12. Click on the "OK" button in the popup dialog
    13. Redeem the loyalty option "600 pts" for "$6.00 OFF"
    14. Click on the "OK" button
    15. Click on the "Close Ticket" button
      Note: receipt: the points left after the ticket
    16. Select the "CLOSED TICKET" tab
    17. Click on refresh
    18. Search for the current ticket id
    19. Select the current ticket in closed tickets
      Note: Balance page: 600 points less, and the Redemption line
    20. Open the HOME page
    21. Navigate to "Balance" on the navigation bar
    22. Click on the "LOYALTY" button
    23. Enter the amount "5555555555"
    24. Click on the "SEARCH" button (wait until the page is loaded)
    25. Go back to the HOME page
    26. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure
    Amount entered: 5555555555

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [7] See the employee "Dylan" in the employee list
    [8] See the "Ticket View" screen
    [10] See a new customer "Bonnie" on ticket
    [11] See a popup dialog with title "Reward"
    [12] See 1 loyalty option
    [13] See the text points used "Points Used: (600) pts" visible
    [14] See the payment history "Loyalty (600 pts) $6.00" visible
    [15] See the selected "SERVICE" tab on the Home page
    [17] See the toast message "Refresh data successfully" visible
    [18] See the current ticket in closed tickets
    [19] The receipt point should be 600 points less than the remembered loyalty balance
    [21] See the "Gift Card / Loyalty Balance" screen
    [24] The loyalty balance should be 600 points less than remembered
    [24] See the first type "Redemption" in the loyalty detail list
    [24] See the first amount "(600)" in the gift card detail list

    Part LOY-9: Points come back when the ticket paid with points is voided
    Reopening and voiding the ticket gives every point back

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Fixed, 1 point = $0.01
    - Setting: Reward popup is shown from 500 points
    - Notes from the old test: Void: the points come back ----

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Click on the "LOYALTY" button
    4. Enter the amount "5555555555"
    5. Click on the "SEARCH" button (wait until the page is loaded)
    6. Remember the loyalty balance
    7. Open the HOME page
    8. Select the "Dylan" employee
    9. Add the "Manicure" service to the cart
    10. Add the phone number customer "5555555555"
    11. Click on the "Pay" button
    12. Click on the "OK" button in the popup dialog
    13. Redeem the loyalty option "600 pts" for "$6.00 OFF"
    14. Click on the "OK" button
    15. Click on the "Close Ticket" button
      Note: closed: 600 points taken
    16. Select the "CLOSED TICKET" tab
    17. Click on refresh
    18. Search for the current ticket id
    19. Select the current ticket in closed tickets
      Note: reopened and voided: the 600 points come back
    20. Reopen to void the current ticket
    21. Open the HOME page
    22. Navigate to "Balance" on the navigation bar
    23. Click on the "LOYALTY" button
    24. Enter the amount "5555555555"
    25. Click on the "SEARCH" button (wait until the page is loaded)
    26. Go back to the HOME page
    27. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure
    Amount entered: 5555555555

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [7] See the employee "Dylan" in the employee list
    [8] See the "Ticket View" screen
    [10] See a new customer "Bonnie" on ticket
    [11] See a popup dialog with title "Reward"
    [13] See the text points used "Points Used: (600) pts" visible
    [14] See the payment history "Loyalty (600 pts) $6.00" visible
    [15] See the selected "SERVICE" tab on the Home page
    [17] See the toast message "Refresh data successfully" visible
    [18] See the current ticket in closed tickets
    [19] The receipt point should be 600 points less than the remembered loyalty balance
    [20] See the selected "SERVICE" tab on the Home page
    [22] See the "Gift Card / Loyalty Balance" screen
    [25] The loyalty balance should be back to the remembered balance

  @LOY-7 @todo
  Scenario: Redemption Fixed: 10 points = $1.00
    A $6.00 ticket is paid with 60 points

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Fixed, 10 points = $1.00
    - Setting: Reward popup is shown from 500 points

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Click on the "LOYALTY" button
    4. Enter the amount "5555555555"
    5. Click on the "SEARCH" button (wait until the page is loaded)
    6. Remember the loyalty balance
    7. Open the HOME page
    8. Select the "Dylan" employee
    9. Add the "Manicure" service to the cart
    10. Add the phone number customer "5555555555"
    11. Click on the "Pay" button
    12. Click on the "OK" button in the popup dialog
    13. Redeem the loyalty option "60 pts" for "$6.00 OFF"
    14. Click on the "OK" button
    15. Click on the "Close Ticket" button
    16. Select the "CLOSED TICKET" tab
    17. Click on refresh
    18. Search for the current ticket id
    19. Select the current ticket in closed tickets
    20. Open the HOME page
    21. Navigate to "Balance" on the navigation bar
    22. Click on the "LOYALTY" button
    23. Enter the amount "5555555555"
    24. Click on the "SEARCH" button (wait until the page is loaded)
    25. Go back to the HOME page
    26. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure
    Amount entered: 5555555555

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [7] See the employee "Dylan" in the employee list
    [8] See the "Ticket View" screen
    [10] See a new customer "Bonnie" on ticket
    [11] See a popup dialog with title "Reward"
    [12] See 1 loyalty option
    [13] See the text points used "Points Used: (60) pts" visible
    [14] See the payment history "Loyalty (60 pts) $6.00" visible
    [15] See the selected "SERVICE" tab on the Home page
    [17] See the toast message "Refresh data successfully" visible
    [18] See the current ticket in closed tickets
    [19] The receipt point should be 60 points less than the remembered loyalty balance
    [21] See the "Gift Card / Loyalty Balance" screen
    [24] The loyalty balance should be 60 points less than remembered
    [24] See the first type "Redemption" in the loyalty detail list
    [24] See the first amount "(60)" in the gift card detail list

  @LOY-8 @todo
  Scenario: Redemption Matrix: levels reached by the ticket
    Every reachable level is offered and the $6.00 level takes 100 points

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Matrix
    - Setting: Reward popup is shown from 500 points
    - Notes from the old test: Matrix: L1 $0 - $5 for 50 pts, L2 $5.01 - $10 for 100 pts

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Click on the "LOYALTY" button
    4. Enter the amount "5555555555"
    5. Click on the "SEARCH" button (wait until the page is loaded)
    6. Remember the loyalty balance
    7. Open the HOME page
    8. Select the "Dylan" employee
    9. Add the "Manicure" service to the cart
    10. Add the phone number customer "5555555555"
    11. Click on the "Pay" button
    12. Click on the "OK" button in the popup dialog
    13. Redeem the loyalty option "100 pts" for "$6.00 OFF"
    14. Click on the "OK" button
    15. Click on the "Close Ticket" button
    16. Select the "CLOSED TICKET" tab
    17. Click on refresh
    18. Search for the current ticket id
    19. Select the current ticket in closed tickets
    20. Open the HOME page
    21. Navigate to "Balance" on the navigation bar
    22. Click on the "LOYALTY" button
    23. Enter the amount "5555555555"
    24. Click on the "SEARCH" button (wait until the page is loaded)
    25. Go back to the HOME page
    26. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure
    Amount entered: 5555555555

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [7] See the employee "Dylan" in the employee list
    [8] See the "Ticket View" screen
    [10] See a new customer "Bonnie" on ticket
    [11] See a popup dialog with title "Reward"
    [12] See 2 loyalty options
    [12] See the loyalty option "50 pts" for "$5.00 OFF"
    [12] See the loyalty option "100 pts" for "$6.00 OFF"
    [13] See the text points used "Points Used: (100) pts" visible
    [14] See the payment history "Loyalty (100 pts) $6.00" visible
    [15] See the selected "SERVICE" tab on the Home page
    [17] See the toast message "Refresh data successfully" visible
    [18] See the current ticket in closed tickets
    [19] The receipt point should be 100 points less than the remembered loyalty balance
    [21] See the "Gift Card / Loyalty Balance" screen
    [24] The loyalty balance should be 100 points less than remembered
    [24] See the first type "Redemption" in the loyalty detail list
    [24] See the first amount "(100)" in the gift card detail list

  @LOY-10 @todo
  Scenario: Redemption by percent: 100 points = 50%
    A $6.00 ticket gets $3.00 off

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Percent, 100 points = 50%
    - Setting: Reward popup is shown from 500 points
    - Notes from the old test: Redemption type: options only (the ticket is voided) ----

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Add the phone number customer "5555555555"
    5. Click on the "Pay" button
    6. Click on the "OK" button in the popup dialog
    7. Void the ticket on screen
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [4] See a new customer "Bonnie" on ticket
    [5] See a popup dialog with title "Reward"
    [6] See 1 loyalty option
    [6] See the loyalty option "100 pts" for "$3.00 OFF"
    [7] See the selected "SERVICE" tab on the Home page

  @LOY-11 @todo
  Scenario: Redemption Matrix: minimum spend not reached
    The level is not offered

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Matrix with a minimum spend
    - Setting: Reward popup is shown from 500 points
    - Notes from the old test: same Matrix, but L2 needs a ticket of $50 or more

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Add the phone number customer "5555555555"
    5. Click on the "Pay" button
    6. Click on the "OK" button in the popup dialog
    7. Void the ticket on screen
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [4] See a new customer "Bonnie" on ticket
    [5] See a popup dialog with title "Reward"
    [6] See 1 loyalty option
    [6] See the loyalty option "50 pts" for "$5.00 OFF"
    [7] See the selected "SERVICE" tab on the Home page

  @LOY-12 @todo
  Scenario: Reward threshold above the balance
    Pay opens the payment screen without the Reward popup

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Fixed, 1 point = $0.01
    - Setting: Notify Reward Point Threshold is above the balance
    - Notes from the old test: Notify Reward Point Threshold ----

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Add the phone number customer "5555555555"
    5. Click on the "Pay" button
    6. Void the ticket on screen
    7. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [4] See a new customer "Bonnie" on ticket
    [5] See the text "AMT DUE" visible
    [5] Do NOT see a popup dialog with title "Reward"
    [6] See the selected "SERVICE" tab on the Home page

  # Not now: it needs a customer who was there 60 days ago, and the old test faked that (2027-01-02). See AND-90.
  @LOY-13 @blocked
  Scenario: Reset Points By Inactivity: customer absent for 60 days
    The customer cannot pay with points

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Fixed, 1 point = $0.01
    - Setting: Reward popup is shown from 500 points
    - Setting: Reset Points By Inactivity = ON (30 days)
    - Notes from the old test: Auto Reset Points By Inactivity (30 days) ----

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. The customer "5555555555" last visited 60 days ago on this POS
    5. Add the phone number customer "5555555555"
    6. Click on the "Pay" button
    7. Select the "Loyalty" payment type
    8. Void the ticket on screen
    9. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure
    Payment type: Loyalty

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [5] See a new customer "Bonnie" on ticket
    [6] See the text "AMT DUE" visible
    [6] Do NOT see a popup dialog with title "Reward"
    [7] See the toast message "Customer has not visited recently - loyalty points are no longer eligible for payment." visible
    [8] See the selected "SERVICE" tab on the Home page

  # Not now: it needs a customer who was there 10 days ago, and the old test faked that (2027-01-02). See AND-90.
  @LOY-14 @blocked
  Scenario: Reset Points By Inactivity: customer seen 10 days ago
    The customer still pays with points
    Note: Not clear in the old text. The steps only look at the option, and nobody pays with the points. Add that, or say less in the name.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Loyalty redemption = Fixed, 1 point = $0.01
    - Setting: Reward popup is shown from 500 points
    - Setting: Reset Points By Inactivity = ON (30 days)

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. The customer "5555555555" last visited 10 days ago on this POS
    5. Add the phone number customer "5555555555"
    6. Click on the "Pay" button
    7. Click on the "OK" button in the popup dialog
    8. Void the ticket on screen
    9. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: 5555555555, Bonnie
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [5] See a new customer "Bonnie" on ticket
    [6] See a popup dialog with title "Reward"
    [7] See the loyalty option "600 pts" for "$6.00 OFF"
    [8] See the selected "SERVICE" tab on the Home page
