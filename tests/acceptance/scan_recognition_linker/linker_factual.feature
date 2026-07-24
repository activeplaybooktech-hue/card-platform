@PHASE_3 @LINKER @FACTUAL
Feature: Resolve an explicit released factual relation

  @UC-LINK-001.01 @UC-LINK-001.02 @BR-LINK-001 @BR-LINK-003
  Scenario: Runtime uses an explicit relation from the compatible released projection
    Given an immutable submitted selection with a deterministic combination signature
    And one compatible factual relation is explicit in the active released projection
    When Linker resolves the combination
    Then the resolution type is FACTUAL
    And the result references the exact relation, projection, rule, and release versions
    And no vector similarity or generated text decides the result

  @UC-LINK-001.03 @BR-LINK-004 @BR-LINK-013
  Scenario: Age routing preserves the factual truth scope
    Given a safety-allowed released factual relation
    And an approved age and learning-mode route is available
    When Linker selects the released presentation variant
    Then the semantic result remains FACTUAL
    And the route cannot broaden or change the relation truth scope

  @UC-LINK-001.04 @BR-LINK-008 @BR-LINK-012
  Scenario: Same factual input tuple replays the same result
    Given a complete deterministic input and release-version tuple
    When the same resolution command is replayed with the same intent
    Then the same ResolutionResult identity and released references are returned
    And no second CardCombinationResolved business event is created
