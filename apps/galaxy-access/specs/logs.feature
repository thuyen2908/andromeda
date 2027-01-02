Feature: Logs

  Background:
    Given the merchant is signed in

  # Merged from:
  # - LOG-1: Open the Waiting Log
  # - LOG-3: Open the Activity Log
  # - LOG-4: Open the Appointment Log page
  # - LOG-5: Open the Run Log
  # - LOG-6: Open the log of inbound SMS
  # - LOG-8: Open the Promotion Log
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
    When I open the log "Promotion Log" with the PIN of the role "Owner"
    Then I see the page "Promotion Log"
    When I go back to the home page
    Then the home page shows the technicians
    When I open the log "Appointment Log" with the PIN of the role "Owner"
    Then I see the page "Appointment Log"
    When I go back to the home page
    Then the home page shows the technicians
    When I open the log "Run Log" with the PIN of the role "Owner"
    Then I see the page "Run Logs"
    When I go back to the home page
    Then the home page shows the technicians
    When I open the log "Activity Log" with the PIN of the role "Owner"
    Then I see the page "Activity Log"
