Feature: Back office

  Background:
    Given the merchant is signed in

  # Merged from:
  # - ADMIN-1: Open the Customers page
  # - ADMIN-22: Create, edit and delete a customer
  @ADMIN-1 @web @android
  Scenario: Customers
    When I open the function "Customers" with the PIN of the role "Owner"
    Then I see the page "Customers"
    When I add the customer "Auto Customer"
    Then the app says "The data item has been saved successfully!"
    When I search for "Auto Customer"
    Then the list shows "Auto Customer" with "(480) 555-01"
    When I open the customer "Auto Customer"
    Then I see the details of the customer "Auto Customer"
    When I open the tab "Tickets"
    And I open the tab "Information"
    And I change the note of the customer to "Auto note"
    Then the changed customer is saved
    When I search for "Auto Customer"
    And I open the customer "Auto Customer"
    Then the note of the customer is "Auto note"
    When I go back to the list
    And I search for "Auto Customer"
    Then the list shows "Auto Customer" with "(480) 555-01"
    When I delete "Auto Customer"
    Then the app says "Customer deleted successfully."
    And the list does not show "Auto Customer"

  # Merged from:
  # - ADMIN-2: Open the Departments page
  # - ADMIN-3: Create a department
  # - ADMIN-4: Copy a department
  # - ADMIN-6: Open the Menu Categories page
  # - ADMIN-7: Add and delete a menu category
  @ADMIN-2 @web @android
  Scenario: Departments and categories
    When I open "Back Office > Departments" in the menu with the PIN of the role "Owner"
    Then I see the page "Departments"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Back Office > Menu Categories" in the menu with the PIN of the role "Owner"
    Then I see the page "Menu Categories"
    When I add the menu category "Auto Category"
    Then the app says "The data item has been saved successfully!"
    When I search for "Auto Category"
    Then the list shows "Auto Category" with "Service"
    When I delete "Auto Category"
    Then the app says "The category has been deleted successfully!"
    And the list does not show "Auto Category"

    # Not automated yet:
    # Because of a bug, our test store shows no "Delete" here, so a test would leave its record there.
    # Other stores show it to the same role.
    #
    # Part ADMIN-3: Create a department
    # A new department is saved, found and cleaned up
    # Note: It was switched off in the old web tests.
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    # - Old test is currently marked @skip
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Click on the header menu
    # 3. Select the "Back Office" label in the menu list
    # 4. Select the "Departments" label in the expanded list
    # 5. Click on the "Refresh" button
    # 6. Click on the "Add New" button
    # 7. Fill the "Department Name" field with value "Pedicure & Manicure"
    # 8. Select the "Department Type" with value "Service"
    # 9. Click on the "Save" button
    # 10. Search for "Pedicure & Manicure"
    # 11. Click on the action "Delete" button for item "Pedicure & Manicure"
    # 12. Click on the "Delete" button in the popup dialog
    #
    # Data:
    # Search value: Pedicure & Manicure
    #
    # Expected, with the number of the step:
    # [4] The DEPARTMENT page opens
    # [4] See the "Departments" screen
    # [6] See a popup dialog with title "Create New Department"
    # [9] See the toast message "The data item has been created successfully" visible
    # [10] See the new "name" "Pedicure & Manicure", created at today, in the list
    # [10] Department type should be "Service"
    # [11] See a popup dialog with title "Delete Confirmation"
    # [12] See the toast message "The data item has been permanently deleted successfully" visible
    #
    # Part ADMIN-4: Copy a department
    # A new department is created from a copy and cleaned up
    # Note: It was switched off in the old web tests.
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    # - Old test is currently marked @skip
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Click on the header menu
    # 3. Select the "Back Office" label in the menu list
    # 4. Select the "Departments" label in the expanded list
    # 5. Click on the "Refresh" button
    # 6. Search for "Nails"
    # 7. Click on the action "Copy" button for item "Nails"
    # 8. Click on the "confirm" button in the popup dialog
    # 9. Fill the "Department Name" field with value "Fancy Nails"
    # 10. Click on the "Save" button
    # 11. Search for "Fancy Nails"
    # 12. Double click on the department row "Fancy Nails"
    # 13. Click on the "Cancel" button
    # 14. Search for "Fancy Nails"
    # 15. Click on the action "Delete" button for item "Fancy Nails"
    # 16. Click on the "Delete" button in the popup dialog
    # 17. Click on the "Refresh" button
    #
    # Data:
    # Search value: Nails, Fancy Nails
    #
    # Expected, with the number of the step:
    # [4] The DEPARTMENT page opens
    # [4] See the "Departments" screen
    # [6] See department "Nails" in the list
    # [7] See a popup dialog with title "Copy Confirmation"
    # [8] See a popup dialog with title "Edit Department: Nails (0)"
    # [10] See the toast message "The data item has been updated successfully" visible
    # [11] See the new "name" "Fancy Nails", created at today, in the list
    # [12] See a popup dialog with title "Edit Department: Fancy Nails"
    # [12] The department name should be "Fancy Nails"
    # [12] The department type should be "Service"
    # [15] See a popup dialog with title "Delete Confirmation"
    # [16] See the toast message "The data item has been permanently deleted successfully" visible

  # Merged from:
  # - ADMIN-8: Open the Menu Items page
  # - ADMIN-9: Add and delete a menu item
  @ADMIN-8
  Scenario Outline: Menu items
    When I open "Back Office > Menu Items" in the menu with the PIN of the role "Owner"
    Then I see the page "Menu Items"
    When I add the hidden menu item "Auto Item" to the department "Nails" and the category "WAXING"
    Then the app says "Product Auto Item saved successfully."
    When I search for "Auto Item"
    Then the list shows "Auto Item" with "$888.00"
    When I delete "Auto Item"
    Then the app says <message>
    And the list does not show "Auto Item"

    @web
    Examples:
      | message                                                    |
      | "The data item has been permanently deleted successfully" |

    @android
    Examples:
      | message                                  |
      | "The item has been deleted successfully!" |

  # Merged from:
  # - ADMIN-5: Create a discount
  # - ADMIN-10: Open the Positions page
  # - ADMIN-11: Add and delete a position
  # - ADMIN-12: Open the Tax page
  # - ADMIN-13: Add and delete a tax
  # - ADMIN-14: Open the Void Reasons page
  # - ADMIN-15: Add and delete a void reason
  @ADMIN-5 @web @android
  Scenario: Discounts, positions, taxes and reasons
    When I open "Back Office > Discounts" in the menu with the PIN of the role "Owner"
    Then I see the page "Discounts"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Back Office > Positions" in the menu with the PIN of the role "Owner"
    Then I see the page "Positions"
    When I add the position "Auto Position"
    Then the app says "The data item has been saved successfully!"
    When I search for "Auto Position"
    Then the list shows "Auto Position" with "$0.00"
    When I delete "Auto Position"
    Then the app says "The job code has been deleted successfully!"
    And the list does not show "Auto Position"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Back Office > Tax" in the menu with the PIN of the role "Owner"
    Then I see the page "Tax"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Back Office > Void Reasons" in the menu with the PIN of the role "Owner"
    Then I see the page "Void Reasons"
    # Not automated yet:
    # Because of a bug, our test store shows no "Delete" for discounts and void reasons, and no "Add New" for taxes.
    # Other stores show them to the same role. Without "Delete", a test would leave its record in the store.
    #
    # Part ADMIN-5: Create a discount
    # A new discount is saved, found and cleaned up
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Click on the header menu
    # 3. Select the "Back Office" label in the menu list
    # 4. Select the "Discounts" label in the expanded list
    # 5. Click on the "Refresh" button
    # 6. Delete the Discount "Auto Discount" if it already exists
    # 7. Click on the "Add New" button
    # 8. Select the Discount method "Percent"
    # 9. Fill the Discount name with a unique name starting with "Auto Discount"
    # 10. Fill the "DisplayDC" field with value "Auto Discount Display"
    # 11. Fill the "Amount Discount" field with value "50"
    # 12. Click on the "Save" button
    # 13. Click on the "Refresh" button
    # 14. Click on the action "Delete" button for item "current discount"
    # 15. Click on the "Delete" button in the popup dialog
    #
    # Expected, with the number of the step:
    # [4] The DISCOUNT page opens
    # [4] See the "Discounts" screen
    # [7] The DISCOUNT_CREATE page opens
    # [7] See the "Create Discount" screen
    # [12] See the toast message "The data item has been saved successfully!" visible
    # [12] See the "Discounts" screen
    # [13] See the new Discount "current discount", Amount "50.00%", in the Discounts list
    # [14] See a popup dialog with title "Delete Confirmation"
    # [15] See the toast message "The discount has been deleted successfully!" visible
    #
    # Part ADMIN-13: Add and delete a tax
    # The tax is saved, found and deleted
    # Note: It was switched off in the old web tests.
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    # - Old test is currently marked @skip
    #
    # Steps:
    # 1. Open the TAX page
    # 2. Click on the "Add New" button
    # 3. Fill the "Tax Name" field with value "AutoTestTax"
    # 4. Fill the "Value Tax" field with value "10"
    # 5. Click on checkbox Active
    # 6. Click on the "Save" button in the popup dialog
    # 7. Search for "AutoTestTax"
    # 8. Click on the action "Delete" button for item "AutoTestTax"
    # 9. Click on the "Delete" button in the popup dialog
    #
    # Data:
    # Search value: AutoTestTax
    #
    # Expected, with the number of the step:
    # [1] See the "Tax" screen
    # [2] See a popup dialog with title "Create New Tax"
    # [5] Active button should be ON with value true
    # [6] See the toast message "AutoTestTax created successfully" visible
    # [7] See the new "name" "AutoTestTax", created at today, in the list
    # [8] See a popup dialog with title "Delete Confirmation"
    # [9] See the toast message "Tax deleted successfully" visible
    #
    # Part ADMIN-15: Add and delete a void reason
    # The reason is saved, found and deleted
    # Note: It was switched off in the old web tests, because it had to be fixed.
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    # - Old test is currently marked @skip @fix
    #
    # Steps:
    # 1. Open the VOID_REASONS page
    # 2. Click on the "Add New" button
    # 3. Fill the "Void Reason" field with value "AutoTestVoidReason"
    # 4. Click on the "Save" button in the popup dialog
    # 5. Search for "AutoTestVoidReason"
    # 6. Click on the action "Delete" button for item "AutoTestVoidReason"
    # 7. Click on the "Delete" button in the popup dialog
    #
    # Data:
    # Search value: AutoTestVoidReason
    #
    # Expected, with the number of the step:
    # [1] See the "Void Reasons" screen
    # [2] See a popup dialog with title "Create New Reason"
    # [3] Active button should be ON with value true
    # [4] See the toast message "The data item has been added successfully" visible
    # [6] See a popup dialog with title "Delete Confirmation"
    # [7] See the toast message "The data has been deleted permanently successfully" visible

  # Merged from:
  # - ADMIN-16: Open the Appointment Colors page
  # - ADMIN-17: Open the Appointment Types page
  # - ADMIN-18: Open the Cash In / Cash Out page
  # - ADMIN-19: Open the Online Gift Card Inventory page
  # - ADMIN-20: Open the Paid Online Gift Card page
  # - ADMIN-21: Open the Synchronize popup
  @ADMIN-16 @web @android
  Scenario: Open the other pages
    When I open "Back Office > Appointment > Appointment Colors" in the menu with the PIN of the role "Owner"
    Then I see the page "Appointment Color" with "Apply"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Back Office > Appointment > Appointment Types" in the menu with the PIN of the role "Owner"
    Then I see the page "Appointment Types" with "Actions"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Manager > Online Gift Card Inventory" in the menu with the PIN of the role "Owner"
    Then I see the page "Online Gift Card Inventory" with "Used Status"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Manager > Paid Online Gift Card" in the menu with the PIN of the role "Owner"
    Then I see the page "Paid Online Gift Card" with "Purchase Date"
    When I go back to the home page
    Then the home page shows the technicians
    When I open the function "Cash In/Out" with the PIN of the role "Owner"
    Then I see the page "Cash In/Out" with "Received By"
    When I go back to the home page
    Then the home page shows the technicians
    When I open "Synchronize" in the menu
    Then I see the window "Synchronize" with the button "Sync"

  # Only on the web: the theme counts for the whole store, so two of these at the same time would disturb each other.
  @ADMIN-23 @web
  Scenario: Change the theme of the app
    When I open "Customize" in the menu
    And I apply the theme "Glow"
    And I go back to the home page
    Then the home page shows the technicians
    And the app has the theme "Glow"
    When I open "Customize" in the menu
    And I apply the theme "Pink"
    And I go back to the home page
    Then the home page shows the technicians
    And the app has the theme "Pink"
