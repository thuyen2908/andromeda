Feature: Referral

  # Merged from:
  # - REF-1: Create a referred customer and check both REFERRAL tabs
  # - REF-7: Referred By must be another existing customer
  @REF-1 @todo
  Scenario: Referral: create a pair

    Part REF-1: Create a referred customer and check both REFERRAL tabs
    The referrer and the referred customer are linked
    Note: Not clear in the old text. It creates no customer: the dialog is cancelled, and the pair is there already. Add the creation, or say less in the name.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 1b / 0000099523 / Referral Guest 1b / 0000099524

    Steps:
    1. Open the Create New Customer dialog on the Customers page
    2. Cancel the Create New Customer dialog
    3. Open the REFERRAL tab of the "referrer"
    4. Copy the referral code
    5. Search the referred customer list for "referred customer"
    6. Search the referred customer list for "Nobody Referred"
    7. Open the REFERRAL tab of the "referred customer"

    Expected, with the number of the step:
    [1] See these fields in the Create New Customer dialog
    [1] | First Name          |
    [1] | Last Name           |
    [1] | Cell Phone          |
    [1] | Loyalty Program     |
    [1] | Email               |
    [1] | DOB                 |
    [1] | Gender              |
    [1] | Notes               |
    [1] | Referred By (Phone) |
    [1] See the "Referred By (Phone)" field as optional in the Create New Customer dialog
    [3] The referral summary should show 1 total referred and 1 available reward
    [3] The referral code should be the phone of the "referrer"
    [3] The referral "By" should be "--"
    [3] The referral "Date" should be "--"
    [3] The referred customer list should show the "referred customer" with reward "($10.00)" and status "Available"
    [4] See the toast message "Referral code copied." visible
    [5] The referred customer list should show 1 row
    [6] The referred customer list should show 0 rows
    [7] The referral "By" should be "referrer"
    [7] The referral code should be the phone of the "referred customer"

    Part REF-7: Referred By must be another existing customer
    Only an existing customer with a 10-digit phone is accepted

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 7 / 0000099567 / Referral Guest 7 / 0000099547 (new)

    Steps:
    1. Open the Create New Customer dialog on the Customers page
    2. Fill the "referred customer" in the Create New Customer dialog
    3. Enter the phone of the "referred customer" as Referred By
    4. Try to save the new customer
    5. Enter "0000099599" as Referred By
    6. Try to save the new customer
    7. Enter "00000995" as Referred By
    8. Try to save the new customer
    9. Cancel the Create New Customer dialog
    10. Open the REFERRAL tab of the "referrer"

    Expected, with the number of the step:
    [4] See the Referred By error "Referred By phone can't be the customer's own phone."
    [6] See the Referred By error "Referred By phone is not an existing customer."
    [8] See the Referred By error "Phone is not in the correct format. For example xxx-xxx-xxxx"
    [10] The referral summary should show 0 total referred and 0 available rewards

  # Merged from:
  # - REF-2: Apply and remove the referral reward
  # - REF-8: Reward larger than the ticket is refused
  @REF-2 @todo
  Scenario: Referral: earn, apply, refuse

    Part REF-2: Apply and remove the referral reward
    A referrer without reward has nothing to use; once earned, the reward is applied and removed

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Camellia is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone / customer without reward / customer without reward phone
      - Referral Owner 2c / 0000099527 / Referral Guest 2c / 0000099528 / Referral Owner 2c Alone / 0000099529

    Steps:
    1. Open the HOME page
    2. Select the "Camellia" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Gel polish" service to the cart
    5. Add the "Fill gel" service to the cart
    6. Add the "customer without reward" to the ticket
    7. Click on the "Pay" button
    8. Click on the function "REFERRAL" payment
    9. Click on the "CANCEL" button in the referral rewards popup
    10. Void the ticket on screen
    11. Open the HOME page
    12. Select the "Camellia" employee
    13. Select the "FULL SET & FILL IN" category
    14. Add the "Gel polish" service to the cart
    15. Add the "Fill gel" service to the cart
    16. Add the "referrer" to the ticket
    17. Click on the "Pay" button
    18. Click on the function "REFERRAL" payment
    19. Click on the "OK" button in the referral rewards popup
    20. Click on the function "REFERRAL" payment
    21. Click on the "REMOVE" button in the referral rewards popup
    22. Click on the function "REFERRAL" payment
    23. Click on the "CANCEL" button in the referral rewards popup
    24. Void the ticket on screen
    25. Open the REFERRAL tab of the "referrer"
    26. Open the HOME page
    27. Clock out the timesheet with PIN "<PIN: Camellia>"

    Data:
    Technician: Camellia
    Service / product: Gel polish, Fill gel

    Expected, with the number of the step:
    [1] See the employee "Camellia" in the employee list
    [2] See the "Ticket View" screen
    [6] See the ticket total "$52.50"
    [7] The function "REFERRAL" payment should be enabled
    [8] See the referral rewards popup saying "This customer has no referral rewards."
    [8] Do NOT see the "OK" button in the referral rewards popup
    [9] Do NOT see the referral rewards popup
    [9] Do NOT see a referral discount in the cart
    [11] See the employee "Camellia" in the employee list
    [12] See the "Ticket View" screen
    [16] See the ticket total "$52.50"
    [18] See the referral rewards popup saying "This customer has available referral rewards. Would you like to apply them?"
    [18] See the referral reward value "$10.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $10.00)"
    [18] See the referral rewards quantity 1
    [18] See the total referral discount "$10.00"
    [18] Do NOT see a referral discount in the cart
    [18] See the ticket total "$52.50"
    [19] Do NOT see the referral rewards popup
    [19] See the discount ticket detail "(R) Referral Reward" in the cart
    [19] See "Discount ($10.00)" in the cart
    [19] See the ticket total "$42.50"
    [20] See the referral rewards popup saying "Maximum referral limit reached for this ticket."
    [21] Do NOT see the referral rewards popup
    [21] Do NOT see a referral discount in the cart
    [21] See the ticket total "$52.50"
    [22] See the referral reward value "$10.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $10.00)"
    [23] Do NOT see the referral rewards popup
    [25] The referral summary should show 1 total referred and 1 available reward
    [25] The referred customer list should show the "referred customer" with reward "($10.00)" and status "Available"

    Part REF-8: Reward larger than the ticket is refused
    A $10 reward cannot be used on a cheaper ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Tessa is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 8b / 0000099534 / Referral Guest 8b / 0000099537

    Steps:
    1. Open the HOME page
    2. Select the "Tessa" employee
    3. Add the "Manicure" service to the cart
    4. Add the "referrer" to the ticket
    5. Click on the "Pay" button
    6. Click on the function "REFERRAL" payment
    7. Click on the "OK" button in the referral rewards popup
    8. Click on the "CANCEL" button in the referral rewards popup
    9. Void the ticket on screen
    10. Open the HOME page
    11. Clock out the timesheet with PIN "<PIN: Tessa>"

    Data:
    Technician: Tessa
    Service / product: Manicure

    Expected, with the number of the step:
    [1] See the employee "Tessa" in the employee list
    [2] See the "Ticket View" screen
    [6] See the referral reward value "$10.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $10.00)"
    [7] See the toast message "Discount exceeds ticket total." visible
    [7] The referral rewards popup should stay open
    [8] Do NOT see a referral discount in the cart

  # Merged from:
  # - REF-3: Referred customer uses the New Customer reward
  # - REF-13: New Customer reward is used once
  @REF-3 @todo
  Scenario: Referral: new customer

    Part REF-3: Referred customer uses the New Customer reward
    The tax is calculated after the discount

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Camellia is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 3b / 0000099525 / Referral Guest 3b / 0000099526

    Steps:
    1. Open the HOME page
    2. Select the "Hailey" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Taxable" service to the cart
    5. Add the "referred customer" to the ticket
    6. Click on the "Pay" button
    7. Click on the function "REFERRAL" payment
    8. Click on the "OK" button in the referral rewards popup
    9. Void the ticket on screen
    10. Select the "CLOSED TICKET" tab
    11. Search for the current ticket id
    12. Delete the current ticket in closed tickets
    13. Open the HOME page
    14. Clock out the timesheet with PIN "<PIN: Camellia>"

    Data:
    Technician: Hailey
    Service / product: Taxable

    Expected, with the number of the step:
    [1] See the employee "Hailey" in the employee list
    [2] See the "Ticket View" screen
    [5] See "Tax $0.96" in the cart
    [5] See the ticket total "$16.96"
    [7] See the referral rewards popup saying "This customer has available referral rewards."
    [7] See the referral reward value "$5.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $5.00)"
    [7] See the total referral discount "$5.00"
    [8] Do NOT see the referral rewards popup
    [8] See the discount ticket detail "(R) Referral Welcome Reward" in the cart
    [8] See "Discount ($5.00)" in the cart
    [8] See "Tax $0.66" in the cart
    [8] See the ticket total "$11.66"
    [11] See the current ticket in closed tickets

    Part REF-13: New Customer reward is used once
    Closing the ticket uses it and voiding the ticket gives it back

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Lauren is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 15b / 0000099596 / Referral Guest 15b / 0000099597

    Steps:
    1. Open the HOME page
    2. Select the "Lauren" employee
    3. Remember the current ticket as "WELCOME_SALE"
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Taxable" service to the cart
    6. Add the "referred customer" to the ticket
    7. Click on the "Pay" button
    8. Click on the function "REFERRAL" payment
    9. Click on the "OK" button in the referral rewards popup
    10. Pay the exact amount by "Cash"
      Note: the reward is gone for the next visit
    11. Select the "Lauren" employee
    12. Select the "FULL SET & FILL IN" category
    13. Add the "Taxable" service to the cart
    14. Add the "referred customer" to the ticket
    15. Click on the "Pay" button
    16. Click on the function "REFERRAL" payment
    17. Click on the "CANCEL" button in the referral rewards popup
    18. Void the ticket on screen
      Note: voiding the paid ticket gives it back
    19. Void the ticket "WELCOME_SALE" in closed tickets
    20. Open the HOME page
    21. Select the "Lauren" employee
    22. Select the "FULL SET & FILL IN" category
    23. Add the "Taxable" service to the cart
    24. Add the "referred customer" to the ticket
    25. Click on the "Pay" button
    26. Click on the function "REFERRAL" payment
    27. Click on the "CANCEL" button in the referral rewards popup
    28. Void the ticket on screen
    29. Open the HOME page
    30. Clock out the timesheet with PIN "<PIN: Lauren>"

    Data:
    Technician: Lauren
    Service / product: Taxable
    Payment type: Cash

    Expected, with the number of the step:
    [1] See the employee "Lauren" in the employee list
    [2] See the "Ticket View" screen
    [8] See the referral reward value "$5.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $5.00)"
    [9] See the discount ticket detail "(R) Referral Welcome Reward" in the cart
    [9] See the ticket total "$11.66"
    [10] See the selected "SERVICE" tab on the Home page
    [10] See the employee "Lauren" in the employee list
    [11] See the "Ticket View" screen
    [16] See the referral rewards popup saying "This customer has no referral rewards."
    [20] See the employee "Lauren" in the employee list
    [21] See the "Ticket View" screen
    [26] See the referral reward value "$5.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $5.00)"

  # Merged from:
  # - REF-4: Reward is used by closing the ticket and given back by voiding it
  # - REF-12: Reward on an open ticket is not offered on another ticket
  @REF-4 @todo
  Scenario: Referral: used and given back

    Part REF-4: Reward is used by closing the ticket and given back by voiding it
    The reward count follows the ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Lauren is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 4 / 0000099588 / Referral Guest 4 / 0000099589

    Steps:
    1. Open the HOME page
    2. Select the "Lauren" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Gel polish" service to the cart
    5. Add the "Fill gel" service to the cart
    6. Add the "referrer" to the ticket
    7. Click on the "Pay" button
    8. Click on the function "REFERRAL" payment
    9. Click on the "OK" button in the referral rewards popup
    10. Pay the exact amount by "Cash"
    11. Open the REFERRAL tab of the "referrer"
    12. Open the HOME page
    13. Select the "CLOSED TICKET" tab
    14. Search for the current ticket id
    15. Reopen to void the current ticket
    16. Open the REFERRAL tab of the "referrer"
    17. Open the HOME page
    18. Clock out the timesheet with PIN "<PIN: Lauren>"

    Data:
    Technician: Lauren
    Service / product: Gel polish, Fill gel
    Payment type: Cash

    Expected, with the number of the step:
    [1] See the employee "Lauren" in the employee list
    [2] See the "Ticket View" screen
    [9] See "Discount ($10.00)" in the cart
    [9] See the ticket total "$42.50"
    [10] See the selected "SERVICE" tab on the Home page
    [11] The referral summary should show 1 total referred and 0 available rewards
    [11] The referred customer list should show the "referred customer" with reward "($10.00)" and status "Used"
    [14] See the current ticket in closed tickets
    [15] See the selected "SERVICE" tab on the Home page
    [16] The referral summary should show 1 total referred and 1 available reward
    [16] The referred customer list should show the "referred customer" with reward "($10.00)" and status "Available"

    Part REF-12: Reward on an open ticket is not offered on another ticket
    It is offered again once the first ticket is voided

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Camellia is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 12 / 0000099571 / Referral Guest 12 / 0000099572

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Camellia>"
    3. Select the "Camellia" employee
    4. Select the "FULL SET & FILL IN" category
    5. Add the "Gel polish" service to the cart
    6. Add the "Fill gel" service to the cart
    7. Add the "referrer" to the ticket
    8. Click on the "Pay" button
    9. Click on the function "REFERRAL" payment
    10. Click on the "OK" button in the referral rewards popup
      Note: the first ticket stays open with the reward: the server counts it as used
    11. Go back to the HOME page
    12. Select the "Hailey" employee
    13. Select the "FULL SET & FILL IN" category
    14. Add the "Gel polish" service to the cart
    15. Add the "Fill gel" service to the cart
    16. Add the "referrer" to the ticket
    17. Click on the "Pay" button
    18. Click on the function "REFERRAL" payment
    19. Click on the "CANCEL" button in the referral rewards popup
    20. Void the ticket on screen
      Note: voiding the first ticket gives the reward back
    21. Click ticket of customer "Referral Owner 12"
    22. Void the ticket on screen
    23. Open the REFERRAL tab of the "referrer"
    24. Open the HOME page
    25. Clock out the timesheet with PIN "<PIN: Camellia>"
    26. Open the HOME page
    27. Clock out the timesheet with PIN "<PIN: Camellia>"

    Data:
    Technician: Camellia, Hailey
    Customer: Referral Owner 12
    Service / product: Gel polish, Fill gel

    Expected, with the number of the step:
    [2] See the employee "Camellia" in the employee list
    [3] See the "Ticket View" screen
    [10] See the discount ticket detail "(R) Referral Reward" in the cart
    [10] See the ticket total "$42.50"
    [11] See the employee "Hailey" in the employee list
    [12] See the "Ticket View" screen
    [18] See the referral rewards popup saying "This customer has no referral rewards."
    [19] Do NOT see a referral discount in the cart
    [21] See the "Ticket View" screen
    [23] The referral summary should show 1 total referred and 1 available reward
    [23] The referred customer list should show the "referred customer" with reward "($10.00)" and status "Available"

  # Merged from:
  # - REF-5: Max Rewards Per Ticket 2 with 3 rewards available
  # - REF-14: Two rewards are applied and removed together
  @REF-5 @todo
  Scenario: Referral: two rewards

    Part REF-5: Max Rewards Per Ticket 2 with 3 rewards available
    The quantity stops at 2

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Brenna is clocked in
    - Setting: Max Rewards Per Ticket = 2
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone / second referred customer / second referred customer phone / third referred customer / third referred customer phone
      - Referral Owner 5b / 0000099530 / Referral Guest 5b / 0000099531 / Referral Guest 5c Two / 0000099543 / Referral Guest 5b Three / 0000099533

    Steps:
    1. Open the HOME page
    2. Select the "Brenna" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Gel polish" service to the cart
    5. Add the "Fill gel" service to the cart
    6. Add the "referrer" to the ticket
    7. Click on the "Pay" button
    8. Click on the function "REFERRAL" payment
    9. Increase the referral rewards quantity
    10. Increase the referral rewards quantity
    11. Decrease the referral rewards quantity
    12. Click on the "CANCEL" button in the referral rewards popup
    13. Void the ticket on screen
    14. Open the HOME page
    15. Clock out the timesheet with PIN "<PIN: Brenna>"

    Data:
    Technician: Brenna
    Service / product: Gel polish, Fill gel

    Expected, with the number of the step:
    [1] See the employee "Brenna" in the employee list
    [2] See the "Ticket View" screen
    [8] See the referral rewards popup saying "This customer has available referral rewards."
    [8] See the referral reward value "$10.00" with "Applied: 00/02 - Available: 3 rewards" and "(Max: $20.00)"
    [8] See the referral rewards quantity 1
    [8] The referral rewards quantity cannot decrease
    [8] See the total referral discount "$10.00"
    [9] See the referral rewards quantity 2
    [9] See the total referral discount "$20.00"
    [9] The referral rewards quantity cannot increase
    [10] See the referral rewards quantity 2
    [11] See the referral rewards quantity 1
    [11] See the total referral discount "$10.00"
    [12] Do NOT see the referral rewards popup
    [12] Do NOT see a referral discount in the cart

    Part REF-14: Two rewards are applied and removed together
    Max Rewards Per Ticket 2 lets both be used on one ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Brenna is clocked in
    - Setting: Max Rewards Per Ticket = 2
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone / second referred customer / second referred customer phone
      - Referral Guest 3a / 0000099575 / Referral Guest 11 / 0000099576 / Referral Guest 11 Two / 0000099577

    Steps:
    1. Open the HOME page
    2. Select the "Brenna" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Gel polish" service to the cart
    5. Add the "Fill gel" service to the cart
    6. Add the "referrer" to the ticket
    7. Click on the "Pay" button
    8. Click on the function "REFERRAL" payment
    9. Increase the referral rewards quantity
    10. Click on the "OK" button in the referral rewards popup
    11. Click on the function "REFERRAL" payment
    12. Click on the "REMOVE" button in the referral rewards popup
    13. Void the ticket on screen
    14. Open the REFERRAL tab of the "referrer"
    15. Open the HOME page
    16. Clock out the timesheet with PIN "<PIN: Brenna>"

    Data:
    Technician: Brenna
    Service / product: Gel polish, Fill gel

    Expected, with the number of the step:
    [1] See the employee "Brenna" in the employee list
    [2] See the "Ticket View" screen
    [8] See the referral reward value "$10.00" with "Applied: 00/02 - Available: 2 rewards" and "(Max: $20.00)"
    [9] See the referral rewards quantity 2
    [9] See the total referral discount "$20.00"
    [10] Do NOT see the referral rewards popup
    [10] See the discount ticket detail "(R) Referral Reward" in the cart
    [10] See the ticket total "$32.50"
    [11] See the referral rewards popup saying "Maximum referral limit reached for this ticket."
    [12] Do NOT see the referral rewards popup
    [12] Do NOT see a referral discount in the cart
    [12] See the ticket total "$52.50"
    [14] The referral summary should show 2 total referred and 2 available rewards

  @REF-6 @todo
  Scenario: Referral Program OFF
    Referred By, the REFERRAL tab and the REFERRAL function are hidden

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Sarah is clocked in
    - Setting: Customer Referral Program = OFF
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone
      - Referral Owner 6 / 0000099566

    Steps:
    1. Open the Create New Customer dialog on the Customers page
    2. Cancel the Create New Customer dialog
    3. Open the HOME page
    4. Select the "Sarah" employee
    5. Select the "FULL SET & FILL IN" category
    6. Add the "Gel polish" service to the cart
    7. Add the "referrer" to the ticket
    8. Click on the "Pay" button
    9. Void the ticket on screen
    10. Open the HOME page
    11. Clock out the timesheet with PIN "<PIN: Sarah>"

    Data:
    Technician: Sarah
    Service / product: Gel polish

    Expected, with the number of the step:
    [1] Do NOT see the "Referred By (Phone)" field in the Create New Customer dialog
    [2] Do NOT see the REFERRAL tab of the "referrer"
    [3] See the employee "Sarah" in the employee list
    [4] See the "Ticket View" screen
    [8] Do NOT see the function "REFERRAL" payment
    [8] The function "DISCOUNT" payment should be enabled

  @REF-9 @todo
  Scenario: Minimum Spend On Ticket $50
    REFERRAL is disabled below the minimum

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Almira is clocked in
    - Setting: Minimum Spend On Ticket = $50
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 9b / 0000099538 / Referral Guest 9b / 0000099539

    Steps:
    1. Open the HOME page
    2. Select the "Almira" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Gel polish" service to the cart
    5. Add the "Taxable" service to the cart
    6. Add the "referrer" to the ticket
    7. Click on the "Pay" button
    8. Void the ticket on screen
    9. Open the HOME page
    10. Select the "Almira" employee
    11. Select the "FULL SET & FILL IN" category
    12. Add the "Gel polish" service to the cart
    13. Add the "Fill gel" service to the cart
    14. Add the "referrer" to the ticket
    15. Click on the "Pay" button
    16. Click on the function "REFERRAL" payment
    17. Click on the "OK" button in the referral rewards popup
    18. Void the ticket on screen
    19. Open the HOME page
    20. Clock out the timesheet with PIN "<PIN: Almira>"

    Data:
    Technician: Almira
    Service / product: Gel polish, Taxable, Fill gel

    Expected, with the number of the step:
    [1] See the employee "Almira" in the employee list
    [2] See the "Ticket View" screen
    [7] The function "REFERRAL" payment should be disabled
    [10] See the "Ticket View" screen
    [15] The function "REFERRAL" payment should be enabled
    [17] See "Discount ($10.00)" in the cart
    [17] See the ticket total "$42.50"

  @REF-10 @todo
  Scenario: Max Referrals Per Customer 1
    The second referred customer is offered to be saved without a referral

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Setting: Max Referrals Per Customer = 1
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone / second referred customer / second referred customer phone
      - Referral Owner 10 / 0000099570 / Referral Guest 10 / 0000099549 / Referral Guest 10 Two / 0000099546 (new)

    Steps:
    1. Open the Create New Customer dialog on the Customers page
    2. Fill the "second referred customer" in the Create New Customer dialog
    3. Enter the phone of the "referrer" as Referred By
    4. Try to save the new customer
    5. Cancel the Referral Limit warning
    6. Cancel the Create New Customer dialog
    7. Open the REFERRAL tab of the "referrer"

    Expected, with the number of the step:
    [4] See the Referral Limit warning for 1 referral
    [7] The referral summary should show 1 total referred and 1 available reward
    [7] The referred customer list should show the "referred customer" with reward "($10.00)" and status "Available"

  @REF-11 @todo
  Scenario: REFERRAL needs a customer and an internet connection
    The function is refused without a customer or offline
    Note: The network goes off in step 14.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Customer Referral Program = ON
    - Technician Tessa is clocked in
    - A fresh referral pair from these fixed customers
      - referrer / referrer phone / referred customer / referred customer phone
      - Referral Owner 14 / 0000099578 / Referral Guest 14 / 0000099579

    Steps:
    1. Open the HOME page
    2. Select the "Tessa" employee
    3. Select the "FULL SET & FILL IN" category
    4. Add the "Gel polish" service to the cart
    5. Click on the "Pay" button
    6. Void the ticket on screen
    7. Open the HOME page
    8. Select the "Tessa" employee
    9. Select the "FULL SET & FILL IN" category
    10. Add the "Gel polish" service to the cart
    11. Add the "Fill gel" service to the cart
    12. Add the "referrer" to the ticket
    13. Click on the "Pay" button
    14. Go offline
    15. Click on the function "REFERRAL" payment
    16. Go back online
    17. Click on the function "REFERRAL" payment
    18. Click on the "CANCEL" button in the referral rewards popup
    19. Void the ticket on screen
    20. Open the HOME page
    21. Clock out the timesheet with PIN "<PIN: Tessa>"

    Data:
    Technician: Tessa
    Service / product: Gel polish, Fill gel

    Expected, with the number of the step:
    [1] See the employee "Tessa" in the employee list
    [2] See the "Ticket View" screen
    [5] Do NOT see the function "REFERRAL" payment
    [5] The function "DISCOUNT" payment should be enabled
    [7] See the employee "Tessa" in the employee list
    [8] See the "Ticket View" screen
    [13] The function "REFERRAL" payment should be enabled
    [15] See the toast message "Referral rewards are only available while online." visible
    [15] Do NOT see the referral rewards popup
    [17] See the referral reward value "$10.00" with "Applied: 00/01 - Available: 1 rewards" and "(Max: $10.00)"
    [18] Do NOT see a referral discount in the cart
