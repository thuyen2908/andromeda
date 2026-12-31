Feature: Multi station

  # Merged from:
  # - SYNC-1: Ticket opened on one station shows on the other
  # - SYNC-2: Ticket open on one station is locked on the other
  # - SYNC-3: Clock in and out updates the queue of the other station
  @SYNC-1 @todo
  Scenario: Two stations: ticket and queue

    Part SYNC-1: Ticket opened on one station shows on the other
    It leaves the other station once paid
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon
    - Technician Jaml4 is clocked in
    - Notes from the old test: The scenario's own station and "the other station" (station + 1, its own browser) work on the same store at the same time. Technicians of this feature only: Jaml4 and Leon.

    Steps:
    1. Open the HOME page
    2. On the other station, I am on the HOME page
    3. Select the "Jaml4" employee
    4. Remember the current ticket as "SHARED"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
    7. Open the ticket "SHARED" from the Home page
    8. Pay the exact amount by "Cash"
    9. Void the ticket "SHARED" in closed tickets
    10. Open the HOME page
    11. Clock out the timesheet with PIN "<PIN: Jaml4>"

    Data:
    Technician: Jaml4
    Service / product: Manicure
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Jaml4" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [6] On the other station, I should see the ticket "SHARED" of "Jaml4" on the Home page
    [8] See the selected "SERVICE" tab on the Home page
    [8] On the other station, I should not see the ticket "SHARED" on the Home page

    Part SYNC-2: Ticket open on one station is locked on the other
    It can be opened once the first station leaves it
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon
    - Technician Jaml4 is clocked in

    Steps:
    1. Open the HOME page
    2. On the other station, I am on the HOME page
    3. Select the "Jaml4" employee
    4. Remember the current ticket as "LOCKED"
    5. Add the "Manicure" service to the cart
    6. Go back to the HOME page
      Note: this station holds the ticket
    7. Open the ticket "LOCKED" from the Home page
    8. On the other station, I try to open the ticket "LOCKED" from the Home page
    9. On the other station, I click on the "OK" button in the popup dialog
      Note: once this station leaves the ticket, the other one can open it
    10. Go back to the HOME page
    11. On the other station, I open the ticket "LOCKED" from the Home page
    12. On the other station, I void the ticket on screen
    13. Open the HOME page
    14. Clock out the timesheet with PIN "<PIN: Jaml4>"

    Data:
    Technician: Jaml4
    Service / product: Manicure

    Expected, with the number of the step:
    [2] See the employee "Jaml4" in the employee list
    [3] See the "Ticket View" screen
    [5] See the service "Manicure" in the cart
    [6] On the other station, I should see the ticket "LOCKED" of "Jaml4" on the Home page
    [8] On the other station, I should see a popup dialog with content "Ticket Is Locked By Station"
    [9] On the other station, I should still be on the HOME page
    [11] On the other station, I should not see the "UNLOCK TICKET" button on the header

    Part SYNC-3: Clock in and out updates the queue of the other station
    Both queues show the same technicians
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. On the other station, I am on the HOME page
    3. Clock in the timesheet with PIN "<PIN: Leon>"
    4. Clock out the timesheet with PIN "<PIN: Leon>"

    Data:
    Technician: Leon

    Expected, with the number of the step:
    [3] See the employee "Leon" in the employee list
    [3] On the other station, I should see the employee "Leon" in the employee list
    [4] On the other station, I should not see the employee "Leon" in the employee list

  @SYNC-4 @todo
  Scenario: Combine and Uncombine are visible on the other station
    The other station can uncombine too
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon
    - Setting: Uncombine Ticket = ON
    - Technician Jaml4 is clocked in

    Steps:
    1. Open the HOME page
    2. On the other station, I am on the HOME page
    3. Clock in the timesheet with PIN "<PIN: Leon>"
    4. Select the "Jaml4" employee
    5. Remember the current ticket as "TICKET_A"
    6. Add the "Manicure" service to the cart
    7. Go back to the HOME page
    8. Select the "Leon" employee
    9. Remember the current ticket as "TICKET_B"
    10. Add the "Pedicure" service to the cart
    11. Click on the "Combine" button on the header
    12. Select the "Jaml4" employee in the list item employee
    13. Click on the "OK" button
    14. Go back to the HOME page
      Note: the combine log reached the other station: it offers UNCOMBINE too
    15. On the other station, I open the ticket "TICKET_B" from the Home page
    16. On the other station, I back to HOME page
    17. Open the ticket "TICKET_B" from the Home page
    18. Click on the UNCOMBINE button
    19. Pick the ticket of "Jaml4" to uncombine
    20. Confirm the uncombine
    21. Go back to the HOME page
    22. Open the ticket "TICKET_A" from the Home page
    23. Void the ticket on screen
    24. Open the ticket "TICKET_B" from the Home page
    25. Void the ticket on screen
    26. Open the HOME page
    27. Clock out the timesheet with PIN "<PIN: Leon>"
    28. Open the HOME page
    29. Clock out the timesheet with PIN "<PIN: Jaml4>"

    Data:
    Technician: Jaml4, Leon
    Service / product: Manicure, Pedicure

    Expected, with the number of the step:
    [3] See the employee "Jaml4" in the employee list
    [4] See the "Ticket View" screen
    [6] See the service "Manicure" in the cart
    [7] See the employee "Leon" in the employee list
    [8] See the "Ticket View" screen
    [10] See the service "Pedicure" in the cart
    [13] See the UNCOMBINE button
    [14] On the other station, I should not see the ticket "TICKET_A" on the Home page
    [14] On the other station, I should see 1 tile of the ticket "TICKET_B" on the Home page
    [15] On the other station, I should see the UNCOMBINE button
    [21] On the other station, I should see the ticket "TICKET_A" of "Jaml4" on the Home page
    [21] On the other station, I should see the ticket "TICKET_B" of "Leon" on the Home page

  @SYNC-5 @todo
  Scenario: Blank Ticket Draft ON: ticket shows once a service is added
    The other station sees the ticket with its first item
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon
    - Technician Jaml4 is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Blank Ticket Draft = ON

    Steps:
    1. Open the HOME page
    2. On the other station, I am on the HOME page
    3. Select the "Jaml4" employee
    4. Add the "Manicure" service to the cart
    5. Go back to the HOME page
    6. Open the ticket "DRAFT" from the Home page
    7. Void the ticket on screen
    8. Clock out the timesheet with PIN "<PIN: Jaml4>"

    Data:
    Technician: Jaml4
    Service / product: Manicure

    Expected, with the number of the step:
    [2] See the employee "Jaml4" in the employee list
    [3] See the "Ticket View" screen
    [3] See the ticket without a ticket number
    [4] See a ticket number on the ticket and remember it as "DRAFT"
    [5] See the ticket "DRAFT" of "Jaml4" on the Home page
    [5] On the other station, I should see the ticket "DRAFT" of "Jaml4" on the Home page
    [7] See the selected "SERVICE" tab on the Home page
    [7] On the other station, I should not see the ticket "DRAFT" on the Home page

  # Merged from:
  # - SYNC-6: Appointment: service removed on one station
  # - SYNC-7: Appointment: service changed on one station
  # - SYNC-8: Appointment: service added on one station
  # - SYNC-9: Appointment: technician changed on one station
  @SYNC-6 @todo
  Scenario: Two stations: services of an appointment

    Part SYNC-6: Appointment: service removed on one station
    It is removed on the other one
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Double click on the time slot at "06:00 AM" for "Ariana"
    5. Add the "Manicure" service to the cart
    6. Add the "Pedicure" service to the cart
    7. Add the "Edit Service" customer
    8. Click on the "SAVE" button
    9. On the other station, I open the APPT BOOK at the multi-station appointment date
    10. Select the booked of "Edit Service"
    11. Click on the "Edit" button on the right panel
    12. Remove the "Pedicure" service from the appointment cart
    13. Click on the "SAVE" button
    14. On the other station, I reload the APPT BOOK at the multi-station appointment date
    15. Select the booked of "Edit Service"
    16. Click on the "Delete" button
    17. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Edit Service
    Service / product: Manicure, Pedicure
    Time: 06:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the "Create Appointment" screen
    [6] See the service "Manicure" in the cart
    [6] See the service "Pedicure" in the cart
    [7] See a new customer "Edit Service" on ticket
    [8] See the toast message "The appointment has been added successfully!" visible
    [8] Toast message "The appointment has been added successfully!" is shown, then disappears
    [9] The appointment of "Edit Service" should be the same on both stations
    [9] On the other station, I should see the booked of "Edit Service" with the service "Pedicure"
    [11] See the "Edit Appointment" screen
    [13] See the toast message "The appointment has been updated successfully!" visible
    [13] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [13] The appointment of "Edit Service" should be the same on both stations
    [13] On the other station, I should see the booked of "Edit Service" without the service "Pedicure"
    [14] The appointment of "Edit Service" should be the same on both stations
    [14] On the other station, I should see the booked of "Edit Service" without the service "Pedicure"
    [16] See a popup dialog with title "Confirm Delete"
    [17] Do NOT see the customer "Edit Service" booked
    [17] On the other station, I should not see the booked of "Edit Service"

    Part SYNC-7: Appointment: service changed on one station
    It is changed on the other one
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Double click on the time slot at "11:00 AM" for "Ariana"
    5. Add the "Manicure" service to the cart
    6. Add the "Edit Service" customer
    7. Click on the "SAVE" button
    8. On the other station, I open the APPT BOOK at the multi-station appointment date
    9. Select the booked of "Edit Service"
    10. Click on the "Edit" button on the right panel
    11. Add the "Gel X" service to the cart
    12. Remove the "Manicure" service from the appointment cart
    13. Click on the "SAVE" button
    14. On the other station, I reload the APPT BOOK at the multi-station appointment date
    15. Select the booked of "Edit Service"
    16. Click on the "Delete" button
    17. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Edit Service
    Service / product: Manicure, Gel X
    Time: 11:00 AM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [6] See a new customer "Edit Service" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] The appointment of "Edit Service" should be the same on both stations
    [8] On the other station, I should see the booked of "Edit Service" with the service "Manicure"
    [10] See the "Edit Appointment" screen
    [11] See the service "Gel X" in the cart
    [13] See the toast message "The appointment has been updated successfully!" visible
    [13] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [13] The appointment of "Edit Service" should be the same on both stations
    [13] On the other station, I should see the booked of "Edit Service" with the service "Gel X"
    [13] On the other station, I should see the booked of "Edit Service" without the service "Manicure"
    [14] The appointment of "Edit Service" should be the same on both stations
    [16] See a popup dialog with title "Confirm Delete"
    [17] Do NOT see the customer "Edit Service" booked

    Part SYNC-8: Appointment: service added on one station
    It is added on the other one
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Double click on the time slot at "12:00 PM" for "Ariana"
    5. Add the "Manicure" service to the cart
    6. Add the "Edit Service" customer
    7. Click on the "SAVE" button
    8. On the other station, I open the APPT BOOK at the multi-station appointment date
    9. Select the booked of "Edit Service"
    10. Click on the "Edit" button on the right panel
    11. Add the "Pedicure" service to the cart
    12. Click on the "SAVE" button
    13. On the other station, I reload the APPT BOOK at the multi-station appointment date
    14. Select the booked of "Edit Service"
    15. Click on the "Delete" button
    16. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Edit Service
    Service / product: Manicure, Pedicure
    Time: 12:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [6] See a new customer "Edit Service" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] The appointment of "Edit Service" should be the same on both stations
    [8] On the other station, I should see the booked of "Edit Service" without the service "Pedicure"
    [10] See the "Edit Appointment" screen
    [11] See the service "Pedicure" in the cart
    [12] See the toast message "The appointment has been updated successfully!" visible
    [12] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [12] The appointment of "Edit Service" should be the same on both stations
    [12] On the other station, I should see the booked of "Edit Service" with the service "Pedicure"
    [13] The appointment of "Edit Service" should be the same on both stations
    [15] See a popup dialog with title "Confirm Delete"
    [16] Do NOT see the customer "Edit Service" booked

    Part SYNC-9: Appointment: technician changed on one station
    It is changed on the other one
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Double click on the time slot at "01:00 PM" for "Ariana"
    5. Add the "Manicure" service to the cart
    6. Add the "Edit Service" customer
    7. Click on the "SAVE" button
    8. On the other station, I open the APPT BOOK at the multi-station appointment date
    9. Select the booked of "Edit Service"
    10. Click on the "Edit" button on the right panel
    11. Select the service "Manicure" in the cart
    12. Click on the "David" text inside the content section of the opening dialog
    13. Click on the "Apply" button in the dialog
    14. Click on the "SAVE" button
    15. Handle the Confirm Validate Time dialog if it appears
    16. On the other station, I reload the APPT BOOK at the multi-station appointment date
    17. Select the booked of "Edit Service"
    18. Click on the "Delete" button
    19. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana
    Customer: Edit Service
    Service / product: Manicure
    Time: 01:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [6] See a new customer "Edit Service" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] The appointment of "Edit Service" should be the same on both stations
    [10] See the "Edit Appointment" screen
    [11] See a popup dialog with title "Edit Multiple"
    [13] See the "David" employee in the cart
    [15] See the toast message "The appointment has been updated successfully!" visible
    [15] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [15] The appointment of "Edit Service" should be the same on both stations
    [16] The appointment of "Edit Service" should be the same on both stations
    [18] See a popup dialog with title "Confirm Delete"
    [19] Do NOT see the customer "Edit Service" booked

  # Merged from:
  # - SYNC-10: Appointment: moved while the book is filtered to one technician
  # - SYNC-11: Appointment: moved to another technician on the full book
  # - SYNC-12: Appointment: deleted on one station
  @SYNC-10 @todo
  Scenario: Two stations: move and delete an appointment

    Part SYNC-10: Appointment: moved while the book is filtered to one technician
    It is moved on the other station
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Click on the triangle open
    5. Select to filter the "Ariana" employee
    6. Double click on the time slot at "02:00 PM"
    7. Add the "Manicure" service to the cart
    8. Add the "Edit Service" customer
    9. Click on the "SAVE" button
    10. On the other station, I open the APPT BOOK at the multi-station appointment date
    11. Select the booked of "Edit Service"
    12. Click on the "Move" button on the right panel
    13. Select the time slot at "03:00 PM"
    14. On the other station, I reload the APPT BOOK at the multi-station appointment date
    15. Select the booked of "Edit Service"
    16. Click on the "Delete" button
    17. Click on the "confirm" button in the popup dialog

    Data:
    Customer: Edit Service
    Service / product: Manicure
    Time: 02:00 PM, 03:00 PM, 03:00 PM - 03:20 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [5] See the title "Ariana"
    [6] See the "Create Appointment" screen
    [7] See the service "Manicure" in the cart
    [8] See a new customer "Edit Service" on ticket
    [9] See the toast message "The appointment has been added successfully!" visible
    [9] Toast message "The appointment has been added successfully!" is shown, then disappears
    [10] The appointment of "Edit Service" should be the same on both stations
    [12] See the toast message "Active move!" visible
    [12] Toast message "Active move!" is shown, then disappears
    [13] See the time slot "03:00 PM - 03:20 PM" booked
    [13] See the toast message "The appointment has been updated successfully!" visible
    [13] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [13] The appointment of "Edit Service" should be the same on both stations
    [14] The appointment of "Edit Service" should be the same on both stations
    [16] See a popup dialog with title "Confirm Delete"
    [17] Do NOT see the customer "Edit Service" booked

    Part SYNC-11: Appointment: moved to another technician on the full book
    It is moved on the other station
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Double click on the time slot at "04:00 PM" for "Ariana"
    5. Add the "Manicure" service to the cart
    6. Add the "Edit Service" customer
    7. Click on the "SAVE" button
    8. On the other station, I open the APPT BOOK at the multi-station appointment date
    9. Select the booked of "Edit Service"
    10. Click on the "Move" button on the right panel
    11. Select the time slot at "05:00 PM" for "David"
    12. Handle the Confirm Validate Time dialog if it appears
    13. On the other station, I reload the APPT BOOK at the multi-station appointment date
    14. Select the booked of "Edit Service"
    15. Click on the "Delete" button
    16. Click on the "confirm" button in the popup dialog

    Data:
    Technician: Ariana, David
    Customer: Edit Service
    Service / product: Manicure
    Time: 04:00 PM, 05:00 PM, 05:00 PM - 05:20 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [6] See a new customer "Edit Service" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] The appointment of "Edit Service" should be the same on both stations
    [10] See the toast message "Active move!" visible
    [10] Toast message "Active move!" is shown, then disappears
    [12] See the time slot "05:00 PM - 05:20 PM" booked for "Edit Service"
    [12] See the toast message "The appointment has been updated successfully!" visible
    [12] Toast message "The appointment has been updated successfully!" is shown, then disappears
    [12] The appointment of "Edit Service" should be the same on both stations
    [13] The appointment of "Edit Service" should be the same on both stations
    [15] See a popup dialog with title "Confirm Delete"
    [16] Do NOT see the customer "Edit Service" booked

    Part SYNC-12: Appointment: deleted on one station
    It is gone from the other one
    Note: It needs two stations at the same time.

    Before:
    - Logged in to the salon; HOME page is available
    - Setting: Two POS stations are logged in to the same salon

    Steps:
    1. Open the HOME page
    2. Navigate to "APPT BOOK" on the navigation bar (wait until the page is loaded)
    3. Go to the multi-station appointment date in the appointment book
    4. Double click on the time slot at "06:00 PM" for "Ariana"
    5. Add the "Manicure" service to the cart
    6. Add the "Edit Service" customer
    7. Click on the "SAVE" button
    8. On the other station, I open the APPT BOOK at the multi-station appointment date
    9. Select the booked of "Edit Service"
    10. Click on the "Delete" button
    11. Click on the "confirm" button in the popup dialog
    12. On the other station, I reload the APPT BOOK at the multi-station appointment date

    Data:
    Technician: Ariana
    Customer: Edit Service
    Service / product: Manicure
    Time: 06:00 PM

    Expected, with the number of the step:
    [2] The APPOINTMENT page opens
    [4] See the "Create Appointment" screen
    [5] See the service "Manicure" in the cart
    [6] See a new customer "Edit Service" on ticket
    [7] See the toast message "The appointment has been added successfully!" visible
    [7] Toast message "The appointment has been added successfully!" is shown, then disappears
    [8] The appointment of "Edit Service" should be the same on both stations
    [8] On the other station, I should see the booked of "Edit Service" with the service "Manicure"
    [10] See a popup dialog with title "Confirm Delete"
    [11] Do NOT see the customer "Edit Service" booked
    [11] The appointment of "Edit Service" should be gone on both stations
    [11] On the other station, I should not see the booked of "Edit Service"
    [12] The appointment of "Edit Service" should be gone on both stations
    [12] On the other station, I should not see the booked of "Edit Service"
