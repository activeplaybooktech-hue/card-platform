@UC-SCAN-001 @phase_1_scan @hybrid
Feature: Camera and manual sources share one validation boundary

  @UC-SCAN-001.03 @UC-SCAN-001.04 @BR-SCAN-P1-002 @BR-SCAN-003
  Scenario: Manual selection is added beside a camera selection
    Given one validated camera selection is active
    When the caregiver adds a different validated card manually
    Then both selections appear once in the same ordered CardSelectionSet
    And each selection keeps its source provenance
    And the aggregate source category is derived as hybrid
    And source does not change ownership entitlement or safety behavior

  @UC-SCAN-001.03 @UC-SCAN-001.04 @BR-SCAN-003
  Scenario: Same card from two sources is deduplicated
    Given a validated camera selection is active
    When the caregiver chooses the same PhysicalCardID manually
    Then no second active selection is created
    And the interface calmly reports that the card is already selected

  @UC-SCAN-001.04 @BR-SCAN-002
  Scenario: Returning to scan does not auto-open the camera
    Given the caregiver has made a manual selection
    When the caregiver returns to the scan screen
    Then the committed selection remains visible
    And the camera opens only after an explicit action and valid permission

  @UC-SCAN-001.03 @UC-SCAN-001.04 @BR-SEL-002 @BR-SEL-003
  Scenario: Reordering a hybrid set preserves item provenance
    Given a draft contains camera manual and digital-library selections
    When the caregiver reorders the complete active set
    Then the new draft version stores the requested deterministic order
    And every item keeps its original item source
    And no item source is rewritten as hybrid

  @UC-SCAN-001.03 @UC-SCAN-001.04 @BR-SEL-003 @BR-SEL-005
  Scenario: Hybrid submission records source without changing meaning
    Given a validated hybrid set passes the approved constraints
    When the caregiver submits the exact set version
    Then the immutable submission records item sources and derived aggregate source
    And the source categories do not grant ownership entitlement or semantic truth
