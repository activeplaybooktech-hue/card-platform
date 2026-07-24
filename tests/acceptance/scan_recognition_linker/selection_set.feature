@UC-SCAN-001 @phase_1_scan @selection_set
Feature: CardSelectionSet mutations are versioned and retry safe

  @UC-SCAN-001.03 @BR-SCAN-P1-003 @BR-SCAN-004
  Scenario: A validated card is added atomically
    Given an authorized caregiver has the current CardSelectionSet version
    And a card passed mapping edition recall and compatibility validation
    When an add command is committed
    Then the selection and monotonic set version are committed together
    And mandatory idempotency audit and outbox effects are atomic if applicable
    And the selection does not contain an ownership or entitlement assertion

  @UC-SCAN-001.03 @BR-SCAN-P1-003
  Scenario: Identical command retry returns the same outcome
    Given an add command has committed with an idempotency key and intent fingerprint
    When the same actor target key and fingerprint are retried
    Then the original committed outcome is returned
    And no second selection event or version increment is created

  @UC-SCAN-001.03 @BR-SCAN-P1-003
  Scenario: Stale version cannot overwrite a newer selection set
    Given another mutation has advanced the CardSelectionSet version
    When a caregiver submits a command with the stale expected version
    Then the command has no side effect
    And the current safe version is returned for review and explicit retry

  @UC-SCAN-001.03 @BR-SEL-002
  Scenario: Reorder is an explicit versioned mutation
    Given an editable set contains multiple active validated selections
    And the caregiver has the current set version
    When the caregiver submits a complete unique order of those selection IDs
    Then one new draft version stores that deterministic order
    And item source and validation provenance do not change

  @UC-SCAN-001.03 @BR-SEL-001 @BR-SEL-005
  Scenario: Submitted version cannot be edited in place
    Given an exact CardSelectionSet version has been submitted
    When a later approved return-to-selection flow changes the cards
    Then the submitted snapshot remains immutable
    And the change creates a newer draft lineage/version
    And downstream consumers cannot mistake the draft for the submitted version
