@PHASE_3 @LINKER @VERSIONING @DETERMINISM
Feature: Resolve against one coherent version tuple

  @UC-LINK-001.01 @BR-LINK-001 @BR-LINK-011
  Scenario: Draft relation projection is rejected
    Given a client or operator supplies a draft relation projection
    When runtime resolution attempts to load it
    Then the projection is ineligible
    And no semantic result or success event is produced

  @UC-LINK-001.01 @BR-LINK-008 @BR-LINK-011
  Scenario: Release mismatch cannot be ignored
    Given the relation projection and Linker rule set are incompatible with the active release
    When Linker validates the compatibility tuple
    Then LINKER_RELEASE_MISMATCH is returned
    And the client cannot continue by suppressing the mismatch

  @UC-LINK-001.01 @UC-LINK-001.04 @BR-LINK-008 @BR-LINK-012
  Scenario: Equally eligible candidates without deterministic precedence fail closed
    Given two released candidates remain equally eligible for the exact input tuple
    And no released tie-break profile or approved diversity seed selects one
    When Linker resolves the combination
    Then LINKER_RESOLUTION_CONFLICT is returned
    And database order, current time, or randomness does not choose a result

  @UC-LINK-001.04 @BR-LINK-008 @BR-LINK-012
  Scenario: Replay after ambiguous timeout returns the committed result
    Given the original resolution transaction committed but the client timed out
    When the client replays the same command with the same idempotency key and fingerprint
    Then the original ResolutionResult is returned
    And no duplicate Session transition, audit effect, or domain event occurs

  @UC-LINK-001.04 @BR-LINK-012 @BR-OBS-002
  Scenario: CardCombinationResolved requires reproducible provenance
    Given a ResolutionResult is ready to commit
    When its provenance lacks a required selection, rule, projection, release, or audit reference
    Then the success transaction fails closed
    And CardCombinationResolved is not emitted
