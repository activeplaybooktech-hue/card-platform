@UC-SCAN-001 @phase_1_scan @public_card_resolution
Feature: Public card recognition remains identification only

  @UC-SCAN-001.02 @BR-SCAN-004 @BR-ENT-001
  Scenario: A known public card resolves through edition validation
    Given a candidate matches a published public-card mapping
    And its edition is released compatible and not recalled
    When the candidate is validated
    Then the result contains an opaque PhysicalCardID and versioned edition provenance
    And it may proceed to the duplicate and selection guard
    But no ownership or entitlement is created

  @UC-SCAN-001.02 @BR-SCAN-P1-001 @BR-ENT-001
  Scenario: A decoder candidate is not accepted as domain truth
    Given the local decoder reports a candidate
    And the authoritative mapping is unknown or ambiguous
    When validation completes
    Then no usable selection is created
    And the caregiver can retry or choose manually
    And no ownership or entitlement endpoint is called

  @UC-SCAN-001.02 @BR-SCAN-004 @BR-OBS-002
  Scenario: Public mapping response is requester safe
    Given a public identifier is resolved in an authorized runtime context
    When the safe projection is returned
    Then it does not contain an activation secret claimant Household or ownership fact
    And logs do not contain the full public identifier
