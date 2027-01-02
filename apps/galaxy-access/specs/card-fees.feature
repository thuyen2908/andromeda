Feature: Card fees

  # Not now: the old test waits for the fix of a bug, and nobody has checked since (2027-01-02). See AND-90.
  @FEE-1 @blocked
  Scenario: No card fee on the sale of a gift card
    The card fee is taken on the service only

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Keelin is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Keelin>" by UI
    3. Select the "Keelin" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Gift card $100" service to the cart
    7. Enter the amount "0852"
    8. Click on the "OK" button in the popup dialog
    9. Click on the "ADD ON" button in the popup dialog
    10. Click on the "Pay" button
    11. Select the "Credit" payment type
    12. Fill the last 4 digits of card number "1234"
    13. Select the "VISA" on the menu
      Note: This issue is awaiting a fix
    14. Click on the "Close Ticket" button
    15. Clock out the timesheet with PIN "<PIN: Keelin>"

    Data:
    Technician: Keelin
    Service / product: Manicure, Gift card $100
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 0852
    Amount entered: 0852

    Expected, with the number of the step:
    [2] See the employee "Keelin" in the employee list
    [6] See a popup dialog with title "Activate Gift Card $100.00"
    [8] See the number card "0852" visible
    [9] See the service "Gift card $100 (0852)" in the cart
    [9] See the cart showing 2 item added
    [10] See the card price amount "$0.18/$106.18" visible
    [10] See the cash price amount "$106.00" visible
    [13] See the payment history "VISA (1234)$106.18" visible
    [14] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - FEE-2: Cash Discount: part cash, then card
  # - FEE-3: Cash Discount: part card, then cash
  # - FEE-4: Cash Discount: no fee on the tip
  @FEE-2 @todo
  Scenario: Cash Discount: part cash, part card, and a tip

    Part FEE-2: Cash Discount: part cash, then card
    The card pays the fee on the rest only

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Enter the amount "10"
    8. Select the "Cash" payment type
    9. Select the "Credit" payment type
    10. Fill the last 4 digits of card number "1234"
    11. Select the "VISA" on the menu
    12. Click on the "Close Ticket" button
    13. Select the "CLOSED TICKET" tab
    14. Search for the current ticket id
    15. Reopen to void the current ticket
    16. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Amount entered: 10

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [8] See the card price amount "$0.30/$10.30" visible
    [8] See the cash price amount "$10.00" visible
    [11] See the payment history "VISA (1234)$10.30" visible
    [12] See the selected "SERVICE" tab on the Home page
    [14] See the current ticket in closed tickets
    [15] See the selected "SERVICE" tab on the Home page

    Part FEE-3: Cash Discount: part card, then cash
    The rest paid by cash has no fee

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Enter the amount "10"
    8. Select the "Credit" payment type
    9. Fill the last 4 digits of card number "1234"
    10. Select the "VISA" on the menu
      Note: the card covered $10.00 of the cash price + CD 3% of it
    11. Enter the amount "10"
    12. Select the "Cash" payment type
    13. Click on the "Close Ticket" button in the popup dialog
    14. Select the "CLOSED TICKET" tab
    15. Search for the current ticket id
    16. Reopen to void the current ticket
    17. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Payment type: Credit, Cash
    Card last 4 digits: 1234
    Amount entered: 10

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [10] See the payment history "VISA (1234)$10.30" visible
    [10] See the cash price amount "$10.00" visible
    [12] See a popup dialog with title "Change Due"
    [12] See a popup dialog with content "CHANGE$0.00"
    [13] See the selected "SERVICE" tab on the Home page
    [15] See the current ticket in closed tickets
    [16] See the selected "SERVICE" tab on the Home page

    Part FEE-4: Cash Discount: no fee on the tip
    The tip of a card payment does not increase the fee

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Add tip amount "5"
    7. Click on the "Pay" button
      Note: CD 3% of the $20.00 service, not of the $5.00 tip
    8. Select the "Credit" payment type
    9. Fill the last 4 digits of card number "1234"
    10. Select the "VISA" on the menu
    11. Click on the "Close Ticket" button
    12. Select the "CLOSED TICKET" tab
    13. Search for the current ticket id
    14. Reopen to void the current ticket
    15. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Tip: 5
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [7] See the card price amount "$0.60/$25.60" visible
    [7] See the cash price amount "$25.00" visible
    [10] See the payment history "VISA (1234)$20.60 + $5.00" visible
    [11] See the selected "SERVICE" tab on the Home page
    [13] See the current ticket in closed tickets
    [14] See the selected "SERVICE" tab on the Home page

  @FEE-7 @todo
  Scenario: Cash Discount: fixed $1.00 fee
    A fixed fee is added to each card payment

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in
    - Setting: Cash Discount fee = fixed $1.00

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Select the "Credit" payment type
    8. Fill the last 4 digits of card number "1234"
    9. Select the "VISA" on the menu
    10. Click on the "Close Ticket" button
    11. Select the "CLOSED TICKET" tab
    12. Search for the current ticket id
    13. Reopen to void the current ticket
    14. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [6] See the card price amount "$1.00/$21.00" visible
    [6] See the cash price amount "$20.00" visible
    [9] See the payment history "VISA (1234)$21.00" visible
    [10] See the selected "SERVICE" tab on the Home page
    [12] See the current ticket in closed tickets
    [13] See the selected "SERVICE" tab on the Home page

  @FEE-8 @todo
  Scenario: Cash Discount OFF
    The card is charged the cash price

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Cash Discount = OFF

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Select the "Credit" payment type
    8. Fill the last 4 digits of card number "1234"
    9. Select the "VISA" on the menu
    10. Click on the "Close Ticket" button
    11. Select the "CLOSED TICKET" tab
    12. Search for the current ticket id
    13. Reopen to void the current ticket
    14. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [6] Do NOT see the card price amount
    [6] See the cash price amount "$20.00" visible
    [9] See the payment history "VISA (1234)$20.00" visible
    [10] See the selected "SERVICE" tab on the Home page
    [12] See the current ticket in closed tickets
    [13] See the selected "SERVICE" tab on the Home page

  @FEE-9 @todo
  Scenario: Cash Discount including gift cards
    The fee is also taken on the gift card

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in
    - Setting: Cash Discount fee also applies to gift cards = ON

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the "GIFT CARD" category
    5. Add the "Gift card $100" service to the cart
    6. Enter the amount "0853"
    7. Click on the "OK" button in the popup dialog
    8. Click on the "Pay" button
    9. Click on the "Cancel" button
    10. Click on the "Void Ticket" button
    11. Select the reason "Mistake"
    12. Click on the "confirm" button in the popup dialog
    13. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure, Gift card $100
    Reason: Mistake
    Amount entered: 0853

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [5] See a popup dialog with title "Activate Gift Card $100.00"
    [7] See the service "Gift card $100 (0853)" in the cart
    [7] See the cart showing 2 item added
    [8] See the card price amount "$3.18/$109.18" visible
    [8] See the cash price amount "$106.00" visible
    [11] See a popup dialog with title "Confirm Void"
    [12] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - FEE-10: Surcharge: fee and cash price on the payment screen
  # - FEE-11: Surcharge: pay a service and a product by Credit with a tip
  # - FEE-12: Surcharge: pay a service, a product and a gift card with a tip
  @FEE-10 @todo
  Scenario: Surcharge: pay

    Part FEE-10: Surcharge: fee and cash price on the payment screen
    A $6.00 ticket shows the surcharge and the cash price

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Surcharge
    - Technician Hanna is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Hanna>" by UI
    3. Select the "Hanna" employee
    4. Add the "Manicure" service to the cart
    5. Click on the "Pay" button
    6. Click on the "Cancel" button
    7. Click on the "Void Ticket" button
    8. Select the reason "Mistake"
    9. Click on the "confirm" button in the popup dialog
    10. Clock out the timesheet with PIN "<PIN: Hanna>"

    Data:
    Technician: Hanna
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] See the employee "Hanna" in the employee list
    [4] See the cart showing 1 item added
    [5] See the surcharge amount "$0.09/$6.09" visible
    [5] See the cash price amount "$6.00" visible
    [8] See a popup dialog with title "Confirm Void"
    [9] See the selected "SERVICE" tab on the Home page

    Part FEE-11: Surcharge: pay a service and a product by Credit with a tip
    The surcharge is included in the card payment

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Surcharge
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Dylan>" by UI
    3. Select the "Dylan" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add tip amount "10"
    8. Click on the "Pay" button
    9. Select the "Credit" payment type
    10. Fill the last 4 digits of card number "1234"
    11. Select the "VISA" on the menu
    12. Click on the "Close Ticket" button
    13. Select the "CLOSED TICKET" tab
    14. Search for the current ticket id
    15. Reopen to void the current ticket
    16. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure, Shampoo
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] See the employee "Dylan" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [6] See the cart showing 2 item added
    [8] See the surcharge amount "$0.84/$66.84" visible
    [8] See the cash price amount "$66.00" visible
    [11] See the payment history "VISA (1234)$56.84 + $10.00" visible
    [12] See the selected "SERVICE" tab on the Home page
    [14] See the current ticket in closed tickets
    [15] See the selected "SERVICE" tab on the Home page

    Part FEE-12: Surcharge: pay a service, a product and a gift card with a tip
    The amount charged to the card is right when a gift card is sold

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Surcharge
    - Technician Harry is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Harry>" by UI
    3. Select the "Harry" employee
    4. Add the "Manicure" service to the cart
    5. Select the "GIFT CARD" category
    6. Add the "Shampoo" service to the cart
    7. Add the "Gift card $100" service to the cart
    8. Enter the amount "2222"
    9. Click on the "OK" button in the popup dialog
    10. Click on the "ADD ON" button in the popup dialog
    11. Add tip amount "10"
    12. Click on the "Pay" button
    13. Select the "Credit" payment type
    14. Fill the last 4 digits of card number "1234"
    15. Select the "VISA" on the menu
    16. Click on the "Close Ticket" button
    17. Select the "CLOSED TICKET" tab
    18. Search for the current ticket id
    19. Reopen to void the current ticket
    20. Clock out the timesheet with PIN "<PIN: Harry>"

    Data:
    Technician: Harry
    Service / product: Manicure, Shampoo, Gift card $100
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Amount entered: 2222

    Expected, with the number of the step:
    [2] See the employee "Harry" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See a popup dialog with title "Activate Gift Card $100.00"
    [9] See the number card "2222" visible
    [10] See the service "Gift card $100 (2222)" in the cart
    [10] See the cart showing 3 item added
    [15] See the payment history "VISA (1234)$158.34 + $10.00" visible
    [16] See the selected "SERVICE" tab on the Home page
    [18] See the current ticket in closed tickets
    [19] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - FEE-13: Surcharge: reopen the ticket to adjust the tip
  # - FEE-14: Surcharge: check the ticket in Ticket Payments and on the receipt
  @FEE-13 @todo
  Scenario: Surcharge: adjust and check the reports

    Part FEE-13: Surcharge: reopen the ticket to adjust the tip
    The tip added after closing does not change the amount already charged

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Surcharge
    - Technician Laura is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Laura>" by UI (wait until the page is loaded)
    3. Select the "Laura" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "11.5"
    7. Click on the "Pay" button
    8. Select the "Credit" payment type
    9. Fill the last 4 digits of card number "1234"
    10. Select the "VISA" on the menu
    11. Click on the "Close Ticket" button
    12. Select the "CLOSED TICKET" tab
    13. Search for the current ticket id
    14. Reopen the current ticket
    15. Click on the "Pay" button
    16. Select the payment history "VISA (1234)$11.67"
    17. Click on the action button "Adjust Tip" of the opening dialog
    18. Enter the amount "10"
    19. Click on the "Adjust" button
    20. Click on the "Close Ticket" button
    21. Clock out the timesheet with PIN "<PIN: Laura>"

    Data:
    Technician: Laura
    Service / product: Manicure
    Price: 11.5
    Payment type: Credit
    Card last 4 digits: 1234
    Amount entered: 10

    Expected, with the number of the step:
    [2] See the employee "Laura" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the surcharge amount "$0.17/$11.67" visible
    [7] See the cash price amount "$11.50" visible
    [10] See the payment history "VISA (1234)$11.67" visible
    [11] See the selected "SERVICE" tab on the Home page
    [13] See the current ticket in closed tickets
    [14] See the "Ticket View" screen
    [14] See the user info "Laura" in the ticket
    [15] See the payment history "VISA (1234)$11.67" visible
    [16] See a popup dialog with title "CONFIRM ADJUST TIP "
    [19] See the payment history "VISA (1234)$11.67 + $10.00" visible
    [20] See the selected "SERVICE" tab on the Home page

    Part FEE-14: Surcharge: check the ticket in Ticket Payments and on the receipt
    Total sale, payment, surcharge, tip and tax are right in the report, Closed Ticket and receipt

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Surcharge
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
    14. Select the "Credit" payment type
    15. Fill the last 4 digits of card number "1234"
    16. Select the "VISA" on the menu
    17. Click on the "Close Ticket" button
    18. Open the TICKET_PAYMENTS page (wait until the page is loaded)
    19. Search for "Hilary" (wait until the page is loaded)
    20. Select the "PAYMENTS" tab
    21. Search for "Hilary" (wait until the page is loaded)
    22. Go back to the HOME page
    23. Select the "CLOSED TICKET" tab
    24. Search for the current ticket id
    25. Select the current ticket in closed tickets
    26. Reopen to void the current ticket
    27. Clock out the timesheet with PIN "<PIN: Hilary>"

    Data:
    Technician: Hilary
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 68.7
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Search value: Hilary
    Amount entered: 2222

    Expected, with the number of the step:
    [1] See the employee "Hilary" in the employee list
    [2] See the "Ticket View" screen
    [2] See the "Manicure" service
    [6] See a popup dialog with title "Activate Gift Card $100.00"
    [8] See the number card "2222" visible
    [9] See the service "Gift card $100 (2222)" in the cart
    [9] See the cart showing 3 item added
    [13] See the surcharge amount "$3.28/$231.98" visible
    [13] See the cash price amount "$228.70" visible
    [16] See the payment history "VISA (1234)$221.98 + $10.00" visible
    [17] See the selected "SERVICE" tab on the Home page
    [18] See the "Ticket Payments" screen
    [19] See the "Total Sale" has value "$218.70" in the ticket payment
    [19] See the "Payment" has value "$231.98" in the ticket payment
    [19] See the "Surcharge" has value "$3.28" in the ticket payment
    [19] See the "Card Fee" has value "$0.00" in the ticket payment
    [19] See the "Tip" has value "$10.00" in the ticket payment
    [19] See the "Tax" has value "$0.00" in the ticket payment
    [20] See the fist Payments table displayed correctly
    [21] See the "Surcharge" has value "$3.28" in the ticket payment
    [24] See the current ticket in closed tickets
    [25] See the date is today on the receipt
    [25] See the first ticket of surcharge "3.28"
    [25] See the SURCHARGE "3.28" on the receipt
    [26] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - FEE-15: Cash Discount: a cash payment pays the cash price
  # - FEE-5: Cash Discount: removing a cash payment restores the fee
  # - FEE-6: Cash Discount: card payment replaced by cash
  @FEE-15 @todo
  Scenario: Cash Discount: change the payment

    Part FEE-15: Cash Discount: a cash payment pays the cash price
    The payment screen shows the card and the cash price, and cash is charged without the fee

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Enter the amount "20"
    8. Select the "Cash" payment type
    9. Click on the "Close Ticket" button in the popup dialog
    10. Select the "CLOSED TICKET" tab
    11. Search for the current ticket id
    12. Reopen to void the current ticket
    13. Clock out the timesheet with PIN "<PIN: Dylan>"

    Expected, with the number of the step:
    [6] See the card price amount "$0.60/$20.60"
    [6] See the cash price amount "$20.00"
    [8] See a popup dialog with title "Change Due"
    [8] See a popup dialog with content "CHANGE$0.00"
    [9] See the selected "SERVICE" tab on the HOME page
    [11] See the current ticket in closed tickets
    [12] See the selected "SERVICE" tab on the HOME page

    Part FEE-5: Cash Discount: removing a cash payment restores the fee
    The fee is again taken on the whole amount

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Enter the amount "10"
    8. Select the "Cash" payment type
    9. Select the payment history "Cash $10.00"
    10. Click on the "Remove" button in the popup dialog
      Note: the whole $20.00 is due again: CD 3% of $20.00
    11. Select the "Credit" payment type
    12. Fill the last 4 digits of card number "1234"
    13. Select the "VISA" on the menu
    14. Click on the "Close Ticket" button
    15. Select the "CLOSED TICKET" tab
    16. Search for the current ticket id
    17. Reopen to void the current ticket
    18. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Payment type: Cash, Credit
    Card last 4 digits: 1234
    Amount entered: 10

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [8] See the payment history "Cash $10.00" visible
    [8] See the card price amount "$0.30/$10.30" visible
    [9] See a popup dialog with title "Cash  - $10.00"
    [10] See the card price amount "$0.60/$20.60" visible
    [10] See the cash price amount "$20.00" visible
    [13] See the payment history "VISA (1234)$20.60" visible
    [14] See the selected "SERVICE" tab on the Home page
    [16] See the current ticket in closed tickets
    [17] See the selected "SERVICE" tab on the Home page

    Part FEE-6: Cash Discount: card payment replaced by cash
    Voiding the card payment and paying cash drops the fee

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Card fee program = Cash Discount
    - Technician Dylan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Add the "Manicure" service to the cart
    4. Select the service "Manicure" in the cart
    5. Change price amount "20"
    6. Click on the "Pay" button
    7. Select the "Credit" payment type
    8. Fill the last 4 digits of card number "1234"
    9. Select the "VISA" on the menu
    10. Select the payment history "VISA (1234)$20.60"
    11. Click on the action button "Adjust Tip" of the opening dialog
      Note: the button text is "VOID" in the DOM (TicketFunsAdjust.jsx)
    12. Click on the "VOID" button
    13. Click on the "Remove" button in the popup dialog
      Note: nothing paid any more: back to the cash price, no fee for cash
    14. Enter the amount "20"
    15. Select the "Cash" payment type
    16. Click on the "Close Ticket" button in the popup dialog
    17. Select the "CLOSED TICKET" tab
    18. Search for the current ticket id
    19. Reopen to void the current ticket
    20. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Service / product: Manicure
    Price: 20
    Payment type: Credit, Cash
    Card last 4 digits: 1234
    Amount entered: 20

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [6] See the card price amount "$0.60/$20.60" visible
    [6] See the cash price amount "$20.00" visible
    [9] See the payment history "VISA (1234)$20.60" visible
    [10] See a popup dialog with title "CONFIRM ADJUST TIP "
    [12] See a popup dialog with title "VISA - $20.60"
    [12] See a popup dialog with content "Are you sure you want to remove this payment ?"
    [13] See the card price amount "$0.60/$20.60" visible
    [13] See the cash price amount "$20.00" visible
    [15] See a popup dialog with title "Change Due"
    [15] See a popup dialog with content "CHANGE$0.00"
    [16] See the selected "SERVICE" tab on the Home page
    [18] See the current ticket in closed tickets
    [19] See the selected "SERVICE" tab on the Home page
