Feature: Gift cards

  # Merged from:
  # - GC-1: Customer ticket is not duplicated in Loyalty history after a gift card payment
  # - GC-9: Gift card gets its money back when its payment is voided
  @GC-1 @todo
  Scenario: Money back on the card

    Part GC-1: Customer ticket is not duplicated in Loyalty history after a gift card payment
    The ticket paid by gift card appears once when the customer is searched

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Alan is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Alan>" by UI
    3. Select the "Alan" employee
    4. Add the phone number customer "0987654321"
    5. Add the "Manicure" service to the cart
    6. Select the "GIFT CARD" category
    7. Add the "Shampoo" service to the cart
    8. Add the "Gift card $100" service to the cart
    9. Enter the amount "2222"
    10. Click on the "OK" button in the popup dialog
    11. Click on the "ADD ON" button in the popup dialog
    12. Add tip amount "10"
    13. Click on the "Pay" button
    14. Click on the "CANCEL" button in the popup dialog
    15. Select the "Gift" payment type
    16. Fill the last 4 digits of card number "1111"
    17. Click on search
    18. Click on the "OK" button
    19. Click on the "Close Ticket" button
    20. Navigate to "Balance" on the navigation bar
    21. Click on the "LOYALTY" button
    22. Search gift card "0987654321" (wait until loading finishes)
    23. Go back to the HOME page
    24. Select the "CLOSED TICKET" tab
    25. Search for the current ticket id
    26. Reopen to void the current ticket
    27. Clock out the timesheet with PIN "<PIN: Alan>"

    Data:
    Technician: Alan
    Customer: 0987654321, Duplicate
    Service / product: Manicure, Shampoo, Gift card $100
    Tip: 10
    Payment type: Gift
    Card last 4 digits: 1111
    Gift card: 2222, 1111, 0987654321
    Amount entered: 2222

    Look twice. Expected, with the number of the step:
    [2] See the employee "Alan" in the employee list
    [3] See the "Ticket View" screen
    [4] See a new customer "Duplicate" on ticket
    [4] See the "Manicure" service
    [8] See a popup dialog with title "Activate Gift Card $100.00"
    [10] See the number card "2222" visible
    [11] See the service "Gift card $100 (2222)" in the cart
    [11] See the cart showing 3 item added
    [13] See a popup dialog with title "Reward"
    [18] See processing payment
    [18] See the payment history "Gift (1111)$156.00 + $10.00" visible
    [19] See the selected "SERVICE" tab on the Home page
    [20] The GIFT_CARD_BALANCE page opens
    [20] See the text "Gift Card / Loyalty Balance" visible
    [22] See the current ticket not duplicate
    [23] See the selected "SERVICE" tab on the Home page
    [25] See the current ticket in closed tickets
    [26] See the selected "SERVICE" tab on the Home page

    Part GC-9: Gift card gets its money back when its payment is voided
    The gift card payment is replaced by cash and the card history is checked

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Willow is clocked in

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Clock in the timesheet with PIN "<PIN: Willow>"
    3. Select the "Willow" employee
    4. Add the "Manicure" service to the cart
    5. Click on the total price of "Manicure"
    6. Change price amount "17.5"
    7. Click on the "Pay" button
    8. Select the "Gift" payment type
    9. Fill the last 4 digits of card number "1003"
    10. Click on search
    11. Click on the "OK" button
    12. Click on the "Close Ticket" button
    13. Select the "CLOSED TICKET" tab
    14. Search for the current ticket id
    15. Reopen the current ticket
    16. Click on the "Pay" button
    17. Select the payment history "Gift (1003)$17.50 "
    18. Click on the "VOID" button
    19. Click on the "Remove" button
    20. Click on the "Cancel" button
    21. Click on the total price of "Manicure"
    22. Change price amount "17.51"
    23. Click on the "Pay" button
    24. Select the "Cash" payment type
    25. Click on the "Close Ticket" button in the popup dialog
    26. Open the GIFT_CARD_BALANCE page
    27. Search gift card "1003"
    28. Go back to the HOME page
    29. Clock out the timesheet with PIN "<PIN: Willow>"

    Data:
    Technician: Willow
    Service / product: Manicure
    Price: 17.5, 17.51
    Payment type: Gift, Cash
    Card last 4 digits: 1003
    Gift card: 1003

    Expected, with the number of the step:
    [2] See the employee "Willow" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [11] See processing payment
    [11] See the payment Gift history "Gift (1003) $17.50" visible
    [12] See the selected "SERVICE" tab on the Home page
    [14] See the current ticket in closed tickets
    [15] See the "Ticket View" screen
    [15] See the user info "Willow" in the ticket
    [16] See the payment history "Gift (1003)$17.50 " visible
    [18] See a popup dialog with title "Gift  - $17.50"
    [24] See a popup dialog with title "Change Due"
    [25] See the selected "SERVICE" tab on the Home page
    [27] See the first type "ActivateNew" in the gift card detail list
    [27] See the first amount "$100.00" in the gift card detail list

  # Merged from:
  # - GC-2: Pay by gift card and check the Redeem history
  # - GC-3: Sell a gift card with ADD ON
  # - GC-4: Sell a gift card with REWRITE
  # - GC-10: Search a gift card balance
  # - GC-11: Adjust a gift card balance
  @GC-2 @todo
  Scenario: Life of a gift card

    Part GC-2: Pay by gift card and check the Redeem history
    The amount paid is taken from the balance of the card

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Emma is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Emma>" by UI
    3. Select the "Emma" employee
    4. Add the "Manicure" service to the cart
    5. Click on the "Pay" button
    6. Select the "Gift" payment type
    7. Fill the last 4 digits of card number "1403"
    8. Click on search (wait until the page is loaded)
    9. Click on the "OK" button (wait until the page is loaded)
    10. Click on the "Close Ticket" button
    11. Open the GIFT_CARD_BALANCE page
    12. Enter the amount "1403"
    13. Click on the "SEARCH" button (wait until the page is loaded)
    14. Go back to the HOME page
    15. Clock out the timesheet with PIN "<PIN: Emma>"

    Data:
    Technician: Emma
    Service / product: Manicure
    Payment type: Gift
    Card last 4 digits: 1403
    Gift card: 1403
    Amount entered: 1403

    Expected, with the number of the step:
    [2] See the employee "Emma" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [9] See the payment Gift history "Gift (1403) $6.00" visible
    [10] See the selected "SERVICE" tab on the Home page
    [13] See the first date is today in the gift card detail list
    [13] See the first type "Redeem" in the gift card detail list
    [13] See the first amount "($6.00)" in the gift card detail list

    Part GC-3: Sell a gift card with ADD ON
    The amount is added to the card and the history shows ActivateAddOn

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tom is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Tom>" by UI
    3. Select the "Tom" employee
    4. Select the "GIFT CARD" category
    5. Add the "Gift card $100" service to the cart
    6. Enter the amount "1234"
    7. Click on the "OK" button in the popup dialog
    8. Click on the "ADD ON" button in the popup dialog
    9. Pay the exact amount by "Cash"
    10. Clock out the timesheet with PIN "<PIN: Tom>" (wait until the page is loaded)
    11. Navigate to "Balance" on the navigation bar
    12. Enter the amount "1234"
    13. Click on the "SEARCH" button (wait until the page is loaded)

    Data:
    Technician: Tom
    Service / product: Gift card $100
    Payment type: Cash
    Gift card: 1234
    Amount entered: 1234

    Expected, with the number of the step:
    [2] See the employee "Tom" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "GIFT CARD" category
    [4] See the "Gift card $100" service
    [5] See a popup dialog with title "Activate Gift Card $100.00"
    [7] See the number card "1234" visible
    [8] See the cart showing 1 item added
    [8] See the service "Gift card $100 (1234)" in the cart
    [9] See the selected "SERVICE" tab on the Home page
    [11] The GIFT_CARD_BALANCE page opens
    [11] See the text "Gift Card / Loyalty Balance" visible
    [13] See the text "Activity History" visible
    [13] See the first date is today in the gift card detail list
    [13] See the first type "ActivateAddOn" in the gift card detail list
    [13] See the first amount "$100.00" in the gift card detail list

    Part GC-4: Sell a gift card with REWRITE
    The amount replaces the balance and the history shows Overwrite

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Sandy is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Sandy>" by UI (wait until the page is loaded)
    3. Select the "Sandy" employee
    4. Select the "GIFT CARD" category
    5. Add the "Gift card $100" service to the cart
    6. Enter the amount "3698"
    7. Click on the "OK" button in the popup dialog
    8. Click on the "REWRITE" button in the popup dialog
    9. Pay the exact amount by "Cash" (wait until the page is loaded)
    10. Navigate to "Balance" on the navigation bar
    11. Enter the amount "3698"
    12. Click on the "SEARCH" button
    13. Go back to the HOME page
    14. Clock out the timesheet with PIN "<PIN: Sandy>"

    Data:
    Technician: Sandy
    Service / product: Gift card $100
    Payment type: Cash
    Gift card: 3698
    Amount entered: 3698

    Expected, with the number of the step:
    [2] See the employee "Sandy" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "GIFT CARD" category
    [4] See the "Gift card $100" service
    [5] See a popup dialog with title "Activate Gift Card $100.00"
    [7] See the number card "3698" visible
    [8] See the cart showing 1 item added
    [8] See the service "Gift card $100 (3698)" in the cart
    [9] See the selected "SERVICE" tab on the Home page
    [10] The GIFT_CARD_BALANCE page opens
    [10] See the text "Gift Card / Loyalty Balance" visible
    [12] See the first amount "$100.00" in the gift card activity history
    [12] See the text "Activity History" visible
    [12] See the first date is today in the gift card detail list
    [12] See the first type "Overwrite" in the gift card detail list

    Part GC-10: Search a gift card balance
    The balance screen shows the dates, amounts and balance of a card

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Search gift card "1234" (wait until loading finishes)
    4. Click on the reset key
    5. Enter the amount "4321"
    6. Click on the "SEARCH" button (wait until loading finishes)

    Data:
    Gift card: 1234
    Amount entered: 4321

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [3] See the text "ACTIVATED DATE" visible
    [3] See the text "ORIGINAL VALUE" visible
    [3] See the text "LAST REDEEMED DATE" visible
    [3] See the text "LAST REDEEMED AMT" visible
    [3] See the text "BALANCE" visible
    [6] See the text "ACTIVATED DATE" visible

    Part GC-11: Adjust a gift card balance
    The manual adjustment is recorded in the card history

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "Balance" on the navigation bar
    3. Enter the amount "1234"
    4. Click on the "SEARCH" button (wait until the page is loaded)
    5. Click on the queue "+$/PTS" button
    6. Enter the amount "50" on the second numpad
    7. Click on the "OK" button in the popup dialog
    8. Click on the "OK" button in the popup dialog (wait until the page is loaded)

    Data:
    Amount entered: 1234, 50

    Expected, with the number of the step:
    [2] See the "Gift Card / Loyalty Balance" screen
    [5] See a popup dialog with title "Enter Amount"
    [7] See a second popup dialog with title "Enter Reason"
    [8] See the first type "PosManualAdjust" in the gift card detail list

  # Merged from:
  # - GC-5: Payment cannot exceed the gift card balance
  # - GC-6: Pay with two gift cards and check both histories
  @GC-5 @todo
  Scenario: Not enough money on the card, and two cards

    Part GC-5: Payment cannot exceed the gift card balance
    The card pays its balance, a second use is refused and the rest is paid by cash

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Aubrey is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Aubrey>" by UI
    3. Select the "Aubrey" employee
    4. Select the "GIFT CARD" category
    5. Add the "Gift card $100" service to the cart
    6. Enter the amount "2020"
    7. Click on the "OK" button in the popup dialog
    8. Click on the "REWRITE" button in the popup dialog if it appears
    9. Pay the exact amount by "Cash"
    10. Select the "Aubrey" employee
    11. Add the "Manicure" service to the cart
    12. Select the service "Manicure" in the cart
    13. Change price amount "135.71"
    14. Click on the "Pay" button
    15. Enter the amount "10020"
    16. Select the "Gift" payment type
    17. Enter the amount "2020"
    18. Click on search (wait until the page is loaded)
    19. Click on the "OK" button
    20. Select the "Gift" payment type
    21. Enter the amount "2020"
    22. Click on search (wait until the page is loaded)
    23. Click on the "OK" button
    24. Click on the "Cancel" button (wait until the page is loaded)
    25. Select the "Cash" payment type
    26. Click on the "Close Ticket" button in the popup dialog
    27. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    28. Search for the current ticket id
    29. Reopen to void the current ticket
    30. Clock out the timesheet with PIN "<PIN: Aubrey>"

    Data:
    Technician: Aubrey
    Service / product: Gift card $100, Manicure
    Price: 135.71
    Payment type: Cash, Gift
    Gift card: 2020
    Amount entered: 2020, 10020

    Expected, with the number of the step:
    [2] See the employee "Aubrey" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "GIFT CARD" category
    [4] See the "Gift card $100" service
    [5] See a popup dialog with title "Activate Gift Card $100.00"
    [7] See the number card "2020" visible
    [8] See the service "Gift card $100 (2020)" in the cart
    [9] See the selected "SERVICE" tab on the Home page
    [10] See the "Ticket View" screen
    [10] See the "Manicure" service
    [11] See the cart showing 1 item added
    [18] See the gift card balance "$100.00" visible
    [19] See processing payment
    [19] See the payment Gift history "Gift (2020) $100.00" visible
    [22] See the gift card lookup result
    [23] See the toast message "Gift Card #2020 does not have enough funds to pay." visible
    [25] See a popup dialog with title "Change Due"
    [25] See a popup dialog with content "CHANGE$0.00"
    [26] See the selected "SERVICE" tab on the Home page
    [28] See the current ticket in closed tickets
    [29] See the selected "SERVICE" tab on the Home page

    Part GC-6: Pay with two gift cards and check both histories
    Each card shows the amount it paid
    Note: Not clear in the old text. The second card is "01578" in step 14 and "8" in step 20. Find out which card the old test meant.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Hung is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Hung>" by UI (wait until the page is loaded)
    3. Select the "Hung" employee
    4. Add the "Pedicure" service to the cart
    5. Click on the total price of "Pedicure"
    6. Change price amount "45.8"
    7. Click on the "Pay" button
    8. Enter the amount "10"
    9. Select the "Gift" payment type
    10. Fill the last 4 digits of card number "0157"
    11. Click on search (wait until the page is loaded)
    12. Click on the "OK" button
    13. Select the "Gift" payment type
    14. Fill the last 4 digits of card number "01578"
    15. Click on search (wait until the page is loaded)
    16. Click on the "OK" button
    17. Click on the "Close Ticket" button
    18. Navigate to "Balance" on the navigation bar
    19. Search gift card "0157"
    20. Search gift card "8"
    21. Go back to the HOME page
    22. Select the "CLOSED TICKET" tab
    23. Search for the current ticket id
    24. Reopen to void the current ticket (wait 1s)
    25. Select the "CLOSED TICKET" tab
    26. Search for the current ticket id
    27. Select the current ticket in closed tickets
    28. Click the Delete ticket button
    29. Click on the "confirm" button in the popup dialog
    30. Clock out the timesheet with PIN "<PIN: Hung>"

    Data:
    Technician: Hung
    Service / product: Pedicure
    Price: 45.8
    Payment type: Gift
    Card last 4 digits: 0157
    Gift card: 0157, 8
    Amount entered: 10

    Expected, with the number of the step:
    [2] See the employee "Hung" in the employee list
    [3] See the "Ticket View" screen
    [4] See the cart showing 1 item added
    [12] See processing payment
    [12] See the payment history "Gift (0157)$10.00 " visible
    [16] See processing payment
    [17] See the selected "SERVICE" tab on the Home page
    [18] The GIFT_CARD_BALANCE page opens
    [18] See the text "Gift Card / Loyalty Balance" visible
    [19] See the first date is today in the gift card detail list
    [19] See the first type "Redeem" in the gift card detail list
    [19] See the first amount "($10.00)" in the gift card detail list
    [20] See the first date is today in the gift card detail list
    [20] See the first type "Redeem" in the gift card detail list
    [20] See the first amount "($35.80)" in the gift card detail list
    [21] See the selected "SERVICE" tab on the Home page
    [23] See the current ticket in closed tickets
    [24] The HOME page opens
    [26] See the current ticket in closed tickets
    [28] See a popup dialog with title 'Confirm Delete'

  # Merged from:
  # - GC-7: Void a ticket that sold a gift card with ADD ON
  # - GC-8: New gift card no longer exists after its item is voided
  # - GC-13: Gift card does not exist after its sale was voided
  @GC-7 @todo
  Scenario: Void the sale of a gift card

    Part GC-7: Void a ticket that sold a gift card with ADD ON
    The add-on is recorded, then the ticket is voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Isabella is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Isabella>" by UI (wait until the page is loaded)
    3. Select the "Isabella" employee
    4. Add the "Acrylic removal" service to the cart
    5. Select the service "Acrylic removal" in the cart
    6. Change price amount "27.5"
    7. Select the "GIFT CARD" category
    8. Add the "Gift card $50" service to the cart
    9. Enter the amount "1703"
    10. Click on the "OK" button in the popup dialog
    11. Click on the "ADD ON" button in the popup dialog
    12. Pay the exact amount by "Cash"
    13. Open the GIFT_CARD_BALANCE page
    14. Search gift card "1703"
    15. Go back to the HOME page
    16. Select the "CLOSED TICKET" tab
    17. Search for the current ticket id
    18. Reopen to void the current ticket
    19. Clock out the timesheet with PIN "<PIN: Isabella>"

    Data:
    Technician: Isabella
    Service / product: Acrylic removal, Gift card $50
    Price: 27.5
    Payment type: Cash
    Gift card: 1703
    Amount entered: 1703

    Expected, with the number of the step:
    [2] See the employee "Isabella" in the employee list
    [3] See the "Ticket View" screen
    [7] See the "Gift card $50" service
    [8] See a popup dialog with title "Activate Gift Card $50.00"
    [11] See the cart showing 2 item added
    [11] See the service "Gift card $50 (1703)" in the cart
    [12] See the selected "SERVICE" tab on the Home page
    [14] See the first type "ActivateAddOn" in the gift card detail list
    [14] See the first amount "$50.00" in the gift card detail list
    [17] See the current ticket in closed tickets
    [18] See the selected "SERVICE" tab on the Home page

    Part GC-8: New gift card no longer exists after its item is voided
    The card sold on the ticket must be activated again when searched

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Alexis is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Alexis>" by UI (wait until the page is loaded)
    3. Select the "Alexis" employee
    4. Add the "Acrylic removal" service to the cart
    5. Select the service "Acrylic removal" in the cart
    6. Change price amount "25.7"
    7. Select the "GIFT CARD" category
    8. Add the "Gift card $50" service to the cart
    9. Enter the amount "4912"
    10. Click on the "OK" button in the popup dialog
    11. Pay the exact amount by "Cash"
    12. Select the "CLOSED TICKET" tab
    13. Search for the current ticket id
    14. Reopen the current ticket
    15. Select the service "Gift card $50 (4912)" in the cart
    16. Select the "VOID ITEM" on the menu
    17. Select the reason "Wrong Item"
    18. Click on the "Pay" button
    19. Select the payment history "Cash $75.70 "
    20. Click on the "Remove" button in the popup dialog
    21. Select the "Cash" payment type
    22. Click on the "Close Ticket" button in the popup dialog
    23. Clock out the timesheet with PIN "<PIN: Alexis>"
    24. Navigate to "Balance" on the navigation bar
    25. Search gift card "4912"

    Data:
    Technician: Alexis
    Service / product: Acrylic removal, Gift card $50
    Price: 25.7
    Payment type: Cash
    Gift card: 4912
    Reason: Wrong Item
    Amount entered: 4912

    Expected, with the number of the step:
    [2] See the employee "Alexis" in the employee list
    [3] See the "Ticket View" screen
    [4] See the service "Acrylic removal" in the cart
    [7] See the "Gift card $50" service
    [8] See a popup dialog with title "Activate Gift Card $50.00"
    [10] See the cart showing 2 item added
    [10] See the service "Gift card $50 (4912)" in the cart
    [11] See the selected "SERVICE" tab on the Home page
    [13] See the current ticket in closed tickets
    [14] See the "Ticket View" screen
    [14] See the user info "Alexis" in the ticket
    [17] Do NOT see the service "Gift card $50 (4912)" in the cart
    [17] See the cart showing 1 item added
    [18] See the payment history "Cash $75.70 " visible
    [19] See a popup dialog with title "Cash  - $75.70"
    [21] See a popup dialog with title "Change Due"
    [21] See a popup dialog with content "CHANGE$0.00"
    [22] See the selected "SERVICE" tab on the Home page
    [24] See the "Gift Card / Loyalty Balance" screen
    [25] See a popup dialog containing the title "ACTIVATE GIFT CARD"
    [25] See a popup dialog with content "Do you want to activate gift card #4912"

    Part GC-13: Gift card does not exist after its sale was voided
    A gift card sold on a voided ticket cannot be found
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Leon>"
    3. Select the "Leon" employee
    4. Select the "GIFT CARD" category
    5. Add the "Gift Card $199.50" service to the cart
    6. Enter a new gift card number and click on "OK"
    7. Click on the "PAY" button and confirm the payment
    8. Reopen the ticket in CLOSED TICKET to void it
    9. Clock out the timesheet with PIN "<PIN: Leon>"
    10. Search for the number on the gift card balance page

    Expected, with the number of the step:
    [5] See a popup dialog with title "Activate Gift Card $199.50"
    [6] See the gift card with its number in the cart
    [7] See a popup dialog with title "Close Ticket" and content "CHANGE$0.00OK"
    [8] The HOME page opens
    [10] See the message "Can't find gift card."

  # Merged from:
  # - GC-12: Gift card balance after reopening a ticket to adjust the tip
  # - GC-14: Gift card balance after a higher tip in Adjust Tip
  @GC-12 @todo
  Scenario: Higher tip on a gift card

    Part GC-12: Gift card balance after reopening a ticket to adjust the tip
    The balance follows the new tip
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available
    - A gift card with enough balance exists

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: thanh>"
    3. Select the "thanh" employee
    4. Add the "Manicure" service to the cart and change its price to "12"
    5. Click on the "PAY" button
    6. Pay $12.00 with the gift card
    7. Reopen the ticket in CLOSED TICKET
    8. Click on the "PAY" button
    9. Adjust the tip to "10"
    10. Click on the "CLOSE TICKET" button
    11. Search for the gift card on the gift card balance page
    12. Clock out the timesheet with PIN "<PIN: thanh>"

    Expected, with the number of the step:
    [6] The HOME page opens
    [7] See the "Ticket View" screen with the technician "thanh"
    [8] See the gift card in "PAYMENT HISTORY"
    [10] The HOME page opens
    [11] See a "Redeem" of today with the amount "($22.00)" first in the list

    Part GC-14: Gift card balance after a higher tip in Adjust Tip
    The higher tip is taken from the gift card
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available
    - A gift card with enough balance exists

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Camellia>"
    3. Select the "Camellia" employee
    4. Add the "Manicure" service, change its price to "17.5" and add a tip of "6"
    5. Click on the "PAY" button
    6. Pay $23.50 with the gift card
    7. Reopen the ticket in CLOSED TICKET
    8. Click on the "PAY" button
    9. Adjust the tip to "10"
    10. Click on the "CLOSE TICKET" button
    11. Search for the gift card on the gift card balance page
    12. Clock out the timesheet with PIN "<PIN: Camellia>"

    Expected, with the number of the step:
    [6] The HOME page opens
    [7] See the "Ticket View" screen with the technician "Camellia"
    [8] See the gift card in "PAYMENT HISTORY" with "$17.50 + $6.00"
    [10] The HOME page opens
    [11] See a "Redeem" of today with the amount "($27.50)" first in the list
