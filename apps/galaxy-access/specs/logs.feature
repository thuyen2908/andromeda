Feature: Logs

  Background:
    Given the merchant is signed in

  @LOG-1 @web @android
  Scenario: Open the Waiting Log
    When I open the log "Waiting Log" with the PIN of the role "Owner"
    Then I see the page "Waiting List Log"

  @LOG-3 @web @android
  Scenario: Open the Activity Log
    When I open the log "Activity Log" with the PIN of the role "Owner"
    Then I see the page "Activity Log"

  @LOG-6 @web @android
  Scenario: Open the log of inbound SMS
    When I open the log "Inbound SMS" with the PIN of the role "Owner"
    Then I see the page "Inbound SMS"

  @LOG-2 @todo
  Scenario: Waiting Log records each change of a waiting
    The actions made on a waiting are written to the log with the right data
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip
    - Notes from the old test: Need to check again

    Steps:
    1. Open the HOME page
    2. Navigate to "WAIT" on the navigation bar
    3. Add the "0003281961" customer
    4. Add the "Manicure" service to the cart
    5. Click on the "Emily" text inside the content section of the opening dialog
    6. Click on the "SAVE" button
    7. Click on the header menu
    8. Select the "Logging" label in the menu list
    9. Select the "Waiting Log" label in the expanded list
    10. Go back to the HOME page
    11. Select the "WAITING LIST" tab (wait until the page is loaded)
    12. Click on the first row for customer "Alicu" to expand details
    13. Select the "Edit" on the Daily Task
    14. Click to change technician of the "Manicure" service in the cart
    15. Click on the "Addison" text inside the content section of the opening dialog
    16. Click on the "SAVE" button
    17. Click on the header menu
    18. Select the "Logging" label in the menu list
    19. Select the "Waiting Log" label in the expanded list
    20. Go back to the HOME page
    21. Select the "WAITING LIST" tab
    22. Click on the first row for customer "Alicu" to expand details
    23. Select the "Create Ticket" on the Daily Task
    24. Go back to the HOME page
    25. Click on the header menu
    26. Select the "Logging" label in the menu list
    27. Select the "Waiting Log" label in the expanded list
    28. Go back to the HOME page
    29. Select "Addison" employee at queue
    30. Click on the "Void Ticket" button
    31. Select the reason "Mistake"
    32. Click on the "confirm" button in the popup dialog
    33. Select the "WAITING LIST" tab
    34. Click on the first row for customer "Alicu" to expand details
    35. Select the "Delete" on the Daily Task
    36. Click on the "confirm" button in the popup dialog

    Data:
    Customer: 0003281961, Alicu
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [2] The CREATE_WAITING page opens
    [2] See the text "Create Waiting" visible
    [2] See the categories displayed correctly in check-in
    [2] See the services displayed correctly in check-in
    [2] See the "Next Available Service" service
    [3] See a new customer "Alicu" on ticket
    [4] See a popup dialog with title "Pick Technician"
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 mins" in the cart
    [6] Toast message "Your information has been successfully added to the waiting list!" is shown, then disappears
    [6] See the selected "WAITING LIST" tab on the Home page
    [6] See the customer "Alicu" in the waiting list
    [6] See the service "Manicure" in the waiting list
    [9] The WAIT_LOG page opens
    [9] See the "Waiting List Log" screen
    [9] The first activity history row should show the "ticket number" "0"
    [9] The first activity history row should show the "action" "Create"
    [9] The first activity history row should show the "phone number" "(000) 328-1961"
    [9] The first activity history row should show the "customer" "Alicu"
    [9] The first activity history row should show the "service" "Manicure"
    [9] The first activity history row should show the "technician" "Emily"
    [13] See the "Edit Waiting" screen
    [14] See a popup dialog with title "Change Technician"
    [15] See the "Addison" employee in the cart
    [16] Toast message "Your information has been successfully added to the waiting list!" is shown, then disappears
    [16] See the selected "WAITING LIST" tab on the Home page
    [16] See the customer "Alicu" in the waiting list
    [16] See the service "Manicure" in the waiting list
    [19] The WAIT_LOG page opens
    [19] See the "Waiting List Log" screen
    [19] The first activity history row should show the "ticket number" "0"
    [19] The first activity history row should show the "action" "Edit"
    [19] The first activity history row should show the "phone number" "(000) 328-1961"
    [19] The first activity history row should show the "customer" "Alicu"
    [19] The first activity history row should show the "service" "Manicure"
    [19] The first activity history row should show the "technician" "Addison"
    [23] See the "Ticket View" screen
    [27] The WAIT_LOG page opens
    [27] See the "Waiting List Log" screen
    [27] The first activity history row should show the "action" "Edit"
    [27] The first activity history row should show the "phone number" "(000) 328-1961"
    [27] The first activity history row should show the "customer" "Alicu"
    [27] The first activity history row should show the "service" "Manicure"
    [27] The first activity history row should show the "technician" "Addison"
    [29] See the "Ticket View" screen
    [31] See a popup dialog with title "Confirm Void"
    [32] See the selected "SERVICE" tab on the Home page
    [35] See a popup dialog with title "Remove Confirmation"
    [36] Do NOT see the customer "Alicu" in the waiting list

  @LOG-4 @todo
  Scenario: Open the Appointment Log page
    The page opens from the Logging menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Logging" label in the menu list
    4. Select the "Appointment Log" label in the expanded list

    Expected, with the number of the step:
    [4] The APPOINTMENT_LOG page opens
    [4] See the "Appointment Log" screen

  @LOG-5 @todo
  Scenario: Open the Run Log
    The page opens from the Logging menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Logging" label in the menu list
    4. Select the "Run Log" label in the expanded list

    Expected, with the number of the step:
    [4] The RUN_LOG page opens
    [4] See the "Run Logs" screen

  @LOG-7 @todo
  Scenario: Open the Connection Log page
    The page opens from the Logging menu
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Logging" label in the menu list
    4. Select the "Connection Log" label in the expanded list

    Expected, with the number of the step:
    [4] The CONNECTION_LOG page opens
    [4] See the "Connection Logs" screen
