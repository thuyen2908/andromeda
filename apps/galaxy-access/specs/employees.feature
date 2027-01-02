Feature: Employees

  @EMP-1 @web
  Scenario: Create an employee, find it, then delete it
    Given the merchant is signed in
    When I open Employees
    And I create an employee with commission
    Then the new employee is listed with the Employee role
    When I delete the new employee
    Then the new employee is not listed

  # Merged from:
  # - EMP-2: Edit an employee, clock in from Clock In: the employee is still in the queue
  # - EMP-3: Edit an employee, clock in from Clock In Others: the employee is still in the queue
  @EMP-2 @web
  Scenario: Edit an employee, still in the queue
    Given the merchant is signed in
    When I open Employees
    And I create an employee with commission
    And I change the new employee's Nails commission to 65
    Then I see the message "The data item has been saved successfully!"
    When I go back to the home page
    And I clock in as the new employee
    Then the new employee is in the queue
    When I clock out as the new employee
    And I open Employees
    And I change the new employee's Nails commission to 75
    Then I see the message "The data item has been saved successfully!"
    When I go back to the home page
    And I open Clock In Others
    And I clock in the new employee from Clock In Others
    And I go back to the home page
    Then the new employee is in the queue
    When I clock out as the new employee
    And I open Employees
    And I delete the new employee
    Then the new employee is not listed
