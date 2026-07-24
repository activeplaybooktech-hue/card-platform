@UC-SCAN-001 @phase_1_scan @privacy @negative
Feature: Scan data is minimized and never grants rights

  @UC-SCAN-001.01 @BR-SCAN-001 @BR-OBS-002
  Scenario: Camera frame is absent from persistent and network surfaces
    Given the caregiver scans both a recognized and an unrecognized card
    When the scan flow finishes
    Then no camera frame crop or thumbnail exists in application storage cache logs telemetry or network requests
    And only approved outcome categories may be observed

  @UC-SCAN-001.01 @BR-SCAN-001
  Scenario: Camera permission is not diagnostic consent
    Given an adult has granted camera permission
    When recognition fails
    Then the app does not upload a frame for diagnostics
    And no diagnostic consent is inferred
    And manual selection remains available

  @UC-SCAN-001.02 @BR-ENT-001
  Scenario: A copied public identifier cannot claim ownership
    Given a person has copied a public identifier from a card
    When the identifier is resolved by the scan flow
    Then the flow may identify only the released card and edition projection
    And it creates no OwnershipRight HouseholdAccessGrant or Effective Entitlement
    And a private activation flow is still independently required where applicable

  @UC-SCAN-001.01 @BR-SCAN-001 @BR-OBS-002
  Scenario: Child profile cannot consent to diagnostic media
    Given the current play context references a ChildProfile
    When a diagnostic-media action is attempted without a separate authorized adult flow
    Then the action is denied
    And no media is retained or uploaded
