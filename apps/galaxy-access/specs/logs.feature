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
