@UC-SCAN-001 @phase_2_card_selection @selection_limit
Feature: Selection count uses an approved versioned constraint profile

  @UC-SCAN-001.03 @BR-SEL-004
  Scenario: Empty set cannot be submitted
    Given an authorized Session is in card selection
    And the current CardSelectionSet has no active selections
    When the caregiver submits the set
    Then the Session remains in card selection
    And no success selection event is emitted
    And the caregiver is asked to choose at least one card

  @UC-SCAN-001.03 @BR-SEL-004
  Scenario: Open OD-024 provides no numeric default
    Given no Owner-approved maximum-by-age constraint profile exists
    And the current resolve schema contains a maximum-items constant
    When a production submission requires maximum-card validation
    Then the schema constant is not treated as Product approval
    And the submission is blocked without inventing a maximum

  @UC-SCAN-001.03 @BR-SEL-004
  Scenario: Approved maximum is evaluated from the exact profile
    Given an approved released constraint profile exists for the Session age context
    And the draft count exceeds that profile maximum
    When the caregiver submits the exact draft version
    Then the Session remains in card selection
    And the draft is preserved for removing cards and explicit resubmission
    And telemetry records only a count bucket and profile version

  @UC-SCAN-001.03 @BR-SCAN-004 @BR-SEL-004
  Scenario: Safety block is evaluated before age-count routing
    Given one selected card has a newly applicable recall
    And the draft count would also require age-profile validation
    When submission is evaluated
    Then the recalled card is blocked first
    And no count result can make the recalled card usable
