Feature: Logs

  Background:
    Given the merchant is signed in

  # Merged from:
  # - LOG-1: Open the Waiting Log
  # - LOG-3: Open the Activity Log
  # - LOG-4: Open the Appointment Log page
  # - LOG-5: Open the Run Log
  # - LOG-6: Open the log of inbound SMS
  # - LOG-7: Open the Connection Log page
  @LOG-1 @web @android
  Scenario: Open every log
    When I open the log "Waiting Log" with the PIN of the role "Owner"
    Then I see the page "Waiting List Log"
    When I go back to the home page
    Then the home page shows the technicians
    When I open the log "Inbound SMS" with the PIN of the role "Owner"
    Then I see the page "Inbound SMS"
    When I go back to the home page
    Then the home page shows the technicians
    When I open the log "Activity Log" with the PIN of the role "Owner"
    Then I see the page "Activity Log"

    # Not automated yet:
    #
    # Part LOG-4: Open the Appointment Log page
    # The page opens from the Logging menu
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Click on the header menu
    # 3. Select the "Logging" label in the menu list
    # 4. Select the "Appointment Log" label in the expanded list
    #
    # Expected, with the number of the step:
    # [4] The APPOINTMENT_LOG page opens
    # [4] See the "Appointment Log" screen
    #
    # Part LOG-5: Open the Run Log
    # The page opens from the Logging menu
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Click on the header menu
    # 3. Select the "Logging" label in the menu list
    # 4. Select the "Run Log" label in the expanded list
    #
    # Expected, with the number of the step:
    # [4] The RUN_LOG page opens
    # [4] See the "Run Logs" screen
    #
    # Part LOG-7: Open the Connection Log page
    # The page opens from the Logging menu
    # Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Click on the header menu
    # 3. Select the "Logging" label in the menu list
    # 4. Select the "Connection Log" label in the expanded list
    #
    # Expected, with the number of the step:
    # [4] The CONNECTION_LOG page opens
    # [4] See the "Connection Logs" screen
