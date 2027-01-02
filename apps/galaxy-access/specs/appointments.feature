Feature: Appointments

  Background:
    Given the merchant is signed in

  @APT-11 @web @android @toggle-off:add-edit-past-appts
  Scenario: Refuse an appointment on a past date
    When I open the appointment book
    Then the book shows today, with a column for "Any Technician"
    When I go to the day before
    Then the book shows yesterday
    When I try to book "Any Technician" at "10:00 AM"
    Then I see the message "Cannot make appointment prior to today"

  @APT-94 @web @android @toggle-on:add-edit-past-appts
  Scenario: Book on a past date when the store allows it
    When I open the appointment book
    Then the book shows today, with a column for "Any Technician"
    When I go to the day before
    Then the book shows yesterday
    When I try to book "Any Technician" at "10:00 AM"
    Then I see the screen "Create Appointment"

  @APT-95 @web @android @toggle-off:go-back-to-current-date
  Scenario: Keep the day when I reopen the appointment book
    When I open the appointment book
    Then the book shows today, with a column for "Any Technician"
    When I go to the next day
    Then the book shows tomorrow
    When I go back to the home page
    Then the home page shows the technicians
    When I open the appointment book
    Then the book shows tomorrow

  # Merged from:
  # - APT-1: Technician columns follow the configured sort order
  # - APT-2: Technician header uses the employee color
  # - APT-3: Open the zoom control
  # - APT-4: Week view starts on the configured day of the week
  # - APT-5: Navigate Today / Day / Week / Month views
  # - APT-6: Current-time line matches the clock
  # - APT-7: Show today again when I reopen the appointment book
  # - APT-9: Unscheduled technician is hidden on the next day off
  # - APT-43: Search date range is limited to 30 days
  # - APT-44: Appointment Log date range is limited to 30 days
  @APT-1 @web @android @toggle-on:go-back-to-current-date
  Scenario: Look around the book
    When I open the appointment book
    Then the book shows today, with a column for "Any Technician"
    When I go to the next day
    Then the book shows tomorrow
    When I go back to the home page
    Then the home page shows the technicians
    When I open the appointment book
    Then the book shows today

    # Not automated yet:
    #
    # Part APT-1: Technician columns follow the configured sort order
    # Employees in the appointment book are listed in the order set in Back Office
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    # - Notes from the old test: Lane: no booking. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [2] See the employees sorted correctly
    #
    # Part APT-2: Technician header uses the employee color
    # The column headers of Any Technician and of an employee use the configured colors
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the color header for Any Technician displayed correctly
    # [2] See the color header for employee 'Anna' displayed correctly
    #
    # Part APT-3: Open the zoom control
    # The book has an icon that opens the zoom control
    # Note: AI ran this on web and Android before, and it last passed on 2026-12-30.
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    # 3. Open the zoom control
    #
    # Expected, with the number of the step:
    # [2] See a column for "Any Technician" and an icon to zoom
    # [3] See a popup with the text "Zoom In / Zoom Out"
    #
    # Part APT-4: Week view starts on the configured day of the week
    # Week view starts on the "start of week" setting
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    # 3. Select view "Week"
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [3] See the start of the week as "Tue"
    #
    # Part APT-5: Navigate Today / Day / Week / Month views
    # Previous and next navigation and the Today shortcut show the right date in every view
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    # 3. Go to the previous date in the appointment header
    # 4. Select view "Today"
    # 5. Go to the next date in the appointment header
    # 6. Select view "Today"
    # 7. Select view "Week"
    # 8. Go to the previous week in the appointment header
    # 9. Select view "Today"
    # 10. Select view "Day"
    # 11. Select view "Month"
    # 12. Go to the previous month in the appointment header
    # 13. Select view "Today"
    # 14. Select view "Month"
    # 15. Go to the next month in the appointment header
    # 16. Select view "Today"
    # 17. Select view "Week"
    # 18. Go to the next week in the appointment header
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [2] See the current date in the appointment header
    # [2] See the app icon action in appointment screen visible
    # [3] See the previous date in the appointment header
    # [4] See the current date in the appointment header
    # [5] See the next date in the appointment header
    # [6] See the current date in the appointment header
    # [6] See the app icon action in appointment screen visible
    # [8] See the previous week in the appointment header
    # [10] See the current date in the appointment header
    # [10] See the app icon action in appointment screen visible
    # [12] See the previous month in the appointment header
    # [15] See the next month in the appointment header
    # [18] See the next week in the appointment header
    #
    # Part APT-6: Current-time line matches the clock
    # The current time indicator is drawn at the present time
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [2] See the current time indicator match the clock
    #
    # Part APT-9: Unscheduled technician is hidden on the next day off
    # The technician enabled for today only is not listed on the next date
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    # 3. Go to the next date the "Unschedule" employee is not scheduled in the appointment header
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [2] See the title "Unschedule"
    # [2] See the current date in the appointment header
    # [2] See the app icon action in appointment screen visible
    # [3] Do NOT see 'Unschedule' employee in the header
    #
    # Part APT-43: Search date range is limited to 30 days
    # A From date more than 30 days back in Search Appointment is not accepted as a longer range
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    # 3. Click on the "Search" span
    # 4. Click on the first From Day in appointment search
    # 5. Go to previous month in appointment search calendar
    # 6. Select a previous-month day before current day in appointment search calendar
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [2] See the current date in the appointment header
    # [3] See a popup dialog with title "Search Appointment"
    # [4] See the appointment search calendar current month and year
    # [5] See the previous month in appointment search calendar
    # [6] See the appointment search date range is not greater than 30 days
    #
    # Part APT-44: Appointment Log date range is limited to 30 days
    # A From date more than 30 days back in Appointment Log is not accepted as a longer range
    #
    # Before:
    # - Logged in to the salon; HOME page is available
    #
    # Steps:
    # 1. Open the HOME page
    # 2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    # 3. Click on the log appointment
    # 4. Click on the first From Day in appointment log
    # 5. Go to previous month in appointment search calendar
    # 6. Select a previous-month day before current day in appointment search calendar
    #
    # Expected, with the number of the step:
    # [2] The APPOINTMENT page opens
    # [2] See the title "Any Technician"
    # [2] See the current date in the appointment header
    # [3] See a popup dialog with title "Appointment Log"
    # [4] See the appointment search calendar current month and year
    # [5] See the previous month in appointment search calendar
    # [6] See the appointment log date range is not greater than 30 days

  # Merged from:
  # - APT-8: Book scrolls to the appointment just saved
  # - APT-17: Customer note is shown in the booking tooltip
  # - APT-28: Booking tooltip shows the service and technician
  # - APT-35: Booking tooltip shows the number of services
  # - APT-54: Change the confirm status between Phone, Email and SMS
  # - APT-55: Confirm status chosen at booking is shown in the tooltip
  @APT-8 @todo
  Scenario: Book, and see it in the tooltip

    Part APT-8: Book scrolls to the appointment just saved
    After saving, the appointment is displayed at the top of the timeline

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "11:00 AM" for "Aloha"
    4. Add the "Manicure" service to the cart
    5. Add the "Top" customer
    6. Click on the "SAVE" button
    7. Select the booked of "Top"
    8. Click on the "Delete" button
    9. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Aloha
    Customer: Top
    Service / product: Manicure
    Time: 11:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [4] See the service "Manicure" in the cart
    [5] See a new customer "Top" on ticket
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [6] See the appointment "Top" at the top of the timeline
    [8] See a popup dialog with title "Confirm Delete"
    [8] See a popup dialog with content "Are you sure you want to delete?"
    [9] Do NOT see the customer "Top" booked

    Part APT-17: Customer note is shown in the booking tooltip
    A note saved on the customer is visible in the booking tooltip

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "David" employee
    5. Double click on the time slot at "01:00 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "Tomm" customer
    8. Click on the "Tomm" customer in the create appointment screen
    9. Click on the "Edit" button
    10. Fill the appointment customer note "Mark content test"
    11. Save the appointment customer note
    12. Click on the "SAVE" button
    13. Select the booked of "Tomm"
    14. Click on the "Delete" button on the right panel
    15. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Tomm
    Service / product: Manicure
    Time: 01:00 PM
    Note: Mark content test, Note: Mark content test

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "David"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Tomm" on ticket
    [8] See a popup dialog with title "Customer: Tomm"
    [11] See the toast message "The data item has been saved successfully!" visible
    [11] Toast message "The data item has been saved successfully!" is shown, then disappears
    [11] See the appointment customer note "Note: Mark content test"
    [12] See the customer "Tomm" booked
    [13] See the appointment note "Mark content test" in the booking tooltip
    [14] See a popup dialog with title "Confirm Delete"
    [14] See a popup dialog with content "Technician: David"
    [14] See a popup dialog with content "Manicure"
    [15] Do NOT see the customer "Tomm" booked

    Part APT-28: Booking tooltip shows the service and technician
    Selecting a booking shows its service, duration and technician in the tooltip; the booking is then deleted

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Anna" employee
    5. Double click on the time slot at "06:40 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Alice" customer
    8. Click on the "SAVE" button
    9. Click on the triangle open
    10. Select the booked of "Alice"
    11. Click on the "Delete" button on the right panel
    12. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Alice
    Service / product: Manicure
    Time: 06:40 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the title "Anna"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Alice" on ticket
    [9] See the customer "Alice" booked
    [10] See the service "Manicure (20m)" in the booking tooltip
    [10] See the technician "Anna" in the booking tooltip
    [11] See a popup dialog with title "Confirm Delete"
    [11] See a popup dialog with content "Are you sure you want to delete?"
    [12] See the toast message "Successfully deleted appointment for Alice !" visible
    [12] Do NOT see the customer "Alice" booked

    Part APT-35: Booking tooltip shows the number of services
    A booking with 3 services shows the total number 3

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Guru is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Guru>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "05:20 PM" for "Guru"
    5. Add the "Manicure" service to the cart
    6. Add the "Pedicure" service to the cart
    7. Add the "Cut cuticle" service to the cart
    8. Add the "Service Tooltip" customer
    9. Click on the "SAVE" button
    10. Select the booked of "Service Tooltip"
    11. Click on the "Delete" button
    12. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Guru
    Customer: Service Tooltip
    Service / product: Manicure, Pedicure, Cut cuticle
    Time: 05:20 PM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [5] See the "Pedicure" service
    [6] See the service "Pedicure" in the cart
    [6] See the "Cut cuticle" service
    [7] See the service "Cut cuticle" in the cart
    [8] See a new customer "Service Tooltip" on ticket
    [9] See the toast message "The appointment has been added successfully!" visible
    [9] Toast message "The appointment has been added successfully!" is shown, then disappears
    [10] See the total number of services "3" in the booking tooltip
    [11] See a popup dialog with title "Confirm Delete"
    [12] See the toast message "Successfully deleted appointment for Service Tooltip !" visible
    [12] Toast message "Successfully deleted appointment for Service Tooltip !" is shown, then disappears
    [12] Do NOT see the customer "Service Tooltip" booked

    Part APT-54: Change the confirm status between Phone, Email and SMS
    Each confirm status selected in Edit Appointment is displayed

    Before:
    - Logged in to the salon; HOME page is available
    - Notes from the old test: Lane: Tony, Unschedule. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Tony" employee
    5. Double click on the time slot at "08:20 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Update Appt" customer
    8. Click on the "SAVE" button
    9. Click on the triangle open
    10. Select the booked of "Update Appt"
    11. Click on the "Edit" button on the right panel
    12. Select the confirm status "Phone"
    13. Select the confirm status "Email"
    14. Select the confirm status "SMS"
    15. Click on the "CANCEL" button
    16. Select the time slot "08:20 AM - 08:40 AM" booked
    17. Click on the "Delete" button
    18. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Update Appt
    Service / product: Manicure
    Time: 08:20 AM, 08:20 AM - 08:40 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Tony"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Update Appt" on ticket
    [9] See the customer "Update Appt" booked
    [11] See the "Edit Appointment" screen
    [11] See the appointment status "None"
    [12] See the appointment status "Phone"
    [13] See the appointment status "Email"
    [14] See the appointment status "SMS"
    [17] See a popup dialog with title "Confirm Delete"
    [17] See a popup dialog with content "Technician: Tony"
    [17] See a popup dialog with content "08:20 AM - 08:40 AM"
    [18] See the toast message "Successfully deleted appointment for Update Appt !" visible
    [18] Toast message "Successfully deleted appointment for Update Appt !" is shown, then disappears
    [18] Do NOT see the customer "Update Appt" booked

    Part APT-55: Confirm status chosen at booking is shown in the tooltip
    An appointment created with Confirm Status "Phone" shows the phone icon

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "04:20 AM" for "Tony"
    4. Add the "Manicure" service to the cart
    5. Add the "Status Appt" customer
    6. Select the "Confirm Status" type with "Phone" option in the appointment
    7. Click on the "SAVE" button
    8. Select the booked of "Status Appt"
    9. Click on the "Delete" button
    10. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Tony
    Customer: Status Appt
    Service / product: Manicure
    Time: 04:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See a new customer "Status Appt" on ticket
    [8] See the confirm "PhoneEnabledIcon" status in the tooltip for booking
    [9] See a popup dialog with title "Confirm Delete"
    [10] See the toast message "Successfully deleted appointment for Status Appt !" visible
    [10] Toast message "Successfully deleted appointment for Status Appt !" is shown, then disappears
    [10] Do NOT see the customer "Status Appt" booked

  # Merged from:
  # - APT-10: Change the duration of a quick appointment, then delete it
  # - APT-20: Create a quick appointment, then delete it
  # - APT-62: Quick appointment is shown as next appointment on HOME
  # - APT-65: Next appointment moves to the new technician
  # - APT-66: Next appointment is removed from HOME once its ticket is paid
  @APT-10 @todo
  Scenario: Quick appointment, up to its place on the home page

    Part APT-10: Change the duration of a quick appointment, then delete it
    A quick appointment can be edited from the book and the delete dialog shows the new time range

    Before:
    - Logged in to the salon; HOME page is available
    - Notes from the old test: Lane: Aloha, Any Technician / Un-Assign, first column. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the quick appointment button in the appointment screen
    4. Add the "Quick Edit Book" customer
    5. Select "MANI & PEDI" service in the quick appointment
    6. Select the "Aloha" employee in the list item employee
    7. Click on the "SAVE" button
    8. Click on the triangle open
    9. Select the booked of "Quick Edit Book"
    10. Change duration "50"
    11. Select the booked of "Quick Edit Book"
    12. Click on the "Delete" button
    13. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Quick Edit Book

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [4] See a new customer "Quick Edit Book" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "Quick Edit Book" booked
    [11] See the duration "50" for the booked appointment
    [12] See a popup dialog with title "Confirm Delete"
    [12] See a popup dialog with content "Are you sure you want to delete?"
    [12] See a popup dialog with content "MANI & PEDI"
    [12] See a popup dialog with content "Technician: Aloha"
    [12] See a popup dialog with content "12:00 AM - 12:50 AM"
    [13] Do NOT see the customer "Quick Edit Book" booked

    Part APT-20: Create a quick appointment, then delete it
    The delete dialog shows the service, technician and time of the quick appointment

    Before:
    - Logged in to the salon; HOME page is available
    - Notes from the old test: Lane: Jarvis. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the quick appointment button in the appointment screen
    4. Add the "Quick Book" customer
    5. Select "MANI & PEDI" service in the quick appointment
    6. Select the "Jarvis" employee in the list item employee
    7. Click on the "SAVE" button
    8. Select the booked of "Quick Book"
    9. Click on the "Delete" button
    10. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Quick Book

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [4] See a new customer "Quick Book" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [7] See the customer "Quick Book" booked
    [9] See a popup dialog with title "Confirm Delete"
    [9] See a popup dialog with content "Are you sure you want to delete?"
    [9] See a popup dialog with content "MANI & PEDI"
    [9] See a popup dialog with content "Technician: Jarvis"
    [9] See a popup dialog with content "12:00 AM - 12:30 AM"
    [10] Do NOT see the customer "Quick Book" booked

    Part APT-62: Quick appointment is shown as next appointment on HOME
    A quick appointment at the next available time appears on the technician's tile

    Before:
    - Logged in to the salon; HOME page is available
    - Technician David is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: David>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Click on the quick appointment button in the appointment screen
    5. Add the "Quick Next Appointment" customer
    6. Select "MANI & PEDI" service in the quick appointment
    7. Select the "David" employee in the list item employee
    8. Click on the start time option
    9. Fill the next available time in the time booking dialog
    10. Click on the "SAVE" button
    11. Go back to the HOME page
    12. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    13. Select the booked of "Quick Next Appointment"
    14. Click on the "Delete" button
    15. Click on the "confirm" button in the popup dialog

    Data:
    Technician: David
    Customer: Quick Next Appointment

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [3] See the current date in the appointment header
    [4] See the "Create Appointment" screen
    [5] See a new customer "Quick Next Appointment" on ticket
    [7] See the service "MANI & PEDI" in the cart
    [8] See a popup dialog with title "Time Booking"
    [10] See the toast message "The appointment has been added successfully!" visible
    [10] Toast message "The appointment has been added successfully!" is shown, then disappears
    [11] See the employee "David" in the employee list
    [11] See the next appointment of "Quick Next Appointment" customer for "David" employee at the next available time
    [12] The APPOINTMENT page opens
    [12] See the title "Any Technician"
    [14] See a popup dialog with title "Confirm Delete"
    [15] See the toast message "Successfully deleted appointment for Quick Next Appointment !" visible
    [15] Toast message "Successfully deleted appointment for Quick Next Appointment !" is shown, then disappears
    [15] Do NOT see the customer "Quick Next Appointment" booked

    Part APT-65: Next appointment moves to the new technician
    After the technician is changed, HOME shows the next appointment on the new technician

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Guru is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Guru>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the next available time slot for "Guru"
    5. Add the "Manicure" service to the cart
    6. Add the "Update Next Appt" customer
    7. Click on the "SAVE" button
    8. Go back to the HOME page
    9. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    10. Select the booked of "Update Next Appt"
    11. Click on the "Edit" button
    12. Select the service "Manicure" in the cart
    13. Click on the "Aloha" text inside the content section of the opening dialog
    14. Click on the "Apply" button in the dialog
    15. Click on the "SAVE" button
    16. Go back to the HOME page
    17. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    18. Select the booked of "Update Next Appt"
    19. Click on the "Delete" button
    20. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Guru
    Customer: Update Next Appt
    Service / product: Manicure

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [3] See the current date in the appointment header
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [6] See a new customer "Update Next Appt" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [7] See the customer "Update Next Appt" booked
    [8] See the employee "Guru" in the employee list
    [8] See the next appointment of "Update Next Appt" customer for "Guru" employee at the next available time
    [9] The APPOINTMENT page opens
    [9] See the title "Any Technician"
    [11] See the "Edit Appointment" screen
    [11] See the service "Manicure" in the cart
    [11] See the employee "Guru" in the cart
    [12] See a popup dialog with title "Edit Multiple"
    [14] See the "Aloha" employee in the cart
    [16] See the employee "Guru" in the employee list
    [16] See the next appointment of "Update Next Appt" customer for "Aloha" employee at the next available time
    [17] The APPOINTMENT page opens
    [19] See a popup dialog with title "Confirm Delete"
    [20] See the toast message "Successfully deleted appointment for Update Next Appt !" visible
    [20] Toast message "Successfully deleted appointment for Update Next Appt !" is shown, then disappears
    [20] Do NOT see the customer "Update Next Appt" booked

    Part APT-66: Next appointment is removed from HOME once its ticket is paid
    The next appointment appears on HOME and disappears after check-in and payment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician GaGa is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: GaGa>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the next available time slot for "GaGa"
    5. Add the "Manicure" service to the cart
    6. Add the "Next Appointment" customer
    7. Click on the "SAVE" button
    8. Go back to the HOME page
    9. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    10. Select the booked of "Next Appointment"
    11. Click on the "Check In" span
    12. Pay the exact amount by "Cash"
    13. Select the "CLOSED TICKET" tab
    14. Search for the current ticket id
    15. Reopen to void the current ticket
    16. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    17. Select the booked of "Next Appointment"
    18. Click on the "Delete" button
    19. Click on the "confirm" button in the popup dialog

    Data:
    Technician: GaGa
    Customer: Next Appointment
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [3] See the current date in the appointment header
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [6] See a new customer "Next Appointment" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [7] See the customer "Next Appointment" booked
    [8] See the employee "GaGa" in the employee list
    [8] See the next appointment of "Next Appointment" customer for "GaGa" employee at the next available time
    [9] The APPOINTMENT page opens
    [9] See the title "Any Technician"
    [11] See the "Ticket View From Appointment" screen
    [11] See the user info "GaGa" in the ticket
    [11] See the service "Manicure" in the cart
    [12] See the selected "SERVICE" tab on the Home page
    [12] The HOME page opens
    [12] Do NOT see the next appointment of "Next Appointment" customer
    [14] See the current ticket in closed tickets
    [15] See the selected "SERVICE" tab on the Home page
    [16] The APPOINTMENT page opens
    [18] See a popup dialog with title "Confirm Delete"
    [19] See the toast message "Successfully deleted appointment for Next Appointment !" visible
    [19] Toast message "Successfully deleted appointment for Next Appointment !" is shown, then disappears
    [19] Do NOT see the customer "Next Appointment" booked

  # Merged from:
  # - APT-12: Assign an Any Technician appointment to a technician
  # - APT-13: Edit an unassigned appointment from the Unassigned tab
  # - APT-14: Delete an unassigned appointment from the Unassigned tab
  @APT-12 @todo
  Scenario: Unassigned appointments

    Part APT-12: Assign an Any Technician appointment to a technician
    An unassigned appointment is dropped on a technician's slot from the Unassigned tab

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "02:20 AM" for "Any Technician"
    4. Add the "Manicure" service to the cart
    5. Add the "Any Tech Assign" customer
    6. Click on the "SAVE" button
    7. Select the booked of "Any Tech Assign"
    8. Click on the triangle open
    9. Select "Any Tech Assign" employee to 'ASSIGN'
    10. Click on the time slot at "02:40 AM" for "Aloha"
    11. Select the booked of "Any Tech Assign"
    12. Click on the "Delete" button on the right panel
    13. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Any Technician, Aloha
    Customer: Any Tech Assign
    Service / product: Manicure
    Time: 02:20 AM, 02:40 AM, 02:40 AM - 03:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [5] See a new customer "Any Tech Assign" on ticket
    [10] See the toast message "The appointment has been updated successfully!" visible
    [10] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [10] See the time slot "02:40 AM - 03:00 AM" booked for "Any Tech Assign"
    [12] See a popup dialog with title "Confirm Delete"
    [13] See the toast message "Successfully deleted appointment for Any Tech Assign !" visible
    [13] Toast message "Successfully deleted appointment for Any Tech Assign !" is shown, then disappears
    [13] Do NOT see the customer "Any Tech Assign" booked

    Part APT-13: Edit an unassigned appointment from the Unassigned tab
    A service added there is saved and both services are listed as unassigned

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "03:20 AM" for "Any Technician"
    4. Add the "Manicure" service to the cart
    5. Add the "Any Tech Edit" customer
    6. Click on the "SAVE" button
    7. Select the booked of "Any Tech Edit"
    8. Click on the triangle open
    9. Select "Any Tech Edit" employee to 'EDIT'
    10. Add the "Pedicure" service to the cart
    11. Click on the "SAVE" button
    12. Select the booked of "Any Tech Edit"
    13. Click on the "Delete" button on the right panel
    14. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Any Technician
    Customer: Any Tech Edit
    Service / product: Manicure, Pedicure
    Time: 03:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [5] See a new customer "Any Tech Edit" on ticket
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] See the "Edit Appointment" screen
    [9] See the service "Manicure" in the cart
    [9] See the "Pedicure" service
    [10] See the service "Pedicure" in the cart
    [11] See the toast message "The appointment has been updated successfully!" visible
    [11] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [11] See the "Manicure (20m) " service in un-assign tab for booking
    [11] See the "Pedicure (25m)" service in un-assign tab for booking
    [13] See a popup dialog with title "Confirm Delete"
    [14] See the toast message "Successfully deleted appointment for Any Tech Edit !" visible
    [14] Toast message "Successfully deleted appointment for Any Tech Edit !" is shown, then disappears
    [14] Do NOT see the customer "Any Tech Edit" booked

    Part APT-14: Delete an unassigned appointment from the Unassigned tab
    The appointment is removed from the book after the confirmation

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "04:00 AM" for "Any Technician"
    4. Add the "Manicure" service to the cart
    5. Add the "Any Tech Delete" customer
    6. Click on the "SAVE" button
    7. Select the booked of "Any Tech Delete"
    8. Click on the triangle open
    9. Select "Any Tech Delete" employee to 'DELETE'
    10. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Any Technician
    Customer: Any Tech Delete
    Service / product: Manicure
    Time: 04:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [5] See a new customer "Any Tech Delete" on ticket
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] See a popup dialog with title "Confirm Delete"
    [10] See the toast message "Successfully delete appointment for Any Tech Delete " visible
    [10] Toast message "Successfully delete appointment for Any Tech Delete " is shown, then disappears
    [10] Do NOT see the customer "Any Tech Delete" booked

  # Merged from:
  # - APT-15: Move an appointment to another time on the same day
  # - APT-16: Move an appointment to another date and refresh
  # - APT-27: Drag and drop an appointment to another time
  # - APT-31: Copy an appointment to another time
  @APT-15 @todo
  Scenario: Move, drag and copy an appointment

    Part APT-15: Move an appointment to another time on the same day
    Move places the appointment on the new slot and the delete dialog shows the new time

    Before:
    - Logged in to the salon; HOME page is available
    - Notes from the old test: Lane: David. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "David" employee
    5. Double click on the time slot at "03:20 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Move Appt" customer
    8. Click on the "SAVE" button
    9. Click on the triangle open
    10. Select the booked of "Move Appt"
    11. Click on the "Move" button on the right panel
    12. Select the time slot at "04:00 AM"
    13. Select the booked of "Move Appt"
    14. Click on the "Delete" button
    15. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Move Appt
    Service / product: Manicure
    Time: 03:20 AM, 04:00 AM, 04:00 AM - 04:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "David"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Move Appt" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] See the customer "Move Appt" booked
    [11] See the toast message "Active move!" visible
    [11] Toast message "Active move!" is shown, then disappears
    [12] See the time slot "04:00 AM - 04:20 AM" booked
    [12] See the toast message "The appointment has been updated successfully!" visible
    [12] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [14] See a popup dialog with title "Confirm Delete"
    [14] See a popup dialog with content "Technician: David"
    [14] See a popup dialog with content "04:00 AM - 04:20 AM"
    [15] Do NOT see the customer "Move Appt" booked

    Part APT-16: Move an appointment to another date and refresh
    After the move and a refresh, the appointment is gone from the old date and present on the new one

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "David" employee
    5. Double click on the time slot at "03:20 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Move Appt" customer
    8. Click on the "SAVE" button
    9. Click on the triangle open
    10. Select the booked of "Move Appt"
    11. Click on the "Move" button on the right panel
      Note: move to the day after tomorrow, 04:00 AM
    12. Select the day 2 days from today in the calendar navigation panel
    13. Select the time slot at "04:00 AM"
      Note: original day: refresh, the old slot must be empty
    14. Go back to the original appointment date in the navigation panel
    15. Click on the appointment refresh button
      Note: moved day: the new slot shows the appointment
    16. Go to the moved appointment date in the navigation panel
    17. Select the booked of "Move Appt"
    18. Click on the "Delete" button
    19. Click on the "confirm" button in the popup dialog
    20. Click on the appointment refresh button

    Data:
    Customer: Move Appt
    Service / product: Manicure
    Time: 03:20 AM, 04:00 AM, 04:00 AM - 04:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "David"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Move Appt" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] See the customer "Move Appt" booked
    [11] See the toast message "Active move!" visible
    [11] Toast message "Active move!" is shown, then disappears
    [12] See the appointment header match the selected date
    [13] See the toast message "The appointment has been updated successfully!" visible
    [13] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [15] Do NOT see the customer "Move Appt" booked on the refreshed date
    [16] See the time slot "04:00 AM - 04:20 AM" booked for "Move Appt"
    [18] See a popup dialog with title "Confirm Delete"
    [18] See a popup dialog with content "Technician: David"
    [18] See a popup dialog with content "04:00 AM - 04:20 AM"
    [20] Do NOT see the customer "Move Appt" booked on the refreshed date

    Part APT-27: Drag and drop an appointment to another time
    Dropping the booking on another slot changes its time range

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Addison" employee
    5. Double click on the time slot at "02:00 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Drag Drop Appt" customer
    8. Click on the "SAVE" button
    9. Drag the booked appointment "Drag Drop Appt" to the time slot at "03:40 AM"
    10. Select the time slot "03:40 AM - 04:00 AM" booked
    11. Click on the "Delete" button
    12. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Drag Drop Appt
    Service / product: Manicure
    Time: 02:00 AM, 03:40 AM, 03:40 AM - 04:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Addison"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Drag Drop Appt" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "Drag Drop Appt" booked
    [9] See the time slot "03:40 AM - 04:00 AM" booked
    [11] See a popup dialog with title "Confirm Delete"
    [11] See a popup dialog with content "Technician: Addison"
    [11] See a popup dialog with content "03:40 AM - 04:00 AM"
    [12] See the toast message "Successfully deleted appointment for Drag Drop Appt !" visible
    [12] Toast message "Successfully deleted appointment for Drag Drop Appt !" is shown, then disappears
    [12] Do NOT see the customer "Drag Drop Appt" booked

    Part APT-31: Copy an appointment to another time
    The copy is created on the new slot and both bookings can be deleted

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Alan" employee
    5. Double click on the time slot at "05:00 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Copy Appt" customer
    8. Click on the "SAVE" button
    9. Click on the triangle open
    10. Select the booked of "Copy Appt"
    11. Click on the "Copy" button on the right panel
    12. Select the time slot at "06:00 AM"
    13. Select the time slot "06:00 AM - 06:20 AM" booked
    14. Click on the "Delete" button
    15. Click on the "confirm" button in the popup dialog
    16. Select the time slot "05:00 AM - 05:20 AM" booked
    17. Click on the "Delete" button
    18. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Copy Appt
    Service / product: Manicure
    Time: 05:00 AM, 06:00 AM, 06:00 AM - 06:20 AM, 05:00 AM - 05:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Alan"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Copy Appt" on ticket
    [9] See the customer "Copy Appt" booked
    [11] See the toast message "Appointment copied !" visible
    [11] Toast message "Appointment copied !" is shown, then disappears
    [12] See the toast message "Appointment copied successfully for Copy Appt" visible
    [12] Toast message "Appointment copied successfully for Copy Appt" is shown, then disappears
    [12] See the time slot "06:00 AM - 06:20 AM" booked
    [14] See a popup dialog with title "Confirm Delete"
    [14] See a popup dialog with content "Technician: Alan"
    [14] See a popup dialog with content "06:00 AM - 06:20 AM"
    [15] See the toast message "Successfully deleted appointment for Copy Appt !" visible
    [15] Toast message "Successfully deleted appointment for Copy Appt !" is shown, then disappears
    [17] See a popup dialog with title "Confirm Delete"
    [17] See a popup dialog with content "Technician: Alan"
    [17] See a popup dialog with content "05:00 AM - 05:20 AM"
    [18] See the toast message "Successfully deleted appointment for Copy Appt !" visible
    [18] Toast message "Successfully deleted appointment for Copy Appt !" is shown, then disappears
    [18] Do NOT see the customer "Copy Appt" booked

  # Merged from:
  # - APT-18: Change the duration of a service in Edit Appointment
  # - APT-32: Appointment tooltip shows the edited duration
  # - APT-33: Book with a custom duration
  # - APT-34: Custom duration is limited to 999 minutes and leaves the other service unchanged
  @APT-18 @todo
  Scenario: Change how long a service takes

    Part APT-18: Change the duration of a service in Edit Appointment
    A 20-minute service changed to 30 minutes is saved with the new time range

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "05:40 AM" for "Jamie"
    4. Add the "Manicure" service to the cart
    5. Add the "Edit Service" customer
    6. Click on the "SAVE" button
    7. Select the booked of "Edit Service"
    8. Click on the "Edit" button
    9. Change the service "30 minutes" time in the cart
    10. Click on the "SAVE" button
    11. Select the booked of "Edit Service"
    12. Click on the "Delete" button
    13. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jamie
    Customer: Edit Service
    Service / product: Manicure
    Time: 05:40 AM, 05:40 AM - 06:10 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [4] See the service "Manicure" in the cart
    [5] See a new customer "Edit Service" on ticket
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the "Edit Appointment" screen
    [8] See the service "Manicure" in the cart
    [8] See the duration "20 minutes"
    [9] See the duration "30 minutes"
    [10] See the time slot "05:40 AM - 06:10 AM" booked for "Edit Service"
    [12] See a popup dialog with title "Confirm Delete"
    [12] See a popup dialog with content "Technician: Jamie"
    [12] See a popup dialog with content "05:40 AM - 06:10 AM"
    [13] See the toast message "Successfully deleted appointment for Edit Service !" visible
    [13] Toast message "Successfully deleted appointment for Edit Service !" is shown, then disappears
    [13] Do NOT see the customer "Edit Service" booked

    Part APT-32: Appointment tooltip shows the edited duration
    A duration changed to 45 minutes while booking is shown in the tooltip

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "04:40 AM" for "Ariana"
    4. Add the "Manicure" service to the cart
    5. Change the service "45 minutes" time in the cart
    6. Add the "Update Duration" customer
    7. Click on the "SAVE" button
    8. Select the booked of "Update Duration"
    9. Click on the "Delete" button
    10. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Update Duration
    Service / product: Manicure
    Time: 04:40 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See the duration "45 minutes"
    [6] See a new customer "Update Duration" on ticket
    [8] See the "Manicure (45m)" service duration in the tooltip for selected booking
    [9] See a popup dialog with title "Confirm Delete"
    [10] See the toast message "Successfully deleted appointment for Update Duration !" visible
    [10] Toast message "Successfully deleted appointment for Update Duration !" is shown, then disappears
    [10] Do NOT see the customer "Update Duration" booked

    Part APT-33: Book with a custom duration
    A custom duration of 90 minutes is saved and shown in the tooltip

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "04:40 AM" for "Ariana"
    4. Add the "Manicure" service to the cart
    5. Select custom duration in the appointment
    6. Enter custom appointment duration "90"
    7. Add the "Custom Duration" customer
    8. Click on the "SAVE" button
    9. Select the booked of "Custom Duration"
    10. Click on the "Delete" button
    11. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Custom Duration
    Service / product: Manicure
    Time: 04:40 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See a popup dialog with title "Custom Duration"
    [7] See a new customer "Custom Duration" on ticket
    [9] See the "Manicure (90m)" service duration in the tooltip for selected booking
    [10] See a popup dialog with title "Confirm Delete"
    [11] See the toast message "Successfully deleted appointment for Custom Duration !" visible
    [11] Toast message "Successfully deleted appointment for Custom Duration !" is shown, then disappears
    [11] Do NOT see the customer "Custom Duration" booked

    Part APT-34: Custom duration is limited to 999 minutes and leaves the other service unchanged
    9999 becomes 999 and the custom duration of the second service is kept

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "04:40 AM" for "Ariana"
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Select custom duration for the service 2 in the appointment
    7. Enter custom appointment duration "300"
    8. Select custom duration for the service 1 in the appointment
    9. Enter custom appointment duration "9999"
    10. Change the service "20 minutes" time in the cart
    11. Add the "Custom Duration" customer
    12. Click on the "SAVE" button
    13. Select the booked of "Custom Duration" at "04:40 AM - 05:00 AM"
    14. Select the booked of "Custom Duration" at "05:00 AM - 10:00 AM"
    15. Click on the "Delete" button
    16. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Custom Duration
    Service / product: Manicure, Pedicure
    Time: 04:40 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [5] See the service "Pedicure" in the cart
    [5] See the duration "20 minutes" for the service 1 in the cart
    [6] See a popup dialog with title "Custom Duration"
    [7] See the duration "300 minutes" for the service 2 in the cart
    [7] See the duration "20 minutes" for the service 1 in the cart
    [8] See a popup dialog with title "Custom Duration"
    [9] See the duration "999 minutes" for the service 1 in the cart
    [9] See the duration "300 minutes" for the service 2 in the cart
    [10] See the duration "20 minutes" for the service 1 in the cart
    [10] See the duration "300 minutes" for the service 2 in the cart
    [11] See a new customer "Custom Duration" on ticket
    [12] See the toast message "The appointment has been added successfully!" visible
    [12] Toast message "The appointment has been added successfully!" is shown, then disappears
    [13] See the "Manicure (20m)" service duration in the tooltip for selected booking
    [14] See the "Pedicure (300m)" service duration in the tooltip for selected booking
    [15] See a popup dialog with title "Confirm Delete"
    [16] See the toast message "Successfully deleted appointment for Custom Duration !" visible
    [16] Toast message "Successfully deleted appointment for Custom Duration !" is shown, then disappears
    [16] Do NOT see the customer "Custom Duration" booked

  # Merged from:
  # - APT-19: Group appointment with two technicians at the end of the day
  # - APT-29: Group appointment: services of two technicians start together
  # - APT-36: Group appointment: one technician for several services
  # - APT-58: Group appointment with a combo at the end of the day, checked in and paid
  @APT-19 @todo
  Scenario: Group appointments

    Part APT-19: Group appointment with two technicians at the end of the day
    Services of a group appointment start together at 11:00 PM and one of them has its duration changed

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "11:00 PM" for "Jamie"
    4. Add the "Manicure" service to the cart
    5. Add the "Gel X" service to the cart
    6. Add the "End Day Service" customer
    7. Click on group appointment
    8. Click to change technician of the "Gel X" service in the cart
    9. Click on the "Jinx" text inside the content section of the opening dialog
    10. Click on the "Apply" button in the dialog
    11. Change the service "45 minutes" time in the cart
    12. Click on the "SAVE" button
    13. Select the booked of "End Day Service" at "11:00 PM - 11:45 PM"
    14. Click on the "Delete" button
    15. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jamie
    Customer: End Day Service
    Service / product: Manicure, Gel X
    Time: 11:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See the service "Gel X" in the cart
    [6] See a new customer "End Day Service" on ticket
    [8] See a popup dialog with title "Edit Multiple"
    [10] See the "Jinx" employee in the cart
    [10] See the "Gel X" service time "Time: 11:00 PM" in my appointment cart
    [11] See the duration "45 minutes"
    [14] See a popup dialog with title "Confirm Delete"
    [15] See the toast message "Successfully deleted appointment for End Day Service !" visible
    [15] Toast message "Successfully deleted appointment for End Day Service !" is shown, then disappears
    [15] Do NOT see the customer "End Day Service" booked

    Part APT-29: Group appointment: services of two technicians start together
    The second service, given to another technician, keeps the same start time

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "02:00 AM" for "Addison"
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Add the "Group Appt" customer
    7. Click on group appointment
    8. Click to change technician of the "Pedicure" service in the cart
    9. Click on the "Anna" text inside the content section of the opening dialog
    10. Click on the "Apply" button in the dialog
    11. Click on the "SAVE" button
    12. Select the booked of "Group Appt" at "02:00 AM - 02:20 AM"
    13. Click on the "Delete" button
    14. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Addison
    Customer: Group Appt
    Service / product: Manicure, Pedicure
    Time: 02:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [4] See the "Pedicure" service
    [5] See the service "Pedicure" in the cart
    [6] See a new customer "Group Appt" on ticket
    [8] See a popup dialog with title "Edit Multiple"
    [10] See the "Anna" employee in the cart
    [10] See the "Pedicure" service time "Time: 02:00 AM" in my appointment cart
    [11] See the toast message "The appointment has been added successfully!" visible
    [11] Toast message "The appointment has been added successfully!" is shown, then disappears
    [13] See a popup dialog with title "Confirm Delete"
    [14] See the toast message "Successfully deleted appointment for Group Appt !" visible
    [14] Toast message "Successfully deleted appointment for Group Appt !" is shown, then disappears
    [14] Do NOT see the customer "Group Appt" booked

    Part APT-36: Group appointment: one technician for several services
    The same technician can do two services that start at the same time

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "03:00 AM" for "GaGa"
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Add the "Same Tech" customer
    7. Click on group appointment
    8. Click on the "SAVE" button
    9. Select the booked of "Same Tech" at "03:00 AM - 03:20 AM"
    10. Click on the "Delete" button
    11. Click on the "confirm" button in the popup dialog

    Data:
    Technician: GaGa
    Customer: Same Tech
    Service / product: Manicure, Pedicure
    Time: 03:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [4] See the "Pedicure" service
    [5] See the service "Pedicure" in the cart
    [6] See a new customer "Same Tech" on ticket
    [7] See the "Pedicure" service time "Time: 03:00 AM" in my appointment cart
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [10] See a popup dialog with title "Confirm Delete"
    [11] See the toast message "Successfully deleted appointment for Same Tech !" visible
    [11] Toast message "Successfully deleted appointment for Same Tech !" is shown, then disappears
    [11] Do NOT see the customer "Same Tech" booked

    Part APT-58: Group appointment with a combo at the end of the day, checked in and paid
    A combo split between two technicians late in the evening is booked, checked in, paid and voided

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "11:00 PM" for "David"
    4. Add the "Combo 1" service to the cart
    5. Add the "End Day Combo" customer
    6. Click on group appointment
    7. Select the service "Manicure" in the cart
    8. Click on the "David" text inside the content section of the opening dialog
    9. Click on the "Apply" button in the dialog
    10. Select the service "Pedicure" in the cart
    11. Click on the "Ariana" text inside the content section of the opening dialog
    12. Click on the "Apply" button in the dialog
    13. Change the service "45 minutes" time in the cart
    14. Click on the "SAVE" button
    15. Select the booked of "End Day Combo"
    16. Click on the "Check In" span
    17. Pay the exact amount by "Cash"
    18. Select the "CLOSED TICKET" tab
    19. Search for the current ticket id
    20. Reopen to void the current ticket
    21. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    22. Select the booked of "End Day Combo"
    23. Click on the "Delete" button
    24. Click on the "confirm" button in the popup dialog

    Data:
    Technician: David, Ariana
    Customer: End Day Combo
    Service / product: Combo 1
    Payment type: Cash
    Time: 11:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the service "Pedicure" in the cart
    [5] See a new customer "End Day Combo" on ticket
    [7] See a popup dialog with title "Edit Multiple"
    [9] See the "David" employee in the cart
    [10] See a popup dialog with title "Edit Multiple"
    [12] See the "Ariana" employee in the cart
    [14] See the toast message "The appointment has been added successfully!" visible
    [14] Toast message "The appointment has been added successfully!" is shown, then disappears
    [16] See the "Ticket View From Appointment" screen
    [16] See the service "Manicure" in the cart
    [16] See the service "Pedicure" in the cart
    [16] See the employee "Ariana" in the cart
    [17] See the selected "SERVICE" tab on the Home page
    [17] The HOME page opens
    [19] See the current ticket in closed tickets
    [20] See the selected "SERVICE" tab on the Home page
    [21] The APPOINTMENT page opens
    [23] See a popup dialog with title "Confirm Delete"
    [24] See the toast message "Successfully deleted appointment for End Day Combo !" visible
    [24] Toast message "Successfully deleted appointment for End Day Combo !" is shown, then disappears
    [24] Do NOT see the customer "End Day Combo" booked

  # Merged from:
  # - APT-21: Change the start time of an appointment, then check in and pay
  # - APT-30: Add a service to an appointment, then check in and pay
  @APT-21 @todo
  Scenario: Change the time or add a service, check in and pay

    Part APT-21: Change the start time of an appointment, then check in and pay
    The new start time is saved in the book and the ticket is created from the changed appointment

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Jarvis" employee
    5. Double click on the time slot at "02:00 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "Change Time Appt Create Ticket" customer
    8. Click on the "SAVE" button
    9. Handle the Confirm Validate Time dialog if it appears
    10. Select the time slot "02:00 PM - 02:20 PM" booked
    11. Click on the "Edit" button on the right panel
    12. Click on the start time option
    13. Fill the custom start time "930" "AM"
    14. Click on the custom start time icon
    15. Click on the "SAVE" button
    16. Handle the Confirm Validate Time dialog if it appears
    17. Select the time slot "09:30 AM - 09:50 AM" booked
    18. Click on the "Check In" button on the header appointment (wait until the page is loaded)
    19. Pay the exact amount by "Cash"
    20. Select the "CLOSED TICKET" tab
    21. Search for the current ticket id
    22. Reopen to void the current ticket
    23. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    24. Click on the triangle open
    25. Select to filter the "Jarvis" employee
    26. Select the booked of "Change Time Appt Create Ticket"
    27. Click on the "Delete" button on the right panel
    28. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jarvis
    Customer: Change Time Appt Create Ticket
    Service / product: Manicure
    Payment type: Cash
    Time: 02:00 PM, 02:00 PM - 02:20 PM, 930, 09:30 AM - 09:50 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Jarvis"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Change Time Appt Create Ticket" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] The APPOINTMENT page opens
    [9] See the customer "Change Time Appt Create Ticket" booked
    [11] See the "Edit Appointment" screen
    [11] See the service "Manicure" in the cart
    [12] See a popup dialog with title "Time Booking"
    [14] See the start time option "09:30 AM"
    [16] The APPOINTMENT page opens
    [16] See the time slot "09:30 AM - 09:50 AM" booked
    [18] See the text "Ticket View From Appointment" visible
    [18] See the user info "Jarvis" in the ticket
    [19] See the selected "SERVICE" tab on the Home page
    [21] See the current ticket in closed tickets
    [22] See the selected "SERVICE" tab on the Home page
    [23] The APPOINTMENT page opens
    [25] See the title "Jarvis"
    [27] See a popup dialog with title "Confirm Delete"
    [27] See a popup dialog with content "Are you sure you want to delete?"
    [28] See the toast message "Successfully deleted appointment for Change Time Appt Create Ticket !" visible
    [28] Do NOT see the customer "Change Time Appt Create Ticket" booked

    Part APT-30: Add a service to an appointment, then check in and pay
    The second service is booked right after the first and the ticket is created from the appointment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Alan is clocked in
    - Notes from the old test: Lane: Alan. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Alan>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Click on the triangle open
    5. Select to filter the "Alan" employee
    6. Double click on the time slot at "09:20 AM" (wait until the page is loaded)
    7. Add the "Manicure" service to the cart
    8. Add the "Ton" customer
    9. Click on the "SAVE" button
    10. Handle the Confirm Validate Time dialog if it appears
    11. Select the booked of "Ton"
    12. Click on the "Edit" button on the right panel
    13. Add the "Pedicure" service to the cart
    14. Click on the "SAVE" button
    15. Handle the Confirm Validate Time dialog if it appears
    16. Select the time slot "09:20 AM - 09:40 AM" booked
    17. Click on the "Check In" button on the header appointment (wait until the page is loaded)
    18. Pay the exact amount by "Cash"
    19. Select the "CLOSED TICKET" tab
    20. Search for the current ticket id
    21. Reopen to void the current ticket
    22. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    23. Click on the triangle open
    24. Select to filter the "Alan" employee
    25. Select the booked of "Ton"
    26. Click on the "Delete" button on the right panel
    27. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Alan
    Customer: Ton
    Service / product: Manicure, Pedicure
    Payment type: Cash
    Time: 09:20 AM, 09:20 AM - 09:40 AM, 09:40 AM - 10:05 AM

    Expected, with the number of the step:
    [2] See the employee "Alan" in the employee list
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [5] See the title "Alan"
    [6] See the "Create Appointment" screen
    [6] See the "Manicure" service
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 minutes"
    [8] See a new customer "Ton" on ticket
    [9] See the toast message "The appointment has been added successfully!" visible
    [9] Toast message "The appointment has been added successfully!" is shown, then disappears
    [10] The APPOINTMENT page opens
    [10] See the customer "Ton" booked
    [10] See the time slot "09:20 AM - 09:40 AM" booked
    [12] See the categories displayed correctly in check-in
    [12] See the "Edit Appointment" screen
    [12] See the "Pedicure" service
    [15] See the time slot "09:40 AM - 10:05 AM" booked
    [17] See the text "Ticket View From Appointment" visible
    [17] See the user info "Alan" in the ticket
    [18] See the selected "SERVICE" tab on the Home page
    [20] See the current ticket in closed tickets
    [21] See the selected "SERVICE" tab on the Home page
    [22] The APPOINTMENT page opens
    [24] See the title "Alan"
    [26] See a popup dialog with title "Confirm Delete"
    [26] See a popup dialog with content "Are you sure you want to delete?"
    [27] See the toast message "Successfully deleted appointment for Ton !" visible
    [27] Do NOT see the customer "Ton" booked

  # Merged from:
  # - APT-22: Change the date of an appointment
  # - APT-23: Change the month of an appointment
  @APT-22 @todo
  Scenario: Change the date and the month

    Part APT-22: Change the date of an appointment
    The appointment leaves the original date and is found on the new date

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Jarvis" employee
    5. Double click on the time slot at "03:00 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "Change Date Appt Create Ticket" customer
    8. Click on the "SAVE" button
    9. Handle the Confirm Validate Time dialog if it appears
    10. Select the booked of "Change Date Appt Create Ticket" at "03:00 PM - 03:20 PM"
    11. Click on the "Edit" button on the right panel
    12. Click on the appointment calendar date booking input
    13. Select a valid future day in the appointment date calendar
    14. Click on the "SAVE" button
    15. Handle the Confirm Validate Time dialog if it appears
    16. Select a valid future day in the calendar navigation panel
    17. Click on the triangle close
    18. Click on the triangle open
    19. Select the booked of "Change Date Appt Create Ticket"
    20. Click on the "Delete" button on the right panel
    21. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Change Date Appt Create Ticket
    Service / product: Manicure
    Time: 03:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Jarvis"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Change Date Appt Create Ticket" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] The APPOINTMENT page opens
    [9] See the customer "Change Date Appt Create Ticket" booked
    [11] See the "Edit Appointment" screen
    [11] See the service "Manicure" in the cart
    [12] See the appointment date calendar visible
    [13] See the appointment date booking input match the selected date
    [14] See the toast message "The appointment has been updated successfully!" visible
    [15] The APPOINTMENT page opens
    [15] Do NOT see the customer "Change Date Appt Create Ticket" booked
    [15] See the calendar navigation panel visible
    [16] See the appointment header match the selected date
    [17] See the customer "Change Date Appt Create Ticket" booked
    [20] See a popup dialog with title "Confirm Delete"
    [20] See a popup dialog with content "Are you sure you want to delete?"
    [21] See the toast message "Successfully deleted appointment for Change Date Appt Create Ticket !" visible
    [21] Do NOT see the customer "Change Date Appt Create Ticket" booked

    Part APT-23: Change the month of an appointment
    The appointment leaves the original month and is found on the 5th of the next month

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Jarvis" employee
    5. Double click on the time slot at "02:20 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "Change Month Appt Create Ticket" customer
    8. Click on the "SAVE" button
    9. Handle the Confirm Validate Time dialog if it appears
    10. Select the booked of "Change Month Appt Create Ticket" at "02:20 PM - 02:40 PM"
    11. Click on the "Edit" button on the right panel
    12. Click on the appointment calendar date booking input
    13. Click on the "Next month" button in the appointment date calendar
    14. Select the day "5" in the appointment date calendar
    15. Click on the "SAVE" button
    16. Handle the Confirm Validate Time dialog if it appears
    17. Click on the "Next month" button in the calendar navigation panel
    18. Select the day "5" in the calendar navigation panel
    19. Click on the triangle close
    20. Click on the triangle open
    21. Select the booked of "Change Month Appt Create Ticket"
    22. Click on the "Delete" button on the right panel
    23. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Change Month Appt Create Ticket
    Service / product: Manicure
    Time: 02:20 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Jarvis"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Change Month Appt Create Ticket" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] The APPOINTMENT page opens
    [9] See the customer "Change Month Appt Create Ticket" booked
    [11] See the "Edit Appointment" screen
    [11] See the service "Manicure" in the cart
    [12] See the appointment date calendar visible
    [14] See the appointment date booking input match the selected date
    [15] See the toast message "The appointment has been updated successfully!" visible
    [15] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [16] The APPOINTMENT page opens
    [16] Do NOT see the customer "Change Month Appt Create Ticket" booked
    [16] See the calendar navigation panel visible
    [18] See the appointment header match the selected date
    [19] See the customer "Change Month Appt Create Ticket" booked
    [22] See a popup dialog with title "Confirm Delete"
    [22] See a popup dialog with content "Are you sure you want to delete?"
    [23] Do NOT see the customer "Change Month Appt Create Ticket" booked

  # Merged from:
  # - APT-24: Moving an appointment to a technician's day off is refused
  # - APT-56: Unscheduled technician working today can be booked and checked in
  @APT-24 @todo
  Scenario: A technician on a day off

    Part APT-24: Moving an appointment to a technician's day off is refused
    Editing the date to a day off shows "This tech is not working at selected time"

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "06:20 AM" for "Unschedule"
    4. Add the "Manicure" service to the cart
    5. Add the "Unschedule Customer" customer
    6. Click on the "SAVE" button
    7. Handle the Confirm Validate Time dialog if it appears
    8. Select the booked of "Unschedule Customer"
    9. Click on the "Edit" button
    10. Click on the appointment calendar date booking input
    11. Select a valid future day in the appointment date calendar
    12. Click on the "SAVE" button
    13. Click on the "CANCEL" button
    14. Select the booked of "Unschedule Customer"
    15. Click on the "Delete" button
    16. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Unschedule
    Customer: Unschedule Customer
    Service / product: Manicure
    Time: 06:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [2] See the title "Unschedule"
    [2] See the current date in the appointment header
    [2] See the app icon action in appointment screen visible
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See a new customer "Unschedule Customer" on ticket
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [7] The APPOINTMENT page opens
    [7] See the customer "Unschedule Customer" booked
    [9] See the "Edit Appointment" screen
    [9] See the service "Manicure" in the cart
    [9] See the employee "Unschedule" in the cart
    [9] See a new customer "Unschedule Customer" on ticket
    [10] See the appointment date calendar visible
    [11] See the appointment date booking input match the selected date
    [12] See the toast message "This technician is not working at the selected time" visible
    [15] See a popup dialog with title "Confirm Delete"
    [16] See the toast message "Successfully deleted appointment for Unschedule Customer !" visible
    [16] Toast message "Successfully deleted appointment for Unschedule Customer !" is shown, then disappears
    [16] Do NOT see the customer "Unschedule Customer" booked

    Part APT-56: Unscheduled technician working today can be booked and checked in
    "Working Today" lets an unscheduled technician take an appointment and its ticket; the status becomes Check In

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Unschedule is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Unschedule>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "07:20 AM" for "Unschedule"
    5. Add the "Manicure" service to the cart
    6. Add the "Unschedule Customer" customer
    7. Click on the "SAVE" button
    8. Handle the Confirm Validate Time dialog if it appears
    9. Select the booked of "Unschedule Customer"
    10. Click on the "Check In" span
    11. Go back to the HOME page (wait until the page is loaded)
    12. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    13. Select the booked of "Unschedule Customer"
    14. Click on the "Edit" button
    15. Click on the "CANCEL" button
    16. Go back to the HOME page
    17. Click ticket of customer "Unschedule Customer"
    18. Click on the "Void Ticket" button
    19. Select the reason "Mistake"
    20. Click on the "confirm" button in the popup dialog
    21. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    22. Select the booked of "Unschedule Customer"
    23. Click on the "Delete" button
    24. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Unschedule
    Customer: Unschedule Customer
    Service / product: Manicure
    Reason: Mistake
    Time: 07:20 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [6] See a new customer "Unschedule Customer" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] The APPOINTMENT page opens
    [8] See the customer "Unschedule Customer" booked
    [10] See the "Ticket View From Appointment" screen
    [10] See the service "Manicure" in the cart
    [10] See the employee "Unschedule" in the cart
    [10] See a new customer "Unschedule Customer" on ticket
    [12] The APPOINTMENT page opens
    [12] See the title "Unschedule"
    [14] See the "Edit Appointment" screen
    [14] See the service "Manicure" in the cart
    [14] See the employee "Unschedule" in the cart
    [14] See a new customer "Unschedule Customer" on ticket
    [14] See the appointment status "Chosen Tech"
    [14] See the appointment status "None"
    [14] See the appointment status "Check In"
    [16] See the selected "SERVICE" tab on the Home page
    [17] See the "Ticket View From Appointment" screen
    [19] See a popup dialog with title "Confirm Void"
    [20] See the selected "SERVICE" tab on the Home page
    [21] The APPOINTMENT page opens
    [23] See a popup dialog with title "Confirm Delete"
    [23] See a popup dialog with content "Are you sure you want to delete?"
    [24] See the title "Unschedule"
    [24] See the toast message "Successfully deleted appointment for Unschedule Customer !" visible
    [24] Do NOT see the customer "Unschedule Customer" booked

  # Merged from:
  # - APT-25: Existing customer: change the technician, then check in and pay
  # - APT-26: New customer: change the technician, then check in and pay
  @APT-25 @todo
  Scenario: Change the technician of an appointment, check in and pay

    Part APT-25: Existing customer: change the technician, then check in and pay
    The appointment moves to the new technician and the ticket carries that technician and service

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Addison is clocked in
    - Notes from the old test: Lane: Addison, Anna. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Addison>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
      Note: Filter technician
    4. Click on the triangle open
    5. Select to filter the "Anna" employee
    6. Double click on the time slot at "07:00 AM"
    7. Add the "Manicure" service to the cart
    8. Add the "Tin tin" customer
    9. Click on the "SAVE" button
    10. Handle the Confirm Validate Time dialog if it appears
    11. Select the booked of "Tin tin"
    12. Click on the "Edit" button on the right panel
    13. Select the service "Manicure" in the cart
    14. Click on the "Addison" text inside the content section of the opening dialog
    15. Click on the "Apply" button in the dialog
    16. Click on the "SAVE" button
    17. Handle the Confirm Validate Time dialog if it appears (wait until the page is loaded)
    18. Click on the triangle open
    19. Select to filter the "Addison" employee
    20. Select the last booking in the time slot at "07:00 AM"
    21. Click on the "Check In" button
    22. Select the service "Manicure" in the cart
    23. Change price amount "4.02"
    24. Pay the exact amount by "Cash"
    25. Select the "CLOSED TICKET" tab
    26. Search for the current ticket id
    27. Reopen to void the current ticket
    28. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    29. Click on the triangle open
    30. Select to filter the "Addison" employee
    31. Select the booked of "Tin tin"
    32. Click on the "Delete" button on the right panel
    33. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Anna, Addison
    Customer: Tin tin
    Service / product: Manicure
    Price: 4.02
    Payment type: Cash
    Time: 07:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [5] See the title "Anna"
    [6] See the "Create Appointment" screen
    [6] See the "Manicure" service
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 minutes"
    [8] See a new customer "Tin tin" on ticket
    [10] See the customer "Tin tin" booked
    [12] See the "Edit Appointment" screen
    [12] See the service "Manicure" in the cart
    [12] See the employee "Anna" in the cart
    [12] See a new customer "Tin tin" on ticket
    [12] See the time "07:00 AM" in the cart
    [13] See a popup dialog with title "Edit Multiple"
    [15] See the "Addison" employee in the cart
    [19] See the title "Addison"
    [21] See the "Ticket View From Appointment" screen
    [21] See the user info "Addison" in the ticket
    [21] See the service "Manicure" in the cart
    [21] See the employee "Addison" in the cart
    [24] See the selected "SERVICE" tab on the Home page
    [26] See the current ticket in closed tickets
    [27] See the selected "SERVICE" tab on the Home page
    [28] The APPOINTMENT page opens
    [30] See the title "Addison"
    [32] See a popup dialog with title "Confirm Delete"
    [32] See a popup dialog with content "Are you sure you want to delete?"
    [33] See the toast message "Successfully deleted appointment for Tin tin !" visible
    [33] Do NOT see the customer "Tin tin" booked

    Part APT-26: New customer: change the technician, then check in and pay
    The same flow as the previous test for a customer created while booking

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Addison is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Addison>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Click on the triangle open
    5. Select to filter the "Anna" employee
    6. Double click on the time slot at "11:00 AM"
    7. Add the "Manicure" service to the cart
    8. Add the "Allow Booking" customer
    9. Click on the "SAVE" button
    10. Handle the Confirm Validate Time dialog if it appears
    11. Select the last booking in the time slot at "11:00 AM"
    12. Click on the "Edit" button on the right panel
    13. Select the service "Manicure" in the cart
    14. Click on the "Addison" text inside the content section of the opening dialog
    15. Click on the "Apply" button in the dialog
    16. Click on the "SAVE" button
    17. Handle the Confirm Validate Time dialog if it appears (wait until the page is loaded)
    18. Click on the triangle open
    19. Select to filter the "Addison" employee
    20. Select the last booking in the time slot at "11:00 AM"
    21. Click on the "Check In" span
    22. Pay the exact amount by "Cash"
    23. Select the "CLOSED TICKET" tab
    24. Search for the current ticket id
    25. Reopen to void the current ticket
    26. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    27. Click on the triangle open
    28. Select to filter the "Addison" employee
    29. Select the booked of "Allow Booking"
    30. Click on the "Delete" button on the right panel
    31. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Anna, Addison
    Customer: Allow Booking
    Service / product: Manicure
    Payment type: Cash
    Time: 11:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [5] See the title "Anna"
    [6] See the "Create Appointment" screen
    [6] See the "Manicure" service
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 minutes"
    [8] See a new customer "Allow Booking" on ticket
    [10] The APPOINTMENT page opens
    [10] See the title "Anna"
    [12] See the "Edit Appointment" screen
    [12] See the service "Manicure" in the cart
    [12] See the employee "Anna" in the cart
    [12] See a new customer "Allow Booking" on ticket
    [12] See the time "11:00 AM" in the cart
    [13] See a popup dialog with title "Edit Multiple"
    [15] See the "Addison" employee in the cart
    [17] The APPOINTMENT page opens
    [19] See the title "Addison"
    [21] See the "Ticket View From Appointment" screen
    [21] See the user info "Addison" in the ticket
    [21] See the service "Manicure" in the cart
    [21] See the employee "Addison" in the cart
    [22] See the selected "SERVICE" tab on the Home page
    [22] The HOME page opens
    [24] See the current ticket in closed tickets
    [25] See the selected "SERVICE" tab on the Home page
    [26] The APPOINTMENT page opens
    [28] See the title "Addison"
    [30] See a popup dialog with title "Confirm Delete"
    [30] See a popup dialog with content "Are you sure you want to delete?"
    [31] See the toast message "Successfully deleted appointment for Allow Booking !" visible
    [31] Do NOT see the customer "Allow Booking" booked

  # Merged from:
  # - APT-37: Book on a day whose full-day block was moved then deleted
  # - APT-38: Book on a day whose full-day block was deleted during a move
  # - APT-39: Add and delete an all-day blocked time
  # - APT-40: Book on a day whose full-day block was deleted
  @APT-37 @todo
  Scenario: Block a whole day

    Part APT-37: Book on a day whose full-day block was moved then deleted
    After a full-day block is moved and deleted, its original time is free for an appointment

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the "Block" span
    4. Select the "Aloha" employee from the technician dropdown in the dialog
    5. Switch ON "All Day"
    6. Fill the reason block "Block all day"
    7. Click on the "Save" button
    8. Select the booked of "Blocked Time"
    9. Click on the "Move" button
    10. Click on the time slot at "11:00 PM" for "Aloha" to complete the move
    11. Click on the "Delete" button
    12. Click on the "confirm" button in the popup dialog
    13. Double click on the time slot at "03:00 AM" for "Aloha"
    14. Add the "Manicure" service to the cart
    15. Add the "Booking At Block Time" customer
    16. Click on the "SAVE" button
    17. Handle the Confirm Validate Time dialog if it appears
    18. Select the booked of "Booking At Block Time"
    19. Click on the "Delete" button
    20. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Aloha
    Customer: Blocked Time, Booking At Block Time
    Service / product: Manicure
    Time: 11:00 PM, 03:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See a popup dialog containing the title "Create Blocked Time"
    [7] See the toast message "Blocked time for Aloha has been saved successfully." visible
    [7] Toast message "Blocked time for Aloha has been saved successfully." is shown, then disappears
    [9] See the toast message "Active move!" visible
    [9] Toast message "Active move!" is shown, then disappears
    [11] See a popup dialog with title "Confirm Delete"
    [11] See a popup dialog with content "Are you sure you want to delete?"
    [11] See a popup dialog with content "Blocked Time"
    [11] See a popup dialog with content "Technician: Aloha"
    [11] See a popup dialog with content "12:00 AM - 11:59 PM"
    [12] See the toast message "Blocked time for Aloha has been deleted successfully!" visible
    [12] Toast message "Blocked time for Aloha has been deleted successfully!" is shown, then disappears
    [12] Do NOT see the customer "Blocked Time" booked
    [13] See the "Create Appointment" screen
    [13] See the "Manicure" service
    [14] See the service "Manicure" in the cart
    [14] See the duration "20 minutes"
    [15] See a new customer "Booking At Block Time" on ticket
    [16] See the toast message "The appointment has been added successfully!" visible
    [16] Toast message "The appointment has been added successfully!" is shown, then disappears
    [17] See the customer "Booking At Block Time" booked
    [19] See a popup dialog with title "Confirm Delete"
    [20] See the toast message "Successfully deleted appointment for Booking At Block Time !" visible
    [20] Toast message "Successfully deleted appointment for Booking At Block Time !" is shown, then disappears
    [20] Do NOT see the customer "Booking At Block Time" booked

    Part APT-38: Book on a day whose full-day block was deleted during a move
    Deleting the block while Move is active frees the day for an appointment

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the "Block" span
    4. Select the "Alan" employee from the technician dropdown in the dialog
    5. Switch ON "All Day"
    6. Fill the reason block "Block all day"
    7. Click on the "Save" button
    8. Select the booked of "Blocked Time"
    9. Click on the "Move" button
    10. Select the booked of "Blocked Time"
    11. Click on the "Delete" button
    12. Click on the "confirm" button in the popup dialog
    13. Double click on the time slot at "03:00 AM" for "Alan"
    14. Add the "Manicure" service to the cart
    15. Add the "Booking At Block Time" customer
    16. Click on the "SAVE" button
    17. Handle the Confirm Validate Time dialog if it appears
    18. Select the booked of "Booking At Block Time"
    19. Click on the "Delete" button
    20. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Alan
    Customer: Blocked Time, Booking At Block Time
    Service / product: Manicure
    Time: 03:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See a popup dialog containing the title "Create Blocked Time"
    [7] See the toast message "Blocked time for Alan has been saved successfully." visible
    [7] Toast message "Blocked time for Alan has been saved successfully." is shown, then disappears
    [9] See the toast message "Active move!" visible
    [9] Toast message "Active move!" is shown, then disappears
    [11] See a popup dialog with title "Confirm Delete"
    [11] See a popup dialog with content "Are you sure you want to delete?"
    [11] See a popup dialog with content "Blocked Time"
    [11] See a popup dialog with content "Technician: Alan"
    [11] See a popup dialog with content "12:00 AM - 11:59 PM"
    [12] See the toast message "Blocked time for Alan has been deleted successfully!" visible
    [12] Toast message "Blocked time for Alan has been deleted successfully!" is shown, then disappears
    [12] Do NOT see the customer "Blocked Time" booked
    [13] See the "Create Appointment" screen
    [13] See the "Manicure" service
    [14] See the service "Manicure" in the cart
    [14] See the duration "20 minutes"
    [15] See a new customer "Booking At Block Time" on ticket
    [16] See the toast message "The appointment has been added successfully!" visible
    [16] Toast message "The appointment has been added successfully!" is shown, then disappears
    [17] See the customer "Booking At Block Time" booked
    [19] See a popup dialog with title "Confirm Delete"
    [20] See the toast message "Successfully deleted appointment for Booking At Block Time !" visible
    [20] Toast message "Successfully deleted appointment for Booking At Block Time !" is shown, then disappears
    [20] Do NOT see the customer "Booking At Block Time" booked

    Part APT-39: Add and delete an all-day blocked time
    An all-day block covers 12:00 AM - 11:59 PM and can be deleted

    Before:
    - Logged in to the salon; HOME page is available
    - Notes from the old test: Lane: Ariana (+ David at 06:00 AM / 11:00 PM). Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the "Block" span
    4. Select the "Ariana" employee from the technician dropdown in the dialog
    5. Switch ON "All Day"
    6. Fill the reason block "Block all day"
    7. Click on the "Save" button
    8. Click on the triangle open
    9. Select to filter the "Ariana" employee
    10. Select the last booking in the time slot at "12:00 AM - 11:59 PM"
    11. Click on the "Delete" button
    12. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Blocked Time
    Time: 12:00 AM - 11:59 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See a popup dialog containing the title "Create Blocked Time"
    [7] See the toast message "Blocked time for Ariana has been saved successfully." visible
    [7] Toast message "Blocked time for Ariana has been saved successfully." is shown, then disappears
    [9] See the title "Ariana"
    [11] See a popup dialog with title "Confirm Delete"
    [11] See a popup dialog with content "Are you sure you want to delete?"
    [11] See a popup dialog with content "Blocked Time"
    [11] See a popup dialog with content "Technician: Ariana"
    [11] See a popup dialog with content "12:00 AM - 11:59 PM"
    [12] See the toast message "Blocked time for Ariana has been deleted successfully!" visible
    [12] Do NOT see the customer "Blocked Time" booked

    Part APT-40: Book on a day whose full-day block was deleted
    After the all-day block is deleted, an appointment can be created

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the "Block" span
    4. Select the "Ariana" employee from the technician dropdown in the dialog
    5. Switch ON "All Day"
    6. Fill the reason block "Block all day"
    7. Click on the "Save" button
    8. Select the booked of "Blocked Time"
    9. Click on the "Delete" button
    10. Click on the "confirm" button in the popup dialog
    11. Double click on the time slot at "02:00 AM" for "Ariana"
    12. Add the "Manicure" service to the cart
    13. Add the "Allow Booking" customer
    14. Click on the "SAVE" button
    15. Handle the Confirm Validate Time dialog if it appears
    16. Select the booked of "Allow Booking"
    17. Click on the "Delete" button
    18. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Blocked Time, Allow Booking
    Service / product: Manicure
    Time: 02:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See a popup dialog containing the title "Create Blocked Time"
    [7] See the toast message "Blocked time for Ariana has been saved successfully." visible
    [7] Toast message "Blocked time for Ariana has been saved successfully." is shown, then disappears
    [9] See a popup dialog with title "Confirm Delete"
    [9] See a popup dialog with content "Are you sure you want to delete?"
    [9] See a popup dialog with content "Blocked Time"
    [9] See a popup dialog with content "Technician: Ariana"
    [9] See a popup dialog with content "12:00 AM - 11:59 PM"
    [10] See the toast message "Blocked time for Ariana has been deleted successfully!" visible
    [10] Toast message "Blocked time for Ariana has been deleted successfully!" is shown, then disappears
    [10] Do NOT see the customer "Blocked Time" booked
    [11] See the "Create Appointment" screen
    [11] See the "Manicure" service
    [12] See the service "Manicure" in the cart
    [12] See the duration "20 minutes"
    [13] See a new customer "Allow Booking" on ticket
    [14] See the toast message "The appointment has been added successfully!" visible
    [14] Toast message "The appointment has been added successfully!" is shown, then disappears
    [15] See the customer "Allow Booking" booked
    [17] See a popup dialog with title "Confirm Delete"
    [18] See the toast message "Successfully deleted appointment for Allow Booking !" visible
    [18] Toast message "Successfully deleted appointment for Allow Booking !" is shown, then disappears
    [18] Do NOT see the customer "Allow Booking" booked

  # Merged from:
  # - APT-41: Book on a slot whose block was deleted during a copy
  # - APT-42: Add and delete a blocked time slot
  @APT-41 @todo
  Scenario: Block an hour

    Part APT-41: Book on a slot whose block was deleted during a copy
    Deleting the slot block while Copy is active frees the slot for an appointment

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the "Block" span
    4. Select the "Ariana" employee from the technician dropdown in the dialog
    5. Fill the start time "08:00 AM"
    6. Fill the end time "09:00 AM"
    7. Fill the reason block "Off for an hour"
    8. Click on the "Save" button
    9. Select the booked of "Blocked Time"
    10. Click on the "Copy" button
    11. Select the booked of "Blocked Time"
    12. Click on the "Delete" button
    13. Click on the "confirm" button in the popup dialog
    14. Double click on the time slot at "08:00 AM" for "Ariana"
    15. Add the "Manicure" service to the cart
    16. Add the "Booking At Block Time" customer
    17. Click on the "SAVE" button
    18. Handle the Confirm Validate Time dialog if it appears
    19. Select the booked of "Booking At Block Time"
    20. Click on the "Delete" button
    21. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Blocked Time, Booking At Block Time
    Service / product: Manicure
    Time: 08:00 AM, 09:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See a popup dialog containing the title "Create Blocked Time"
    [8] See the toast message "Blocked time for Ariana has been saved successfully." visible
    [8] Toast message "Blocked time for Ariana has been saved successfully." is shown, then disappears
    [10] See the toast message "Appointment copied !" visible
    [10] Toast message "Appointment copied !" is shown, then disappears
    [12] See a popup dialog with title "Confirm Delete"
    [12] See a popup dialog with content "Are you sure you want to delete?"
    [12] See a popup dialog with content "Blocked Time"
    [12] See a popup dialog with content "Technician: Ariana"
    [12] See a popup dialog with content "08:00 AM - 09:00 AM"
    [13] See the toast message "Blocked time for Ariana has been deleted successfully!" visible
    [13] Toast message "Blocked time for Ariana has been deleted successfully!" is shown, then disappears
    [13] Do NOT see the customer "Blocked Time" booked
    [14] See the "Create Appointment" screen
    [14] See the "Manicure" service
    [15] See the service "Manicure" in the cart
    [15] See the duration "20 minutes"
    [16] See a new customer "Booking At Block Time" on ticket
    [17] See the toast message "The appointment has been added successfully!" visible
    [17] Toast message "The appointment has been added successfully!" is shown, then disappears
    [18] See the customer "Booking At Block Time" booked
    [20] See a popup dialog with title "Confirm Delete"
    [21] See the toast message "Successfully deleted appointment for Booking At Block Time !" visible
    [21] Toast message "Successfully deleted appointment for Booking At Block Time !" is shown, then disappears
    [21] Do NOT see the customer "Booking At Block Time" booked

    Part APT-42: Add and delete a blocked time slot
    A one-hour block is shown in the book and can be deleted

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Bella is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Bella>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar
    4. Click on the "Block" span
    5. Select the "Bella" employee from the technician dropdown in the dialog
    6. Fill the start time "08:00 AM"
    7. Fill the end time "09:00 AM"
    8. Fill the reason block "Off for an hour"
    9. Click on the "Save" button
      Note: Filter technician
    10. Click on the triangle open
    11. Select to filter the "Bella" employee
    12. Select the last booking in the time slot at "Blocked Time"
    13. Click on the "Delete" button
    14. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Blocked Time
    Time: 08:00 AM, 09:00 AM, Blocked Time

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See a popup dialog containing the title "Create Blocked Time"
    [9] See the toast message "Blocked time for Bella has been saved successfully." visible
    [11] See the title "Bella"
    [13] See a popup dialog with title "Confirm Delete"
    [13] See a popup dialog with content "Are you sure you want to delete?"
    [13] See a popup dialog with content "Blocked Time"
    [13] See a popup dialog with content "Technician: Bella"
    [13] See a popup dialog with content "08:00 AM - 09:00 AM"
    [14] Do NOT see the customer "Blocked Time" booked

  # Merged from:
  # - APT-45: Edit an appointment from the search result
  # - APT-46: Add a service to an appointment and check the "Edit" log
  # - APT-49: Find an appointment by customer name and open it
  # - APT-50: Create an appointment and check the "New" log
  @APT-45 @todo
  Scenario: Search an appointment, and read the log

    Part APT-45: Edit an appointment from the search result
    The service replaced from the search result is saved with the new time range

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "David" employee
    5. Double click on the time slot at "10:20 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Search Edit Appt" customer
    8. Click on the "SAVE" button
    9. Click on the "Search" span
    10. Search appointment with keyword "Search Edit Appt"
    11. Edit the appointment search result "Search Edit Appt" at "10:20 AM"
    12. Remove the "Manicure" service from the appointment cart
    13. Add the "Pedicure" service to the cart
    14. Click on the "SAVE" button
    15. Select the booked of "Search Edit Appt"
    16. Click on the "Delete" button on the right panel
    17. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Search Edit Appt
    Service / product: Manicure, Pedicure
    Time: 10:20 AM, 10:20 AM - 10:45 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "David"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Search Edit Appt" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "Search Edit Appt" booked
    [10] See the appointment search result "Search Edit Appt" at "10:20 AM"
    [11] See the "Edit Appointment" screen
    [11] See the service "Manicure" in the cart
    [12] Do NOT see the service "Manicure" in the cart
    [12] See the "Pedicure" service
    [13] See the service "Pedicure" in the cart
    [14] See the toast message "The appointment has been updated successfully!" visible
    [14] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [14] See the customer "Search Edit Appt" booked
    [14] See the time slot "10:20 AM - 10:45 AM" booked
    [16] See a popup dialog with title "Confirm Delete"
    [16] See a popup dialog with content "Are you sure you want to delete?"
    [16] See a popup dialog with content "Technician: David"
    [16] See a popup dialog with content "10:20 AM - 10:45 AM"
    [16] See a popup dialog with content "Pedicure"
    [17] See the toast message "Successfully deleted appointment for Search Edit Appt !" visible
    [17] Do NOT see the customer "Search Edit Appt" booked

    Part APT-46: Add a service to an appointment and check the "Edit" log
    The edit is recorded in the Appointment Log with technician, customer, start time and type Edit

    Before:
    - Logged in to the salon; HOME page is available
    - Notes from the old test: Lane: Jamie, Jinx (+ No Show / Cancelled search, "Edit Service" log). Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Jinx" employee
    5. Double click on the time slot at "06:20 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "Edit Service" customer
    8. Click on the "SAVE" button
    9. Select the booked of "Edit Service"
    10. Click on the "Edit" button on the right panel
    11. Add the "Pedicure" service to the cart
    12. Click on the "SAVE" button
    13. Click on the log appointment
    14. Filter appointment log by type "Edit"
    15. Click on the "Close" button
    16. Select the booked of "Edit Service"
    17. Click on the "Delete" button on the right panel
    18. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Edit Service
    Service / product: Manicure, Pedicure
    Time: 06:20 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Jinx"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Edit Service" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "Edit Service" booked
    [10] See the categories displayed correctly in check-in
    [10] See the "Edit Appointment" screen
    [10] See the service "Manicure" in the cart
    [11] See the service "Pedicure" in the cart
    [12] See the toast message "The appointment has been updated successfully!" visible
    [12] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [12] See the customer "Edit Service" booked
    [13] See a popup dialog with title "Appointment Log"
    [14] See the first appointment log row "Technician" value "Jinx"
    [14] See the first appointment log row "Customer" value "Edit Service"
    [14] See the first appointment log row "Start Time" value "06:40 PM"
    [14] See the first appointment log row "Type" value "Edit"
    [17] See a popup dialog with title "Confirm Delete"
    [17] See a popup dialog with content "Are you sure you want to delete?"
    [18] Do NOT see the customer "Edit Service" booked

    Part APT-49: Find an appointment by customer name and open it
    The search result opens the booking, which is then deleted

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Tony" employee
    5. Double click on the time slot at "09:00 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Search Appt" customer
    8. Click on the "SAVE" button
    9. Click on the "Search" span
    10. Search appointment with keyword "Search Appt"
    11. Select the appointment search result "Search Appt" at "09:00 AM"
    12. Click on the "Delete" button on the right panel
    13. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Search Appt
    Service / product: Manicure
    Time: 09:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Tony"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Search Appt" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "Search Appt" booked
    [10] See the appointment search result "Search Appt" at "09:00 AM"
    [12] See a popup dialog with title "Confirm Delete"
    [12] See a popup dialog with content "Are you sure you want to delete?"
    [13] See the toast message "Successfully deleted appointment for Search Appt !" visible
    [13] Toast message "Successfully deleted appointment for Search Appt !" is shown, then disappears
    [13] Do NOT see the customer "Search Appt" booked

    Part APT-50: Create an appointment and check the "New" log
    The new appointment is recorded in the Appointment Log with technician, customer, start time and type NewAppt

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Tony" employee
    5. Double click on the time slot at "05:00 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "New" customer
    8. Click on the "SAVE" button
    9. Click on the log appointment
    10. Filter appointment log by type "New"
    11. Click on the "Close" button
    12. Select the booked of "New"
    13. Click on the "Delete" button on the right panel
    14. Click on the "confirm" button in the popup dialog

    Data:
    Customer: New
    Service / product: Manicure
    Time: 05:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Tony"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "New" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "New" booked
    [9] See a popup dialog with title "Appointment Log"
    [10] See the first appointment log row "Technician" value "Tony"
    [10] See the first appointment log row "Customer" value "New"
    [10] See the first appointment log row "Start Time" value "05:00 PM"
    [10] See the first appointment log row "Type" value "NewAppt"
    [13] See a popup dialog with title "Confirm Delete"
    [13] See a popup dialog with content "Are you sure you want to delete?"
    [14] Do NOT see the customer "New" booked

  # Merged from:
  # - APT-47: Search and rebook a No Show appointment
  # - APT-48: Search and rebook a Cancelled appointment
  @APT-47 @todo
  Scenario: No Show, Cancelled and rebook

    Part APT-47: Search and rebook a No Show appointment
    A No Show appointment is found with "Show Cancel & NoShow" and can be rebooked

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jamie is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jamie>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "02:00 AM" for "Jamie"
    5. Add the "Manicure" service to the cart
    6. Add the "No Show" customer
    7. Continue the "No Show Customer" warning if it appears
    8. Click on the "SAVE" button
    9. Select the booked of "No Show"
    10. Click on the "Status" span
    11. Click on the "No Show" button
    12. Click on the "confirm" button in the popup dialog
    13. Click on the "Search" span
    14. Click on the check-box "Show Cancel & NoShow" button (wait until loading finishes)
    15. Click on the "Rebook" button
    16. Click on the "Close" button
    17. Select the booked of "No Show"
    18. Click on the "Delete" button
    19. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jamie
    Customer: No Show
    Service / product: Manicure
    Time: 02:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [7] See a new customer "No Show" on ticket
    [8] See the customer "No Show" booked
    [10] See a popup dialog with title "Change Status"
    [11] See a popup dialog with title "Confirm Change Status"
    [11] See a popup dialog with content "Are you sure you want to No Show this appointment?"
    [12] See the toast message "The Appointment has been updated successfully" visible
    [12] Toast message "The Appointment has been updated successfully" is shown, then disappears
    [13] See a popup dialog with title "Search Appointment"
    [14] See the "noshow" color of appointment in confirm status
    [15] Toast message "Appointment saved successfully for No Show" is shown, then disappears
    [16] See the customer "No Show" booked
    [18] See a popup dialog with title "Confirm Delete"
    [19] See the toast message "Successfully deleted appointment for No Show !" visible
    [19] Toast message "Successfully deleted appointment for No Show !" is shown, then disappears
    [19] Do NOT see the customer "No Show" booked

    Part APT-48: Search and rebook a Cancelled appointment
    A Cancelled appointment is found with "Show Cancel & NoShow" and can be rebooked

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jinx is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jinx>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "02:00 AM" for "Jinx"
    5. Add the "Manicure" service to the cart
    6. Add the "Cancelled" customer
    7. Click on the "SAVE" button
    8. Select the booked of "Cancelled"
    9. Click on the "Status" span
    10. Click on the "Cancel" button
    11. Click on the "confirm" button in the popup dialog
    12. Click on the "Search" span
    13. Click on the check-box "Show Cancel & NoShow" button (wait until loading finishes)
    14. Click on the "Rebook" button
    15. Click on the "Close" button
    16. Select the booked of "Cancelled"
    17. Click on the "Delete" button
    18. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jinx
    Customer: Cancelled
    Service / product: Manicure
    Time: 02:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [6] See a new customer "Cancelled" on ticket
    [7] See the customer "Cancelled" booked
    [9] See a popup dialog with title "Change Status"
    [10] See a popup dialog with title "Confirm Change Status"
    [10] See a popup dialog with content "Are you sure you want to Cancel this appointment?"
    [11] See the toast message "The Appointment has been updated successfully" visible
    [11] Toast message "The Appointment has been updated successfully" is shown, then disappears
    [12] See a popup dialog with title "Search Appointment"
    [13] See the "cancelled" color of appointment in confirm status
    [14] Toast message "Appointment saved successfully for Cancelled" is shown, then disappears
    [15] See the customer "Cancelled" booked
    [17] See a popup dialog with title "Confirm Delete"
    [18] See the toast message "Successfully deleted appointment for Cancelled !" visible
    [18] Toast message "Successfully deleted appointment for Cancelled !" is shown, then disappears
    [18] Do NOT see the customer "Cancelled" booked

  @APT-51 @todo
  Scenario: Voided ticket lets the appointment be checked in again
    After the first ticket is voided, the same appointment creates a second ticket that can be paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Aloha is clocked in

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Aloha" employee
    5. Double click on the time slot at "11:20 PM"
    6. Add the "Manicure" service to the cart
    7. Add the "Ton Void" customer
    8. Click on the "SAVE" button
    9. Select the booked of "Ton Void"
    10. Click on the "Check In" span
    11. Void the current open ticket with reason "Mistake"
    12. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    13. Select the booked of "Ton Void"
    14. Click on the "Check In" span
    15. Pay the exact amount by "Cash"
    16. Select the "CLOSED TICKET" tab
    17. Search for the current ticket id
    18. Reopen to void the current ticket
    19. Open the APPOINTMENT page (wait until the page is loaded)
    20. Click on the triangle open
    21. Select the booked of "Ton Void"
    22. Click on the "Delete" button on the right panel
    23. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Aloha
    Customer: Ton Void
    Service / product: Manicure
    Payment type: Cash
    Reason: Mistake
    Time: 11:20 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Aloha"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Ton Void" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the customer "Ton Void" booked
    [10] See the "Ticket View From Appointment" screen
    [10] See the service "Manicure" in the cart
    [10] See the employee "Aloha" in the cart
    [11] See the selected "SERVICE" tab on the Home page
    [12] The APPOINTMENT page opens
    [12] See the title "Aloha"
    [14] See the "Ticket View From Appointment" screen
    [14] See the service "Manicure" in the cart
    [14] See the employee "Aloha" in the cart
    [15] See the selected "SERVICE" tab on the Home page
    [17] See the current ticket in closed tickets
    [18] See the selected "SERVICE" tab on the Home page
    [22] See a popup dialog with title "Confirm Delete"
    [23] Do NOT see the customer "Ton Void" booked

  # Merged from:
  # - APT-53: Check in from the search result and pay by card with tip
  # - APT-52: Receipt shows the retention type of the appointment
  @APT-53 @todo
  Scenario: Check in from the search, pay by card and read the receipt

    Part APT-53: Check in from the search result and pay by card with tip
    The appointment found by search creates the right ticket, which is paid, found in Closed Ticket and voided

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Click on the triangle open
    4. Select to filter the "Jarvis" employee
    5. Double click on the time slot at "11:00 AM"
    6. Add the "Manicure" service to the cart
    7. Add the "Search Checkin Appt" customer
    8. Click on the "SAVE" button
    9. Click on the "Search" span
    10. Search appointment with keyword "Search Checkin Appt"
    11. Check in the appointment search result "Search Checkin Appt" at "11:00 AM"
    12. Add tip amount "10"
    13. Click on the "Pay" button
    14. Select the "Credit" payment type
    15. Fill the last 4 digits of card number "1234"
    16. Select the "VISA" on the menu
    17. Click on the "Close Ticket" button
    18. Select the "CLOSED TICKET" tab
    19. Search for the current ticket id
    20. Reopen to void the current ticket
    21. Open the APPOINTMENT page
    22. Click on the triangle open
    23. Select the booked of "Search Checkin Appt"
    24. Click on the "Delete" button on the right panel
    25. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jarvis
    Customer: Search Checkin Appt
    Service / product: Manicure
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Time: 11:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [4] See the title "Jarvis"
    [5] See the "Create Appointment" screen
    [5] See the "Manicure" service
    [6] See the service "Manicure" in the cart
    [6] See the duration "20 minutes"
    [7] See a new customer "Search Checkin Appt" on ticket
    [8] See the customer "Search Checkin Appt" booked
    [10] See the appointment search result "Search Checkin Appt" at "11:00 AM"
    [11] See the "Ticket View From Appointment" screen
    [11] See the service "Manicure" in the cart
    [11] See the employee "Jarvis" in the cart
    [11] See a new customer "Search Checkin Appt" on ticket
    [16] See the payment history "VISA (1234)$6.18 + $10.00" visible
    [17] See the selected "SERVICE" tab on the Home page
    [19] See the current ticket in closed tickets
    [20] See the selected "SERVICE" tab on the Home page
    [21] See the title "Any Technician"
    [24] See a popup dialog with title "Confirm Delete"
    [24] See a popup dialog with content "Are you sure you want to delete?"
    [24] See a popup dialog with content "Technician: Jarvis"
    [24] See a popup dialog with content "Manicure"
    [25] See the toast message "Successfully deleted appointment for Search Checkin Appt !" visible
    [25] Do NOT see the customer "Search Checkin Appt" booked

    Part APT-52: Receipt shows the retention type of the appointment
    After check-in and card payment, the closed ticket receipt shows "(Chosen Tech)" next to the customer

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "04:00 AM" for "Jinx"
    4. Add the "Manicure" service to the cart
    5. Add the "Retention" customer
    6. Click on the "SAVE" button
    7. Select the booked of "Retention"
    8. Click on the "Check In" button
    9. Add tip amount "10"
    10. Click on the "Pay" button
    11. Select the "Credit" payment type
    12. Fill the last 4 digits of card number "1234"
    13. Select the "VISA" on the menu
    14. Click on the "Close Ticket" button
    15. Select the "CLOSED TICKET" tab
    16. Search for the current ticket id
    17. Select the current ticket in closed tickets
    18. Reopen to void the current ticket
    19. Open the APPOINTMENT page
    20. Select the booked of "Retention"
    21. Click on the "Delete" button
    22. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Jinx
    Customer: Retention
    Service / product: Manicure
    Tip: 10
    Payment type: Credit
    Card last 4 digits: 1234
    Time: 04:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See a new customer "Retention" on ticket
    [5] See the "Chosen Tech" retention type
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] See the "Ticket View From Appointment" screen
    [8] See the user info "Jinx" in the ticket
    [8] See the service "Manicure" in the cart
    [13] See the payment history "VISA (1234)$6.18 + $10.00" visible
    [14] See the selected "SERVICE" tab on the Home page
    [16] See the current ticket in closed tickets
    [17] See the customer name "Retention  (Chosen Tech)" on the receipt
    [18] See the selected "SERVICE" tab on the Home page
    [19] The APPOINTMENT page opens
    [21] See a popup dialog with title "Confirm Delete"
    [21] See a popup dialog with content "Are you sure you want to delete?"
    [22] See the toast message "Successfully deleted appointment for Retention !" visible
    [22] Do NOT see the customer "Retention" booked

  # Merged from:
  # - APT-57: Status goes New, Check In and back to New after the ticket is voided
  # - APT-60: Status goes Completed after payment and back to New after the void
  @APT-57 @todo
  Scenario: Status of an appointment, from New to Completed and back

    Part APT-57: Status goes New, Check In and back to New after the ticket is voided
    Creating a ticket sets Check In; voiding the ticket sets New again

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Anna is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Anna>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Click on the triangle open
    5. Select to filter the "Anna" employee
    6. Double click on the time slot at "02:00 AM"
    7. Add the "Manicure" service to the cart
    8. Add the "Ten1234" customer
    9. Click on the "SAVE" button
    10. Handle the Confirm Validate Time dialog if it appears (wait until the page is loaded)
    11. Select the booked of "Ten1234"
    12. Click on the "Check In" span
    13. Go back to the HOME page (wait until the page is loaded)
    14. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    15. Select the booked of "Ten1234"
    16. Click on the "Edit" button on the right panel
    17. Click on the "CANCEL" button
    18. Go back to the HOME page
    19. Click ticket of customer "Ten1234"
    20. Click on the "Void Ticket" button
    21. Select the reason "Mistake"
    22. Click on the "confirm" button in the popup dialog
    23. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    24. Click on the triangle open
    25. Select to filter the "Anna" employee
    26. Select the booked of "Ten1234"
    27. Click on the "Edit" button on the right panel
    28. Click on the "CANCEL" button
    29. Select the booked of "Ten1234"
    30. Click on the "Delete" button on the right panel
    31. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Anna
    Customer: Ten1234
    Service / product: Manicure
    Reason: Mistake
    Time: 02:00 AM

    Expected, with the number of the step:
    [2] See the employee "Anna" in the employee list
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [5] See the title "Anna"
    [6] See the "Create Appointment" screen
    [6] See the "Manicure" service
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 minutes"
    [8] See a new customer "Ten1234" on ticket
    [10] See the title "Anna"
    [12] See the "Ticket View From Appointment" screen
    [12] See the service "Manicure" in the cart
    [12] See the employee "Anna" in the cart
    [12] See a new customer "Ten1234" on ticket
    [14] The APPOINTMENT page opens
    [14] See the title "Anna"
    [16] See the "Edit Appointment" screen
    [16] See the service "Manicure" in the cart
    [16] See the employee "Anna" in the cart
    [16] See a new customer "Ten1234" on ticket
    [16] See the appointment status "Chosen Tech"
    [16] See the appointment status "None"
    [16] See the appointment status "Check In"
    [18] See the selected "SERVICE" tab on the Home page
    [19] See the "Ticket View From Appointment" screen
    [21] See a popup dialog with title "Confirm Void"
    [22] See the selected "SERVICE" tab on the Home page
    [23] The APPOINTMENT page opens
    [25] See the title "Anna"
    [27] See the "Edit Appointment" screen
    [27] See the service "Manicure" in the cart
    [27] See the employee "Anna" in the cart
    [27] See a new customer "Ten1234" on ticket
    [27] See the appointment status "Chosen Tech"
    [27] See the appointment status "None"
    [27] See the appointment status "New"
    [30] See a popup dialog with title "Confirm Delete"
    [30] See a popup dialog with content "Are you sure you want to delete?"
    [31] See the title "Anna"
    [31] See the toast message "Successfully deleted appointment for Ten1234 !" visible
    [31] Do NOT see the customer "Ten1234" booked

    Part APT-60: Status goes Completed after payment and back to New after the void
    Paying the ticket sets Completed; voiding the ticket sets New again

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Bella is clocked in
    - Notes from the old test: Lane: Bella, Guru. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Bella>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar
    4. Click on the triangle open
    5. Select to filter the "Bella" employee
    6. Double click on the time slot at "03:00 AM"
    7. Add the "Manicure" service to the cart
    8. Add the "Tun" customer
    9. Click on the "SAVE" button
    10. Handle the Confirm Validate Time dialog if it appears (wait until the page is loaded)
    11. Select the last booking in the time slot at "03:00 AM"
    12. Click on the "Check In" button
    13. Select the service "Manicure" in the cart
    14. Change price amount "428.46"
    15. Pay the exact amount by "Cash"
    16. Navigate to "APPT BOOK" on the navigation bar
    17. Select the booked of "Tun"
    18. Click on the "Edit" button on the right panel
    19. Click on the "CANCEL" button
    20. Go back to the HOME page
    21. Select the "CLOSED TICKET" tab
    22. Search for the current ticket id
    23. Reopen to void the current ticket (wait until the page is loaded)
    24. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    25. Click on the triangle open
    26. Select to filter the "Bella" employee
    27. Select the booked of "Tun"
    28. Click on the "Edit" button on the right panel
    29. Click on the "CANCEL" button
    30. Select the booked of "Tun"
    31. Click on the "Delete" button on the right panel
    32. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Bella
    Customer: Tun
    Service / product: Manicure
    Price: 428.46
    Payment type: Cash
    Time: 03:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [5] See the title "Bella"
    [6] See the "Create Appointment" screen
    [6] See the "Manicure" service
    [7] See the service "Manicure" in the cart
    [7] See the duration "20 minutes"
    [8] See a new customer "Tun" on ticket
    [10] See the title "Bella"
    [12] See the "Ticket View From Appointment" screen
    [12] See the service "Manicure" in the cart
    [12] See the employee "Bella" in the cart
    [12] See a new customer "Tun" on ticket
    [15] See the selected "SERVICE" tab on the Home page
    [15] The HOME page opens
    [16] The APPOINTMENT page opens
    [16] See the title "Bella"
    [16] See the title "Any Technician"
    [16] See the current date in the appointment header
    [16] See the app icon action in appointment screen visible
    [18] See the "Edit Appointment" screen
    [18] See the service "Manicure" in the cart
    [18] See the employee "Bella" in the cart
    [18] See a new customer "Tun" on ticket
    [18] See the appointment status "Chosen Tech"
    [18] See the appointment status "None"
    [18] See the appointment status "Completed"
    [22] See the current ticket in closed tickets
    [23] See the selected "SERVICE" tab on the Home page
    [24] The APPOINTMENT page opens
    [26] See the title "Bella"
    [28] See the "Edit Appointment" screen
    [28] See the service "Manicure" in the cart
    [28] See the employee "Bella" in the cart
    [28] See a new customer "Tun" on ticket
    [28] See the appointment status "Chosen Tech"
    [28] See the appointment status "None"
    [28] See the appointment status "New"
    [31] See a popup dialog with title "Confirm Delete"
    [31] See a popup dialog with content "Are you sure you want to delete?"
    [32] See the title "Bella"
    [32] See the toast message "Successfully deleted appointment for Tun !" visible
    [32] Do NOT see the customer "Tun" booked

  # Merged from:
  # - APT-59: Combine the tickets of two technicians' appointments and pay by card
  # - APT-61: Combine the tickets of two appointments of one technician and pay by cash
  @APT-59 @todo
  Scenario: Two appointments on one ticket

    Part APT-59: Combine the tickets of two technicians' appointments and pay by card
    Both appointments stay in the book after their combined ticket is paid

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "05:20 AM" for "Ariana"
    4. Add the "Manicure" service to the cart
    5. Add the "Combine Appt 1" customer
    6. Click on the "SAVE" button
    7. Double click on the time slot at "06:00 AM" for "David"
    8. Add the "Pedicure" service to the cart
    9. Add the "Combine Appt 2" customer
    10. Click on the "SAVE" button
    11. Select the booked of "Combine Appt 1" at "05:20 AM - 05:40 AM"
    12. Click on the "Check In" span
    13. Go back to the HOME page (wait until the page is loaded)
    14. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    15. Select the booked of "Combine Appt 2" at "06:00 AM - 06:25 AM"
    16. Click on the "Check In" span
    17. Click on the "Combine" button on the header
    18. Select the "Ariana" employee in the list item employee
    19. Click on the "OK" button
    20. Click on the "Pay" button
    21. Select the "Credit" payment type
    22. Fill the last 4 digits of card number "1234"
    23. Select the "VISA" on the menu
    24. Click on the "Close Ticket" button
    25. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    26. Go back to the HOME page
    27. Select the "CLOSED TICKET" tab
    28. Search for the current ticket id
    29. Reopen to void the current ticket
    30. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    31. Select the booked of "Combine Appt 1"
    32. Click on the "Delete" button
    33. Click on the "confirm" button in the popup dialog
    34. Select the booked of "Combine Appt 2"
    35. Click on the "Delete" button
    36. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana, David
    Customer: Combine Appt 1, Combine Appt 2
    Service / product: Manicure, Pedicure
    Payment type: Credit
    Card last 4 digits: 1234
    Time: 05:20 AM, 06:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See a new customer "Combine Appt 1" on ticket
    [6] See the customer "Combine Appt 1" booked
    [7] See the "Create Appointment" screen
    [7] See the "Pedicure" service
    [8] See the service "Pedicure" in the cart
    [8] See the duration "25 minutes"
    [9] See a new customer "Combine Appt 2" on ticket
    [10] See the customer "Combine Appt 2" booked
    [12] See the "Ticket View From Appointment" screen
    [12] See the service "Manicure" in the cart
    [12] See the employee "Ariana" in the cart
    [12] See a new customer "Combine Appt 1" on ticket
    [14] The APPOINTMENT page opens
    [16] See the "Ticket View From Appointment" screen
    [16] See the service "Pedicure" in the cart
    [16] See the employee "David" in the cart
    [16] See a new customer "Combine Appt 2" on ticket
    [16] See the categories displayed correctly in ticket view
    [19] See the cart showing 2 item added
    [19] See the service "Manicure" in the cart
    [19] See the service "Pedicure" in the cart
    [19] See the employee "Ariana" in the cart
    [19] See the employee "David" in the cart
    [23] See the payment history "VISA (1234)$14.42" visible
    [24] See the selected "SERVICE" tab on the Home page
    [25] The APPOINTMENT page opens
    [25] See the title "Any Technician"
    [25] See the customer "Combine Appt 1" booked
    [25] See the customer "Combine Appt 2" booked
    [26] See the selected "SERVICE" tab on the Home page
    [28] See the current ticket in closed tickets
    [29] See the selected "SERVICE" tab on the Home page
    [30] The APPOINTMENT page opens
    [32] See a popup dialog with title "Confirm Delete"
    [33] See the toast message "Successfully deleted appointment for Combine Appt 1 !" visible
    [33] Toast message "Successfully deleted appointment for Combine Appt 1 !" is shown, then disappears
    [33] Do NOT see the customer "Combine Appt 1" booked
    [35] See a popup dialog with title "Confirm Delete"
    [36] See the toast message "Successfully deleted appointment for Combine Appt 2 !" visible
    [36] Toast message "Successfully deleted appointment for Combine Appt 2 !" is shown, then disappears
    [36] Do NOT see the customer "Combine Appt 2" booked

    Part APT-61: Combine the tickets of two appointments of one technician and pay by cash
    Both services are on the combined ticket, which is paid and voided

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Bella is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Bella>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "11:00 AM" for "Bella"
    5. Add the "Manicure" service to the cart
    6. Add the "Combine Appt 1" customer
    7. Click on the "SAVE" button
    8. Double click on the time slot at "11:20 AM" for "Bella"
    9. Add the "Pedicure" service to the cart
    10. Add the "Combine Appt 2" customer
    11. Click on the "SAVE" button
    12. Select the booked of "Combine Appt 1"
    13. Click on the "Check In" span
    14. Go back to the HOME page (wait until the page is loaded)
    15. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    16. Select the booked of "Combine Appt 2"
    17. Click on the "Check In" span
    18. Click on the "Combine" button on the header
    19. Select the "Bella" employee in the list item employee
    20. Click on the "OK" button
    21. Pay the exact amount by "Cash"
    22. Select the "CLOSED TICKET" tab
    23. Search for the current ticket id
    24. Reopen to void the current ticket
    25. Open the APPOINTMENT page (wait until the page is loaded)
    26. Click on the triangle open
    27. Select the booked of "Combine Appt 2"
    28. Click on the "Delete" button on the right panel
    29. Click on the "confirm" button in the popup dialog
    30. Select the booked of "Combine Appt 1"
    31. Click on the "Delete" button on the right panel
    32. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Bella
    Customer: Combine Appt 1, Combine Appt 2
    Service / product: Manicure, Pedicure
    Payment type: Cash
    Time: 11:00 AM, 11:20 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [6] See a new customer "Combine Appt 1" on ticket
    [7] See the customer "Combine Appt 1" booked
    [8] See the "Create Appointment" screen
    [8] See the "Pedicure" service
    [9] See the service "Pedicure" in the cart
    [9] See the duration "25 minutes"
    [10] See a new customer "Combine Appt 2" on ticket
    [11] See the customer "Combine Appt 2" booked
    [13] See the "Ticket View From Appointment" screen
    [13] See the service "Manicure" in the cart
    [13] See the employee "Bella" in the cart
    [15] The APPOINTMENT page opens
    [15] See the title "Bella"
    [17] See the "Ticket View From Appointment" screen
    [17] See the service "Pedicure" in the cart
    [17] See the employee "Bella" in the cart
    [17] See the categories displayed correctly in ticket view
    [20] See the cart showing 2 item added
    [20] See the service "Manicure" in the cart
    [20] See the service "Pedicure" in the cart
    [20] See the employee "Bella" in the cart
    [21] See the selected "SERVICE" tab on the Home page
    [23] See the current ticket in closed tickets
    [24] See the selected "SERVICE" tab on the Home page
    [28] See a popup dialog with title "Confirm Delete"
    [29] Do NOT see the customer "Combine Appt 2" booked
    [31] See a popup dialog with title "Confirm Delete"
    [32] Do NOT see the customer "Combine Appt 1" booked

  # Merged from:
  # - APT-63: Warning when opening a ticket for a technician with an upcoming appointment
  # - APT-64: Warning for a technician with an upcoming quick appointment
  @APT-63 @todo
  Scenario: Warning before the next appointment

    Part APT-63: Warning when opening a ticket for a technician with an upcoming appointment
    Tapping the technician inside the time buffer of a booked appointment asks for confirmation

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Alan is clocked in
    - Setting: Appointment conflict check ON with a time buffer before/after

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Alan>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the next available time slot for "Alan"
    5. Add the "Manicure" service to the cart
    6. Add the "Buffer Base Appt" customer
    7. Click on the "SAVE" button
    8. Go back to the HOME page
    9. Select "Alan" employee at queue
    10. Click on the "CANCEL" button in the popup dialog
    11. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    12. Select the booked of "Buffer Base Appt"
    13. Click on the "Delete" button
    14. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Alan
    Customer: Buffer Base Appt
    Service / product: Manicure

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [3] See the current date in the appointment header
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [6] See a new customer "Buffer Base Appt" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [7] See the customer "Buffer Base Appt" booked
    [8] See the selected "SERVICE" tab on the Home page
    [8] See the employee "Alan" in the employee list
    [9] See a popup dialog with title "Message"
    [9] See a popup dialog with content "You have upcoming appointments for the following services. Do you want to continue ?"
    [11] The APPOINTMENT page opens
    [11] See the title "Any Technician"
    [13] See a popup dialog with title "Confirm Delete"
    [14] See the toast message "Successfully deleted appointment for Buffer Base Appt !" visible
    [14] Toast message "Successfully deleted appointment for Buffer Base Appt !" is shown, then disappears
    [14] Do NOT see the customer "Buffer Base Appt" booked

    Part APT-64: Warning for a technician with an upcoming quick appointment
    Tapping the technician inside the time buffer of a quick appointment asks for confirmation

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Ariana is clocked in
    - Setting: Appointment conflict check ON with a time buffer before/after

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Ariana>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Click on the quick appointment button in the appointment screen
    5. Add the "Buffer Quick Appt" customer
    6. Select "MANI & PEDI" service in the quick appointment
    7. Select the "Ariana" employee in the list item employee
    8. Click on the start time option
    9. Fill the next available time in the time booking dialog
    10. Click on the "SAVE" button
    11. Go back to the HOME page
    12. Select "Ariana" employee at queue
    13. Click on the "CANCEL" button in the popup dialog
    14. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    15. Select the booked of "Buffer Quick Appt"
    16. Click on the "Delete" button
    17. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Buffer Quick Appt

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [3] See the current date in the appointment header
    [4] See the "Create Appointment" screen
    [5] See a new customer "Buffer Quick Appt" on ticket
    [7] See the service "MANI & PEDI" in the cart
    [8] See a popup dialog with title "Time Booking"
    [10] See the toast message "The appointment has been added successfully!" visible
    [10] Toast message "The appointment has been added successfully!" is shown, then disappears
    [11] See the employee "Ariana" in the employee list
    [12] See a popup dialog with title "Message"
    [12] See a popup dialog with content "You have upcoming appointments for the following services. Do you want to continue ?"
    [14] The APPOINTMENT page opens
    [14] See the title "Any Technician"
    [16] See a popup dialog with title "Confirm Delete"
    [17] See the toast message "Successfully deleted appointment for Buffer Quick Appt !" visible
    [17] Toast message "Successfully deleted appointment for Buffer Quick Appt !" is shown, then disappears
    [17] Do NOT see the customer "Buffer Quick Appt" booked

  # Merged from:
  # - APT-67: Appointment colors match the retention types
  # - APT-68: Each service has its own retention type color
  @APT-67 @todo
  Scenario: Colors of an appointment

    Part APT-67: Appointment colors match the retention types
    The colors shown in Back Office > Appointment Colors match the retention types of the booking screen

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Double click on the time slot at "06:20 AM" for "Alan"
    4. Add the "Manicure" service to the cart
    5. Add the "Appoint Color" customer
    6. Click on the "SAVE" button
    7. Click on the header menu
    8. Select the "Back Office" label in the menu list
    9. Select the "Appointment" label in the expanded list
    10. Select the "Appointment Colors" label in the expanded list
    11. Go back to the HOME page
    12. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    13. Select the booked of "Appoint Color"
    14. Click on the "Delete" button
    15. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Alan
    Customer: Appoint Color
    Service / product: Manicure
    Time: 06:20 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [2] See the title "Any Technician"
    [3] See the "Create Appointment" screen
    [3] See the "Manicure" service
    [4] See the service "Manicure" in the cart
    [4] See the duration "20 minutes"
    [5] See a new customer "Appoint Color" on ticket
    [5] See the "Chosen Tech" retention type
    [5] See the retention type
    [6] See the toast message "The appointment has been added successfully!" visible
    [6] Toast message "The appointment has been added successfully!" is shown, then disappears
    [10] The APPOINTMENT_COLOR page opens
    [10] See the "Appointment Color" screen
    [10] See the appointment colors matching the retention type colors
    [12] The APPOINTMENT page opens
    [14] See a popup dialog with title "Confirm Delete"
    [15] See the toast message "Successfully deleted appointment for Appoint Color !" visible
    [15] Toast message "Successfully deleted appointment for Appoint Color !" is shown, then disappears
    [15] Do NOT see the customer "Appoint Color" booked

    Part APT-68: Each service has its own retention type color
    A service changed to "Online" is displayed with the color of its retention type

    Before:
    - Logged in to the salon; HOME page is available
    - Technician GaGa is clocked in
    - Notes from the old test: Lane: GaGa. Scenarios that book for the same technician live in the same file; the files run in parallel (see azure-pipelines.yml).

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: GaGa>" by UI
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "05:40 AM" for "GaGa"
    5. Add the "Manicure" service to the cart
    6. Add the "Pedicure" service to the cart
    7. Add the "Retention Each" customer
    8. Change the "Online" retentionType for "Manicure" service
    9. Click on the "SAVE" button
    10. Select the booked of "Retention Each"
    11. Click on the "Delete" button
    12. Click on the "confirm" button in the popup dialog

    Data:
    Technician: GaGa
    Customer: Retention Each
    Service / product: Manicure, Pedicure
    Time: 05:40 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [4] See the "Manicure" service
    [5] See the service "Manicure" in the cart
    [5] See the duration "20 minutes"
    [5] See the "Pedicure" service
    [6] See the service "Pedicure" in the cart
    [7] See a new customer "Retention Each" on ticket
    [7] See the "Chosen Tech" retention type
    [9] See the toast message "The appointment has been added successfully!" visible
    [9] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] See the "Manicure" service booking color match its retention type
    [11] See a popup dialog with title "Confirm Delete"
    [12] See the toast message "Successfully deleted appointment for Retention Each !" visible
    [12] Toast message "Successfully deleted appointment for Retention Each !" is shown, then disappears
    [12] Do NOT see the customer "Retention Each" booked

  @APT-69 @todo
  Scenario: Auto Assign Tech to Combo Services ON
    Every service of a combo gets the technician of the appointment

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Auto Assign Tech to Combo Services = ON

    Steps:
    1. Open the HOME page
    2. The technician "David" works from "12:00 AM" to "11:59 PM" every day on the appointment book
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "02:00 AM" for "David"
    5. Add the "Combo 1" service to the cart

    Data:
    Technician: David
    Service / product: Combo 1
    Time: 02:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [5] See the service "Pedicure" in the cart
    [5] See the technician "David" on the service "Manicure" in the appointment cart
    [5] See the technician "David" on the service "Pedicure" in the appointment cart

  # Merged from:
  # - APT-70: Auto Assign Tech to Combo Services OFF
  # - APT-77: Show Only Clocked In Technicians OFF
  @APT-70 @todo
  Scenario: Combo services and the book with the normal switches

    Part APT-70: Auto Assign Tech to Combo Services OFF
    The services of a combo are added without a technician

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Auto Assign Tech to Combo Services = OFF

    Steps:
    1. Open the HOME page
    2. The technician "David" works from "12:00 AM" to "11:59 PM" every day on the appointment book
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Double click on the time slot at "02:00 AM" for "David"
    5. Add the "Combo 1" service to the cart

    Data:
    Technician: David, no technician
    Service / product: Combo 1
    Time: 02:00 AM

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [3] See the title "Any Technician"
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [5] See the service "Pedicure" in the cart
    [5] See the technician "no technician" on the service "Manicure" in the appointment cart
    [5] See the technician "no technician" on the service "Pedicure" in the appointment cart

    Part APT-77: Show Only Clocked In Technicians OFF
    Today's book also lists a technician who is not clocked in

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Show Only Clocked In Technicians = OFF

    Steps:
    1. Open the HOME page
    2. The technician "Poppy" works from "12:00 AM" to "11:59 PM" every day on the appointment book
      Note: make sure Poppy is not clocked in (no-op when she is not)
    3. Clock out the technician "Poppy" by UI
    4. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)

    Data:
    Technician: Poppy

    Expected, with the number of the step:
    [3] Do NOT see the employee "Poppy" in the employee list
    [4] The APPOINTMENT page opens
    [4] See the current date in the appointment header
    [4] See the technician "Poppy" column on the appointment book

  # Not now: it needs a store with shorter opening hours. The owner decided it on 2027-01-02. See AND-90.
  @APT-71 @blocked
  Scenario: Hide Hours Technician Not Working OFF: Day view shows store hours
    The whole store hours are displayed

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Hide Hours Technician Not Working = OFF

    Steps:
    1. Open the HOME page
    2. Every technician works the mocked shifts on the appointment book
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Go to a Sunday about two weeks ahead in the appointment book
    5. Go to the next date in the appointment header

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [5] See the appointment book from "09:00 AM" to "07:30 PM"

  # Not now: it needs a store with shorter opening hours. The owner decided it on 2027-01-02. See AND-90.
  @APT-72 @blocked
  Scenario: Hide Hours ON: going from Sunday to Monday shows Monday's hours
    Day view follows the technicians' schedule and the hours are recalculated when the date changes

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Hide Hours Technician Not Working = ON
    - Store hours: Mon-Fri 09:00 AM - 07:30 PM, Sat 09:00 AM - 07:00 PM, Sun 11:00 AM - 05:00 PM
    - Technician hours: Mon-Fri 09:30 AM - 07:30 PM, Sat 09:15 AM - 07:00 PM, Sunday off except Ariana 11:00 AM - 05:00 PM, David 12:00 PM - 04:00 PM and GaGa 11:00 AM - 03:00 PM
    - Day view starts on the 20-minute slot of the earliest shift (09:30 AM shift: 09:20 AM slot)
    - Notes from the old test: Prod bug: Sunday opens later than the other days; going from Sunday to Monday without a reload kept Sunday's hours and hid the start of Monday.

    Steps:
    1. Open the HOME page
    2. Every technician works the mocked shifts on the appointment book
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
      Note: Sunday: only the Sunday workers, later start than Monday
    4. Go to a Sunday about two weeks ahead in the appointment book
      Note: "Unscheduled, yet clocked in today" only counts for today
      Note: no reload: the header arrows only
    5. Go to the next date in the appointment header
      Note: Monday: every technician works again
    6. Go to the previous date in the appointment header
    7. Go to the next date in the appointment header

    Data:
    Technician: Ariana, David, GaGa, Jamie, Jinx

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [4] See the appointment book from "11:00 AM" to "05:00 PM"
    [4] See the technician "Ariana" column on the appointment book
    [4] See the technician "David" column on the appointment book
    [4] See the technician "GaGa" column on the appointment book
    [4] Do NOT see the technician "Jamie" column on the appointment book
    [4] Do NOT see the technician "Jinx" column on the appointment book
    [5] See the appointment book from "09:20 AM" to "07:30 PM"
    [5] See the technician "Jamie" column on the appointment book
    [5] See the technician "Jinx" column on the appointment book
    [6] See the appointment book from "11:00 AM" to "05:00 PM"
    [7] See the appointment book from "09:20 AM" to "07:30 PM"

  # Not now: it needs a store with shorter opening hours. The owner decided it on 2027-01-02. See AND-90.
  @APT-73 @blocked
  Scenario: Hide Hours ON: switching Week, previous week and Month keeps the Day slots
    Coming back to Day view shows every time slot

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Hide Hours Technician Not Working = ON
    - Store hours: Mon-Fri 09:00 AM - 07:30 PM, Sat 09:00 AM - 07:00 PM, Sun 11:00 AM - 05:00 PM
    - Technician hours: Mon-Fri 09:30 AM - 07:30 PM, Sat 09:15 AM - 07:00 PM, Sunday off except Ariana 11:00 AM - 05:00 PM, David 12:00 PM - 04:00 PM and GaGa 11:00 AM - 03:00 PM
    - Day view starts on the 20-minute slot of the earliest shift (09:30 AM shift: 09:20 AM slot)

    Steps:
    1. Open the HOME page
    2. Every technician works the mocked shifts on the appointment book
    3. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    4. Go to a Sunday about two weeks ahead in the appointment book
    5. Go to the next date in the appointment header
      Note: Week view uses the store hours of the selected day (Monday)
    6. Select view "Week"
    7. Go to the previous week in the appointment header
    8. Go to the next week in the appointment header
    9. Select view "Month"
    10. Select view "Day"

    Expected, with the number of the step:
    [3] The APPOINTMENT page opens
    [5] See the appointment book from "09:20 AM" to "07:30 PM"
    [6] See the appointment book from "09:00 AM" to "07:30 PM"
    [7] See the appointment book from "09:00 AM" to "07:30 PM"
    [8] See the appointment book from "09:00 AM" to "07:30 PM"
    [10] See the appointment book from "09:20 AM" to "07:30 PM"

  # Not now: it needs a store with shorter opening hours. The owner decided it on 2027-01-02. See AND-90.
  @APT-74 @blocked
  Scenario: Hide Hours ON: technician working today only follows his own hours
    The book follows the start hour given to an unscheduled technician

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Hide Hours Technician Not Working = ON
    - Notes from the old test: Prod bug with "Unscheduled, yet clocked in today": a technician whose shift of today is off but who works anyway must be on the book, and the Day view follows HIS hours of today, not the store hours. Today's date (weekday only): store 09:00 AM - 07:30 PM, the others 09:30 AM - 07:30 PM.

    Steps:
    1. Open the HOME page
    2. Every technician works the mocked shifts on the appointment book
    3. The technician "Ariana" is unscheduled today but works today from "<from>" to "07:30 PM" on the appointment book
    4. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
      Note: today: other scenarios' appointments can open the book earlier (store
      Note: opens 09:00 AM), so only "no later than" the slot of Ariana is certain

    Data:
    Technician: Ariana
    Run once for each row:
      - from / book starts
      - 09:00 AM / 09:00 AM
      - 09:30 AM / 09:20 AM

    Expected, with the number of the step:
    [4] The APPOINTMENT page opens
    [4] See the current date in the appointment header
    [4] See the technician "Ariana" column on the appointment book
    [4] See the appointment book starting no later than "<book starts>" and ending at "07:30 PM"

  # Not now: it needs a store with shorter opening hours. The owner decided it on 2027-01-02. See AND-90.
  @APT-75 @blocked
  Scenario: Hide Hours ON: book stays inside the store hours
    Technician hours outside the store hours do not extend the book

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Hide Hours Technician Not Working = ON
    - Notes from the old test: A shift longer than the store hours never opens the book outside them.

    Steps:
    1. Open the HOME page
    2. Every technician works the mocked shifts on the appointment book
    3. The technician "Ariana" works from "07:00 AM" to "09:00 PM" on "Monday" on the appointment book
    4. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    5. Go to a Sunday about two weeks ahead in the appointment book
    6. Go to the next date in the appointment header

    Data:
    Technician: Ariana

    Expected, with the number of the step:
    [4] The APPOINTMENT page opens
    [6] See the appointment book from "09:00 AM" to "07:30 PM"

  @APT-76 @todo
  Scenario: Show Only Clocked In Technicians ON
    Today's book lists a technician only while clocked in

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Show Only Clocked In Technicians = ON

    Steps:
    1. Open the HOME page
    2. The technician "Poppy" works from "12:00 AM" to "11:59 PM" every day on the appointment book
    3. Clock in the technician "Poppy" by UI
      Note: clocked in: on today's book
    4. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
      Note: clocked out: gone from today's book
    5. Go back to the HOME page
    6. Clock out the technician "Poppy" by UI
    7. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
      Note: other days are not affected
    8. Go to the next date in the appointment header
    9. Go to the previous date in the appointment header

    Data:
    Technician: Poppy

    Expected, with the number of the step:
    [3] See the employee "Poppy" in the employee list
    [4] The APPOINTMENT page opens
    [4] See the current date in the appointment header
    [4] See the technician "Poppy" column on the appointment book
    [4] See the title "Any Technician"
    [6] Do NOT see the employee "Poppy" in the employee list
    [7] The APPOINTMENT page opens
    [7] See the current date in the appointment header
    [7] Do NOT see the technician "Poppy" column on the appointment book
    [8] See the technician "Poppy" column on the appointment book
    [9] See the current date in the appointment header
    [9] Do NOT see the technician "Poppy" column on the appointment book
