Feature: Timesheet

  # Merged from:
  # - TIME-1: Delete a timesheet and add a new one
  # - TIME-2: Clock in, then clock out
  # - TIME-3: Clock in with "clock in others", then clock out
  # - CLOSEOUT-1: Close Out
  @TIME-1 @web @android
  Scenario: Clock in and out, timesheet and Close Out
    Given I work with "Employee 1"
    And the merchant is signed in
    When I open Timesheet for "Employee 1"
    And I remember their timesheet entries
    And I go back to the home page
    And I clock in as "Employee 1"
    Then "Employee 1" is in the queue
    When I clock out as "Employee 1"
    Then "Employee 1" is not in the queue
    When I open Timesheet for "Employee 1"
    And I delete the new timesheet entry
    Then I see the message "Item successfully deleted"
    When I add the timesheet entry again at a regular rate of 10
    Then the app confirms that it saved the attendance
    When I go back to the home page
    And I open Clock In Others
    And I clock in "Employee 1" from Clock In Others
    And I go back to the home page
    Then "Employee 1" is in the queue
    When I clock out as "Employee 1"
    Then "Employee 1" is not in the queue
    When I clock in as "Employee 1"
    And I open Timesheet for "Employee 1"
    And I remember their open timesheet entry
    And I go back to the home page
    And I open Close Out
    And I clock out "Employee 1" from Close Out
    Then Close Out shows their clock-out time and lets them clock back in
    When I open Timesheet for "Employee 1"
    Then Timesheet shows the same clock-out time
    When I go back to the home page
    Then "Employee 1" is not in the queue
    # Not automated yet: The Close Out reports are pictures without text.
