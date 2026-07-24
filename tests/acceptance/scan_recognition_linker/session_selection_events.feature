@UC-SCAN-001 @phase_2_card_selection @session_events
Feature: Session selection submission is atomic and auditable

  @UC-SCAN-001.03 @BR-SEL-001 @BR-SEL-005
  Scenario: Exact selection version transitions the Session once
    Given an authorized Session is in card selection
    And the exact draft version passes edition count order and approved grammar checks
    When the caregiver submits that version
    Then an immutable submitted snapshot is locked
    And the Session transitions to card recognition
    And one CardSelectionSubmitted event is appended with set Session profile and validation provenance

  @UC-SCAN-001.03 @BR-SEL-005
  Scenario: Identical submit replay is idempotent
    Given a selection submission committed with an idempotency key and fingerprint
    When the same actor target key and fingerprint are retried
    Then the original submission and Session outcome are returned
    And no second Session transition or CardSelectionSubmitted event is produced

  @UC-SCAN-001.03 @BR-SEL-001 @BR-SEL-005
  Scenario: Edit and submit race has one winner
    Given a caregiver submits one set version while another mutation targets that draft
    When the operations race
    Then either the exact submitted version commits or the edit advances the draft
    But no mixed snapshot or partial Session transition is committed
    And the losing operation receives current authorized versions

  @UC-SCAN-001.03 @BR-SEL-005
  Scenario: Audit or outbox failure rolls back submission
    Given the selection and Session guards pass
    But mandatory audit or outbox cannot commit
    When submission is attempted
    Then the Session remains in card selection
    And no immutable success submission or success event is visible

  @UC-SCAN-001.03 @BR-SEL-005
  Scenario: Existing CARD_RECOGNIZED is not submission proof
    Given the current session event schema contains CARD_RECOGNIZED
    But it has no selection-set version order source constraint or submission provenance
    When a consumer needs proof that card selection was submitted
    Then CARD_RECOGNIZED alone is insufficient
    And the contract remains blocked until a versioned selection event is published
