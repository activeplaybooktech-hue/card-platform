@PHASE_3 @LINKER @UNRESOLVED
Feature: Handle combinations without a released relation safely

  @UC-LINK-001.02 @BR-LINK-001 @BR-LINK-007
  Scenario: Missing explicit released relation returns unresolved
    Given a compatible released projection contains no explicit relation for the combination
    When Linker resolves the submitted selection
    Then the resolution type is UNRESOLVED
    And no vector similarity, runtime model, or generated episode is invoked

  @UC-LINK-001.03 @BR-LINK-007 @BR-LINK-013
  Scenario: Unresolved returns only an approved caregiver fallback
    Given an UNRESOLVED semantic outcome
    And an approved fallback exists in the compatible release
    When the ResolutionResult is composed
    Then the result references the exact approved fallback version
    And the user may change cards or stop without a wrong-answer message

  @UC-LINK-001.04 @BR-LINK-007 @BR-LINK-012 @BR-OBS-002
  Scenario: Unresolved audit preserves provenance without child data
    Given an UNRESOLVED result is persisted for an authorized Session
    When audit and CardCombinationResolved are committed
    Then they reference the selection, projection, rule, release, and fallback versions
    And they contain no camera frame, raw public code, or raw child data
