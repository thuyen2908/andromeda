Feature: Timesheet

  # Merged from:
  # - TIME-1: Delete a timesheet and add a new one
  # - TIME-2: Clock in, then clock out
  # - TIME-3: Clock in with "clock in others", then clock out
  # - CLOSEOUT-1: Close Out
  @TIME-1 @todo
  Scenario: Clock in and out, timesheet and Close Out

    Part TIME-1: Delete a timesheet and add a new one
    The attendance of a clocked-out technician is deleted and created again
    Note: It was switched off in the old web tests.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Brenna is clocked in
    - Old test is currently marked @skip
    - Notes from the old test: fail and need to check again

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Brenna>" by UI (wait until the page is loaded)
    3. Clock out the timesheet with PIN "<PIN: Brenna>"
    4. Click on the header menu
    5. Select the "Manager" label in the menu list
    6. Select the "Timesheet" label in the expanded list (wait until the loading spinner disappears)
    7. Search for "Brenna"
    8. Select the employee "Brenna"
    9. Click on the action "Delete" button for item "Brenna"
    10. Click on the "Delete" button in the popup dialog
    11. Click on the "Add New" button
    12. Fill the "Regular Rate" field with value "10"
    13. Click on the "Save" button in the popup dialog

    Data:
    Technician: Brenna
    Search value: Brenna

    Expected, with the number of the step:
    [2] See the employee "Brenna" in the employee list
    [3] Do NOT see the employee "Brenna" in the employee list
    [6] See the data row first visible in the page
    [9] See a popup dialog with title "Delete Confirmation"
    [10] Toast message "Item successfully deleted" is shown, then disappears
    [11] See a popup dialog with title "Create New Timesheet for Brenna"
    [13] See the toast message "Attendance has been saved successfully" visible

    Part TIME-2: Clock in, then clock out
    The technician leaves the queue after clocking out

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Tessa is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Tessa>" by UI (wait until the page is loaded)
    3. Clock out the timesheet with PIN "<PIN: Tessa>"

    Data:
    Technician: Tessa

    Expected, with the number of the step:
    [2] See the employee "Tessa" in the employee list
    [3] Do NOT see the employee "Tessa" in the employee list

    Part TIME-3: Clock in with "clock in others", then clock out
    The technician leaves the queue after clocking out

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Click on the functions
    3. Select the "Clock In Others" on the Daily Task
    4. Click button clock in for employee "Ashley"
    5. Go back to the HOME page
    6. Clock out the timesheet with PIN "<PIN: Ashley>"

    Data:
    Technician: Ashley

    Expected, with the number of the step:
    [3] The CLOCK_IN_OTHERS page opens
    [3] See the text "Clock In Others" visible
    [5] See the employee "Ashley" in the employee list
    [6] Do NOT see the employee "Ashley" in the employee list

    Part CLOSEOUT-1: Close Out

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Charlene is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Charlene>" by UI (wait until the page is loaded)
    3. Click on the functions
    4. Select the "Close Out" on the Daily Task (wait until the loading spinner disappears)
    5. Search for "Charlene" and select the result
    6. Click on the action "Clock Out" button for item "Charlene"
    7. Go back to the HOME page
    8. Click on the header menu
    9. Select the "Manager" label in the menu list
    10. Select the "Timesheet" label in the expanded list (wait until the loading spinner disappears)
    11. Search for "Charlene"
    12. Select the employee "Charlene"
    13. Go back to the HOME page

    Data:
    Technician: Charlene
    Search value: Charlene

    Expected, with the number of the step:
    [2] See the employee "Charlene" in the employee list
    [4] The CLOSE_OUT page opens
    [4] See the "Close Out" screen
    [4] See the data row first visible in the page
    [5] See "Charlene" as the first row in the search result
    [6] See the action "Clock Back In" button for item "Charlene"
    [6] See the clock out time for "Charlene" displayed in the timesheet grid
    [10] The MANAGER_TIMESHEET page opens
    [10] See the "Timesheet" screen
    [10] See the data row first visible in the page
    [12] See the clock out time for "Charlene" matches the Close Out record
    [13] Do NOT see the employee "Charlene" in the employee list
