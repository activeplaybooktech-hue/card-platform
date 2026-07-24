@PHASE_3 @LINKER @SAFETY
Feature: Safety decisions precede routing and cannot be overridden

  @UC-LINK-001.02 @BR-LINK-006 @BR-LINK-010 @BR-ENT-008
  Scenario: Safety is evaluated before age routing
    Given a submitted combination matches a released blocking safety rule
    And an otherwise eligible age and mode route exists
    When Linker evaluates the combination
    Then the resolution type is SAFETY_BLOCKED
    And age or mode routing cannot select an episode
    And the result contains an approved safe action

  @UC-LINK-001.02 @BR-LINK-006 @BR-LINK-010
  Scenario: Client safety override is denied
    Given Linker has produced SAFETY_BLOCKED
    When a client submits an allow flag, alternate age band, or playable episode
    Then the server keeps SAFETY_BLOCKED
    And no episode or Play Session start is authorized
    And the bypass attempt is audited with requester-safe detail

  @UC-LINK-001.04 @BR-LINK-006 @BR-LINK-012
  Scenario: Safety result and Session transition commit atomically
    Given a provenance-complete SAFETY_BLOCKED result candidate
    When mandatory audit or outbox persistence fails
    Then no ResolutionResult success or CardCombinationResolved event commits
    And the Session does not enter COMBINATION_RESOLVED
