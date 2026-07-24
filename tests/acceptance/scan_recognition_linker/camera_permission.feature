@UC-SCAN-001 @phase_1_scan @privacy
Feature: Camera permission does not block card selection

  @UC-SCAN-001.01 @BR-SCAN-001 @BR-SCAN-002
  Scenario: Caregiver grants camera permission at the moment of use
    Given an authorized caregiver is on the scan screen
    And camera permission has not been decided
    When the caregiver chooses to start scanning
    Then the screen explains why the camera is used before the operating-system prompt
    And granting permission opens only one foreground scanner instance
    And no frame is stored or uploaded

  @UC-SCAN-001.01 @BR-SCAN-001 @BR-SCAN-002
  Scenario: Caregiver denies camera permission
    Given an authorized caregiver is on the scan screen
    When the operating system denies camera permission
    Then the camera remains closed
    And the screen states that no image was saved
    And manual card selection is reachable in no more than two actions

  @UC-SCAN-001.01 @BR-SCAN-002
  Scenario: Caregiver chooses manual selection before the permission prompt
    Given camera permission has not been requested
    When the caregiver chooses to select a card another way
    Then the operating-system camera prompt is not opened
    And the manual card selection screen is shown
