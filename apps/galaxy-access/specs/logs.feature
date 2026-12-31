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
