@UC-SCAN-001 @phase_1_scan @manual
Feature: Manual card selection is always available

  @UC-SCAN-001.04 @BR-SCAN-002
  Scenario Outline: Manual selection follows a scan problem
    Given the scan flow has outcome "<outcome>"
    When the caregiver chooses to select a card another way
    Then the manual selection screen opens in no more than two actions
    And the camera is closed
    And existing committed selections remain available

    Examples:
      | outcome             |
      | permission denied   |
      | camera unavailable  |
      | card not recognized |

  @UC-SCAN-001.04 @BR-SCAN-002 @BR-SCAN-004
  Scenario: A manual card passes the same validation
    Given the caregiver chooses a released card manually
    When the card is added
    Then its mapping edition recall and compatibility are validated
    And duplicate rules are applied
    And the selection source is recorded as manual

  @UC-SCAN-001.04 @BR-ENT-001 @BR-ENT-008
  Scenario: Manual selection does not bypass access or recall
    Given a manually listed card is recalled or not available for the current capability
    When the caregiver tries to add it
    Then the card is not added as usable
    And no ownership or entitlement is created
    And no direct paywall is shown on the child play surface
