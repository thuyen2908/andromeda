Feature: Employees

  @EMP-1 @todo
  Scenario: Create an employee, find it, then delete it
    All tabs of the employee form are filled and saved

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Click on the header menu
    3. Select the "Back Office" label in the menu list
    4. Select the "Employees" label in the expanded list
    5. Click on the "Add New" button (wait until the page is loaded)
    6. Fill a unique employee first name with prefix "AutoTestFirstName"
    7. Fill a unique employee nick name with prefix "AutoTestNickName"
    8. Select the "Job Title" with value "Nail Tech"
    9. Select the "Role Tech" with value "Employee"
    10. Click on the "Get New Password" button
    11. Click on the "Same as Business Hours" button
    12. Select the "Compensation Info" tab
    13. Select the "Payroll Type" with value "Commission"
    14. Fill the "Non-cash tip" field with value "100"
    15. Select the "Non-cash Tip Option" with value "Add To Check"
    16. Fill the Commission Services "Massage" with value "60" for the new employee
    17. Fill the Commission Services "Facial" with value "50" for the new employee
    18. Fill the Commission Services "Hair" with value "40" for the new employee
    19. Fill the Commission Services "Nail" with value "30" for the new employee
    20. Fill the Commission Services "Waxing" with value "20" for the new employee
    21. Fill the Commission Services "Eyelash" with value "10" for the new employee
    22. Select the "Service/Product" tab
    23. Switch ON Service,Product select all
    24. Select the "Advanced" tab
    25. Switch OFF "Appointment Book" in the selected tab
    26. Select the "Queue Group" tab
    27. Switch ON Queue group select all
    28. Select the "Default Queue Group For Appt" with value "Nails"
    29. Click on the "Save" button (wait until the page is loaded)
    30. Search for "current employee"
    31. Click on the action "Delete" button for item "current employee"
    32. Click on the "Delete" button in the popup dialog

    Expected, with the number of the step:
    [4] The EMPLOYEES page opens
    [4] See the "Employees" screen
    [5] The EMPLOYEES_CREATE page opens
    [5] See the "Create Employee" screen
    [29] See the "Employees" screen
    [30] See the new Employee "current employee", Role "Employee", in the Employees list
    [31] See a popup dialog with title "Delete Confirmation"
    [32] Do NOT see the Employee "current employee" in the Employees list

  # Merged from:
  # - EMP-2: Edit an employee, clock in from Clock In: the employee is still in the queue
  # - EMP-3: Edit an employee, clock in from Clock In Others: the employee is still in the queue
  @EMP-2 @todo
  Scenario: Edit an employee, still in the queue

    Part EMP-2: Edit an employee, clock in from Clock In: the employee is still in the queue
    An employee whose information was changed (commission) is listed in the queue after clocking in again from the Clock In function

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Clock out the timesheet with PIN "<PIN: GaGa>"
    3. Click on the header menu
    4. Select the "Back Office" label in the menu list
    5. Select the "Employees" label in the expanded list
    6. Search for "GaGa"
    7. Open the employee "GaGa" edit page (wait until the loading spinner disappears)
    8. Select the "Compensation Info" tab
    9. Change Commission Services "Nails" to a random percent from 50 to 90
    10. Click on the "Save" button
    11. Go back to the HOME page
    12. Clock in the timesheet with PIN "<PIN: GaGa>" by UI

    Data:
    Technician: GaGa
    Search value: GaGa

    Expected, with the number of the step:
    [5] The EMPLOYEES page opens
    [7] See the "Edit Employee: GaGa" screen
    [10] Toast message "The data item has been saved successfully!" is shown, then disappears
    [12] See the employee "GaGa" in the employee list

    Part EMP-3: Edit an employee, clock in from Clock In Others: the employee is still in the queue
    An employee whose information was changed (commission) is listed in the queue after clocking in again from the Clock In Others function

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page (wait until the page is loaded)
    2. Clock out the timesheet with PIN "<PIN: Guru>"
    3. Click on the header menu
    4. Select the "Back Office" label in the menu list
    5. Select the "Employees" label in the expanded list
    6. Search for "Guru"
    7. Open the employee "Guru" edit page (wait until the loading spinner disappears)
    8. Select the "Compensation Info" tab
    9. Change Commission Services "Nails" to a random percent from 50 to 90
    10. Click on the "Save" button
    11. Go back to the HOME page
    12. Click on the functions
    13. Select the "Clock In Others" on the Daily Task
    14. Search for "Guru"
    15. Click button clock in for employee "Guru"
    16. Go back to the HOME page (wait until the page is loaded)

    Data:
    Technician: Guru
    Search value: Guru

    Expected, with the number of the step:
    [5] The EMPLOYEES page opens
    [7] See the "Edit Employee: Guru" screen
    [10] Toast message "The data item has been saved successfully!" is shown, then disappears
    [13] The CLOCK_IN_OTHERS page opens
    [13] See the "Clock In Others" screen
    [15] See the no results found
    [16] See the employee "Guru" in the employee list
