Feature: Kiosk

  # Not now: we do not have the kiosk app (2027-01-02). See AND-90.
  @KIOSK-1 @blocked
  Scenario: Confirm a POS appointment on the kiosk
    The appointment confirmed on the kiosk reaches the waiting list of the POS
    Note: It needs the kiosk app next to the app.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: The check-in kiosk is open next to the POS
    - Technician Alan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Bonnie"
    4. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    5. Click on the triangle open
    6. Select to filter the "Alan" employee
    7. Double click on the next available time slot for "Alan" (wait until the page is loaded)
    8. Add the "Manicure" service to the cart
    9. Add the "5555555555" customer
    10. Click on the "SAVE" button
    11. Handle the Confirm Validate Time dialog if it appears
    12. The check-in kiosk is on its phone screen
    13. On the check-in kiosk, I check in with the phone "5555555555"
    14. On the check-in kiosk, I answer "YES"
    15. On the check-in kiosk, I finish the check-in
    16. Go back to the HOME page
    17. Select the "WAITING LIST" tab
    18. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    19. Select the booked of "Bonnie"
    20. Click on the "Delete" button
    21. Click on the "confirm" button in the popup dialog
    22. Go back to the HOME page
    23. Select the "WAITING LIST" tab
    24. Remove every waiting of the customer "Bonnie"
    25. Clock out the timesheet with PIN "<PIN: Alan>"

    Data:
    Technician: Alan
    Customer: Bonnie, 5555555555
    Service / product: Manicure

    Expected, with the number of the step:
    [4] The APPOINTMENT page opens
    [6] See the title "Alan"
    [7] See the "Create Appointment" screen
    [8] See the service "Manicure" in the cart
    [9] See a new customer "Bonnie" on ticket
    [10] See the toast message "The appointment has been added successfully!" visible
    [11] The APPOINTMENT page opens
    [13] On the check-in kiosk, I should see my appointment for "Manicure" with "Alan" today at the booked time
    [17] See the customer "Bonnie" in the waiting list
    [17] See the service "Manicure" in the waiting list
    [17] See the technician "Alan" in the waiting list
    [18] The APPOINTMENT page opens
    [20] See a popup dialog with title "Confirm Delete"
    [21] Do NOT see the customer "Bonnie" booked

  # Not now: we do not have the kiosk app (2027-01-02). See AND-90.
  @KIOSK-2 @blocked
  Scenario: Walk-in on the kiosk reaches the POS waiting list
    The walk-in is listed with the technician chosen on the kiosk
    Note: It needs the kiosk app next to the app.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: The check-in kiosk is open next to the POS
    - Technician Alan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Bonnie"
    4. The check-in kiosk is on its phone screen
    5. On the check-in kiosk, I check in with the phone "5555555555" as a walk-in
    6. On the check-in kiosk, I choose the category "MANI & PEDI"
    7. On the check-in kiosk, I choose the technician "<technician>"
    8. On the check-in kiosk, I finish the check-in
    9. Go back to the HOME page
    10. Select the "WAITING LIST" tab
    11. Remove every waiting of the customer "Bonnie"
    12. Clock out the timesheet with PIN "<PIN: Alan>"

    Data:
    Technician: <technician>
    Customer: Bonnie
    Run once for each row:
      - technician
      - Alan
      - Next Available

    Expected, with the number of the step:
    [5] On the check-in kiosk, I should see "Hello Bonnie!"
    [10] See the customer "Bonnie" in the waiting list
    [10] See the service "MANI & PEDI" in the waiting list
    [10] See the technician "<technician>" in the waiting list

  # Not now: we do not have the kiosk app (2027-01-02). See AND-90.
  @KIOSK-3 @blocked
  Scenario: Create a ticket from a kiosk waiting
    The ticket has the customer and technician chosen on the kiosk
    Note: It needs the kiosk app next to the app.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: The check-in kiosk is open next to the POS
    - Technician Alan is clocked in

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Bonnie"
    4. The check-in kiosk is on its phone screen
    5. On the check-in kiosk, I check in with the phone "5555555555" as a walk-in
    6. On the check-in kiosk, I choose the category "MANI & PEDI"
    7. On the check-in kiosk, I choose the technician "Alan"
    8. On the check-in kiosk, I finish the check-in
    9. Go back to the HOME page
    10. Select the "WAITING LIST" tab
    11. Click on the first row for customer "Bonnie" to expand details
    12. Select the "Create Ticket" on the Daily Task
    13. Void the ticket on screen
    14. Open the HOME page
    15. Select the "WAITING LIST" tab
    16. Remove every waiting of the customer "Bonnie"
    17. Clock out the timesheet with PIN "<PIN: Alan>"

    Data:
    Technician: Alan
    Customer: Bonnie

    Expected, with the number of the step:
    [5] On the check-in kiosk, I should see "Hello Bonnie!"
    [10] See the customer "Bonnie" in the waiting list
    [12] See the "Ticket View" screen
    [12] See a new customer "Bonnie" on ticket
    [12] See the user info "Alan" in the ticket
    [12] See the service hint
    [12] See the hint details "MANI & PEDI (Alan)"

  # Not now: we do not have the kiosk app (2027-01-02). See AND-90.
  @KIOSK-4 @blocked
  Scenario: Clocked-out technician is not offered on the kiosk
    Clocking out on the POS removes the technician from the kiosk
    Note: It needs the kiosk app next to the app.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: The check-in kiosk is open next to the POS
    - Technician Alan is clocked in

    Steps:
    1. Open the HOME page
      Note: while Alan is clocked in, the kiosk offers him
    2. The check-in kiosk is on its phone screen
    3. On the check-in kiosk, I check in with the phone "5555555555" as a walk-in
    4. On the check-in kiosk, I choose the category "MANI & PEDI"
    5. On the check-in kiosk, I leave without checking in
      Note: clock Alan out on the POS
    6. Clock out the timesheet with PIN "<PIN: Alan>"
      Note: the kiosk must not offer him any more
    7. On the check-in kiosk, I check in with the phone "5555555555" as a walk-in
    8. On the check-in kiosk, I choose the category "MANI & PEDI"
    9. On the check-in kiosk, I leave without checking in

    Data:
    Technician: Alan

    Expected, with the number of the step:
    [1] See the employee "Alan" in the employee list
    [3] On the check-in kiosk, I should see "Hello Bonnie!"
    [4] On the check-in kiosk, I should see the technician "Alan" to choose
    [6] Do NOT see the employee "Alan" in the employee list
    [7] On the check-in kiosk, I should see "Hello Bonnie!"
    [8] On the check-in kiosk, I should not see the technician "Alan" to choose
