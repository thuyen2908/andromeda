Feature: Back office

  # Merged from:
  # - ADMIN-1: Open the Customers page
  # - ADMIN-22: Create, edit and delete a customer
  @ADMIN-1 @todo
  Scenario: Customers

    Part ADMIN-1: Open the Customers page
    Customers opens from the menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the functions
    3. Select the "Customers" on the Daily Task

    Expected, with the number of the step:
    [3] The CUSTOMERS page opens
    [3] See the "Customers" screen

    Part ADMIN-22: Create, edit and delete a customer
    A customer is saved, found, changed and removed again
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Customers" label in the menu list
    4. Click on the "Add New Customer" button
    5. Fill the name "Cuong Jayden" and a new phone number
    6. Click on the "Save" button
    7. Search for "Cuong Jay"
    8. Click on the edit button of the customer
    9. Open "Tickets", then "Information"
    10. Click on the "Edit" button, add a note and click on "Save"
    11. Search for "Cuong Jay"
    12. Click on the delete button of the customer, then on "Delete"
    13. Search for "Cuong Jay"

    Expected, with the number of the step:
    [3] The CUSTOMERS page opens
    [4] See a popup dialog with title "Create New Customer"
    [4] See the default loyalty program "2 Points = $1"
    [6] The CUSTOMERS page opens
    [7] See 1 result
    [8] See the name "Cuong Jayden"
    [11] See 1 result
    [12] See a popup dialog with title "Delete Confirmation"
    [13] See no result

  # Merged from:
  # - ADMIN-2: Open the Departments page
  # - ADMIN-3: Create a department
  # - ADMIN-4: Copy a department
  # - ADMIN-6: Open the Menu Categories page
  # - ADMIN-7: Add and delete a menu category
  # - ADMIN-8: Open the Menu Items page
  # - ADMIN-9: Add and delete a menu item
  @ADMIN-2 @todo
  Scenario: Departments, categories and items

    Part ADMIN-2: Open the Departments page
    Back Office > Departments opens

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Departments" label in the expanded list

    Expected, with the number of the step:
    [4] The DEPARTMENT page opens
    [4] See the "Departments" screen

    Part ADMIN-3: Create a department
    A new department is saved, found and cleaned up
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Departments" label in the expanded list
    5. Click on the "Refresh" button
    6. Click on the "Add New" button
    7. Fill the "Department Name" field with value "Pedicure & Manicure"
    8. Select the "Department Type" with value "Service"
    9. Click on the "Save" button
    10. Search for "Pedicure & Manicure"
    11. Click on the action "Delete" button for item "Pedicure & Manicure"
    12. Click on the "Delete" button in the popup dialog

    Data:
    Search value: Pedicure & Manicure

    Expected, with the number of the step:
    [4] The DEPARTMENT page opens
    [4] See the "Departments" screen
    [6] See a popup dialog with title "Create New Department"
    [9] See the toast message "The data item has been created successfully" visible
    [10] See the new "name" "Pedicure & Manicure", created at today, in the list
    [10] Department type should be "Service"
    [11] See a popup dialog with title "Delete Confirmation"
    [12] See the toast message "The data item has been permanently deleted successfully" visible

    Part ADMIN-4: Copy a department
    A new department is created from a copy and cleaned up
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Departments" label in the expanded list
    5. Click on the "Refresh" button
    6. Search for "Nails"
    7. Click on the action "Copy" button for item "Nails"
    8. Click on the "confirm" button in the popup dialog
    9. Fill the "Department Name" field with value "Fancy Nails"
    10. Click on the "Save" button
    11. Search for "Fancy Nails"
    12. Double click on the department row "Fancy Nails"
    13. Click on the "Cancel" button
    14. Search for "Fancy Nails"
    15. Click on the action "Delete" button for item "Fancy Nails"
    16. Click on the "Delete" button in the popup dialog
    17. Click on the "Refresh" button

    Data:
    Search value: Nails, Fancy Nails

    Expected, with the number of the step:
    [4] The DEPARTMENT page opens
    [4] See the "Departments" screen
    [6] See department "Nails" in the list
    [7] See a popup dialog with title "Copy Confirmation"
    [8] See a popup dialog with title "Edit Department: Nails (0)"
    [10] See the toast message "The data item has been updated successfully" visible
    [11] See the new "name" "Fancy Nails", created at today, in the list
    [12] See a popup dialog with title "Edit Department: Fancy Nails"
    [12] The department name should be "Fancy Nails"
    [12] The department type should be "Service"
    [15] See a popup dialog with title "Delete Confirmation"
    [16] See the toast message "The data item has been permanently deleted successfully" visible

    Part ADMIN-6: Open the Menu Categories page
    Back Office > Menu Categories opens

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Menu Categories" label in the expanded list

    Expected, with the number of the step:
    [4] The CATEGORIES page opens
    [4] See the "Menu Categories" screen

    Part ADMIN-7: Add and delete a menu category
    The category is saved, found and deleted
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Menu Categories" label in the expanded list
    5. Click on the "New Category" button
    6. Fill the "Category Name" field with value "AutoTestMenuCategory" (wait 1s)
    7. Fill the "Check-in Name" field with value "AutoTestMenuCategory"
    8. Click on the check-box "Add to CheckIn" button
    9. Select the "Employees Show on Check-In" tab
    10. Click on the check-box Select All button
    11. Click on the "Save" button
    12. Click on the "Refresh" button
    13. Search for "AutoTestMenuCategory"
    14. Click on the action "Delete" button for item "AutoTestMenuCategory"
    15. Click on the "Delete" button in the popup dialog

    Data:
    Search value: AutoTestMenuCategory

    Expected, with the number of the step:
    [4] The CATEGORIES page opens
    [4] See the "Menu Categories" screen
    [5] The CATEGORIES_CREATE page opens
    [5] See the "Create Menu Category" screen
    [11] See the toast message "The data item has been created successfully" visible
    [13] See the new Menu Category  "AutoTestMenuCategory", Category Type "Service", in the Menu Categories list
    [14] See a popup dialog with title "Delete Confirmation"
    [15] See the toast message "The data has been deleted permanently successfully" visible

    Part ADMIN-8: Open the Menu Items page
    Back Office > Menu Items opens

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Menu Items" label in the expanded list

    Expected, with the number of the step:
    [4] The PRODUCTS page opens
    [4] See the "Menu Items" screen

    Part ADMIN-9: Add and delete a menu item
    The item is saved, found and deleted
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Menu Items" label in the expanded list
    5. Click on the "New Service" button
    6. Fill the "Item Name" field with value "AutoTestMenuItem" (wait 1s)
    7. Fill the "Online Appt book item name" field with value "AutoTestMenuItem" (wait 1s)
    8. Fill the "Regular Price" field with value "888"
    9. Fill the "Service Duration" field with value "30"
    10. Select the "Department menu item" with value "Nails"
    11. Select the "Category menu item" with value "WAXING"
    12. Select the "Advance" tab
    13. Switch ON "Taxable"
    14. Switch ON "Hide"
    15. Click on the "Save" button
    16. Click on the "Refresh" button
    17. Search for "AutoTestMenuItem"
    18. Click on the action "Delete" button for item "AutoTestMenuItem"
    19. Click on the "Delete" button in the popup dialog

    Data:
    Search value: AutoTestMenuItem

    Expected, with the number of the step:
    [4] The PRODUCTS page opens
    [4] See the "Menu Items" screen
    [5] The PRODUCTS_CREATE_MENU_ITEM page opens
    [15] See the toast message "The data has been added successfully" visible
    [17] See the new item "AutoTestMenuItem", Category "WAXING", in the Menu Items list
    [17] See the new "name" "AutoTestMenuItem", created at today, in the list
    [18] See a popup dialog with title "Delete Confirmation"
    [19] See the toast message "The data has been deleted permanently successfully" visible

  # Merged from:
  # - ADMIN-5: Create a discount
  # - ADMIN-10: Open the Positions page
  # - ADMIN-11: Add and delete a position
  # - ADMIN-12: Open the Tax page
  # - ADMIN-13: Add and delete a tax
  # - ADMIN-14: Open the Void Reasons page
  # - ADMIN-15: Add and delete a void reason
  @ADMIN-5 @todo
  Scenario: Discounts, positions, taxes and reasons

    Part ADMIN-5: Create a discount
    A new discount is saved, found and cleaned up

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Discounts" label in the expanded list
    5. Click on the "Refresh" button
    6. Delete the Discount "Auto Discount" if it already exists
    7. Click on the "Add New" button
    8. Select the Discount method "Percent"
    9. Fill the Discount name with a unique name starting with "Auto Discount"
    10. Fill the "DisplayDC" field with value "Auto Discount Display"
    11. Fill the "Amount Discount" field with value "50"
    12. Click on the "Save" button
    13. Click on the "Refresh" button
    14. Click on the action "Delete" button for item "current discount"
    15. Click on the "Delete" button in the popup dialog

    Expected, with the number of the step:
    [4] The DISCOUNT page opens
    [4] See the "Discounts" screen
    [7] The DISCOUNT_CREATE page opens
    [7] See the "Create Discount" screen
    [12] See the toast message "The data item has been saved successfully!" visible
    [12] See the "Discounts" screen
    [13] See the new Discount "current discount", Amount "50.00%", in the Discounts list
    [14] See a popup dialog with title "Delete Confirmation"
    [15] See the toast message "The discount has been deleted successfully!" visible

    Part ADMIN-10: Open the Positions page
    Back Office > Positions opens

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Positions" label in the expanded list

    Expected, with the number of the step:
    [4] The POSITIONS page opens
    [4] See the "Positions" screen

    Part ADMIN-11: Add and delete a position
    The position is saved, found and deleted
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Positions" label in the expanded list
    5. Click on the "Add New" button
    6. Fill the "Position Name" field with value "AutoTestPosition"
    7. Fill the "Regular Rate" field with value "100"
    8. Fill the "Overtime Rate" field with value "150"
    9. Click on the "Save" button in the popup dialog
    10. Click on the "Refresh" button
    11. Search for "AutoTestPosition"
    12. Click on the action "Delete" button for item "AutoTestPosition"
    13. Click on the "Delete" button in the popup dialog

    Data:
    Search value: AutoTestPosition

    Expected, with the number of the step:
    [4] The POSITIONS page opens
    [4] See the "Positions" screen
    [5] See a popup dialog with title "Create New Position Type"
    [9] See the toast message "The data item has been created successfully" visible
    [11] See the new "jobName" "AutoTestPosition", created at today, in the list
    [12] See a popup dialog with title "Delete Confirmation"
    [13] See the toast message "The data has been deleted permanently successfully" visible

    Part ADMIN-12: Open the Tax page
    The list of taxes is displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Tax" label in the expanded list

    Expected, with the number of the step:
    [4] The TAX page opens
    [4] See the "Tax" screen

    Part ADMIN-13: Add and delete a tax
    The tax is saved, found and deleted
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip

    Steps:
    1. Open the TAX page
    2. Click on the "Add New" button
    3. Fill the "Tax Name" field with value "AutoTestTax"
    4. Fill the "Value Tax" field with value "10"
    5. Click on checkbox Active
    6. Click on the "Save" button in the popup dialog
    7. Search for "AutoTestTax"
    8. Click on the action "Delete" button for item "AutoTestTax"
    9. Click on the "Delete" button in the popup dialog

    Data:
    Search value: AutoTestTax

    Expected, with the number of the step:
    [1] See the "Tax" screen
    [2] See a popup dialog with title "Create New Tax"
    [5] Active button should be ON with value true
    [6] See the toast message "AutoTestTax created successfully" visible
    [7] See the new "name" "AutoTestTax", created at today, in the list
    [8] See a popup dialog with title "Delete Confirmation"
    [9] See the toast message "Tax deleted successfully" visible

    Part ADMIN-14: Open the Void Reasons page
    The list of void reasons is displayed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Void Reasons" label in the expanded list

    Expected, with the number of the step:
    [4] The VOID_REASONS page opens
    [4] See the "Void Reasons" screen

    Part ADMIN-15: Add and delete a void reason
    The reason is saved, found and deleted
    Note: It was switched off in the old web tests, because it had to be fixed.

    Before:
    - Logged in to the salon; HOME page is available
    - Old test is currently marked @skip @fix

    Steps:
    1. Open the VOID_REASONS page
    2. Click on the "Add New" button
    3. Fill the "Void Reason" field with value "AutoTestVoidReason"
    4. Click on the "Save" button in the popup dialog
    5. Search for "AutoTestVoidReason"
    6. Click on the action "Delete" button for item "AutoTestVoidReason"
    7. Click on the "Delete" button in the popup dialog

    Data:
    Search value: AutoTestVoidReason

    Expected, with the number of the step:
    [1] See the "Void Reasons" screen
    [2] See a popup dialog with title "Create New Reason"
    [3] Active button should be ON with value true
    [4] See the toast message "The data item has been added successfully" visible
    [6] See a popup dialog with title "Delete Confirmation"
    [7] See the toast message "The data has been deleted permanently successfully" visible

  # Merged from:
  # - ADMIN-16: Open the Appointment Colors page
  # - ADMIN-17: Open the Appointment Types page
  # - ADMIN-18: Open the Cash In / Cash Out page
  # - ADMIN-19: Open the Online Gift Card Inventory page
  # - ADMIN-20: Open the Paid Online Gift Card page
  # - ADMIN-21: Open the Synchronize popup
  # - ADMIN-23: Change the theme of the app
  # - LOG-4: Open the Appointment Log page
  # - LOG-5: Open the Run Log
  # - LOG-7: Open the Connection Log page
  @ADMIN-16 @todo
  Scenario: Open the other pages

    Part ADMIN-16: Open the Appointment Colors page
    Back Office > Appointment > Appointment Colors opens

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Appointment" label in the expanded list
    5. Select the "Appointment Colors" label in the expanded list

    Expected, with the number of the step:
    [5] The APPOINTMENT_COLOR page opens
    [5] See the "Appointment Color" screen

    Part ADMIN-17: Open the Appointment Types page
    Back Office > Appointment > Appointment Types opens

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Appointment" label in the expanded list
    5. Select the "Appointment Types" label in the expanded list

    Expected, with the number of the step:
    [5] The APPOINTMENT_TYPES page opens
    [5] See the "Appointment Types" screen

    Part ADMIN-18: Open the Cash In / Cash Out page
    The page opens from the function menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the functions
    3. Select the "Cash In/Out" on the Daily Task

    Expected, with the number of the step:
    [3] The CASH_IN_OUT page opens
    [3] See the "Cash In/Out" screen

    Part ADMIN-19: Open the Online Gift Card Inventory page
    The page opens from the menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Online Gift Card Inventory" label in the expanded list

    Expected, with the number of the step:
    [4] The ONLINE_GIFT_CARD_INVENTORY page opens
    [4] See the "Online Gift Card Inventory" screen

    Part ADMIN-20: Open the Paid Online Gift Card page
    The page opens from the menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the header menu
    3. Select the "Manager" label in the menu list
    4. Select the "Paid Online Gift Card" label in the expanded list

    Expected, with the number of the step:
    [4] The PAID_ONLINE_GIFT_CARD page opens
    [4] See the "Paid Online Gift Card" screen

    Part ADMIN-21: Open the Synchronize popup
    The popup is displayed from the menu

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Synchronize" label in the menu list

    Expected, with the number of the step:
    [3] See a popup dialog with title "Synchronize"

    Part ADMIN-23: Change the theme of the app
    A chosen theme is applied at once and saved
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Change Theme" label in the menu list
    4. Select the theme "Blush"
    5. Select the theme "Fresh"
    6. Select the theme "Default"
    7. Click on the "Save" button of the dialog

    Expected, with the number of the step:
    [3] See a popup dialog with title "Change Theme"
    [4] See the theme "Blush" applied to the app
    [5] See the theme "Fresh" applied to the app
    [7] See the theme "Default" applied to the app

    Part LOG-4: Open the Appointment Log page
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

    Part LOG-5: Open the Run Log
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

    Part LOG-7: Open the Connection Log page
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
