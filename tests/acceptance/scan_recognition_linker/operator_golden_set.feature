@PHASE_5 @LINKER @OPERATOR @GOLDEN
Feature: Run deterministic governed Linker golden sets

  @UC-LINK-001.06 @BR-LINK-021
  Scenario: Golden run pins the complete compatibility tuple
    Given an authorized reviewer selects a versioned golden set
    And an exact draft, projection, rule, release, recall, runner, and schema tuple
    When the run starts
    Then the immutable run records every pinned version and input fingerprint
    And no mutable alias is used as evidence

  @UC-LINK-001.06 @BR-LINK-021
  Scenario: Repeated complete tuple returns the same ordered outcomes
    Given a completed golden run has an unchanged complete input tuple
    When the exact run is repeated
    Then every case outcome and ordered failure report is identical
    And the same idempotent run evidence may be returned

  @UC-LINK-001.06 @BR-LINK-022
  Scenario: Passing golden set cannot approve a release
    Given every required golden case passes for the exact tuple
    When the result is presented in O-008
    Then it is recorded only as validation evidence
    And approval, publication, activation, rollback, and recall remain unchanged

  @UC-LINK-001.06 @BR-LINK-021 @BR-LINK-022
  Scenario: Golden version mismatch invalidates the run
    Given the selected golden-set digest references a different rule or release version
    When execution is requested
    Then GOLDEN_SET_VERSION_MISMATCH is returned
    And no review eligibility or release state changes

  @UC-LINK-001.06 @BR-LINK-021
  Scenario: Equal eligible candidates fail as a deterministic conflict
    Given a golden case produces multiple equally eligible candidates
    And no released deterministic precedence selects one
    When the run completes
    Then the case is recorded as a conflict
    And no candidate is selected by order, time, randomness, or operator preference
