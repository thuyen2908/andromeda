Feature: Membership

  @MEM-1 @todo
  Scenario: Sell and renew membership cards with every sale guard, then void the sale
    A new Silver card and a Bronze renewal follow the sale rules and are cancelled with the ticket
    Note: The network goes off in step 10.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in
    - One of the fixed members owns these membership cards with every use left
      - name / phone / Bronze / Silver
      - Membership / 0000099669 / 00002299 / 00005599
      - Membership 2 / 0000099668 / 00002298 / 00005598
      - Membership 3 / 0000099667 / 00002297 / 00005597

    Steps:
    1. Open the HOME page
    2. Open the membership tab of the customer "current customer"
    3. Remember the expire date of the membership card "BRONZE_CARD"
    4. Open the HOME page
    5. Select the "Tin Tin" employee
    6. Remember the current ticket as "SALE_TICKET"
    7. Select the "Membership" category
    8. Select the "Silver" membership program
    9. Add the phone number customer "current customer" and wait for the membership data
    10. Go offline
    11. Select the "Silver" membership program
    12. Go back online
      Note: the customer already owns Silver "SILVER_CARD" -> "Add New Membership"
    13. Select the "Silver" membership program for a new card
    14. Select the "Yearly" billing cycle in the membership dialog
    15. Select the "Monthly" billing cycle in the membership dialog
    16. Enter the membership card number "BRONZE_CARD"
    17. Click on the "OK" button in the popup dialog
    18. Click on the "CANCEL" button in the popup dialog
    19. Select the "Silver" membership program for a new card
    20. Enter a new membership card number "SILVER_NEW" starting with "0000"
    21. Confirm the membership "Activate"
    22. Select the "Silver" membership program for a new card
    23. Enter the membership card number "SILVER_NEW"
    24. Click on the "OK" button in the popup dialog
    25. Click on the "CANCEL" button in the popup dialog
    26. Renew the "Monthly" membership card "BRONZE_CARD" of "Bronze"
      Note: not in Bronze / Silver -> full price: Silver 20 + Bronze renew 10 + 29 + 23.50
    27. Select the "FULL SET & FILL IN" category
    28. Add the "Gel polish" service to the cart
    29. Add the "Fill gel" service to the cart
    30. Click on the "Pay" button
    31. Select the "Credit" payment type
    32. Fill the last 4 digits of card number "1234"
    33. Select the "VISA" on the menu
    34. Click on the "Close Ticket" button
      Note: the new card is active only now that the ticket is closed, the renewal adds 1 month
    35. Open the MEMBERSHIP_LOG page
    36. Search the membership card "SILVER_NEW"
    37. Open the membership tab of the customer "current customer"
      Note: clean up: the new card is voided with its sale, Bronze gets its old expire date back
    38. Void the ticket "SALE_TICKET" in closed tickets
    39. Open the membership tab of the customer "current customer"
    40. Open the HOME page
    41. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Gel polish, Fill gel
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [2] The membership card "BRONZE_CARD" of the customer "current customer" should be "Active"
    [4] See the employee "Tin Tin" in the employee list
    [5] See the "Ticket View" screen
    [8] See the toast message "Please select a customer before adding a membership." visible
    [11] See the toast message "You need an internet connection to sell a membership." visible
    [13] See the membership dialog "Activate Silver" with "Monthly" fee "$20.00" expiring in 1 month
    [14] See the membership dialog "Activate Silver" with "Yearly" fee "$200.00" expiring in 12 months
    [17] See the toast message "Card #<card> belongs to another membership program." for the membership card "BRONZE_CARD"
    [21] See the membership "Silver" card "SILVER_NEW" in the cart
    [24] See the toast message "This membership card is already added to this ticket." visible
    [26] See the membership "Bronze" card "BRONZE_CARD" in the cart
    [29] See the ticket total "$82.50"
    [33] See the payment history "VISA (1234)" with the card price of "$82.50"
    [34] See the selected "SERVICE" tab on the Home page
    [36] See the membership card "SILVER_NEW" of "Silver" expiring in 1 month in the Membership Log
    [37] The membership card "SILVER_NEW" of the customer "current customer" should be "Active"
    [37] The membership card "BRONZE_CARD" of the customer "current customer" should expire 1 month after the remembered date
    [39] The membership card "SILVER_NEW" of the customer "current customer" should be "Inactive"
    [39] The membership card "BRONZE_CARD" of the customer "current customer" should expire 0 months after the remembered date

  @MEM-2 @todo
  Scenario: Pick one of several cards
    Bronze discount limits and Silver free services are applied according to the card picked

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in
    - One of the fixed members owns these membership cards with every use left
      - name / phone / Bronze / Silver
      - Membership / 0000099669 / 00002299 / 00005599
      - Membership 2 / 0000099668 / 00002298 / 00005598
      - Membership 3 / 0000099667 / 00002297 / 00005597

    Steps:
    1. Open the HOME page
      Note: Bronze: services first, customer after -> SELECT MEMBERSHIP (2 cards)
    2. Select the "Tin Tin" employee
    3. Remember the current ticket as "BRONZE_TICKET"
    4. Add the "Cut cuticle" service to the cart
    5. Add the "Cut cuticle" service to the cart
    6. Add the "Cut cuticle" service to the cart
    7. Add the "Manicure" service to the cart
    8. Add the "Manicure" service to the cart
    9. Add the "Pedicure" service to the cart
    10. Select the "FULL SET & FILL IN" category
    11. Add the "Gel polish" service to the cart
    12. Add the phone number customer "current customer" and wait for the membership data
    13. Apply the benefits of the membership card "BRONZE_CARD"
      Note: Cut cuticle 9 + 9 + 10 | Manicure 5.40 + 6 | Pedicure 8 (Silver benefit, other card) | Gel polish 29
    14. Click on the "Pay" button
    15. Select the "Credit" payment type
    16. Fill the last 4 digits of card number "1234"
    17. Select the "VISA" on the menu
    18. Click on the "Close Ticket" button
      Note: the server counted the Bronze uses before the member's next ticket
    19. Open the membership tab of the customer "current customer"
      Note: Silver: customer first, services after -> panel on the first benefit service
    20. Open the HOME page
    21. Select the "Tin Tin" employee
    22. Remember the current ticket as "SILVER_TICKET"
    23. Add the phone number customer "current customer" and wait for the membership data
    24. Add the "Cut cuticle" service to the cart
    25. Apply the benefits of the membership card "SILVER_CARD"
    26. Add the "Cut cuticle" service to the cart
    27. Add the "Pedicure" service to the cart
    28. Add the "Pedicure" service to the cart
    29. Add the "Manicure" service to the cart
      Note: Cut cuticle 0 + 10 | Pedicure 0 + 8 | Manicure 6 (Bronze benefit, other card)
    30. Click on the "Pay" button
    31. Select the "Credit" payment type
    32. Fill the last 4 digits of card number "1234"
    33. Select the "VISA" on the menu
    34. Click on the "Close Ticket" button
      Note: each card used only its own quota
    35. Open the membership tab of the customer "current customer"
      Note: voiding gives the uses back, one ticket at a time (when the server does not, the next run resets
      Note: the fixed cards with "Adjust Remain" in the Membership Log before using them)
    36. Void the ticket "SILVER_TICKET" in closed tickets
    37. Open the membership tab of the customer "current customer"
    38. Void the ticket "BRONZE_TICKET" in closed tickets
    39. Open the membership tab of the customer "current customer"
    40. Open the HOME page
    41. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Cut cuticle, Manicure, Pedicure, Gel polish
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Tin Tin" in the employee list
    [2] See the "Ticket View" screen
    [12] See the membership card "BRONZE_CARD" offering "Cut cuticle" "10%" with "Remain: 2/2"
    [12] See the membership card "BRONZE_CARD" offering "Manicure" "10%" with "Remain: 1/1"
    [12] See the membership card "SILVER_CARD" offering "Cut cuticle" "Free" with "Remain: 1/1"
    [12] See the membership card "SILVER_CARD" offering "Pedicure" "Free" with "Remain: 1/1"
    [13] See the ticket total "$76.40"
    [17] See the payment history "VISA (1234)" with the card price of "$76.40"
    [18] See the selected "SERVICE" tab on the Home page
    [19] The membership card "BRONZE_CARD" of the customer "current customer" should have these remaining uses
    [19] | Cut cuticle | 0/2 |
    [19] | Manicure    | 0/1 |
    [19] The membership card "BRONZE_CARD" should show the activity "RedeemDiscount" for the ticket "BRONZE_TICKET"
    [20] See the employee "Tin Tin" in the employee list
    [21] See the "Ticket View" screen
    [26] See the toast message "Cut cuticle quantity exceeds the remaining membership uses (0 left)." visible
    [29] See the ticket total "$24.00"
    [33] See the payment history "VISA (1234)" with the card price of "$24.00"
    [34] See the selected "SERVICE" tab on the Home page
    [35] The membership card "SILVER_CARD" of the customer "current customer" should have these remaining uses
    [35] | Cut cuticle | 0/1 |
    [35] | Pedicure    | 0/1 |
    [35] The membership card "SILVER_CARD" should show the activity "RedeemFree" for the ticket "SILVER_TICKET"
    [35] The membership card "BRONZE_CARD" of the customer "current customer" should have these remaining uses
    [35] | Cut cuticle | 0/2 |
    [35] | Manicure    | 0/1 |
    [37] Voiding the ticket "SILVER_TICKET" should give back the uses of the membership card "SILVER_CARD" of the customer "current customer"
    [37] | Cut cuticle | 1/1 |
    [37] | Pedicure    | 1/1 |
    [39] Voiding the ticket "BRONZE_TICKET" should give back the uses of the membership card "BRONZE_CARD" of the customer "current customer"
    [39] | Cut cuticle | 2/2 |
    [39] | Manicure    | 1/1 |

  @MEM-3 @todo
  Scenario: Gold: birthday reward first, then monthly free services
    The birthday reward is used once before the monthly services

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in
    - One of the fixed members owns these membership cards with every use left
      - name / phone / Bronze
      - Membership / 0000099669 / 00002299
      - Membership 2 / 0000099668 / 00002298
      - Membership 3 / 0000099667 / 00002297

    Steps:
    1. Open the HOME page
      Note: sell Gold to a new customer born today (the birthday reward needs a DOB)
    2. Select the "Tin Tin" employee
    3. Remember the current ticket as "GOLD_SALE"
    4. Click on the Select customer
    5. Click on the "Click Here To Add Customers" button
    6. Create a unique membership customer with prefix "Mbs Gold" born today
    7. Select the "Membership" category
      Note: a card of another customer cannot be sold again
    8. Select the "Gold" membership program for a new card
    9. Enter the membership card number "BRONZE_CARD"
    10. Click on the "OK" button in the popup dialog
    11. Click on the "CANCEL" button in the popup dialog
    12. Select the "Gold" membership program for a new card
    13. Enter a new membership card number "GOLD_CARD" starting with "0000"
    14. Confirm the membership "Activate"
    15. Select the "MANI & PEDI" category
    16. Add the "Acrylic removal" service to the cart
      Note: benefits never apply on the ticket that sells the card: Gold 30 + Acrylic removal 30
    17. Click on the "Pay" button
    18. Select the "Credit" payment type
    19. Fill the last 4 digits of card number "1234"
    20. Select the "VISA" on the menu
    21. Click on the "Close Ticket" button
      Note: use it (single card -> applied automatically)
    22. Select the "Tin Tin" employee
    23. Remember the current ticket as "GOLD_USE"
    24. Add the current membership customer to the ticket
    25. Add the "Acrylic removal" service to the cart
    26. Add the "Acrylic removal" service to the cart
    27. Add the "Gel removal" service to the cart
    28. Add the "Pedicure" service to the cart
    29. Select the "FULL SET & FILL IN" category
    30. Add the "Gel polish" service to the cart
    31. Add the "Gel polish" service to the cart
    32. Add the "Fill gel" service to the cart
    33. Add the "Fill gel" service to the cart
    34. Add the "Fill gel" service to the cart
      Note: Acrylic removal 0 (birthday) + 0 (monthly) | Gel removal 40 (birthday already used)
      Note: Pedicure 8 (not Gold) | Gel polish 0 + 29 | Fill gel 0 + 0 + 23.50
    35. Click on the "Pay" button
    36. Select the "Credit" payment type
    37. Fill the last 4 digits of card number "1234"
    38. Select the "VISA" on the menu
    39. Click on the "Close Ticket" button
    40. Open the membership tab of the customer "current customer"
    41. Void the ticket "GOLD_USE" in closed tickets
    42. Open the membership tab of the customer "current customer"
    43. Void the ticket "GOLD_SALE" in closed tickets
    44. Open the membership tab of the customer "current customer"
    45. Open the HOME page
    46. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Acrylic removal, Gel removal, Pedicure, Gel polish, Fill gel
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Tin Tin" in the employee list
    [2] See the "Ticket View" screen
    [5] See a popup dialog with title "Create New Customer"
    [10] See the toast message "Card #<card> is already in use by another membership." for the membership card "BRONZE_CARD"
    [16] See the ticket total "$60.00"
    [20] See the payment history "VISA (1234)" with the card price of "$60.00"
    [21] See the selected "SERVICE" tab on the Home page
    [22] See the "Ticket View" screen
    [34] See the ticket total "$100.50"
    [38] See the payment history "VISA (1234)" with the card price of "$100.50"
    [39] See the selected "SERVICE" tab on the Home page
    [40] The membership card "GOLD_CARD" of the customer "current customer" should have these remaining uses
    [40] | Acrylic removal | 0/1 |
    [40] | Fill gel        | 0/2 |
    [40] | Gel polish      | 0/1 |
    [40] The membership card "GOLD_CARD" should show the activity "RedeemBirthday" for the ticket "GOLD_USE"
    [42] Voiding the ticket "GOLD_USE" should give back the uses of the membership card "GOLD_CARD" of the customer "current customer"
    [42] | Acrylic removal | 1/1 |
    [42] | Fill gel        | 2/2 |
    [42] | Gel polish      | 1/1 |
    [44] The membership card "GOLD_CARD" of the customer "current customer" should be "Inactive"

  @MEM-4 @todo
  Scenario: Platinum: flat discount, free services and gift card discount
    Each benefit is applied within its limit
    Note: Not clear in the old text. It says that a card with used benefits cannot have its sale voided, but no step tries it. Add the try before step 48.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in
    - One of the fixed members owns these membership cards with every use left
      - name / phone / Bronze / Silver
      - Membership / 0000099669 / 00002299 / 00005599
      - Membership 2 / 0000099668 / 00002298 / 00005598
      - Membership 3 / 0000099667 / 00002297 / 00005597

    Steps:
    1. Open the HOME page
      Note: sell Platinum to the same member
    2. Select the "Tin Tin" employee
    3. Remember the current ticket as "PLATINUM_SALE"
    4. Add the phone number customer "current customer" and wait for the membership data
    5. Select the "Membership" category
    6. Select the "Platinum" membership program for a new card
    7. Enter a new membership card number "PLATINUM_CARD" starting with "0000"
    8. Confirm the membership "Activate"
    9. Select the "FULL SET & FILL IN" category
    10. Add the "Gel polish" service to the cart
      Note: Platinum 50 + Gel polish 29 (no card covers it)
    11. Click on the "Pay" button
    12. Select the "Credit" payment type
    13. Fill the last 4 digits of card number "1234"
    14. Select the "VISA" on the menu
    15. Click on the "Close Ticket" button
      Note: use it: services first, then the customer -> pick Platinum among 3 cards
    16. Select the "Tin Tin" employee
    17. Remember the current ticket as "PLATINUM_USE"
    18. Add the "Gel X" service to the cart
    19. Add the "Gel X" service to the cart
    20. Add the "Gel removal" service to the cart
    21. Add the "Gel removal" service to the cart
    22. Add the "Pedicure" service to the cart
    23. Select the "FULL SET & FILL IN" category
    24. Add the "Full set" service to the cart
    25. Add the "Full set" service to the cart
    26. Add the "Full set" service to the cart
    27. Add the "French full set" service to the cart
    28. Add the "French full set" service to the cart
    29. Add the "French full set" service to the cart
    30. Select the "GIFT CARD" category
    31. Add the "Gift card $100" service to the cart
    32. Enter the amount "2222"
    33. Click on the "OK" button in the popup dialog
    34. Click on the "ADD ON" button in the popup dialog
    35. Add the phone number customer "current customer" and wait for the membership data
    36. Apply the benefits of the membership card "PLATINUM_CARD"
      Note: Gel X 22 + 27 | Gel removal 0 + 40 | Pedicure 8 | Full set 31 + 31 + 36
      Note: French full set 0 + 0 + 32 | Gift card 100 - 10% = 90
    37. Click on the "Pay" button
    38. Select the "Credit" payment type
    39. Fill the last 4 digits of card number "1234"
    40. Select the "VISA" on the menu
    41. Click on the "Close Ticket" button
      Note: AC23: the gift card is sold at $90 and its 10% membership discount is a discount cost
    42. Click on the header menu
    43. Select the "Reports" label in the menu list
    44. Select the "Sales" label in the expanded list
    45. Open the "TOTAL SALES" tab of the Sales Report
    46. Open the "TICKETS/ITEM DISCOUNT" tab of the Sales Report
    47. Open the membership tab of the customer "current customer"
      Note: a card that already used benefits cannot have its sale voided
    48. Void the ticket "PLATINUM_USE" in closed tickets
    49. Open the membership tab of the customer "current customer"
    50. Void the ticket "PLATINUM_SALE" in closed tickets
    51. Open the membership tab of the customer "current customer"
    52. Open the HOME page
    53. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Gel polish, Gel X, Gel removal, Pedicure, Full set, French full set, Gift card $100
    Payment type: Credit
    Card last 4 digits: 1234
    Gift card: 2222
    Amount entered: 2222

    Expected, with the number of the step:
    [1] See the employee "Tin Tin" in the employee list
    [2] See the "Ticket View" screen
    [10] See the ticket total "$79.00"
    [14] See the payment history "VISA (1234)" with the card price of "$79.00"
    [15] See the selected "SERVICE" tab on the Home page
    [16] See the "Ticket View" screen
    [31] See a popup dialog with title "Activate Gift Card $100.00"
    [33] See the number card "2222" visible
    [34] See the service "Gift card $100 (2222)" in the cart
    [35] See the membership card "PLATINUM_CARD" offering "Full set" "$5.00" with "Remain: 2/2"
    [35] See the membership card "PLATINUM_CARD" offering "Gel removal" "Free" with "Remain: 1/1"
    [36] See the ticket total "$317.00"
    [40] See the payment history "VISA (1234)" visible
    [41] See the selected "SERVICE" tab on the Home page
    [44] See the "Sales Report" screen
    [45] The sales report row of the ticket "PLATINUM_USE" should show "Gift Sale" "$90.00"
    [46] The sales report should list the discount "Platinum 10%" for the ticket "PLATINUM_USE"
    [47] The membership card "PLATINUM_CARD" of the customer "current customer" should have these remaining uses
    [47] | Full set        | 0/2 |
    [47] | Gel X           | 0/1 |
    [47] | Gel removal     | 0/1 |
    [47] | French full set | 0/2 |
    [47] | Gift Card       | 1/2 |
    [47] Cannot void the ticket "PLATINUM_SALE" because its membership card was used
    [49] Voiding the ticket "PLATINUM_USE" should give back the uses of the membership card "PLATINUM_CARD" of the customer "current customer"
    [49] | Full set        | 2/2 |
    [49] | Gel X           | 1/1 |
    [49] | Gel removal     | 1/1 |
    [49] | French full set | 2/2 |
    [49] | Gift Card       | 2/2 |
    [51] The membership card "PLATINUM_CARD" of the customer "current customer" should be "Inactive"

  @MEM-5 @todo
  Scenario: Membership Reports show a new card and a renewal
    Both sales are listed in the reports

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in
    - One of the fixed members owns these membership cards with every use left
      - name / phone / Bronze / Silver
      - Membership / 0000099669 / 00002299 / 00005599
      - Membership 2 / 0000099668 / 00002298 / 00005598
      - Membership 3 / 0000099667 / 00002297 / 00005597

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Reports" label in the menu list
    4. Select the "Membership" label in the expanded list
    5. Open the "BY PROGRAM" tab of the Membership Reports
    6. Remember the membership report row "Silver"
    7. Remember the membership report row "Bronze"
    8. Open the "BY TECHNICIAN" tab of the Membership Reports
    9. Remember the membership report row "Tin Tin"
    10. Open the HOME page
    11. Select the "Tin Tin" employee
    12. Remember the current ticket as "REPORT_SALE"
    13. Add the phone number customer "current customer" and wait for the membership data
    14. Select the "Membership" category
    15. Select the "Silver" membership program for a new card
    16. Enter a new membership card number "SILVER_NEW" starting with "0000"
    17. Confirm the membership "Activate"
    18. Renew the "Monthly" membership card "BRONZE_CARD" of "Bronze"
      Note: Silver new 20 + Bronze renew 10
    19. Click on the "Pay" button
    20. Select the "Credit" payment type
    21. Fill the last 4 digits of card number "1234"
    22. Select the "VISA" on the menu
    23. Click on the "Close Ticket" button
    24. Click on the header menu
    25. Select the "Reports" label in the menu list
    26. Select the "Membership" label in the expanded list
    27. Open the "MEMBERSHIP SALES" tab of the Membership Reports
    28. Open the "BY PROGRAM" tab of the Membership Reports
    29. Open the "BY TECHNICIAN" tab of the Membership Reports
      Note: clean up: the new card is voided with its sale, the Bronze renewal is undone
    30. Void the ticket "REPORT_SALE" in closed tickets
    31. Open the membership tab of the customer "current customer"
    32. Open the HOME page
    33. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [4] See the "Membership Reports" screen
    [10] See the employee "Tin Tin" in the employee list
    [11] See the "Ticket View" screen
    [17] See the membership "Silver" card "SILVER_NEW" in the cart
    [18] See the membership "Bronze" card "BRONZE_CARD" in the cart
    [18] See the ticket total "$30.00"
    [22] See the payment history "VISA (1234)" with the card price of "$30.00"
    [23] See the selected "SERVICE" tab on the Home page
    [26] See the "Membership Reports" screen
    [27] The membership sales report should list the card "SILVER_NEW" with
    [27] | Ticket # | REPORT_SALE    |
    [27] | Customer | <customer>     |
    [27] | Phone    | <phone>        |
    [27] | Program  | Silver         |
    [27] | Billing  | Monthly        |
    [27] | Type     | New            |
    [27] | Source   | Ticket         |
    [27] | Sold By  | Tin Tin        |
    [27] | Amount   | $20.00         |
    [27] The membership sales report should list the card "BRONZE_CARD" with
    [27] | Ticket # | REPORT_SALE    |
    [27] | Customer | <customer>     |
    [27] | Phone    | <phone>        |
    [27] | Program  | Bronze         |
    [27] | Billing  | Monthly        |
    [27] | Type     | Renew          |
    [27] | Source   | Ticket         |
    [27] | Sold By  | Tin Tin        |
    [27] | Amount   | $10.00         |
    [28] The membership report row "Silver" should have grown by 1 new, 0 renew and "$20.00"
    [28] The membership report row "Bronze" should have grown by 0 new, 1 renew and "$10.00"
    [29] The membership report row "Tin Tin" should have grown by 1 new, 1 renew and "$30.00"
    [31] The membership card "SILVER_NEW" of the customer "current customer" should become "Inactive" after the clean-up void

  @MEM-6 @todo
  Scenario: Gold: 20% birthday discount within 3 days of the birthday
    The discount is applied once a year

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in

    Steps:
    1. Open the HOME page
      Note: sell the card to a new customer born today
    2. Select the "Tin Tin" employee
    3. Remember the current ticket as "BDAY_SALE"
    4. Click on the Select customer
    5. Click on the "Click Here To Add Customers" button
    6. Create a unique membership customer with prefix "Mbs Bday" born today
    7. Select the "Membership" category
    8. Sell a new "Monthly" "Gold Birthday Discount" membership card "BDAY_CARD"
    9. Select the "MANI & PEDI" category
    10. Add the "Manicure" service to the cart
      Note: no birthday discount on the ticket that sells the card: 35 + 6
    11. Click on the "Pay" button
    12. Select the "Credit" payment type
    13. Fill the last 4 digits of card number "1234"
    14. Select the "VISA" on the menu
    15. Click on the "Close Ticket" button
      Note: birthday today, inside the 3-day window (AC25, AC26): 20% off every service
    16. Select the "Tin Tin" employee
    17. Remember the current ticket as "BDAY_USE"
    18. Add the "Pedicure" service to the cart
    19. Select the "FULL SET & FILL IN" category
    20. Add the "Gel polish" service to the cart
    21. Add the "Fill gel" service to the cart
    22. Add the current membership customer to the ticket
      Note: (8 + 29 + 23.50) - 20% = 60.50 - 12.10
    23. Click on the "Pay" button
    24. Select the "Credit" payment type
    25. Fill the last 4 digits of card number "1234"
    26. Select the "VISA" on the menu
    27. Click on the "Close Ticket" button
      Note: the birthday reward is used once a year (AC28): full price now
    28. Select the "Tin Tin" employee
    29. Remember the current ticket as "BDAY_AGAIN"
    30. Add the "Manicure" service to the cart
    31. Add the "Pedicure" service to the cart
    32. Add the current membership customer to the ticket
    33. Click on the "Pay" button
    34. Select the "Credit" payment type
    35. Fill the last 4 digits of card number "1234"
    36. Select the "VISA" on the menu
    37. Click on the "Close Ticket" button
    38. Open the membership tab of the customer "current customer"
    39. Void the ticket "BDAY_AGAIN" in closed tickets
    40. Void the ticket "BDAY_USE" in closed tickets
    41. Void the ticket "BDAY_SALE" in closed tickets
    42. Open the membership tab of the customer "current customer"
    43. Open the HOME page
    44. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Manicure, Pedicure, Gel polish, Fill gel
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Tin Tin" in the employee list
    [2] See the "Ticket View" screen
    [5] See a popup dialog with title "Create New Customer"
    [10] See the ticket total "$41.00"
    [14] See the payment history "VISA (1234)" with the card price of "$41.00"
    [15] See the selected "SERVICE" tab on the Home page
    [16] See the "Ticket View" screen
    [22] See the ticket total "$48.40"
    [26] See the payment history "VISA (1234)" with the card price of "$48.40"
    [27] See the selected "SERVICE" tab on the Home page
    [28] See the "Ticket View" screen
    [32] See the ticket total "$14.00"
    [36] See the payment history "VISA (1234)" with the card price of "$14.00"
    [37] See the selected "SERVICE" tab on the Home page
    [38] The membership card "BDAY_CARD" should show the activity "RedeemBirthday" for the ticket "BDAY_USE"
    [42] The membership card "BDAY_CARD" of the customer "current customer" should be "Inactive"

  @MEM-7 @todo
  Scenario: Member without a birthdate gets no birthday discount
    The discount is never applied

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in

    Steps:
    1. Open the HOME page
      Note: sell Gold Birthday Discount to a new customer without DOB
    2. Select the "Tin Tin" employee
    3. Remember the current ticket as "NODOB_SALE"
    4. Click on the Select customer
    5. Click on the "Click Here To Add Customers" button
    6. Create a unique membership customer with prefix "Mbs NoDob"
    7. Select the "Membership" category
    8. Sell a new "Monthly" "Gold Birthday Discount" membership card "NODOB_CARD"
    9. Select the "MANI & PEDI" category
    10. Add the "Manicure" service to the cart
    11. Click on the "Pay" button
    12. Select the "Credit" payment type
    13. Fill the last 4 digits of card number "1234"
    14. Select the "VISA" on the menu
    15. Click on the "Close Ticket" button
      Note: no DOB -> no birthday discount (AC27): 8 + 29 + 23.50
    16. Select the "Tin Tin" employee
    17. Remember the current ticket as "NODOB_USE"
    18. Add the "Pedicure" service to the cart
    19. Select the "FULL SET & FILL IN" category
    20. Add the "Gel polish" service to the cart
    21. Add the "Fill gel" service to the cart
    22. Add the current membership customer to the ticket
    23. Click on the "Pay" button
    24. Select the "Credit" payment type
    25. Fill the last 4 digits of card number "1234"
    26. Select the "VISA" on the menu
    27. Click on the "Close Ticket" button
    28. Void the ticket "NODOB_USE" in closed tickets
    29. Void the ticket "NODOB_SALE" in closed tickets
    30. Open the membership tab of the customer "current customer"
    31. Open the HOME page
    32. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Manicure, Pedicure, Gel polish, Fill gel
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Tin Tin" in the employee list
    [2] See the "Ticket View" screen
    [5] See a popup dialog with title "Create New Customer"
    [10] See the ticket total "$41.00"
    [14] See the payment history "VISA (1234)" with the card price of "$41.00"
    [15] See the selected "SERVICE" tab on the Home page
    [16] See the "Ticket View" screen
    [22] See the ticket total "$60.50"
    [26] See the payment history "VISA (1234)" with the card price of "$60.50"
    [27] See the selected "SERVICE" tab on the Home page
    [30] The membership card "NODOB_CARD" of the customer "current customer" should be "Inactive"

  @MEM-8 @todo
  Scenario: Membership benefits are not applied offline
    The ticket keeps its normal price while the POS is offline
    Note: The network has to go off in the middle, which is hard on Android.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tin Tin is clocked in
    - One of the fixed members owns these membership cards with every use left
      - name / phone / Bronze / Silver
      - Membership / 0000099669 / 00002299 / 00005599
      - Membership 2 / 0000099668 / 00002298 / 00005598
      - Membership 3 / 0000099667 / 00002297 / 00005597

    Steps:
    1. Open the HOME page
    2. Select the "Tin Tin" employee
    3. Remember the current ticket as "OFFLINE_TICKET"
    4. Add the phone number customer "current customer" and wait for the membership data
    5. Go offline
      Note: Cut cuticle (Bronze 10% / Silver free) and Pedicure (Silver free) stay at full price (AC37)
    6. Add the "Cut cuticle" service to the cart
    7. Add the "Pedicure" service to the cart
    8. Go back online
    9. Click on the "Pay" button
    10. Select the "Credit" payment type
    11. Fill the last 4 digits of card number "1234"
    12. Select the "VISA" on the menu
    13. Click on the "Close Ticket" button
      Note: nothing was redeemed
    14. Open the membership tab of the customer "current customer"
    15. Void the ticket "OFFLINE_TICKET" in closed tickets
    16. Open the HOME page
    17. Clock out the timesheet with PIN "<PIN: Tin Tin>"

    Data:
    Technician: Tin Tin
    Service / product: Cut cuticle, Pedicure
    Payment type: Credit
    Card last 4 digits: 1234

    Expected, with the number of the step:
    [1] See the employee "Tin Tin" in the employee list
    [2] See the "Ticket View" screen
    [7] Do NOT see the membership selection panel
    [7] See the ticket total "$18.00"
    [12] See the payment history "VISA (1234)" with the card price of "$18.00"
    [13] See the selected "SERVICE" tab on the Home page
    [14] The membership card "BRONZE_CARD" of the customer "current customer" should have these remaining uses
    [14] | Cut cuticle | 2/2 |
    [14] | Manicure    | 1/1 |
    [14] The membership card "SILVER_CARD" of the customer "current customer" should have these remaining uses
    [14] | Cut cuticle | 1/1 |
    [14] | Pedicure    | 1/1 |
