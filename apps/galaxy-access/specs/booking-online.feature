Feature: Booking online

  # Merged from:
  # - ONLINE-1: Home screen default display
  # - ONLINE-2: Phone number is required
  # - ONLINE-3: 10-digit phone number enables History
  # - ONLINE-4: First name is required
  # - ONLINE-5: Phone input keeps only valid digits
  # - ONLINE-6: 9-digit phone number cannot start a booking
  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-1 @blocked
  Scenario: Booking online: the form

    Part ONLINE-1: Home screen default display
    The first screen of online booking shows its default content
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS

    Steps:
    1. Open the Booking Online page

    Expected, with the number of the step:
    [1] See the Booking Online home screen
    [1] See the Booking Online customer form fields
    [1] See the Booking Online booking options "Select Technician" and "Any Available"
    [1] See the Booking Online Group Appointment checkbox unchecked
    [1] See the Booking Online History link "disabled"

    Part ONLINE-2: Phone number is required
    Booking cannot go on with an empty phone number
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online first name "Nguyen Van A"
    3. Fill the Booking Online phone ""
    4. Choose the Booking Online option "Select Technician"
    5. Choose the Booking Online option "Any Available"

    Expected, with the number of the step:
    [3] See the Booking Online History link "disabled"
    [4] See the Booking Online field error "Phone number is required." under "Phone *"
    [4] Should stay on the Booking Online home screen
    [5] See the Booking Online field error "Phone number is required." under "Phone *"
    [5] Should stay on the Booking Online home screen
    [5] See the Booking Online History link "disabled"

    Part ONLINE-3: 10-digit phone number enables History
    The boundary value of 10 digits is accepted
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone with a new virtual number

    Expected, with the number of the step:
    [2] See the Booking Online phone formatted as a US number
    [2] Do NOT see any Booking Online field error under "Phone *"
    [2] See the Booking Online History link "enabled"

    Part ONLINE-4: First name is required
    Booking cannot go on without a first name
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone with a new virtual number
    3. Choose the Booking Online option "Any Available"

    Expected, with the number of the step:
    [3] See the Booking Online field error "First name is required." under "First Name *"
    [3] Should stay on the Booking Online home screen

    Part ONLINE-5: Phone input keeps only valid digits
    What is typed is displayed in the expected format for each example
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS

    Steps:
    1. Open the Booking Online page
    2. Type "<typed>" into the Booking Online phone

    Data:
    Run once for each row:
      - tc / typed / shown / history
      - TC-HOM-007 / 12345678901 / (123) 456 - 7890 / enabled
      - TC-HOM-008 / abc / (empty) / disabled

    Expected, with the number of the step:
    [2] See the Booking Online phone value "<shown>"
    [2] See the Booking Online History link "<history>"

    Part ONLINE-6: 9-digit phone number cannot start a booking
    The boundary value below 10 digits is refused
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS

    Steps:
    1. Open the Booking Online page
    2. Type "000012345" into the Booking Online phone
    3. Fill the Booking Online first name "AutoNineDigits"
    4. Choose the Booking Online option "Select Technician"

    Expected, with the number of the step:
    [4] See the Booking Online field error "Enter a 10-digit phone number." under "Phone *"
    [4] See the Booking Online History link "disabled"
    [4] Should stay on the Booking Online home screen

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-7 @blocked
  Scenario: Customer below the no-show threshold can book
    The number of no-shows under the limit does not block the booking options
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Notes from the old test: Sub-flow S0: No-show ---
    - The Booking Online store blocks customers with 2 or more no-shows
    - The Booking Online customer lookup returns a customer with <noShows> no-shows

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoNoShow" with a new virtual phone
    3. Choose the Booking Online option "<option>"

    Data:
    Customer: AutoNoShow
    Run once for each row:
      - tc / noShows / option / screen
      - TC-S0-002 / 1 / Select Technician / SELECT TECHNICIAN
      - TC-S0-002 / 1 / Any Available / SELECT SERVICE

    Expected, with the number of the step:
    [3] Do NOT see the Booking Online notice
    [3] See the Booking Online screen "<screen>"

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-8 @blocked
  Scenario: Customer at the no-show threshold is blocked
    The number of no-shows at the limit blocks the booking option
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - The Booking Online store blocks customers with 2 or more no-shows
    - The Booking Online customer lookup returns a customer with <noShows> no-shows

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoNoShow" with a new virtual phone
    3. Choose the Booking Online option "<option>"
    4. Click on the "OK" button in the Booking Online notice

    Data:
    Customer: AutoNoShow
    Run once for each row:
      - tc / noShows / option
      - TC-S0-003 / 2 / Select Technician
      - TC-S0-004 / 3 / Any Available

    Expected, with the number of the step:
    [3] See the Booking Online notice "Online Booking Unavailable"
    [3] See the Booking Online notice text "Online booking isn't available at this time."
    [3] See the salon hotline in the Booking Online notice
    [4] Should stay on the Booking Online home screen

  # Merged from:
  # - ONLINE-9: Book with a technician, receive the SMS, approve in the POS
  # - ONLINE-10: Book with Any Technician, confirm from the SMS link
  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-9 @blocked
  Scenario: Booking online: approve in the app, confirm by SMS

    Part ONLINE-9: Book with a technician, receive the SMS, approve in the POS
    End to end: the online booking reaches the POS and is approved there
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: POS notification of online appointments = ON
    - Setting: A real SMS is sent to the test phone

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoE2E" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the first available Booking Online time slot
    7. Click on the "NEXT" button in the Booking Online modal
    8. Click on the "ADD" button in the Booking Online modal
    9. Click on the Booking Online checkout button
    10. Submit the Booking Online booking for real
    11. Open the HOME page
    12. Click on the header menu
    13. Select the "Logging" label in the menu list
    14. Select the "Run Log" label in the expanded list
    15. Open the link of the "NewAppointment" SMS to the Booking Online customer in a new browser
    16. Close the SMS link browser
    17. Open the POS appointment book on the Booking Online booking date
    18. Open the POS online appointment confirmation list
    19. Approve the Booking Online appointment in the POS
    20. Close the POS online appointment confirmation list
    21. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Jerry
    Customer: AutoE2E

    Expected, with the number of the step:
    [7] See the Booking Online modal time as the selected slot
    [9] See the Booking Online checkout screen with 1 service
    [10] See the Booking Online booking success
    [14] The RUN_LOG page opens
    [14] See the "NewAppointment" SMS to the Booking Online customer in the POS run log
    [15] See the SMS link page title "YOUR APPOINTMENT"
    [15] See the Booking Online appointment on the SMS link page
    [15] See the service "Manicure" with the technician "Jerry" on the SMS link page
    [15] See the "Confirm Appt" button on the SMS link page
    [15] See the "Cancel Appt" button on the SMS link page
    [17] See the Booking Online appointment in the POS appointment book
    [17] See the Booking Online appointment service "Manicure" in the POS
    [18] See the Booking Online appointment waiting for confirmation
    [19] See the toast message "The Appointments have been confirmed successfully." visible
    [21] Do NOT see the Booking Online appointment in the POS appointment book

    Part ONLINE-10: Book with Any Technician, confirm from the SMS link
    End to end: the confirmation made by the customer reaches the POS
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: A real SMS is sent to the test phone

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoE2E" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Any Available"
    4. Select the Booking Online service "Pedicure"
    5. Select the first available Booking Online time slot
    6. Click on the "NEXT" button in the Booking Online modal
    7. Click on the "ADD" button in the Booking Online modal
    8. Click on the Booking Online checkout button
    9. Submit the Booking Online booking for real
    10. Open the HOME page
    11. Click on the header menu
    12. Select the "Logging" label in the menu list
    13. Select the "Run Log" label in the expanded list
    14. Open the link of the "NewAppointment" SMS to the Booking Online customer in a new browser
    15. Click on the "Confirm Appt" button on the SMS link page
    16. Close the SMS link browser
    17. Open the POS appointment book on the Booking Online booking date
    18. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Any Technician
    Customer: AutoE2E

    Expected, with the number of the step:
    [9] See the Booking Online booking success
    [13] The RUN_LOG page opens
    [13] See the "NewAppointment" SMS to the Booking Online customer in the POS run log
    [14] See the SMS link page title "YOUR APPOINTMENT"
    [14] See the Booking Online appointment on the SMS link page
    [14] See the service "Pedicure" with the technician "Any Technician" on the SMS link page
    [15] See the SMS link page title "APPOINTMENT CONFIRMED"
    [15] Do NOT see the "Confirm Appt" button on the SMS link page
    [15] See the "Cancel Appt" button on the SMS link page
    [17] See the Booking Online appointment in the POS appointment book
    [17] See the Booking Online appointment service "Pedicure" in the POS
    [17] See the Booking Online appointment confirmed by the customer in the POS
    [18] Do NOT see the Booking Online appointment in the POS appointment book

  # Merged from:
  # - ONLINE-11: Book two services with one technician, cancel from the SMS link
  # - ONLINE-14: Close the cancel dialog, then cancel an appointment without deposit
  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-11 @blocked
  Scenario: Booking online: cancel by SMS and in the history

    Part ONLINE-11: Book two services with one technician, cancel from the SMS link
    End to end: the cancellation made by the customer reaches the POS
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: A real SMS is sent to the test phone

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoE2E" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Poppy"
    5. Select the Booking Online service "Cut cuticle"
    6. Select the first available Booking Online time slot
    7. Click on the "NEXT" button in the Booking Online modal
    8. Click on the "ADD" button in the Booking Online modal
    9. Click on the Booking Online add more service button
    10. Select the Booking Online service "Gel removal"
    11. Click on the "ADD" button in the Booking Online modal
    12. Click on the Booking Online checkout button
    13. Submit the Booking Online booking for real
    14. Open the POS appointment book on the Booking Online booking date
    15. Go back to the HOME page
    16. Click on the header menu
    17. Select the "Logging" label in the menu list
    18. Select the "Run Log" label in the expanded list
    19. Open the link of the "NewAppointment" SMS to the Booking Online customer in a new browser
    20. Click on the "Cancel Appt" button on the SMS link page
    21. Answer "No" to the SMS link question "Are you sure you want to cancel this appointment?"
    22. Click on the "Cancel Appt" button on the SMS link page
    23. Answer "Yes" to the SMS link question "Are you sure you want to cancel this appointment?"
    24. Close the SMS link browser
    25. Open the POS appointment book on the Booking Online booking date

    Data:
    Technician: Poppy
    Customer: AutoE2E

    Expected, with the number of the step:
    [11] See 2 services in the Booking Online summary
    [13] See the Booking Online booking success
    [14] See the Booking Online appointment in the POS appointment book
    [14] See the Booking Online appointment service "Cut cuticle" in the POS
    [14] See the Booking Online appointment service "Gel removal" in the POS
    [18] The RUN_LOG page opens
    [18] See the "NewAppointment" SMS to the Booking Online customer in the POS run log
    [19] See the SMS link page title "YOUR APPOINTMENT"
    [19] See the Booking Online appointment on the SMS link page
    [19] See the service "Cut cuticle" with the technician "Poppy" on the SMS link page
    [19] See the service "Gel removal" with the technician "Poppy" on the SMS link page
    [21] See the SMS link page title "YOUR APPOINTMENT"
    [21] See the "Confirm Appt" button on the SMS link page
    [23] See the SMS link page title "APPOINTMENT CANCELED"
    [23] Do NOT see the "Confirm Appt" button on the SMS link page
    [23] Do NOT see the "Cancel Appt" button on the SMS link page
    [25] Do NOT see the Booking Online appointment cancelled by the customer in the POS

    Part ONLINE-14: Close the cancel dialog, then cancel an appointment without deposit
    Closing the dialog keeps the appointment; confirming cancels it
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone
    - Notes from the old test: Real data end to end: the appointment is booked for real on the real phone, found in the real Booking History (real OTP from the portal Run Logs) and cancelled there; the POS no longer shows it. Only the store setting "view and cancel" is mocked.
    - The Booking Online store lets customers "view and cancel" their bookings

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoCancel" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 21 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online checkout button
    11. Submit the Booking Online booking "to cancel" for real
      Note: the same phone opens its real Booking History
    12. Click on the Booking Online book another appointment button
    13. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    14. Click on the Booking Online History link
    15. Open the portal Run Logs in a new browser
    16. Sign in to the portal with the web account
    17. Go back to the Booking Online page
    18. Enter the Booking Online OTP from the portal
    19. Click on the Booking Online OTP "VERIFY" button
      Note: TC-F3-CAN-002: CLOSE keeps the appointment, nothing is sent
    20. Click on the "Cancel" button of the Booking Online history appointment "to cancel"
    21. Click on the "CLOSE" button in the Booking Online modal
      Note: TC-F3-CAN-001: CANCEL APPT - the real cancel succeeds, the appointment moves to Cancelled
    22. Click on the "Cancel" button of the Booking Online history appointment "to cancel"
    23. Click on the "CANCEL APPT" button in the Booking Online modal
      Note: POS: the cancelled appointment is gone from the APPT BOOK
    24. Open the POS appointment book on the Booking Online booking date

    Data:
    Technician: Jerry
    Customer: AutoCancel

    Expected, with the number of the step:
    [10] See the Booking Online checkout screen with 1 service
    [11] See the Booking Online booking success
    [16] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [19] See the Booking Online booking history with the title "Booking History"
    [19] See the Booking Online history tab "Upcoming" selected
    [19] See the Booking Online history appointment "to cancel" on its booking date
    [19] See the Booking Online history appointment "to cancel" line 1 with service "Manicure" and technician "Jerry" at the booked time
    [19] See only the "Cancel" button on the Booking Online history appointment "to cancel"
    [20] See the Booking Online modal "CANCEL APPOINTMENT"
    [20] See the Booking Online modal text "Are you sure you want to cancel this appointment?"
    [20] See the Booking Online modal text "All selected services will be canceled."
    [21] Do NOT see any Booking Online modal
    [21] No Booking Online cancel request should be sent
    [21] See the Booking Online history tab "Upcoming" selected
    [21] See the "Cancel" button on the Booking Online history appointment "to cancel"
    [23] The Booking Online cancel request should be sent for "to cancel"
    [23] See the Booking Online history tab "Cancelled" selected
    [23] See the Booking Online history appointment "to cancel"
    [24] Do NOT see the Booking Online appointment cancelled by the customer in the POS

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-12 @blocked
  Scenario: Book with a deposit, check in, pay cash, void and delete
    End to end: the deposit is taken by card online and used on the POS ticket
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Technician Jerry is clocked in
    - Setting: Creates a real online booking on the salon
    - Setting: POS notification of online appointments = ON
    - Notes from the old test: Check In needs the technician (Jerry) clocked in: the @pin-in hook clocks him in first
    - The Booking Online store requires a flat deposit of 20 dollars until 1 visit paid with a deposit
    - The Booking Online deposit of 20 dollars is mocked on the real booking

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone with a new virtual number
    3. Fill the Booking Online first name "AutoDeposit"
    4. Fill the Booking Online email "<TEST_EMAIL>"
    5. Choose the Booking Online option "Select Technician"
    6. Select the Booking Online technician "Jerry"
    7. Select the Booking Online service "Gel removal"
    8. Select the first available Booking Online time slot
    9. Click on the "NEXT" button in the Booking Online modal
    10. Click on the "ADD" button in the Booking Online modal
    11. Click on the Booking Online checkout button
    12. Fill the Booking Online deposit card "4111 1111 1111 1111" expiring "12/30" with CVV "123"
    13. Fill the Booking Online billing address "1 Test Street", city "Yonkers", state "NJ", zip "07001"
    14. Submit the Booking Online booking for real
      Note: the booking reached the POS: approve it
    15. Open the POS appointment book on the Booking Online booking date
    16. Open the POS online appointment confirmation list
    17. Approve the Booking Online appointment in the POS
    18. Close the POS online appointment confirmation list
      Note: Check In creates the ticket; the deposit paid online is taken off the amount due
    19. Check in the Booking Online appointment in the POS
    20. Click on the "Pay" button
    21. Pay the exact amount by "Cash"
      Note: void the closed ticket
    22. Select the "CLOSED TICKET" tab
    23. Search for the current ticket id
    24. Reopen to void the current ticket
      Note: delete the appointment
    25. Open the POS appointment book on the Booking Online booking date
    26. Delete the Booking Online appointment from the POS appointment book
      Note: leave the shared store as found: Jerry clocked out (the Functions menu is on HOME)
    27. Go back to the HOME page
    28. Clock out the timesheet with PIN "<PIN: Jerry>"

    Data:
    Technician: Jerry
    Payment type: Cash

    Expected, with the number of the step:
    [14] The Booking Online booking request should carry a deposit of 20 dollars
    [14] The Booking Online booking should be submitted 1 time
    [14] See the Booking Online booking success with a deposit of "$20.00"
    [15] See the Booking Online appointment in the POS appointment book
    [15] See the Booking Online appointment service "Gel removal" in the POS
    [16] See the Booking Online appointment waiting for confirmation
    [17] See the toast message "The Appointments have been confirmed successfully." visible
    [19] See the "Ticket View From Appointment" screen
    [19] See the service "Gel removal" in the cart
    [20] See the POS ticket total "$40.00" with the Booking Online deposit "$20.00" and the amount due "$20.00"
    [21] See the selected "SERVICE" tab on the Home page
    [23] See the current ticket in closed tickets
    [24] See the selected "SERVICE" tab on the Home page
    [26] Do NOT see the Booking Online appointment in the POS appointment book

  # Merged from:
  # - ONLINE-13: Open Booking History with the real OTP
  # - ONLINE-30: OTP form: 6 digits, wrong code, resend
  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-13 @blocked
  Scenario: Booking online: code by SMS

    Part ONLINE-13: Open Booking History with the real OTP
    The phone is verified with the code read from the portal Run Logs
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone
    - Notes from the old test: Real OTP: the SMS is sent to a real phone (one of the 3 real test numbers) web account, in a second browser. The OTP expires in 1 minute.

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    3. Click on the Booking Online History link
      Note: second browser: the OTP SMS in the portal Run Logs
    4. Open the portal Run Logs in a new browser
    5. Sign in to the portal with the web account
    6. Go back to the Booking Online page
    7. Enter the Booking Online OTP from the portal
    8. Click on the Booking Online OTP "VERIFY" button
    9. Select the Booking Online history tab "Completed"
    10. Select the Booking Online history tab "Incomplete"
    11. Select the Booking Online history tab "Cancelled"
    12. Select the Booking Online history tab "Upcoming"

    Expected, with the number of the step:
    [2] See the Booking Online History link "enabled"
    [3] See the Booking Online OTP form sent to the last 4 digits of the phone
    [3] See the Booking Online OTP text "Didn't you receive the OTP? Resend OTP"
    [5] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [7] See the Booking Online OTP "VERIFY" button enabled
    [8] See the Booking Online booking history with the title "Booking History"
    [8] See the Booking Online history tabs "Upcoming, Completed, Incomplete, Cancelled"
    [8] See the Booking Online history tab "Upcoming" selected
    [9] See the Booking Online history tab "Completed" selected
    [10] See the Booking Online history tab "Incomplete" selected
    [11] See the Booking Online history tab "Cancelled" selected
    [12] See the Booking Online history tab "Upcoming" selected

    Part ONLINE-30: OTP form: 6 digits, wrong code, resend
    The code form accepts 6 digits only, refuses a wrong code and resends after the countdown
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    3. Click on the Booking Online History link
    4. Open the portal Run Logs in a new browser
    5. Sign in to the portal with the web account
    6. Go back to the Booking Online page
      Note: TC-SHR-006: 5 digits - VERIFY disabled; no 7th digit; digits only; a wrong code is refused
    7. Type "12345" into the Booking Online OTP form
    8. Type "1234567" into the Booking Online OTP form
    9. Type "1a2b3#" into the Booking Online OTP form
    10. Submit a wrong Booking Online OTP (wait until the Booking Online OTP can be resent)
      Note: TC-SHR-007: resend only after the countdown, a new code is sent and works
    11. Resend the Booking Online OTP
    12. Go back to the portal Run Logs
    13. Go back to the Booking Online page
    14. Enter the Booking Online OTP from the portal
    15. Click on the Booking Online OTP "VERIFY" button

    Expected, with the number of the step:
    [3] See the Booking Online OTP form sent to the last 4 digits of the phone
    [3] See the Booking Online OTP countdown
    [3] See the Booking Online resend OTP link disabled with a countdown
    [5] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [7] See the Booking Online OTP input value "12345"
    [7] See the Booking Online OTP "VERIFY" button disabled
    [8] See the Booking Online OTP input value "123456"
    [9] See the Booking Online OTP input value "123"
    [10] See a Booking Online OTP error
    [11] See the Booking Online OTP countdown
    [12] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [15] See the Booking Online booking history with the title "Booking History"

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-15 @blocked
  Scenario: Any Available slot follows the salon threshold and locks the date
    The slot offered respects the threshold and the booking date becomes read-only
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoThreshold" with a unique last name and a new virtual phone
    3. Choose the Booking Online option "Any Available"
    4. Select the Booking Online service "Manicure"
      Note: step 2: date + afternoon slot - the date becomes the booking date (BR-12)
    5. Select the Booking Online booking date 20 days from today
    6. Select the Booking Online time slot "03:40 PM"
    7. Click on the "NEXT" button in the Booking Online modal
      Note: step 3: confirm and add to the summary, then book it for real
    8. Click on the "ADD" button in the Booking Online modal
    9. Click on the Booking Online checkout button
    10. Submit the Booking Online booking for real
      Note: book another Any Available appointment on the same day: the slot taken by the
      Note: first booking must not be offered any more (threshold = 1), the others still are
    11. Click on the Booking Online book another appointment button
    12. Enter the Booking Online customer "AutoThreshold" with a unique last name and a new virtual phone
    13. Choose the Booking Online option "Any Available"
    14. Select the Booking Online service "Manicure"
    15. Select the Booking Online booking date 20 days from today
      Note: clean up: the first booking is deleted in the POS
    16. Open the POS appointment book on the Booking Online booking date
    17. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Any Technician
    Customer: AutoThreshold
    Time: 03:40 PM, 03:20 PM, 04:00 PM

    Expected, with the number of the step:
    [4] See the Booking Online modal "SELECT SLOT TIME"
    [4] See the Booking Online modal detail "Technician" as "Any Technician"
    [7] See the Booking Online modal "SERVICE DETAILS"
    [7] See the Booking Online modal detail "Date" as "the selected booking date"
    [7] See the Booking Online modal detail "Time" as "03:40 PM"
    [8] See 1 service in the Booking Online summary
    [8] See the Booking Online summary line 1 with service "Manicure" and technician "Any Technician"
    [8] See the Booking Online summary line 1 at "03:40 PM - 04:00 PM"
    [8] See the Booking Online summary booking date as the selected date
    [9] See the Booking Online checkout screen with 1 service
    [10] See the Booking Online booking success
    [15] See the Booking Online time slot "03:40 PM" not available
    [15] See the Booking Online time slot "03:20 PM" available
    [15] See the Booking Online time slot "04:00 PM" available
    [16] See the Booking Online appointment in the POS appointment book
    [17] Do NOT see the Booking Online appointment in the POS appointment book

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-16 @blocked
  Scenario: "Call to Book" slot shows the salon hotline
    The slot shows the phone number to call and is not kept as the selected time
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Notes from the old test: Portal > Appointments > Online Appointment V2 "Allow Call To Book" ON and Online Appointment "Online Appt Min Minute From Current Time" = 20, both mocked on get-booking-setting (the store is not touched): today's slots starting within 20 minutes from now become "Call To Book" - online booking is refused, the customer is asked to call the salon.
    - The Booking Online store allows Call to Book for slots within 20 minutes from now

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoCallToBook" with a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jinx"
    5. Select the Booking Online service "Manicure"
      Note: S2: the "Call To Book" chip opens the call notice with the salon hotline
    6. Select the first Call to Book time slot in the Booking Online slot picker
      Note: GOT IT: the slot is not kept, back on the slot picker to choose another time
    7. Click on the "GOT IT" button in the Booking Online notice
    8. Select the first available Booking Online time slot

    Data:
    Technician: Jinx
    Customer: AutoCallToBook

    Expected, with the number of the step:
    [5] See the Booking Online modal "SELECT SLOT TIME"
    [5] See the Booking Online slot legend "Call To Book"
    [5] See the Booking Online Call to Book slots within 20 minutes from now
    [6] See the Booking Online notice "Give Us A Ring To Book!"
    [6] See the Booking Online notice text "to check availability and make an appointment."
    [6] See the salon hotline in the Booking Online notice
    [6] See the Booking Online notice with the only button "GOT IT"
    [7] See the Booking Online modal "SELECT SLOT TIME"
    [7] See no Booking Online time slot selected
    [7] See the "NEXT" button disabled in the Booking Online modal
    [8] See the "NEXT" button enabled in the Booking Online modal

  # Merged from:
  # - ONLINE-17: Remove services from the summary down to none
  # - ONLINE-19: Date lock, summary and a second service with another technician
  # - ONLINE-20: Change the booking date from the summary
  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-17 @blocked
  Scenario: Booking online: services and dates

    Part ONLINE-17: Remove services from the summary down to none
    Removing the last service goes back to step 1
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Notes from the old test: Remove services from the Booking Summary of Flow 1: a remove asks first (CANCEL keeps the service), with services left the customer stays on the summary, removing the last one goes back to step 1. Nothing is booked.

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoRemove" with a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 14 days from today
    7. Select the Booking Online time slot "10:00 AM"
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online add more service button
    11. Select the Booking Online service "Pedicure"
    12. Click on the "ADD" button in the Booking Online modal
      Note: TC-F1-011 (N >= 2): CANCEL keeps the service
    13. Click on the remove icon of the Booking Online summary line 2
    14. Click on the "CANCEL" button in the Booking Online modal
      Note: TC-F1-011: YES removes it, the customer stays on the summary
    15. Click on the remove icon of the Booking Online summary line 2
    16. Click on the "YES" button in the Booking Online modal
      Note: TC-F1-012 (BVA N = 1 -> 0): removing the only service goes back to step 1
    17. Click on the remove icon of the Booking Online summary line 1
    18. Click on the "YES" button in the Booking Online modal

    Data:
    Technician: Jerry
    Customer: AutoRemove
    Time: 10:00 AM

    Expected, with the number of the step:
    [12] See 2 services in the Booking Online summary
    [13] See the Booking Online modal "REMOVE SERVICE"
    [13] See the Booking Online modal text "Are you sure you want to remove this service?"
    [13] See the Booking Online modal text "Pedicure"
    [14] Do NOT see any Booking Online modal
    [14] See 2 services in the Booking Online summary
    [16] Do NOT see any Booking Online modal
    [16] See 1 service in the Booking Online summary
    [16] See the Booking Online summary line 1 with service "Manicure" and technician "Jerry"
    [16] See the Booking Online summary line 1 at "10:00 AM - 10:20 AM"
    [16] See the Booking Online summary booking date as the selected date
    [17] See the Booking Online modal "REMOVE SERVICE"
    [18] Do NOT see the Booking Online summary
    [18] See the Booking Online screen "SELECT TECHNICIAN"
    [18] See the Booking Online technician list

    Part ONLINE-19: Date lock, summary and a second service with another technician
    The booking date is locked, the summary is on the technician page and services can have different technicians
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Notes from the old test: Flow 1 step 3 -> summary: the date of the first service becomes the booking date of the whole appointment (BR-12), the summary stays on the technician page (BR-14), and a service with another technician picked below it keeps that date. Nothing is booked.

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoFlowOne" with a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
      Note: TC-F1-004: date + slot of the first service -> booking date of the appointment
    6. Select the Booking Online booking date 14 days from today
    7. Select the Booking Online time slot "10:00 AM"
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
      Note: TC-F1-006: same page - no modal over it, no navigation, the technicians stay usable
      Note: TC-F1-008: another technician from the list below the summary - date locked,
      Note: the service starts after the previous one
    10. Select the Booking Online technician "Poppy"
    11. Select the Booking Online service "Gel removal"
    12. Click on the "ADD" button in the Booking Online modal

    Data:
    Technician: Jerry, Poppy
    Customer: AutoFlowOne
    Time: 10:00 AM

    Expected, with the number of the step:
    [5] See the Booking Online modal "SELECT SLOT TIME"
    [5] See the "NEXT" button disabled in the Booking Online modal
    [8] See the Booking Online modal "SERVICE DETAILS"
    [8] See the Booking Online modal detail "Date" as "the selected booking date"
    [8] See the Booking Online modal detail "Time" as "10:00 AM"
    [9] See 1 service in the Booking Online summary
    [9] See the Booking Online summary line 1 with service "Manicure" and technician "Jerry"
    [9] See the Booking Online summary line 1 at "10:00 AM - 10:20 AM"
    [9] See the Booking Online summary booking date as the selected date
    [9] See the current customer in the Booking Online summary
    [9] See the Booking Online summary and the "technician" list on the same page
    [9] See the Booking Online technician "Poppy" in the list
    [9] See the Booking Online add more service button for "Jerry"
    [10] See the Booking Online modal "SELECT SERVICE"
    [11] See the Booking Online modal "SERVICE DETAILS"
    [11] See the Booking Online modal detail "Service" as "Gel removal"
    [11] See the Booking Online modal detail "Technician" as "Poppy"
    [11] See the Booking Online modal detail "Date" as "the selected booking date"
    [12] See 2 services in the Booking Online summary
    [12] See the Booking Online summary line 1 with service "Manicure" and technician "Jerry"
    [12] See the Booking Online summary line 2 with service "Gel removal" and technician "Poppy"
    [12] See the Booking Online summary line 2 start no earlier than the end of line 1
    [12] See the Booking Online summary booking date as the selected date

    Part ONLINE-20: Change the booking date from the summary
    The date is read-only when changing a slot; changing it from the summary resets the services
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Notes from the old test: Booking date rules of the summary: from the 2nd service on only the time can change (S1); the date can only change from the summary's "Booking Date" line, after a warning, and

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoBookingDate" with a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 14 days from today
    7. Select the Booking Online time slot "10:00 AM"
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online add more service button
    11. Select the Booking Online service "Pedicure"
    12. Click on the "ADD" button in the Booking Online modal
      Note: TC-SHR-001 (S1): editing a slot time - the date is read-only, only the time changes
    13. Click on the change time icon of the Booking Online summary line 2
    14. Select the Booking Online time slot "11:00 AM"
    15. Click on the "SAVE" button in the Booking Online modal
      Note: TC-SHR-010 (S5): the warning, then CANCEL - same date, every service kept
    16. Click on the change booking date icon in the Booking Online summary
    17. Click on the "CANCEL" button in the Booking Online modal
      Note: TC-SHR-009 (S5): confirm + new date - every service is removed, back to step 1
    18. Click on the change booking date icon in the Booking Online summary
    19. Click on the "CONFIRM" button in the Booking Online modal
    20. Select the Booking Online booking date 16 days from today
      Note: the new date is the locked booking date of the next service
    21. Select the Booking Online technician "Jerry"
    22. Select the Booking Online service "Manicure"

    Data:
    Technician: Jerry
    Customer: AutoBookingDate
    Time: 10:00 AM, 11:00 AM

    Expected, with the number of the step:
    [12] See 2 services in the Booking Online summary
    [12] See the Booking Online summary line 2 at "10:20 AM - 10:45 AM"
    [13] See the Booking Online modal "CHANGE SERVICE TIME"
    [13] See the Booking Online booking date locked in the modal
    [15] See the Booking Online summary line 2 at "11:00 AM - 11:25 AM"
    [15] See the Booking Online summary booking date as the selected date
    [16] See the Booking Online modal "CHANGE BOOKING DATE"
    [16] See the Booking Online modal text "Are you sure you want to change the booking date?"
    [16] See the Booking Online modal text "This will remove all selected services"
    [17] Do NOT see any Booking Online modal
    [17] See 2 services in the Booking Online summary
    [17] See the Booking Online summary line 1 with service "Manicure" and technician "Jerry"
    [17] See the Booking Online summary line 2 with service "Pedicure" and technician "Jerry"
    [17] See the Booking Online summary booking date as the selected date
    [20] Do NOT see any Booking Online modal
    [20] Do NOT see the Booking Online summary
    [20] See the Booking Online screen "SELECT TECHNICIAN"
    [22] See the Booking Online modal "SELECT SLOT TIME"
    [22] See the Booking Online booking date locked in the modal

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-18 @blocked
  Scenario: Slot taken by another customer just before submit
    An error is shown and another time can be picked
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Notes from the old test: Two real customers want the same slot: customer A (own browser) books it for real while customer B is on the checkout screen; B's SUBMIT meets the real conflict of validate-booking, picks another time and books for real. Both are deleted in the POS.

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoConflictB" with a unique last name and a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 14 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online checkout button
      Note: customer A completes the booking of the same slot first (real booking)
    11. Another customer books "Manicure" with "Jerry" at the same slot for real
    12. Click on the "SUBMIT" button on the Booking Online checkout screen
      Note: customer B is sent straight back to the slot picker of that service, no crash
    13. Select the first available Booking Online time slot
    14. Click on the "SAVE" button in the Booking Online modal
    15. Submit the Booking Online booking for real
      Note: POS: B's appointment is on the new time; both bookings are deleted at the end
    16. Open the POS appointment book on the Booking Online booking date
    17. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Jerry
    Customer: AutoConflictB

    Expected, with the number of the step:
    [10] See the Booking Online checkout screen with 1 service
    [12] The Booking Online validation request should contain 1 service for the current customer
    [12] See the Booking Online checkout error "That service needs a new time. Everything else is kept."
    [12] See the Booking Online summary line 1 warning "{selected slot} was just taken. Pick another time for this service."
    [12] No appointment should be sent to the Booking Online API
    [12] See the Booking Online modal "CHANGE SERVICE TIME"
    [12] See the Booking Online slot notice "{selected slot} was just taken. Pick another time for this service."
    [12] See the Booking Online booking date locked in the modal
    [14] See the Booking Online checkout screen with 1 service
    [14] Do NOT see any Booking Online checkout error
    [15] See the Booking Online booking success
    [16] See the Booking Online appointment in the POS appointment book
    [17] Do NOT see the Booking Online appointment in the POS appointment book

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-21 @blocked
  Scenario: Appointment with a deposit cannot be cancelled online
    Online cancellation is not offered when a deposit was paid
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - The Booking Online store lets customers "view and cancel" their bookings
    - The Booking Online customer has these appointments in the booking history:
      - appointment / tab / days / service / technician / start / note / for another person / deposit / confirmed
      - with deposit / Upcoming / 15 / Gel removal / Poppy / 11:00 AM / (empty) / no / 20 / no

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone with a new virtual number
    3. Open the Booking Online booking history with the OTP code "123456"
    4. Click on the "Cancel" button of the Booking Online history appointment "with deposit"
    5. Click on the "GOT IT" button in the Booking Online notice

    Expected, with the number of the step:
    [3] See the Booking Online booking history with the title "Booking History"
    [4] See the Booking Online notice "Cancel Appointment"
    [4] See the Booking Online notice text "This booking includes a deposit."
    [4] See the salon hotline in the Booking Online notice
    [4] See the Booking Online notice with the only button "GOT IT"
    [5] See the Booking Online history tab "Upcoming" selected
    [5] See the Booking Online history appointment "with deposit"
    [5] No Booking Online cancel request should be sent

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-22 @blocked
  Scenario: Booking History tabs, actions, search and sort
    The history of the customer is filtered, searched and sorted correctly
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: POS notification of online appointments = ON
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone
    - The Booking Online store lets customers "fully manage" their bookings

    Steps:
    1. Open the Booking Online page
      Note: two real appointments of the phone: one stays "New", one is confirmed in the POS
    2. Enter the Booking Online customer "AutoHistory" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 22 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online checkout button
    11. Submit the Booking Online booking "history visit" for real
    12. Click on the Booking Online book another appointment button
    13. Enter the Booking Online customer "AutoHistory" with the real phone "<TEST_PHONE_NUMBER>"
    14. Choose the Booking Online option "Select Technician"
    15. Select the Booking Online technician "Poppy"
    16. Select the Booking Online service "Cut cuticle"
    17. Select the Booking Online booking date 23 days from today
    18. Select the first available Booking Online time slot
    19. Click on the "NEXT" button in the Booking Online modal
    20. Click on the "ADD" button in the Booking Online modal
    21. Click on the Booking Online checkout button
    22. Submit the Booking Online booking "confirmed visit" for real
    23. Open the POS appointment book on the Booking Online booking date
    24. Open the POS online appointment confirmation list
    25. Approve the Booking Online appointment in the POS
    26. Close the POS online appointment confirmation list
      Note: the real Booking History of the phone
    27. Open the Booking Online page
    28. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    29. Click on the Booking Online History link
    30. Open the portal Run Logs in a new browser
    31. Sign in to the portal with the web account
    32. Go back to the Booking Online page
    33. Enter the Booking Online OTP from the portal
    34. Click on the Booking Online OTP "VERIFY" button
      Note: TC-F3-HIST-002: Upcoming first, its actions; the confirmed one cannot be changed online
    35. Click on the "Cancel" button of the Booking Online history appointment "confirmed visit"
    36. Click on the "GOT IT" button in the Booking Online notice
      Note: TC-F3-HIST-007: the order is asked to the API and the cards follow it
    37. Sort the Booking Online history by "Time Descending"
    38. Sort the Booking Online history by "Time Ascending"
      Note: TC-F3-HIST-003 / 004: search by technician, service (the history cannot be searched by date or time)
    39. Search the Booking Online history for "Poppy"
    40. Search the Booking Online history for "Manicure"
      Note: TC-F3-HIST-006: nothing found, Back only closes the search
    41. Search the Booking Online history for "XYZ99999"
    42. Go back from the Booking Online screen
      Note: TC-F3-HIST-002: past tabs (latest first) only offer Rebook
    43. Select the Booking Online history tab "Completed"
    44. Select the Booking Online history tab "Cancelled"

    Data:
    Technician: Jerry, Poppy
    Customer: AutoHistory
    Search value: Poppy

    Expected, with the number of the step:
    [11] See the Booking Online booking success
    [22] See the Booking Online booking success
    [23] See the Booking Online appointment in the POS appointment book
    [24] See the Booking Online appointment waiting for confirmation
    [25] See the toast message "The Appointments have been confirmed successfully." visible
    [31] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [34] See the Booking Online booking history with the title "Booking History"
    [34] See the Booking Online history tabs "Upcoming, Completed, Incomplete, Cancelled"
    [34] See the Booking Online history tab "Upcoming" selected
    [34] See at least 2 appointments in the Booking Online history list
    [34] See the Booking Online history appointment "history visit" on its booking date
    [34] See the Booking Online history appointment "history visit" line 1 with service "Manicure" and technician "Jerry" at the booked time
    [34] See only the "Edit, Cancel" buttons on the Booking Online history appointment "history visit"
    [34] See the Booking Online history appointment "confirmed visit" with the status "Confirmed"
    [34] See the "Edit" button disabled on the Booking Online history appointment "confirmed visit"
    [35] See the Booking Online notice "Appointment Confirmed"
    [35] See the Booking Online notice text "This appointment has already been confirmed by the salon."
    [36] No Booking Online cancel request should be sent
    [36] See the Booking Online history sorted by "Time Ascending"
    [36] The last Booking Online history request should ask for "upcoming" with the order "newest"
    [36] See the Booking Online history list in "ascending" date order
    [37] The last Booking Online history request should ask for "upcoming" with the order "oldest"
    [37] See the Booking Online history list in "descending" date order
    [38] See the Booking Online history list in "ascending" date order
    [39] The last Booking Online history request should search for "Poppy"
    [39] Every appointment in the Booking Online history list should mention "Poppy"
    [39] See the Booking Online history appointment "confirmed visit"
    [40] Every appointment in the Booking Online history list should mention "Manicure"
    [40] See the Booking Online history appointment "history visit"
    [41] See 0 appointments in the Booking Online history list
    [41] See the Booking Online history message "No appointment"
    [41] See the Booking Online history message "Try another keyword or adjust your search"
    [42] See the Booking Online booking history with the title "Booking History"
    [42] See the Booking Online history search box empty
    [42] See at least 2 appointments in the Booking Online history list
    [43] See the Booking Online history sorted by "Time Descending"
    [43] The last Booking Online history request should ask for "completed" with the order "newest"
    [43] Every appointment in the Booking Online history list should only offer "Rebook"
    [44] Every appointment in the Booking Online history list should only offer "Rebook"

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-23 @blocked
  Scenario: Edit an appointment online and check it in the POS
    Date change, added service and removed service are saved and visible in the POS
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone
    - The Booking Online store lets customers "fully manage" their bookings

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoEdit" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 24 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online add more service button
    11. Select the Booking Online service "Pedicure"
    12. Click on the "ADD" button in the Booking Online modal
    13. Click on the Booking Online checkout button
    14. Submit the Booking Online booking "to edit" for real
    15. Click on the Booking Online book another appointment button
    16. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    17. Click on the Booking Online History link
    18. Open the portal Run Logs in a new browser
    19. Sign in to the portal with the web account
    20. Go back to the Booking Online page
    21. Enter the Booking Online OTP from the portal
    22. Click on the Booking Online OTP "VERIFY" button
      Note: TC-F3-EDIT-001: the edit screen shows the real appointment, CANCEL changes nothing
    23. Click on the "Edit" button of the Booking Online history appointment "to edit"
    24. Click on the "CANCEL" button on the Booking Online edit screen
      Note: TC-F3-EDIT-007: a new date straight from the picker keeps every service
    25. Click on the "Edit" button of the Booking Online history appointment "to edit"
    26. Open the Booking Online edit date picker
    27. Pick the date 25 days from today in the Booking Online date picker
      Note: TC-F3-EDIT-002: service -> slot (date fixed) -> technician -> details, tagged "New"
    28. Click on the Booking Online edit add more service button
    29. Select the Booking Online service "Cut cuticle"
    30. Select the first available Booking Online time slot
    31. Click on the "NEXT" button in the Booking Online modal
    32. Pick the first available Booking Online technician in the modal
    33. Click on the "NEXT" button in the Booking Online modal
    34. Click on the "ADD" button in the Booking Online modal
      Note: remove one line - the list is ordered by start time, so Pedicure is found by name
      Note: (CANCEL keeps it, YES removes it)
    35. Click on the remove icon of the Booking Online edit service "Pedicure"
    36. Click on the "CANCEL" button in the Booking Online modal
    37. Click on the remove icon of the Booking Online edit service "Pedicure"
    38. Click on the "YES" button in the Booking Online modal
      Note: TC-F3-EDIT-009: SAVE - the real edit is saved, the history and the POS show it
    39. Click on the "SAVE" button on the Booking Online edit screen
      Note: TC-F3-EDIT-006: BVA N = 1 - the last service cannot be removed (nothing saved)
    40. Click on the "Edit" button of the Booking Online history appointment "to edit"
    41. Click on the remove icon of the Booking Online edit line 2
    42. Click on the "YES" button in the Booking Online modal
    43. Click on the "CANCEL" button on the Booking Online edit screen
      Note: POS: the appointment moved to the new date with the new services
    44. Open the POS appointment book on the Booking Online booking date
    45. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Jerry, the picked technician
    Customer: AutoEdit

    Expected, with the number of the step:
    [12] See 2 services in the Booking Online summary
    [14] See the Booking Online booking success
    [19] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [22] See the Booking Online booking history with the title "Booking History"
    [23] See the Booking Online edit appointment screen for "to edit"
    [23] See the Booking Online edit start time of "to edit"
    [23] See 2 services on the Booking Online edit screen
    [23] See the Booking Online edit line 1 with service "Manicure" and technician "Jerry"
    [23] See the Booking Online edit line 2 with service "Pedicure" and technician "Jerry"
    [24] See the Booking Online booking history with the title "Booking History"
    [24] No Booking Online edit request should be sent
    [26] See the Booking Online date picker text "Only showing available dates for your selection."
    [27] Do NOT see any Booking Online modal
    [27] See the Booking Online edit date as the selected date
    [27] See 2 services on the Booking Online edit screen
    [27] See the Booking Online edit line 1 with service "Manicure" and technician "Jerry"
    [27] See the Booking Online edit line 2 with service "Pedicure" and technician "Jerry"
    [28] See the Booking Online modal "SELECT SERVICE"
    [29] See the Booking Online modal "SELECT SLOT TIME"
    [29] See the Booking Online modal detail "Date" as "the selected booking date"
    [31] See the Booking Online modal "SELECT TECHNICIAN"
    [33] See the Booking Online modal "SERVICE DETAILS"
    [34] See 3 services on the Booking Online edit screen
    [34] See the Booking Online edit service "Cut cuticle" with technician "the picked technician"
    [34] See the Booking Online edit service "Cut cuticle" marked "New"
    [35] See the Booking Online modal "REMOVE SERVICE"
    [36] See 3 services on the Booking Online edit screen
    [38] See 2 services on the Booking Online edit screen
    [39] The Booking Online edit request should be sent for "to edit" on the selected date with 2 services
    [39] The Booking Online edit request line 1 should be the service "Manicure"
    [39] The Booking Online edit request line 2 should be the service "Cut cuticle"
    [39] See the Booking Online history tab "Upcoming" selected
    [39] See the Booking Online history appointment "to edit" on its booking date
    [39] See the Booking Online history appointment "to edit" line 1 with service "Manicure" and technician "Jerry"
    [39] See the Booking Online history appointment "to edit" line 2 with service "Cut cuticle" and technician "the picked technician"
    [42] See 1 service on the Booking Online edit screen
    [42] See the remove icon of the Booking Online edit line 1 disabled
    [43] The Booking Online edit request should be sent 1 time
    [44] See the Booking Online appointment in the POS appointment book
    [44] See the Booking Online appointment service "Manicure" in the POS
    [44] See the Booking Online appointment service "Cut cuticle" in the POS
    [44] Do NOT see the Booking Online appointment service "Pedicure" in the POS
    [45] Do NOT see the Booking Online appointment in the POS appointment book

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-24 @blocked
  Scenario: Rebook a cancelled visit with a new policy signature
    A cancelled visit is booked again after the policy is signed again
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone
    - The Booking Online store lets customers "fully manage" their bookings
    - The Booking Online service "Gel removal" requires a signed policy

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoRebook" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 26 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online add more service button
    11. Select the Booking Online service "Gel removal"
    12. Click on the "ADD" button in the Booking Online modal
    13. Click on the Booking Online checkout button
    14. Sign on the Booking Online policy signature pad
    15. Agree to the Booking Online policy
    16. Click on the "CONFIRM" button in the Booking Online modal
    17. Submit the Booking Online booking "past visit" for real
      Note: the visit is cancelled online: it becomes a past visit of the "Cancelled" tab
    18. Click on the Booking Online book another appointment button
    19. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    20. Click on the Booking Online History link
    21. Open the portal Run Logs in a new browser
    22. Sign in to the portal with the web account
    23. Go back to the Booking Online page
    24. Enter the Booking Online OTP from the portal
    25. Click on the Booking Online OTP "VERIFY" button
    26. Click on the "Cancel" button of the Booking Online history appointment "past visit"
    27. Click on the "CANCEL APPT" button in the Booking Online modal
      Note: TC-F3-REB-001: preferences, Keep Same Technicians by default, CANCEL does nothing
    28. Click on the "Rebook" button of the Booking Online history appointment "past visit"
    29. Click on the "CANCEL" button in the Booking Online modal
      Note: TC-F3-REB-007: same services and technicians; a start time is required
    30. Click on the "Rebook" button of the Booking Online history appointment "past visit"
    31. Click on the "CONTINUE" button in the Booking Online modal
      Note: TC-F3-REB-005: remove (struck through + Restore, renumbered) then restore
    32. Click on the remove icon of the Booking Online rebook line 1
    33. Click on the "YES" button in the Booking Online modal
    34. Restore the Booking Online rebook line 1
      Note: TC-F3-REB-002: a date and one start time, the services follow each other
    35. Open the Booking Online rebook date picker
    36. Pick the date 27 days from today in the Booking Online date picker
    37. Select the first available Booking Online rebook start time
      Note: TC-F3-REB-009: a rebook is a new booking - the policy is signed again (real booking)
    38. Click on the "REBOOK" button on the Booking Online rebook screen
    39. Sign on the Booking Online policy signature pad
    40. Agree to the Booking Online policy
    41. Click on the "CONFIRM" button in the Booking Online modal
      Note: TC-F3-REB-011: back to the history, the new booking is in Upcoming
    42. Click on the "BACK TO BOOKING HISTORY" button on the Booking Online success screen
      Note: POS: the rebooked appointment is in the APPT BOOK
    43. Open the POS appointment book on the Booking Online booking date
    44. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Jerry
    Customer: AutoRebook

    Expected, with the number of the step:
    [13] See the Booking Online policy confirmation for "Gel removal"
    [16] See the Booking Online checkout screen with 2 services
    [17] See the Booking Online booking success
    [22] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [25] See the Booking Online booking history with the title "Booking History"
    [27] The Booking Online cancel request should be sent for "past visit"
    [27] See the Booking Online history tab "Cancelled" selected
    [27] See only the "Rebook" button on the Booking Online history appointment "past visit"
    [28] See the Booking Online modal "REBOOK PREFERENCES"
    [28] See the Booking Online modal text "How would you like to schedule this visit?"
    [28] See the Booking Online rebook options "Keep Same Technicians, Any Available"
    [28] See the Booking Online rebook option "Keep Same Technicians" selected
    [29] Do NOT see any Booking Online modal
    [29] See the Booking Online history tab "Cancelled" selected
    [31] See the Booking Online rebook screen with 2 services
    [31] See the Booking Online rebook line 1 with service "Manicure" and technician "Jerry"
    [31] See the Booking Online rebook line 2 with service "Gel removal" and technician "Jerry"
    [31] See the Booking Online rebook alert "Please select a visit start time"
    [31] See the "REBOOK" button disabled on the Booking Online rebook screen
    [32] See the Booking Online modal "REMOVE SERVICE"
    [33] See the Booking Online rebook line 1 removed
    [33] See the Booking Online rebook line 2 numbered 1
    [34] See the Booking Online rebook line 1 numbered 1
    [34] See the Booking Online rebook line 2 numbered 2
    [37] See the Booking Online rebook line 1 start at the selected time
    [37] See the Booking Online rebook line 2 start no earlier than the end of line 1
    [37] See the "REBOOK" button enabled on the Booking Online rebook screen
    [38] See the Booking Online policy confirmation for "Gel removal"
    [38] Do NOT see the Booking Online reuse signature option
    [41] See the Booking Online success title "Your appointment has been rebooked successfully."
    [41] The Booking Online booking request should contain the services "Manicure, Gel removal"
    [42] See the Booking Online booking history with the title "Booking History"
    [42] See the Booking Online history tab "Upcoming" selected
    [42] See the Booking Online history appointment "rebooked" on its booking date
    [42] See the Booking Online history appointment "rebooked" line 1 with service "Manicure" and technician "Jerry" at the booked time
    [43] See the Booking Online appointment in the POS appointment book
    [43] See the Booking Online appointment service "Manicure" in the POS
    [43] See the Booking Online appointment service "Gel removal" in the POS
    [44] Do NOT see the Booking Online appointment in the POS appointment book

  # Merged from:
  # - ONLINE-25: Group Appointment flag
  # - ONLINE-26: Book for another person with a note, change technician and slot in the review
  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-25 @blocked
  Scenario: Booking online: for a group and for another person

    Part ONLINE-25: Group Appointment flag
    Group is only a flag without headcount and the booking arrives as a group
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoGroup" with a unique last name and a new virtual phone
    3. Tick the Booking Online Group Appointment checkbox
    4. Choose the Booking Online option "Any Available"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 17 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online checkout button
    11. Submit the Booking Online booking for real
    12. Open the POS appointment book on the Booking Online booking date
    13. Delete the Booking Online appointment from the POS appointment book

    Data:
    Customer: AutoGroup

    Expected, with the number of the step:
    [3] See the Booking Online Group Appointment checkbox checked
    [3] Do NOT see a people count field on the Booking Online home screen
    [10] See the Booking Online checkout screen with 1 service
    [11] See the Booking Online booking success
    [11] The Booking Online validation request should be a group appointment
    [11] The Booking Online booking request should be a group appointment
    [12] See the Booking Online appointment in the POS appointment book
    [13] Do NOT see the Booking Online appointment in the POS appointment book

    Part ONLINE-26: Book for another person with a note, change technician and slot in the review
    Changes made from the review and summary are kept in the booking
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoFlowOne" with a unique last name and a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 16 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
      Note: TC-F1-005: own note + "Book for another person"
    9. Add the Booking Online service note "Sensitive nails, be gentle"
    10. Tick "Book for another person" in the Booking Online modal
      Note: TC-F1-009: change the technician in the review - only free ones, same slot
    11. Click on the change link of the Booking Online modal detail "Technician"
    12. Pick a Booking Online technician other than "Jerry" in the modal
    13. Click on the "NEXT" button in the Booking Online modal
    14. Click on the "ADD" button in the Booking Online modal
      Note: TC-F1-010: edit icon of line 2 - the slot dialog opens directly, the line takes the new time
    15. Click on the Booking Online add more service button
    16. Select the Booking Online service "Pedicure"
    17. Click on the "ADD" button in the Booking Online modal
    18. Click on the change time icon of the Booking Online summary line 2
    19. Select the last available Booking Online time slot
    20. Click on the "SAVE" button in the Booking Online modal
      Note: the booking is real: note / for another person reach the API, the POS shows both services
    21. Click on the Booking Online checkout button
    22. Submit the Booking Online booking for real
    23. Open the POS appointment book on the Booking Online booking date
    24. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Jerry, the picked technician
    Customer: AutoFlowOne
    Note: Sensitive nails, be gentle

    Expected, with the number of the step:
    [8] See the Booking Online modal "SERVICE DETAILS"
    [11] See the Booking Online modal "CHANGE TECHNICIAN"
    [13] See the Booking Online modal "SERVICE DETAILS"
    [13] See the Booking Online modal detail "Technician" as "the picked technician"
    [13] See the Booking Online modal time as the selected slot
    [14] See 1 service in the Booking Online summary
    [14] See the Booking Online summary line 1 with service "Manicure" and technician "the picked technician"
    [14] See the Booking Online summary line 1 at the selected slot
    [14] See the Booking Online summary line 1 note "Sensitive nails, be gentle"
    [14] See the Booking Online summary line 1 booked for another person
    [17] See 2 services in the Booking Online summary
    [18] See the Booking Online modal "CHANGE SERVICE TIME"
    [18] See the Booking Online booking date locked in the modal
    [20] See the Booking Online summary line 2 at the selected slot
    [21] See the Booking Online checkout screen with 2 services
    [21] See the Booking Online summary line 1 note "Sensitive nails, be gentle"
    [22] See the Booking Online booking success
    [22] The Booking Online booking request line 1 should keep the note "Sensitive nails, be gentle" for another person
    [23] See the Booking Online appointment in the POS appointment book
    [23] See the Booking Online appointment service "Manicure" in the POS
    [23] See the Booking Online appointment service "Pedicure" in the POS
    [24] Do NOT see the Booking Online appointment in the POS appointment book

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-27 @blocked
  Scenario: Change Any Technician to a technician who is busy
    The technician is busy at the slot and becomes free after a time change
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoBusyJerry" with a unique last name and a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 15 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
    10. Click on the Booking Online checkout button
    11. Submit the Booking Online booking "jerry busy" for real
    12. Click on the Booking Online book another appointment button
    13. Enter the Booking Online customer "AutoAnyTech" with a unique last name and a new virtual phone
    14. Choose the Booking Online option "Any Available"
    15. Select the Booking Online service "Manicure"
    16. Select the Booking Online booking date 15 days from today
    17. Select the Booking Online time slot of "jerry busy"
    18. Click on the "NEXT" button in the Booking Online modal
    19. Click on the "ADD" button in the Booking Online modal
      Note: TC-F2-006: Jerry is busy at this slot - not offered, nothing changes
    20. Click on the change technician link of the Booking Online summary line 1
    21. Click on the "CANCEL" button in the Booking Online modal
      Note: the customer changes the time first (Sub-flow S1)
    22. Click on the change time icon of the Booking Online summary line 1
    23. Select the last available Booking Online time slot
    24. Click on the "SAVE" button in the Booking Online modal
      Note: TC-F2-005: now Jerry is free - Any -> Jerry, the time is kept
    25. Click on the change technician link of the Booking Online summary line 1
    26. Pick the Booking Online technician "Jerry" in the modal
    27. Click on the "SAVE" button in the Booking Online modal
    28. Click on the Booking Online checkout button
    29. Submit the Booking Online booking for real
    30. Open the POS appointment book on the Booking Online booking date

    Data:
    Technician: Jerry, Any Technician
    Customer: AutoBusyJerry, AutoAnyTech

    Expected, with the number of the step:
    [11] See the Booking Online booking success
    [19] See the Booking Online summary line 1 with service "Manicure" and technician "Any Technician"
    [20] See the Booking Online modal "CHANGE TECHNICIAN"
    [20] Do NOT see the Booking Online technician "Jerry" in the modal
    [21] See the Booking Online summary line 1 with service "Manicure" and technician "Any Technician"
    [22] See the Booking Online modal "CHANGE SERVICE TIME"
    [24] See the Booking Online summary line 1 at the selected slot
    [25] See the Booking Online modal "CHANGE TECHNICIAN"
    [27] Do NOT see any Booking Online modal
    [27] See the Booking Online summary line 1 with service "Manicure" and technician "Jerry"
    [27] See the Booking Online summary line 1 at the selected slot
    [29] See the Booking Online booking success
    [30] See the Booking Online appointment in the POS appointment book
    [30] See the Booking Online appointment service "Manicure" in the POS

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-28 @blocked
  Scenario: Refuse the policy, then add a service and sign again
    Checkout stays closed without the policy; adding a service asks for a new signature
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - The Booking Online service "Gel X" requires a signed policy
    - The Booking Online service "Cut cuticle" requires a signed policy

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoPolicy" with a new virtual phone
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Gel X"
    6. Select the Booking Online booking date 18 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Click on the "ADD" button in the Booking Online modal
      Note: TC-SHR-004: no signature / no agreement - Checkout stays closed, the service can be removed
    10. Click on the Booking Online checkout button
    11. Sign on the Booking Online policy signature pad
    12. Close the Booking Online policy confirmation
      Note: sign + agree -> Checkout
    13. Click on the Booking Online checkout button
    14. Sign on the Booking Online policy signature pad
    15. Agree to the Booking Online policy
    16. Click on the "CONFIRM" button in the Booking Online modal
      Note: TC-SHR-012: Add More Service from Checkout -> "Sign Again" -> a new signature
    17. Click on the Booking Online add more service button
    18. Select the Booking Online technician "Jerry"
    19. Select the Booking Online service "Cut cuticle"
    20. Click on the "ADD" button in the Booking Online modal
    21. Click on the Booking Online checkout button
    22. Click on the "Sign Again" button in the Booking Online modal
    23. Sign on the Booking Online policy signature pad
    24. Agree to the Booking Online policy
    25. Click on the "CONFIRM" button in the Booking Online modal

    Data:
    Technician: Jerry
    Customer: AutoPolicy

    Expected, with the number of the step:
    [10] See the Booking Online policy confirmation for "Gel X"
    [10] See the "CONFIRM" button disabled in the Booking Online modal
    [11] See the "CONFIRM" button disabled in the Booking Online modal
    [12] Do NOT see the Booking Online checkout screen
    [12] See 1 service in the Booking Online summary
    [12] The Booking Online signature should be uploaded 0 times
    [16] The Booking Online signature should be uploaded 1 time
    [16] See the Booking Online checkout screen with 1 service
    [21] See the Booking Online reuse signature dialog with new service "Cut cuticle"
    [22] See the Booking Online policy confirmation for "Cut cuticle"
    [22] See the "CONFIRM" button disabled in the Booking Online modal
    [25] The Booking Online signature should be uploaded 2 times
    [25] See the Booking Online checkout screen with 2 services

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-29 @blocked
  Scenario: Card details, then Rebook with Any Available keeping the note
    The history card shows its details and rebooking keeps the note
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - Setting: Creates a real online booking on the salon
    - Setting: The real OTP is read from the portal Run Logs
    - Setting: A real SMS is sent to the test phone
    - The Booking Online store lets customers "fully manage" their bookings

    Steps:
    1. Open the Booking Online page
    2. Enter the Booking Online customer "AutoRebookAny" with the real phone "<TEST_PHONE_NUMBER>"
    3. Choose the Booking Online option "Select Technician"
    4. Select the Booking Online technician "Jerry"
    5. Select the Booking Online service "Manicure"
    6. Select the Booking Online booking date 28 days from today
    7. Select the first available Booking Online time slot
    8. Click on the "NEXT" button in the Booking Online modal
    9. Add the Booking Online service note "Keep this note"
    10. Tick "Book for another person" in the Booking Online modal
    11. Click on the "ADD" button in the Booking Online modal
    12. Click on the Booking Online add more service button
    13. Select the Booking Online service "Pedicure"
    14. Click on the "ADD" button in the Booking Online modal
    15. Click on the Booking Online checkout button
    16. Submit the Booking Online booking "noted visit" for real
    17. Click on the Booking Online book another appointment button
    18. Fill the Booking Online phone "<TEST_PHONE_NUMBER>"
    19. Click on the Booking Online History link
    20. Open the portal Run Logs in a new browser
    21. Sign in to the portal with the web account
    22. Go back to the Booking Online page
    23. Enter the Booking Online OTP from the portal
    24. Click on the Booking Online OTP "VERIFY" button
      Note: TC-F3-HIST-008: time, service, technician, note and "Book for another person" on the card
      Note: cancelled online -> a past visit to rebook
    25. Click on the "Cancel" button of the Booking Online history appointment "noted visit"
    26. Click on the "CANCEL APPT" button in the Booking Online modal
      Note: TC-F3-REB-004 + TC-F3-REB-008: Any Available - every line Any Technician, note kept
    27. Click on the "Rebook" button of the Booking Online history appointment "noted visit"
    28. Choose the Booking Online rebook option "Any Available"
    29. Click on the "CONTINUE" button in the Booking Online modal
    30. Open the Booking Online rebook date picker
    31. Pick the date 29 days from today in the Booking Online date picker
    32. Select the first available Booking Online rebook start time
      Note: TC-F3-REB-006: remove line 1, Restore it - line 2 moves back right after it
    33. Click on the remove icon of the Booking Online rebook line 1
    34. Click on the "YES" button in the Booking Online modal
    35. Restore the Booking Online rebook line 1
      Note: the rebook is booked for real with the note, and lands in the POS
    36. Click on the "REBOOK" button on the Booking Online rebook screen
    37. Click on the "BACK TO BOOKING HISTORY" button on the Booking Online success screen
    38. Open the POS appointment book on the Booking Online booking date
    39. Delete the Booking Online appointment from the POS appointment book

    Data:
    Technician: Jerry, Any Technician
    Customer: AutoRebookAny
    Note: Keep this note

    Expected, with the number of the step:
    [16] See the Booking Online booking success
    [21] See the "OTPBookingOnline" SMS of the phone in the portal Run Logs with the message "Your Booking Online OTP is <OTP>. It expires in 1 minute(s)."
    [24] See the Booking Online booking history with the title "Booking History"
    [24] See the Booking Online history appointment "noted visit" on its booking date
    [24] See the Booking Online history appointment "noted visit" line 1 with service "Manicure" and technician "Jerry" at the booked time
    [24] See the Booking Online history appointment "noted visit" line 1 note "Keep this note"
    [24] See the Booking Online history appointment "noted visit" line 1 booked for another person
    [24] See the Booking Online history appointment "noted visit" line 2 with service "Pedicure" and technician "Jerry"
    [26] The Booking Online cancel request should be sent for "noted visit"
    [26] See the Booking Online history tab "Cancelled" selected
    [29] See the Booking Online rebook screen with 2 services
    [29] See the Booking Online rebook line 1 with service "Manicure" and technician "Any Technician"
    [29] See the Booking Online rebook line 2 with service "Pedicure" and technician "Any Technician"
    [29] See the Booking Online rebook line 1 note "Keep this note"
    [29] See the Booking Online rebook line 1 booked for another person
    [32] See the Booking Online rebook line 1 start at the selected time
    [32] See the Booking Online rebook line 2 start right after line 1
    [34] See the Booking Online rebook line 1 removed
    [35] See the Booking Online rebook line 1 numbered 1
    [35] See the Booking Online rebook line 2 numbered 2
    [35] See the Booking Online rebook line 2 start right after line 1
    [36] See the Booking Online success title "Your appointment has been rebooked successfully."
    [36] The Booking Online booking request should contain the services "Manicure, Pedicure"
    [36] The Booking Online booking request line 1 should keep the note "Keep this note" for another person
    [37] See the Booking Online history tab "Upcoming" selected
    [37] See the Booking Online history appointment "rebooked" line 1 note "Keep this note"
    [38] See the Booking Online appointment in the POS appointment book
    [38] See the Booking Online appointment service "Manicure" in the POS
    [38] See the Booking Online appointment service "Pedicure" in the POS
    [39] Do NOT see the Booking Online appointment in the POS appointment book

  # Not now: version 2 of the booking website is not released yet. The owner decided it on 2027-01-01. See AND-90.
  @ONLINE-31 @blocked
  Scenario: Network drops while the deposit is submitted
    An error is shown and the form keeps its data
    Note: It needs the website for online booking next to the app, so Maestro alone could not do it in the old project.

    Before:
    - The online booking page can be reached; the salon is logged in on the POS where the steps use the POS
    - The Booking Online store requires a flat deposit of 20 dollars until 1 visit paid with a deposit
    - The Booking Online network drops when the booking is submitted

    Steps:
    1. Open the Booking Online page
    2. Fill the Booking Online phone with a new virtual number
    3. Fill the Booking Online first name "AutoDeposit"
    4. Fill the Booking Online email "<TEST_EMAIL>"
    5. Choose the Booking Online option "Select Technician"
    6. Select the Booking Online technician "Jerry"
    7. Select the Booking Online service "Gel removal"
    8. Select the Booking Online booking date 19 days from today
    9. Select the first available Booking Online time slot
    10. Click on the "NEXT" button in the Booking Online modal
    11. Click on the "ADD" button in the Booking Online modal
    12. Click on the Booking Online checkout button
    13. Fill the Booking Online deposit card "4111 1111 1111 1111" expiring "12/30" with CVV "123"
    14. Fill the Booking Online billing address "1 Test Street", city "Yonkers", state "NJ", zip "07001"
    15. Click on the "SUBMIT" button on the Booking Online checkout screen

    Data:
    Technician: Jerry

    Expected, with the number of the step:
    [12] See the Booking Online deposit amount "$20.00"
    [15] See a Booking Online checkout error
    [15] The Booking Online booking should be submitted 1 time
    [15] See the Booking Online checkout screen with 1 service
    [15] Should still see the Booking Online deposit card "4111 1111 1111 1111" filled in

  @ONLINE-32 @todo
  Scenario: New customer books one service for Any Technician
    The whole booking of a new customer goes through, from the service to the confirmation

    Before:
    - Online booking of the test store is open

    Steps:
    1. Open the Booking Online page
    2. Click to select a service
    3. Select "MANI & PEDI", then "Manicure"
    4. Click to select a technician
    5. Select "Any Technician"
    6. Add the note "Lorem Ipsum"
    7. Select the next date
    8. Click on the "Next Step" button
    9. Select a time slot
    10. Click on the "Continue" button
    11. Fill a new phone number, the first name "Booking-online" and the last name "Auto"
    12. Click on the "Submit" button
      Note: the test store has a Google Captcha here

    Expected, with the number of the step:
    [1] See "Booking Appointment", the name of the salon and its phone number
    [1] The booking date is today
    [2] See a popup dialog with title "Select Service" and the categories
    [3] See the selected service "Manicure - 20 mins"
    [4] See a popup dialog with title "Select Technician" and the technicians
    [5] See the selected technician "Any Technician"
    [8] See the text "Morning"
    [10] See the text "How do we say hello?"
    [12] See the text "Your appointment has been sent to the "
    [12] See the next day, the chosen time, "Manicure" and "Any Technician"

  @ONLINE-33 @todo
  Scenario: Existing customer books a combo for two technicians
    A known phone number is recognized, and each service of the combo gets a technician

    Before:
    - Online booking of the test store is open
    - A customer with a known phone number exists

    Steps:
    1. Open the Booking Online page
    2. Click to select a service
    3. Select "MANI & PEDI", then "Combo 1"
    4. Select "Any Technician" for the first service
    5. Select "Any Technician" for the last service
    6. Add the note "Lorem Ipsum"
    7. Select the next date
    8. Click on the "Next Step" button
    9. Select a time slot
    10. Click on the "Continue" button
    11. Fill the phone number of the existing customer
    12. Click on the "Submit" button
      Note: the test store has a Google Captcha here

    Expected, with the number of the step:
    [3] See the selected services "Manicure - 20 mins" and "Pedicure - 25 mins"
    [5] See "Any Technician" for both services
    [10] See the text "How do we say hello?"
    [11] See the name of the existing customer
    [12] See the text "Your appointment has been sent to the "
    [12] See the next day, the chosen time, "Manicure", "Pedicure" and "Any Technician" twice

  # Merged from:
  # - ONLINE-34: Ticket shows the amount due after a deposit that is not the default
  # - ONLINE-35: Nothing is due when the deposit equals the price
  # - ONLINE-36: Deposit is higher than the price of the service
  # Not now: our store takes no deposits (2027-01-02). See AND-90.
  @ONLINE-34 @blocked
  Scenario: Booking online: other deposits

    Part ONLINE-34: Ticket shows the amount due after a deposit that is not the default
    The deposit paid online is taken off the ticket on the POS
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Online booking of the test store takes a deposit by test card

    Steps:
    1. Book "Manicure" ($6.00) online for the technician "David" with a deposit of $3.00
    2. Open the POS and navigate to "APPT BOOK"
    3. Open the appointment and click on "Check In"
    4. Click on the "Pay" button
    5. Pay the rest by "Cash" and close the ticket
    6. Open the ticket in CLOSED TICKET
    7. Open "Close Out" in the Daily Task
    8. Reopen the ticket to void it
    9. Delete the appointment

    Expected, with the number of the step:
    [1] See the confirmation with "$3.00" and "(Deposit)"
    [2] See the customer in the appointment book
    [4] See the deposit "$3.00" and the cash price "$3.00"
    [5] See "Change Due" with "CHANGE$0.00"
    [6] See DEPOSIT "$3.00" and "Cash - $3.00" on the receipt
    [7] See the deposit of $3.00 with the last 4 digits of the card
    [9] See the message "Successfully deleted appointment for ...", and the appointment is gone

    Part ONLINE-35: Nothing is due when the deposit equals the price
    The ticket on the POS shows an amount due of zero
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Online booking of the test store takes a deposit by test card

    Steps:
    1. Book "Manicure" ($6.00) online for the technician "Ariana" with a deposit of $6.00
    2. Open the POS and navigate to "APPT BOOK"
    3. Open the appointment and click on "Check In"
    4. Click on the "Pay" button
    5. Click on the "Close Ticket" button without a payment
    6. Open the ticket in CLOSED TICKET
    7. Open "Close Out" in the Daily Task
    8. Reopen the ticket to void it
    9. Delete the appointment

    Expected, with the number of the step:
    [1] See the confirmation with "$6.00" and "(Deposit)"
    [4] See the deposit "$6.00" and the cash price "$0.00"
    [5] The ticket is closed
    [6] See DEPOSIT "$6.00" on the receipt
    [7] See the deposit of $6.00 with the last 4 digits of the card
    [9] See the message "Successfully deleted appointment for ...", and the appointment is gone

    Part ONLINE-36: Deposit is higher than the price of the service
    The ticket on the POS handles the money that is left over
    Note: From an older version of the app (old repo salon-auto). Check first if the feature still exists

    Before:
    - Online booking of the test store takes a deposit by test card

    Steps:
    1. Book "Manicure" ($6.00) online for the technician "Alan" with a deposit of $10.00
    2. Open the POS and navigate to "APPT BOOK"
    3. Open the appointment and click on "Check In"
    4. Click on the "Pay" button
    5. Click on the "Cancel" button and add the "Pedicure" service
    6. Click on the "Pay" button
    7. Pay the rest by "Cash" and close the ticket
    8. Open the ticket in CLOSED TICKET
    9. Open "Close Out" in the Daily Task
    10. Reopen the ticket to void it
    11. Delete the appointment

    Expected, with the number of the step:
    [1] See the confirmation with "$10.00" and "(Deposit)"
    [4] See the deposit "$10.00" and the cash price "($4.00)"
    [6] See the deposit "$10.00", the card price "$0.12/$4.12" and the cash price "$4.00"
    [7] See "Change Due" with "CHANGE$0.00"
    [8] See DEPOSIT "$10.00" and "Cash - $4.00" on the receipt
    [9] See the deposit of $10.00 with the last 4 digits of the card
    [11] See the message "Successfully deleted appointment for ...", and the appointment is gone
