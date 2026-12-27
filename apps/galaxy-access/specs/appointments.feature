Feature: Appointments

  Background:
    Given the merchant is signed in

  @APT-11 @web @android
  Scenario: Refuse an appointment on a past date
    When I open the appointment book
    Then the book shows today, with a column for "Any Technician"
    When I go to the day before
    Then the book shows yesterday
    When I try to book "Any Technician" at "10:00 AM"
    Then I see the message "Cannot make appointment prior to today"

  @APT-7 @web @android
  Scenario: Show today again when I reopen the appointment book
    When I open the appointment book
    Then the book shows today, with a column for "Any Technician"
    When I go to the next day
    Then the book shows tomorrow
    When I go back to the home page
    Then the home page shows the technicians
    When I open the appointment book
    Then the book shows today

  @APT-3 @web-ai @android-ai
  Scenario: Open the zoom control
    When I open the appointment book
    Then the book has a column for "Any Technician" and an icon to zoom
    When I open the zoom control
    Then I see a popup with the text "Zoom In / Zoom Out"
