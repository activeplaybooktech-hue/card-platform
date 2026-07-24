@UC-SCAN-001 @phase_1_scan @camera_lifecycle
Feature: Scanner lifecycle releases private sensor data

  @UC-SCAN-001.01 @BR-SCAN-001 @BR-SCAN-P1-004
  Scenario: Leaving the scan screen closes capture
    Given the scanner is active in the foreground
    When the caregiver leaves the scan screen
    Then capture is stopped
    And volatile frame buffers are discarded
    And a late decoder callback cannot create a candidate or selection

  @UC-SCAN-001.01 @BR-SCAN-001 @BR-SCAN-P1-004
  Scenario: Backgrounding the app closes capture
    Given the scanner is active
    When the app moves to the background
    Then the scanner enters closing and then closed
    And capture does not continue in the background
    And reopening the app does not restart capture without an explicit action

  @UC-SCAN-001.01 @BR-SCAN-001
  Scenario: Repeated close callbacks are idempotent
    Given the scanner is closing
    When multiple lifecycle close callbacks arrive
    Then one closed outcome is observed
    And the camera is not reopened
    And no duplicate lifecycle side effect is produced
