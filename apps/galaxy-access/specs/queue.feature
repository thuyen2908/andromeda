Feature: Queue

  # Merged from:
  # - QUEUE-1: Queue shows total, last service and clock-in time
  # - QUEUE-2: In Service shows service count, done time and price
  # - QUEUE-9: Turn is removed when the ticket is voided
  @QUEUE-1 @todo
  Scenario: The queue after a payment and a void

    Part QUEUE-1: Queue shows total, last service and clock-in time
    T and L of the technician are updated after a payment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Ciara is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Ciara>" by UI
    3. Select the "Ciara" employee
    4. Add the "Manicure" service to the cart
    5. Select the service "Manicure" in the cart
    6. Change price amount "20.11"
    7. Pay the exact amount by "Cash"
    8. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    9. Search for the current ticket id
    10. Reopen to void the current ticket
    11. Clock out the timesheet with PIN "<PIN: Ciara>"

    Data:
    Technician: Ciara
    Service / product: Manicure
    Price: 20.11
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Ciara" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [4] See the cart showing 1 item added
    [7] See the selected "SERVICE" tab on the Home page
    [7] See Employee "Ciara" with "T = 20.11" in the employee list
    [7] See Employee "Ciara" with "L = 20.11" in the employee list
    [9] See the current ticket in closed tickets
    [10] See the selected "SERVICE" tab on the Home page

    Part QUEUE-2: In Service shows service count, done time and price
    A ticket on hold shows its details in the ticket list and is then paid

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Daria is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Daria>" by UI
    3. Select the "Daria" employee
    4. Add the "Manicure" service to the cart
    5. Add the "Pedicure" service to the cart
    6. Add the "Combo 1" service to the cart
    7. Add the "1233000000" customer
    8. Click on the "Pay" button
    9. Close the "Reward" dialog if it appears
    10. Click on the "Hold" button on the header
    11. Click ticket of current ticket
    12. Click on the "Pay" button
    13. Close the "Reward" dialog if it appears
    14. Select the "Cash" payment type
    15. Click on the "Close Ticket" button in the popup dialog
    16. Clock out the timesheet with PIN "<PIN: Daria>"

    Data:
    Technician: Daria
    Customer: 1233000000, InService
    Service / product: Manicure, Pedicure, Combo 1
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Daria" in the employee list
    [3] See the "Ticket View" screen
    [3] See the "Manicure" service
    [6] See the cart showing 3 item added
    [7] See a new customer "InService" on ticket
    [10] See employee "Daria" with service count "3" in the ticket list
    [10] See employee "Daria" display done time in the ticket list
    [10] See employee "Daria" with price service ticket "$59.00" in the ticket list
    [14] See a popup dialog with title "Change Due"
    [15] See the selected "SERVICE" tab on the Home page

    Part QUEUE-9: Turn is removed when the ticket is voided
    The turn is counted after payment and returns to 0 after the void

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Jessica is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Jessica>" by UI
    3. Click on the queue "HAIR" button
    4. Ensure employee "Jessica" in the "HAIR" queue has zero turn
    5. Select the "Jessica" employee
    6. Add the "Gel X" service to the cart
    7. Select the service "Gel X" in the cart
    8. Change price amount "27.11"
    9. Pay the exact amount by "Cash"
    10. Click on the queue "Hair" button
    11. Select the "TURN DETAILS" tab (wait until the page is loaded)
    12. Click on the "Hair" button
    13. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    14. Search for "27.11" (wait until the page is loaded)
    15. Reopen to void ticket with payment amount "$27.11"
    16. Click on the queue "HAIR" button
    17. Select the "TURN DETAILS" tab
    18. Click on the "Hair" button

    Data:
    Technician: Jessica
    Service / product: Gel X
    Price: 27.11
    Payment type: Cash
    Search value: 27.11

    Expected, with the number of the step:
    [4] See the employee "Jessica" in the employee list
    [4] See Employee "Jessica" with "C = 0.0" in the employee list
    [5] See the "Ticket View" screen
    [5] See the "Gel X" service
    [6] See the cart showing 1 item added
    [9] See the selected "SERVICE" tab on the Home page
    [10] See the employee "Jessica" in the employee list
    [10] See Employee "Jessica" with "C = 1.0" in the employee list
    [11] See the text "Technicians" visible
    [11] See the text "Hair" visible
    [12] See "Round 1" for "Jessica"
    [12] See "Turn 1.00" for "Jessica"
    [14] See the first ticket of payment "27.11"
    [15] See the selected "SERVICE" tab on the Home page
    [15] Do NOT see the employee "Jessica" in the ticket list
    [16] See the employee "Jessica" in the employee list
    [16] See Employee "Jessica" with "C = 0.0" in the employee list
    [17] See the text "Technicians" visible
    [17] See the text "Hair" visible
    [18] See "Round 0" for "Jessica"
    [18] See "Turn 0.00" for "Jessica"

  @QUEUE-3 @todo
  Scenario: Queue Option: Monitor In Service With Receptionist
    Tapping a technician creates the ticket and stays on HOME

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Monitor In Service With Receptionist

    Steps:
    1. Open the HOME page
    2. Tap the technician "Dylan" once in the queue
    3. Open the ticket of "Dylan" from the Home page
    4. Click on the "Void Ticket" button
    5. Select the reason "Mistake"
    6. Click on the "confirm" button in the popup dialog
    7. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] Should stay on the Home page
    [2] See a ticket of "Dylan" on the Home page
    [5] See a popup dialog with title "Confirm Void"
    [6] See the selected "SERVICE" tab on the Home page

  # Merged from:
  # - QUEUE-4: Queue Option: Just Create Ticket
  # - QUEUE-5: Show Check In Popup ON
  # - TKT-56: Override Default Technician ON
  # - TKT-57: Auto Prompt Wait List Number ON
  @QUEUE-4 @todo
  Scenario: Tap a technician while customers wait

    Part QUEUE-4: Queue Option: Just Create Ticket
    Tapping a technician opens the new ticket

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket

    Steps:
    1. Open the HOME page
    2. Tap the technician "Dylan" once in the queue
    3. Click on the "Void Ticket" button
    4. Select the reason "Mistake"
    5. Click on the "confirm" button in the popup dialog
    6. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [4] See a popup dialog with title "Confirm Void"
    [5] See the selected "SERVICE" tab on the Home page

    Part QUEUE-5: Show Check In Popup ON
    Tapping a technician first offers the waiting customers

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = ON

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
      Note: a customer is waiting
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Select the "SERVICE" tab
    10. Tap the technician "Dylan" once in the queue
      Note: the ticket is created from that waiting: its customer, service, technician
    11. Select the waiting of the customer "Blank Ticket" in the waiting customers dialog
    12. Create the ticket from the waiting customers dialog
    13. Click on the "Void Ticket" button
    14. Select the reason "Mistake"
    15. Click on the "confirm" button in the popup dialog
    16. Select the "WAITING LIST" tab
    17. Remove every waiting of the customer "Blank Ticket"
    18. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the waiting customers dialog
    [12] See the "Ticket View" screen
    [12] See a new customer "Blank Ticket" on ticket
    [12] See the service "Manicure" in the cart
    [12] See the "Dylan" employee in the cart
    [14] See a popup dialog with title "Confirm Void"
    [15] See the selected "SERVICE" tab on the Home page

    Part TKT-56: Override Default Technician ON
    A waiting for Any Technician asks for the technician when the ticket is created

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Laura is clocked in
    - Setting: Override Default Technician = ON

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Any Technician" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Click on the first row for customer "Blank Ticket" to expand details
    10. Select the "Create Ticket" on the Daily Task
    11. Click on the "Laura" text inside the content section of the opening dialog
    12. Click on the "Void Ticket" button
    13. Select the reason "Mistake"
    14. Click on the "confirm" button in the popup dialog
    15. Select the "WAITING LIST" tab
    16. Remove every waiting of the customer "Blank Ticket"
    17. Clock out the timesheet with PIN "<PIN: Laura>"
    18. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Laura
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Laura" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [11] See the "Ticket View" screen
    [11] See a new customer "Blank Ticket" on ticket
    [11] See the service "Manicure" in the cart
    [11] See the "Laura" employee in the cart
    [13] See a popup dialog with title "Confirm Void"
    [14] See the selected "SERVICE" tab on the Home page

    Part TKT-57: Auto Prompt Wait List Number ON
    The waiting customers dialog opens with the wait number numpad

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = ON
    - Setting: Auto Prompt Wait List Number = ON

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Select the "SERVICE" tab
    10. Tap the technician "Dylan" once in the queue
    11. Click on the "CANCEL" button in the popup dialog
    12. Click on the "SKIP" button
    13. Click on the "Void Ticket" button
    14. Select the reason "Mistake"
    15. Click on the "confirm" button in the popup dialog
    16. Select the "WAITING LIST" tab
    17. Remove every waiting of the customer "Blank Ticket"
    18. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See a popup dialog with title "ENTER WAIT #"
    [11] See the waiting customers dialog
    [12] See the "Ticket View" screen
    [14] See a popup dialog with title "Confirm Void"
    [15] See the selected "SERVICE" tab on the Home page

  @QUEUE-6 @todo
  Scenario: Show Check In Popup OFF
    Tapping a technician opens a ticket even with customers waiting

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Queue Option = Just Create Ticket
    - Setting: Show Check In Popup = OFF

    Steps:
    1. Open the HOME page
    2. Select the "WAITING LIST" tab
    3. Remove every waiting of the customer "Blank Ticket"
    4. Navigate to "WAIT" on the navigation bar
    5. Add the "0000009876" customer
    6. Add the "Manicure" service to the cart
    7. Click on the "Dylan" text inside the content section of the opening dialog
    8. Click on the "SAVE" button
    9. Select the "SERVICE" tab
    10. Tap the technician "Dylan" once in the queue
    11. Click on the "Void Ticket" button
    12. Select the reason "Mistake"
    13. Click on the "confirm" button in the popup dialog
    14. Select the "WAITING LIST" tab
    15. Remove every waiting of the customer "Blank Ticket"
    16. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Customer: Blank Ticket, 0000009876
    Service / product: Manicure
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [4] See the text "Create Waiting" visible
    [5] See a new customer "Blank Ticket" on ticket
    [6] See a popup dialog with title "Pick Technician"
    [8] See the selected "WAITING LIST" tab on the Home page
    [10] See the "Ticket View" screen
    [10] Do NOT see the waiting customers dialog
    [12] See a popup dialog with title "Confirm Void"
    [13] See the selected "SERVICE" tab on the Home page

  @QUEUE-7 @todo
  Scenario: Hide Tech On Blank Ticket ON
    A technician with a blank ticket leaves the queue

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Dylan is clocked in
    - Setting: Hide Tech On Blank Ticket = ON

    Steps:
    1. Open the HOME page
    2. Select the "Dylan" employee
    3. Click on the "Hold" button on the header
    4. Open the ticket of "Dylan" from the Home page
    5. Click on the "Void Ticket" button
    6. Select the reason "Mistake"
    7. Click on the "confirm" button in the popup dialog
    8. Clock out the timesheet with PIN "<PIN: Dylan>"

    Data:
    Technician: Dylan
    Reason: Mistake

    Expected, with the number of the step:
    [1] See the employee "Dylan" in the employee list
    [2] See the "Ticket View" screen
    [3] See a ticket of "Dylan" on the Home page
    [3] Do NOT see the employee "Dylan" in the employee list
    [6] See a popup dialog with title "Confirm Void"
    [7] See the selected "SERVICE" tab on the Home page
    [7] See the employee "Dylan" in the employee list

  # Merged from:
  # - QUEUE-10: Turn moves to the new technician
  # - QUEUE-11: Decrease a turn moves the technician to the top of the queue
  # - QUEUE-12: Increase a turn moves the technician to the bottom of the queue
  @QUEUE-10 @todo
  Scenario: Move turns between technicians

    Part QUEUE-10: Turn moves to the new technician
    Reopening the ticket and changing the technician moves the turn

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Avery is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Avery>" by UI
    3. Ensure employee "Avery" in the "NAILS" queue has zero turn
    4. Select the "Avery" employee
    5. Select the "FULL SET & FILL IN" category
    6. Add the "Fill gel" service to the cart
    7. Select the service "Fill gel" in the cart
    8. Change price amount "23.58"
    9. Pay the exact amount by "Cash"
    10. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    11. Search for the current ticket id
    12. Reopen the current ticket
    13. Select the service "Fill gel" in the cart
    14. Select the "Zoey" employee in the list item employee
    15. Click on the "Pay" button
    16. Click on the "Close Ticket" button
    17. Select the "TURN DETAILS" tab
    18. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    19. Search for the current ticket id
    20. Reopen to void the current ticket
    21. Clock out the timesheet with PIN "<PIN: Avery>"

    Data:
    Technician: Avery, Zoey
    Service / product: Fill gel
    Price: 23.58
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Avery" in the employee list
    [3] See Employee "Avery" with "C = 0.0" in the employee list
    [4] See the "Ticket View" screen
    [4] See the "FULL SET & FILL IN" category
    [6] See the cart showing 1 item added
    [9] See the selected "SERVICE" tab on the Home page
    [9] See the employee "Avery" in the employee list
    [9] See Employee "Avery" with "C = 1.0" in the employee list
    [11] See the current ticket in closed tickets
    [12] See the "Ticket View" screen
    [12] See the user info "Avery" in the ticket
    [14] See the "Zoey" employee in the cart
    [16] See the selected "SERVICE" tab on the Home page
    [16] See Employee "Avery" with "C = 0.0" in the employee list
    [16] See Employee "Zoey" with "C = 1.0" in the employee list
    [17] See the text "Technicians" visible
    [17] See the text "All" visible
    [17] See "Round 1" for "Zoey"
    [17] See "Turn 1.00" for "Zoey"
    [17] See "Round 0" for "Avery"
    [17] See "Turn 0.00" for "Avery"
    [19] See the current ticket in closed tickets
    [20] See the selected "SERVICE" tab on the Home page

    Part QUEUE-11: Decrease a turn moves the technician to the top of the queue
    Deleting the manual turn restores 0

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Select the "TURN DETAILS" tab (wait until the page is loaded)
    3. Click on the "Nails" button
    4. Double click on the first turn detail for "Leah"
    5. Enter the amount "1"
    6. Click on the "DECREASE" button in the popup dialog (wait until the page is loaded)
    7. Select the "SERVICE" tab
    8. Select the "TURN DETAILS" tab (wait until the page is loaded)
    9. Click on the "Nails" button
    10. Double click on the first turn detail for "Leah"
    11. Click on the "DELETE TURN" button in the popup dialog (wait until the page is loaded)
    12. Select the "SERVICE" tab
    13. Select the "TURN DETAILS" tab (wait until the page is loaded)
    14. Click on the "Nails" button

    Data:
    Technician: Leah
    Amount entered: 1

    Expected, with the number of the step:
    [2] See the text "Technicians" visible
    [2] See the text "All" visible
    [3] See "Round 0" for "Leah"
    [3] See "Turn 0.00" for "Leah"
    [4] See a popup dialog containing the title "Nails"
    [4] See a popup dialog with content "Technician: Leah"
    [6] See the Auto Turn "-1.00" for "Leah"
    [7] See the employee "Leah" listed first in the employee list
    [8] See the text "Technicians" visible
    [8] See the text "All" visible
    [9] See "Round 1" for "Leah"
    [9] See "Turn -1.00" for "Leah"
    [10] See a popup dialog containing the title "Nails"
    [13] See the text "Technicians" visible
    [13] See the text "All" visible
    [14] See "Round 0" for "Leah"
    [14] See "Turn 0.00" for "Leah"

    Part QUEUE-12: Increase a turn moves the technician to the bottom of the queue
    Deleting the manual turn restores 0

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Select the "TURN DETAILS" tab (wait until the page is loaded)
    3. Click on the "Nails" button
    4. Double click on the first turn detail for "Ariana"
    5. Enter the amount "100"
    6. Click on the "INCREASE" button in the popup dialog (wait until the page is loaded)
    7. Select the "SERVICE" tab
    8. Go back to the HOME page
    9. Select the "TURN DETAILS" tab (wait until the page is loaded)
    10. Click on the "Nails" button
    11. Double click on the first turn detail for "Ariana"
    12. Click on the "DELETE TURN" button in the popup dialog (wait until the page is loaded)
    13. Select the "SERVICE" tab
    14. Go back to the HOME page
    15. Select the "TURN DETAILS" tab (wait until the page is loaded)
    16. Click on the "Nails" button

    Data:
    Technician: Ariana
    Amount entered: 100

    Expected, with the number of the step:
    [2] See the text "Technicians" visible
    [2] See the text "All" visible
    [3] See "Round 0" for "Ariana"
    [3] See "Turn 0.00" for "Ariana"
    [4] See a popup dialog containing the title "Nails"
    [4] See a popup dialog with content "Technician: Ariana"
    [6] See the Auto Turn "100.00" for "Ariana"
    [8] See the employee "Ariana" listed last in the employee list
    [9] See the text "Technicians" visible
    [9] See the text "All" visible
    [10] See "Round 1" for "Ariana"
    [10] See "Turn 100.00" for "Ariana"
    [11] See a popup dialog containing the title "Nails"
    [15] See the text "Technicians" visible
    [15] See the text "All" visible
    [16] See "Turn 0.00" for "Ariana"
    [16] See "Round 0" for "Ariana"

  # Merged from:
  # - QUEUE-13: Add and remove a Late Turn
  # - QUEUE-14: Add and remove Go Again
  # - QUEUE-15: Move a technician to the first position and undo it
  @QUEUE-13 @todo
  Scenario: Late Turn, Go Again and Move

    Part QUEUE-13: Add and remove a Late Turn
    The turn count follows the adjustment

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Late Turn is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Late Turn>" by UI (wait until the page is loaded)
    3. Hold the "Late Turn" employee two seconds
    4. Click on the "Add Late Turn" in turn adjustment
    5. Enter the amount "20"
    6. Click on the "INCREASE" button in the popup dialog (wait until the page is loaded) (wait 1s)
    7. Hold the "Late Turn" employee two seconds
    8. Click on the "Remove Late Turn" in turn adjustment (wait until the page is loaded) (wait 1s)
    9. Clock out the timesheet with PIN "<PIN: Late Turn>"

    Data:
    Technician: Late Turn
    Amount entered: 20

    Expected, with the number of the step:
    [2] See the employee "Late Turn" in the employee list
    [3] See the "TURN" Adjustment
    [4] See a popup dialog with title "Adjust Turn"
    [6] See Employee "Late Turn" with "C = 20.0" in the employee list
    [7] See the "TURN" Adjustment
    [8] See Employee "Late Turn" with "C = 0.0" in the employee list

    Part QUEUE-14: Add and remove Go Again
    The next ticket counts no turn until Go Again is removed

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Go Again is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Go Again>" by UI (wait until the page is loaded)
    3. Ensure employee "Go Again" in the "NAILS" queue has zero turn
    4. Hold the "Go Again" employee two seconds
    5. Click on the "Add Go Again" in turn adjustment (wait until the page is loaded)
    6. Select the "Go Again" employee
    7. Add the "Manicure" service to the cart
    8. Select the service "Manicure" in the cart
    9. Change price amount "21.26" (wait until the page is loaded)
    10. Pay the exact amount by "Cash" (wait until the page is loaded)
    11. Hold the "Go Again" employee two seconds
    12. Click on the "Remove Go Again" in turn adjustment
    13. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    14. Search for the current ticket id
    15. Reopen to void the current ticket
    16. Select the "CLOSED TICKET" tab
    17. Click on refresh (wait until the page is loaded)
    18. Search for the current ticket id
    19. Select the current ticket in closed tickets
    20. Click the Delete ticket button
    21. Click on the "confirm" button in the popup dialog
    22. Clock out the timesheet with PIN "<PIN: Go Again>"

    Data:
    Technician: Go Again
    Service / product: Manicure
    Price: 21.26
    Payment type: Cash

    Expected, with the number of the step:
    [2] See the employee "Go Again" in the employee list
    [4] See the "TURN" Adjustment
    [5] See Employee "Go Again" with "C = 0.0" in the employee list
    [6] See the "Ticket View" screen
    [6] See the "Manicure" service
    [7] See the cart showing 1 item added
    [9] See the total price "$21.26" visible
    [10] See the selected "SERVICE" tab on the Home page
    [10] See Employee "Go Again" with "C = 0.0 " in the employee list
    [11] See the "TURN" Adjustment
    [12] See Employee "Go Again" with "C = 1.0" in the employee list
    [14] See the current ticket in closed tickets
    [15] See the selected "SERVICE" tab on the Home page
    [15] See Employee "Go Again" with "C = 0.0" in the employee list
    [17] See the toast message "Refresh data successfully" visible
    [18] See the current ticket in closed tickets
    [20] See a popup dialog with title 'Confirm Delete'

    Part QUEUE-15: Move a technician to the first position and undo it
    The position in the queue follows the adjustment
    Note: Not clear in the old text. Steps 5 and 6 only press Delete. Find out what is in the field before, and which position to type.

    Before:
    - Logged in to the salon; HOME page is available
    - Technician Move is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: Move>" by UI
    3. Hold the "Move" employee two seconds
    4. Click on the "Move" in turn adjustment
    5. Enter the amount Delete button
    6. Enter the amount Delete button
    7. Click on the "CONFIRM" button in the popup dialog (wait until the page is loaded)
    8. Hold the "Move *" employee two seconds
    9. Click on the "Remove Move" in turn adjustment (wait until the page is loaded)
    10. Clock out the timesheet with PIN "<PIN: Move>"

    Data:
    Technician: Move

    Expected, with the number of the step:
    [2] See the employee "Move" in the employee list
    [3] See the "TURN" Adjustment
    [4] See a popup dialog with title "Enter New Position"
    [7] See the position employee "Move" is "#1"
    [8] See the "TURN" Adjustment
    [9] See the employee "Move" is not at position 1

  # Merged from:
  # - QUEUE-16: Turn Details show the amounts of the ticket
  # - QUEUE-17: Turn Details show only the technicians of the chosen queue
  @QUEUE-16 @todo
  Scenario: Turn details

    Part QUEUE-16: Turn Details show the amounts of the ticket
    Turn, regular, total and left are right for a ticket with product, gift card and tip

    Before:
    - Logged in to the salon; HOME page is available
    - Technician TurnDetail is clocked in

    Steps:
    1. Open the HOME page
    2. Clock in the timesheet with PIN "<PIN: TurnDetail>" by UI
    3. Click on the queue "HAIR" button
    4. Select the "TurnDetail" employee
    5. Add the "Manicure" service to the cart
    6. Select the "GIFT CARD" category
    7. Add the "Shampoo" service to the cart
    8. Add the "Gift card $100" service to the cart
    9. Enter the amount "2222"
    10. Click on the "OK" button in the popup dialog
    11. Click on the "ADD ON" button in the popup dialog
    12. Select the service "Manicure" in the cart
    13. Change price amount "95.7"
    14. Add tip amount "10"
    15. Pay the exact amount by "Cash"
    16. Select the "TURN DETAILS" tab (wait until the page is loaded)
    17. Click on the "Hair" button
    18. Select the last turn "4.00" for "TurnDetail"
    19. Select the "CLOSED TICKET" tab (wait until the page is loaded)
    20. Search for "255.70" (wait until the page is loaded)
    21. Reopen to void ticket with payment amount "$255.70"
    22. Clock out the timesheet with PIN "<PIN: TurnDetail>"

    Data:
    Technician: TurnDetail
    Service / product: Manicure, Shampoo, Gift card $100
    Price: 95.7
    Tip: 10
    Payment type: Cash
    Gift card: 2222
    Search value: 255.70
    Amount entered: 2222

    Expected, with the number of the step:
    [3] See the employee "TurnDetail" in the employee list
    [4] See the "Ticket View" screen
    [8] See a popup dialog with title "Activate Gift Card $100.00"
    [10] See the number card "2222" visible
    [11] See the service "Gift card $100 (2222)" in the cart
    [11] See the cart showing 3 item added
    [15] See the selected "SERVICE" tab on the Home page
    [18] See the Turn, Regular, Total, Left as "4.00 $95.70 $95.70 $15.70" in turn details
    [20] See the first ticket of payment "$255.70"
    [21] See the selected "SERVICE" tab on the Home page

    Part QUEUE-17: Turn Details show only the technicians of the chosen queue
    Each queue lists its own technicians
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Logged in to the salon; HOME page is available

    Steps:
    1. Open the HOME page
    2. Navigate to "Turn" on the navigation bar (wait until the page is loaded)
    3. Click on the "Hair" button

    Expected, with the number of the step:
    [2] The TURN_DETAILS page opens
    [2] See the texts "Technicians", "Nails" and "Hair"
    [3] See only the technicians of the queue "Hair"
