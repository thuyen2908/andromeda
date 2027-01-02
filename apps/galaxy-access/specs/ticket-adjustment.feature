Feature: Ticket adjustment

  # Merged from:
  # - ADJ-1: Add a service, replace Cash by Credit and adjust the tip
  # - ADJ-4: Change the price, replace Cash by gift card and adjust the tip
  @ADJ-1 @todo
  Scenario: Adjust a ticket: service, price, payment and tip

    Part ADJ-1: Add a service, replace Cash by Credit and adjust the tip
    The changes are saved from the Ticket Adjustment page

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Evelyn is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Evelyn>" by UI
    3. Select the "Evelyn" employee
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "21"
    7. Pay the exact amount by "Cash" (wait until the page is loaded)
    8. Click on the header menu
    9. Select the "Manager" label in the menu list
    10. Select the "Ticket Adjustment" label in the expanded list (wait until the page is loaded)
    11. Search for "21"
    12. Select the first ticket with total "$21.00"
    13. Add the "Acrylic removal" service to the cart
    14. Select the "PAYMENT" tab
    15. Remove the payment history "Cash"
    16. Click on the "PAY" button
    17. Select the "Credit" payment type on the payment ticket dialog
    18. Fill the last 4 digits of card number "1234" on the payment ticket dialog
    19. Click on the element with id "payment"
    20. Adjust tip amount "10" in ticket adjustment
    21. Click on the "CONFIRM" button
    22. Click on the "SAVE" button in the popup dialog (wait until the page is loaded)
    23. Go back to the HOME page
    24. Clock out the timesheet with PIN "<PIN: Evelyn>"

    Data:
    Technician: Evelyn
    Service / product: Manicure, Acrylic removal
    Price: 21
    Tip: 10
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Search value: 21

    Expected, with the number of the step:
    [2] See the employee "Evelyn" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [10] The TICKET_ADJUSTMENT page opens
    [10] See the "Ticket Adjustment" screen
    [10] See the text "TICKET" visible
    [11] See the first ticket with total "$21.00"
    [12] See the service "Manicure" in the cart
    [12] See the "Acrylic removal" service
    [13] See the service "Acrylic removal" in the cart
    [14] See the payment history "Cash" visible in payment tab
    [16] See a popup dialog with title "PAYMENT TICKET"
    [19] See the payment history "VISA (1234)" visible in payment tab
    [21] See a popup dialog with title "Confirm Save Ticket"
    [22] See the text "Please select a ticket." in the ticket adjustment screen

    Part ADJ-4: Change the price, replace Cash by gift card and adjust the tip
    The new total is paid by gift card and saved

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Addison is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Addison>" by UI
    3. Select the "Addison" employee
    4. Add the "Gel removal" service to the cart
    5. Click on the total price of "Gel removal"
    6. Change price amount "42"
    7. Pay the exact amount by "Cash" (wait until the page is loaded)
    8. Click on the header menu
    9. Select the "Manager" label in the menu list
    10. Select the "Ticket Adjustment" label in the expanded list
    11. Search for the current ticket id
    12. Select the current ticket in closed tickets
    13. Select the service "Gel removal" in the cart
    14. Click on the action "PRICE" button
    15. Enter the amount "20"
    16. Click on the "OK" button in the popup dialog
    17. Select the "PAYMENT" tab
    18. Remove the payment history "Cash"
    19. Click on the "PAY" button
    20. Select the "Gift" payment type on the payment ticket dialog
    21. Fill the Gift card with "1111"
    22. Click on the "CHECK BALANCE" button
    23. Click on the element with id "payment"
    24. Adjust tip amount "10" in ticket adjustment
    25. Click on the "CONFIRM" button
    26. Click on the "SAVE" button in the popup dialog

    Data:
    Technician: Addison
    Service / product: Gel removal
    Price: 42
    Tip: 10
    Payment type: Cash, Gift
    Gift card: 1111
    Amount entered: 20

    Expected, with the number of the step:
    [2] See the employee "Addison" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Gel removal" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [10] The TICKET_ADJUSTMENT page opens
    [10] See the "Ticket Adjustment" screen
    [10] See the text "TICKET" visible
    [11] See the current ticket in closed tickets
    [12] See the service "Gel removal" in the cart
    [13] See the check icon
    [14] See a popup dialog with title "CHANGE PRICE"
    [16] See the charge display "TOTAL$20.00"
    [17] See the payment history "Cash" visible in payment tab
    [19] See a popup dialog with title "PAYMENT TICKET"
    [20] See the "ID GIFT CARD" name
    [23] See the payment history "Gift (1111)" visible in payment tab
    [25] See a popup dialog with title "Confirm Save Ticket"
    [26] See the text "Please select a ticket." in the ticket adjustment screen

  # Merged from:
  # - ADJ-2: Check the DETAILS of a combo shared by two technicians
  # - ADJ-6: Change the technician and split the tip
  @ADJ-2 @todo
  Scenario: Adjust technicians and shared tip

    Part ADJ-2: Check the DETAILS of a combo shared by two technicians
    Tip, supply fees, package amount and commission are right for each service

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Natalie is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Natalie" employee
    3. Add the "Combo 1" service to the cart
    4. Click on the total price of "Combo 1"
    5. Change price amount "49"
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
    16. The paid ticket changes are synced to the server
    17. Click on the header menu
    18. Select the "Manager" label in the menu list
    19. Select the "Ticket Adjustment" label in the expanded list
    20. Search for the current ticket id
    21. Select the current ticket in closed tickets
    22. Click on the title "DETAILS" in the ticket adjustment screen
    23. Go back to the HOME page
    24. Clock out the timesheet with PIN "<PIN: Natalie>"

    Data:
    Technician: Natalie
    Service / product: Combo 1
    Price: 49
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Natalie" in the employee list
    [2] See the "Ticket View" screen
    [2] See the "Combo 1" service
    [3] See the cart showing 1 item added
    [7] See the "Kelley" employee in the cart
    [12] See the payment history "VISA (1234)$50.47 + $5.00" visible
    [14] See all split tips non-zero
    [15] See the selected "SERVICE" tab on the Home page
    [19] The TICKET_ADJUSTMENT page opens
    [19] See the "Ticket Adjustment" screen
    [19] See the text "TICKET" visible
    [19] See the data row first visible in the page
    [20] See the current ticket in closed tickets
    [21] See the service "Combo 1" in the cart
    [22] See the package item "Manicure" in the cart
    [22] See the detail "Tip (Non Cash)$2.87"
    [22] See the detail "Item Supply Fee($2.00)"
    [22] See multiple "Ticket Supply Fee($1.00)" details
    [22] See multiple "Comm Loyalty$0.00" details
    [22] See the detail "Package Amount$39.00"
    [22] See the detail "Commission$21.60"
    [22] See the package item "Pedicure" in the cart
    [22] See the detail "Tip (Non Cash)$2.13"
    [22] See the detail "Item Supply Fee($3.00)"
    [22] See the detail "Package Amount$29.00"
    [22] See the detail "Commission$15.00"

    Part ADJ-6: Change the technician and split the tip
    The tip is shared by percent between both technicians and saved

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Ava is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Ava>" by UI
    3. Select the "Ava" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Click on the total price of "Manicure"
    7. Change price amount "22"
    8. Add tip amount "5"
    9. Click on the "Pay" button
    10. Select the "Credit" payment type
    11. Fill the last 4 digits of card number "1234"
    12. Select the "VISA" on the menu
    13. Click on the "Close Ticket" button (wait until the page is loaded)
    14. Click on the header menu
    15. Select the "Manager" label in the menu list
    16. Select the "Ticket Adjustment" label in the expanded list
    17. Search for the current ticket id
    18. Select the current ticket in closed tickets
    19. Select the service "Manicure" in the cart
    20. Select the "TECHS" tab
    21. Select the employee "Anna" in the ticket adjustment screen
    22. Select the group "Nails"
    23. Click on the action "SPLIT TIPS" button
    24. Click on the "PERCENT SPLIT" button in the split tip dialog
    25. Click on the "OK" button in the popup dialog
    26. Click on the "CONFIRM" button
    27. Click on the "SAVE" button in the popup dialog
    28. Go back to the HOME page
    29. Clock out the timesheet with PIN "<PIN: Ava>"

    Data:
    Technician: Ava, Anna
    Service / product: Manicure, Pedicure
    Price: 22
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Ava" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [5] See the cart showing 2 item added
    [12] See the payment history "VISA (1234)$30.90 + $5.00" visible
    [13] See the selected "SERVICE" tab on the Home page
    [16] The TICKET_ADJUSTMENT page opens
    [16] See the "Ticket Adjustment" screen
    [16] See the text "TICKET" visible
    [17] See the current ticket in closed tickets
    [18] See the service "Manicure" in the cart
    [18] See the service "Pedicure" in the cart
    [19] See the check icon
    [21] See a popup dialog with title "SELECT TURN GROUP"
    [22] See the "Anna" employee in the cart
    [22] See the text "Please select a service to change the technician." in the ticket adjustment screen
    [23] See a popup dialog with title "SPLIT TIPS"
    [23] See the employee "Anna" visible in the split tip dialog
    [23] See the employee "Ava" visible in the split tip dialog
    [23] See the text "TOTAL TIP" visible in the split tip screen
    [23] See the total tip "$5.00" visible in the split tip dialog
    [24] See all split tips non-zero in the split tip dialog
    [26] See a popup dialog with title "Confirm Save Ticket"
    [27] See the text "Please select a ticket." in the ticket adjustment screen

  # Merged from:
  # - ADJ-3: Create a ticket with tip, ticket discount and item discount
  # - ADJ-10: Add a customer to a closed ticket and check the points
  @ADJ-3 @todo
  Scenario: Create on the adjustment page, and add a customer

    Part ADJ-3: Create a ticket with tip, ticket discount and item discount
    A ticket created on the page is paid and saved with the right amount

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Ticket Adjustment" label in the expanded list
    5. Click on the "Create Ticket" button
    6. Click on the "Anna" text inside the content section of the opening dialog
    7. Click on the "Save" button in the popup dialog
    8. Add the "Acrylic removal" service to the cart
    9. Click on the charge item "Tip" in the ticket adjustment screen
    10. Enter the amount "10"
    11. Click on the "OK" button in the add tip dialog
    12. Click on the charge item "Discount" in the ticket adjustment screen
    13. Select the discount "$5 Off"
    14. Select the service "Acrylic removal" in the cart
    15. Click on the action "DISCOUNT ITEM" button
    16. Select the discount "10% Off"
    17. Click on the "PAY" button
    18. Select the "Credit" payment type on the payment ticket dialog
    19. Fill the last 4 digits of card number "1234" on the payment ticket dialog
    20. Click on the element with id "payment"
    21. Click on the "CONFIRM" button
    22. Click on the "SAVE" button in the popup dialog

    Data:
    Technician: Anna
    Service / product: Acrylic removal
    Payment type: Credit
    Card last 4 digits: 1234
    Discount: $5 Off, 10% Off
    Amount entered: 10

    Expected, with the number of the step:
    [4] The TICKET_ADJUSTMENT page opens
    [4] See the "Ticket Adjustment" screen
    [4] See the text "TICKET" visible
    [5] See a popup dialog containing the title "Create Ticket"
    [7] See the "Acrylic removal" service
    [8] See the service "Acrylic removal" in the cart
    [8] See the employee "Anna" in the cart
    [9] See a popup dialog with title "ADD TIP TICKET"
    [11] See the charge display "Tip$10.00"
    [12] See a popup dialog with title "DISCOUNT TICKET"
    [12] See the "Original Price (Owner)" option is active
    [13] See the charge display "Discount($5.00)"
    [14] See the check icon
    [15] See a popup dialog with title "DISCOUNT ITEM"
    [15] See the "Original Price (Owner)" option is active
    [16] See the "10% Off" discount in the cart
    [16] See discount "($3.00)" in the cart
    [17] See a popup dialog with title "PAYMENT TICKET"
    [19] See the amount "$32.66" in the payment ticket
    [20] See the payment history "VISA (1234)" visible in payment tab
    [20] See the payment price contain amount "+ $10.00"
    [21] See a popup dialog with title "Confirm Save Ticket"
    [22] See the text "Please select a ticket." in the ticket adjustment screen

    Part ADJ-10: Add a customer to a closed ticket and check the points
    The loyalty points of the ticket are issued to the customer

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Hazel is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Hazel>" by UI
    3. Select the "Hazel" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "51.51"
    7. Click on the "Pay" button
    8. Select the "Cash" payment type
    9. Click on the "Close Ticket" button in the popup dialog
    10. Click on the header menu
    11. Select the "Manager" label in the menu list
    12. Select the "Ticket Adjustment" label in the expanded list
    13. Search for the current ticket id
    14. Select the current ticket in closed tickets
    15. Add the phone number customer "9999999999"
    16. Click on the "CONFIRM" button
    17. Click on the "SAVE" button in the popup dialog
    18. Open the GIFT_CARD_BALANCE page
    19. Click on the "LOYALTY" button
    20. Search gift card "9999999999"
    21. Go back to the HOME page
    22. Clock out the timesheet with PIN "<PIN: Hazel>"

    Data:
    Technician: Hazel
    Customer: 9999999999, Tin
    Service / product: Manicure
    Price: 51.51
    Payment type: Cash
    Gift card: 9999999999

    Expected, with the number of the step:
    [2] See the employee "Hazel" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [6] See the total price "$51.51" visible
    [8] See a popup dialog with title "Change Due"
    [8] See a popup dialog with content "CHANGE$0.00"
    [9] The HOME page opens
    [9] See the selected "SERVICE" tab on the Home page
    [12] The TICKET_ADJUSTMENT page opens
    [12] See the "Ticket Adjustment" screen
    [12] See the text "TICKET" visible
    [13] See the current ticket in closed tickets
    [14] See the service "Manicure" in the cart
    [15] See a new customer "Tin" on ticket
    [16] See a popup dialog with title "Confirm Save Ticket"
    [17] See the text "Please select a ticket." in the ticket adjustment screen
    [20] See the first date is today in the loyalty detail list
    [20] See the first type "Issuance" in the loyalty detail list
    [20] See the first amount "102" in the gift card detail list

  # Merged from:
  # - ADJ-5: Void an item and replace the payment
  # - ADJ-11: Remove the payment and void the item
  @ADJ-5 @todo
  Scenario: Adjust a ticket: void an item, or empty it

    Part ADJ-5: Void an item and replace the payment
    The total is updated, then paid by Credit and saved

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Olivia is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Olivia" employee
    3. Add the "Gel removal" service to the cart
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "11"
    7. Pay the exact amount by "Cash" (wait until the page is loaded)
    8. Click on the header menu
    9. Select the "Manager" label in the menu list
    10. Select the "Ticket Adjustment" label in the expanded list
    11. Search for the current ticket id
    12. Select the current ticket in closed tickets
    13. Select the service "Manicure" in the cart
    14. Click on the action "VOID ITEM" button
    15. Select the reason "Mistake"
    16. Click on the "OK" button in the popup dialog
    17. Select the "PAYMENT" tab
    18. Remove the payment history "Cash"
    19. Click on the "PAY" button
    20. Select the "Credit" payment type on the payment ticket dialog
    21. Fill the last 4 digits of card number "1234" on the payment ticket dialog
    22. Click on the element with id "payment"
    23. Click on the "CONFIRM" button
    24. Click on the "SAVE" button in the popup dialog
    25. Go back to the HOME page
    26. Clock out the timesheet with PIN "<PIN: Olivia>"

    Data:
    Technician: Olivia
    Service / product: Gel removal, Manicure
    Price: 11
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Olivia" in the employee list
    [2] See the "Ticket View" screen
    [2] See the "Gel removal" service
    [4] See the cart showing 2 item added
    [7] See the selected "SERVICE" tab on the Home page
    [10] The TICKET_ADJUSTMENT page opens
    [10] See the "Ticket Adjustment" screen
    [10] See the text "TICKET" visible
    [11] See the current ticket in closed tickets
    [12] See the service "Gel removal" in the cart
    [12] See the service "Manicure" in the cart
    [13] See the check icon
    [14] See a popup dialog with title "VOID ITEM"
    [16] See the charge display "TOTAL$40.00"
    [17] See the payment history "Cash" visible in payment tab
    [19] See a popup dialog with title "PAYMENT TICKET"
    [22] See the payment history "VISA (1234)" visible in payment tab
    [23] See a popup dialog with title "Confirm Save Ticket"
    [24] See the text "Please select a ticket." in the ticket adjustment screen

    Part ADJ-11: Remove the payment and void the item
    The emptied ticket returns to HOME, where it is voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Luna is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Luna>" by UI
    3. Select the "Luna" employee
    4. Add the "Manicure" service to the cart
    5. Pay the exact amount by "Cash" (wait until the page is loaded)
    6. Click on the header menu
    7. Select the "Manager" label in the menu list
    8. Select the "Ticket Adjustment" label in the expanded list
    9. Search for the current ticket id
    10. Select the current ticket in closed tickets
    11. Select the "PAYMENT" tab
    12. Remove the payment history "Cash"
    13. Select the service "Manicure" in the cart
    14. Click on the action "VOID ITEM" button
    15. Select the reason "System Test"
    16. Click on the "OK" button
    17. Click on the "CONFIRM" button
    18. Click on the "SAVE" button in the popup dialog
    19. Go back to the HOME page
    20. Click ticket of current ticket
    21. Click on the "Void Ticket" button
    22. Select the reason "Mistake"
    23. Click on the "confirm" button in the popup dialog
    24. Clock out the timesheet with PIN "<PIN: Luna>"

    Data:
    Technician: Luna
    Service / product: Manicure
    Payment type: Cash
    Reason: System Test, Mistake

    Expected, with the number of the step:
    [2] See the employee "Luna" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [5] See the selected "SERVICE" tab on the Home page
    [8] The TICKET_ADJUSTMENT page opens
    [8] See the "Ticket Adjustment" screen
    [8] See the text "TICKET" visible
    [9] See the current ticket in closed tickets
    [10] See the service "Manicure" in the cart
    [11] See the payment history "Cash" visible in payment tab
    [13] See the check icon
    [14] See a popup dialog containing the title "VOID ITEM"
    [16] Do NOT see the service "Manicure" in the cart
    [17] See a popup dialog with title "Confirm Save Ticket"
    [17] See a popup dialog with content "Are you sure you want to save this ticket?"
    [18] See the text "Please select a ticket." in the ticket adjustment screen
    [22] See a popup dialog with title "Confirm Void"
    [23] See the selected "SERVICE" tab on the Home page

  @ADJ-7 @todo
  Scenario: Void a sold gift card and check its history
    The ticket is paid again without the gift card and the card history is checked

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Mackenzie is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Mackenzie>" by UI
    3. Select the "Mackenzie" employee
    4. Add the "Acrylic removal" service to the cart
    5. Click on the total price of "Acrylic removal"
    6. Change price amount "26.7"
    7. Select the "GIFT CARD" category
    8. Add the "Gift card $50" service to the cart
    9. Enter the amount "0403"
    10. Click on the "OK" button in the popup dialog
    11. Click on the "ADD ON" button in the popup dialog
    12. Pay the exact amount by "Cash" (wait until the page is loaded)
    13. Click on the header menu
    14. Select the "Manager" label in the menu list
    15. Select the "Ticket Adjustment" label in the expanded list
    16. Search for the current ticket id
    17. Select the current ticket in closed tickets
    18. Select the service "Gift card $50 (0403)" in the cart
    19. Click on the action "VOID ITEM" button
    20. Select the reason "System Test"
    21. Click on the "OK" button
    22. Select the "PAYMENT" tab
    23. Remove the payment history "Cash"
    24. Click on the "PAY" button
    25. Click on the element with id "payment"
    26. Click on the "CONFIRM" button
    27. Click on the "SAVE" button in the popup dialog
    28. Go back to the HOME page
    29. Navigate to "Balance" on the navigation bar
    30. Search gift card "0403"
    31. Go back to the HOME page
    32. Clock out the timesheet with PIN "<PIN: Mackenzie>"

    Data:
    Technician: Mackenzie
    Service / product: Acrylic removal, Gift card $50
    Price: 26.7
    Payment type: Cash
    Gift card: 0403
    Reason: System Test
    Amount entered: 0403

    Expected, with the number of the step:
    [2] See the employee "Mackenzie" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "GIFT CARD" category
    [7] See the "Gift card $50" service
    [8] See a popup dialog with title "Activate Gift Card $50.00"
    [10] See the number card "0403" visible
    [11] See the cart showing 2 item added
    [11] See the service "Gift card $50 (0403)" in the cart
    [12] See the selected "SERVICE" tab on the Home page
    [15] The TICKET_ADJUSTMENT page opens
    [15] See the "Ticket Adjustment" screen
    [15] See the text "TICKET" visible
    [16] See the current ticket in closed tickets
    [17] See the service "Acrylic removal" in the cart
    [17] See the service "Gift card $50 (0403)" in the cart
    [18] See the check icon
    [19] See a popup dialog containing the title "VOID ITEM"
    [21] Do NOT see the service "Gift card $50 (0403)" in the cart
    [21] See the charge display "TOTAL$26.70"
    [22] See the payment history "Cash" visible in payment tab
    [24] See a popup dialog with title "PAYMENT TICKET"
    [25] See the payment history "Cash" visible in payment tab
    [25] See the payment history amount "$26.70" visible
    [26] See a popup dialog with title "Confirm Save Ticket"
    [27] See the text "Please select a ticket." in the ticket adjustment screen
    [29] The GIFT_CARD_BALANCE page opens
    [29] See the text "Gift Card / Loyalty Balance" visible
    [30] See the first type "ActivateAddOn" in the gift card detail list
    [30] See the first amount "$50.00" in the gift card detail list

  # Merged from:
  # - ADJ-8: Remove the tax and pay by gift card
  # - ADJ-9: Add the tax back and pay by gift card
  # Not now: our store has no tax (2027-01-02). See AND-90.
  @ADJ-8 @blocked
  Scenario: Adjust a ticket: remove the tax and add it back

    Part ADJ-8: Remove the tax and pay by gift card
    The tax becomes $0.00 and the ticket is paid again and saved

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Iris is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Iris>" by UI (wait until the page is loaded)
    3. Select the "Iris" employee
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Taxable" service to the cart
    6. Click on the "Pay" button
    7. Select the "Cash" payment type
    8. Click on the "Close Ticket" button in the popup dialog
    9. Click on the header menu
    10. Select the "Manager" label in the menu list
    11. Select the "Ticket Adjustment" label in the expanded list
    12. Search for the current ticket id
    13. Select the current ticket in closed tickets
    14. "Remove Tax" in ticket
    15. Select the "PAYMENT" tab
    16. Remove the payment history "Cash"
    17. Click on the "PAY" button
    18. Select the "Gift" payment type on the payment ticket dialog
    19. Fill the Gift card with "1111"
    20. Click on the "CHECK BALANCE" button
    21. Click on the element with id "payment"
    22. Adjust tip amount "10" in ticket adjustment
    23. Click on the "CONFIRM" button
    24. Click on the "SAVE" button in the popup dialog
    25. Go back to the HOME page
    26. Clock out the timesheet with PIN "<PIN: Iris>"

    Data:
    Technician: Iris
    Service / product: Taxable
    Tip: 10
    Payment type: Cash, Gift
    Gift card: 1111

    Expected, with the number of the step:
    [2] See the employee "Iris" in the employee list
    [3] See the "Ticket View" screen
    [5] See the cart showing 1 item added
    [5] See the tax amount non-zero
    [7] See a popup dialog with title "Change Due"
    [7] See a popup dialog with content "CHANGE$0.00"
    [8] See the selected "SERVICE" tab on the Home page
    [11] See the "Ticket Adjustment" screen
    [11] See the text "TICKET" visible
    [12] See the current ticket in closed tickets
    [13] See the service "Taxable" in the cart
    [13] See the tax amount non-zero
    [14] See the tax display "$0.00"
    [15] See the payment history "Cash" visible in payment tab
    [17] See a popup dialog with title "PAYMENT TICKET"
    [18] See the "ID GIFT CARD" name
    [21] See the payment history "Gift (1111)" visible in payment tab
    [23] See a popup dialog with title "Confirm Save Ticket"
    [24] See the text "Please select a ticket." in the ticket adjustment screen

    Part ADJ-9: Add the tax back and pay by gift card
    The tax is charged again and the ticket is paid again and saved

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Luna is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Luna>" by UI (wait until the page is loaded)
    3. Select the "Luna" employee
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Taxable 1" service to the cart
    6. "Remove Tax" in ticket
    7. Click on the "Pay" button
    8. Select the "Cash" payment type
    9. Click on the "Close Ticket" button in the popup dialog
    10. Click on the header menu
    11. Select the "Manager" label in the menu list
    12. Select the "Ticket Adjustment" label in the expanded list
    13. Search for the current ticket id
    14. Select the current ticket in closed tickets
    15. "Add Tax" in ticket
    16. Select the "PAYMENT" tab
    17. Remove the payment history "Cash"
    18. Click on the "PAY" button
    19. Select the "Gift" payment type on the payment ticket dialog
    20. Fill the Gift card with "1111"
    21. Click on the "CHECK BALANCE" button
    22. Click on the element with id "payment"
    23. Adjust tip amount "20" in ticket adjustment
    24. Click on the "CONFIRM" button
    25. Click on the "SAVE" button in the popup dialog
    26. Go back to the HOME page
    27. Clock out the timesheet with PIN "<PIN: Luna>"

    Data:
    Technician: Luna
    Service / product: Taxable 1
    Tip: 20
    Payment type: Cash, Gift
    Gift card: 1111

    Expected, with the number of the step:
    [2] See the employee "Luna" in the employee list
    [3] See the "Ticket View" screen
    [5] See the cart showing 1 item added
    [5] See the tax amount non-zero
    [6] See the tax display "$0.00"
    [8] See a popup dialog with title "Change Due"
    [8] See a popup dialog with content "CHANGE$0.00"
    [9] See the selected "SERVICE" tab on the Home page
    [12] See the "Ticket Adjustment" screen
    [12] See the text "TICKET" visible
    [13] See the current ticket in closed tickets
    [14] See the service "Taxable 1" in the cart
    [14] See the tax display "$0.00"
    [15] See the tax amount non-zero
    [16] See the payment history "Cash" visible in payment tab
    [18] See a popup dialog with title "PAYMENT TICKET"
    [19] See the "ID GIFT CARD" name
    [22] See the payment history "Gift (1111)" visible in payment tab
    [24] See a popup dialog with title "Confirm Save Ticket"
    [25] See the text "Please select a ticket." in the ticket adjustment screen
