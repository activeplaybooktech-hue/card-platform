@PHASE_3 @LINKER @CONTEXTUAL
Feature: Preserve contextual truth and qualifiers

  @UC-LINK-001.02 @BR-LINK-002 @BR-LINK-003
  Scenario: Contextual relation is not presented as an unconditional fact
    Given an explicit released relation whose truth scope requires a qualifier
    When Linker resolves the exact submitted combination
    Then the resolution type is CONTEXTUAL
    And the approved qualifier remains in the result provenance and caregiver presentation
    And the relation is not promoted to FACTUAL

  @UC-LINK-001.03 @BR-LINK-004 @BR-LINK-013
  Scenario: Missing age route does not rewrite contextual truth
    Given a safety-allowed CONTEXTUAL relation
    And no compatible released presentation exists for the authorized age and mode
    When Linker composes the ResolutionResult
    Then the semantic outcome remains CONTEXTUAL
    And a separate routing or content-availability outcome blocks play
    And no runtime generation creates a replacement

  @UC-LINK-001.02 @BR-LINK-008 @BR-LINK-012
  Scenario: Context is not inferred from child profiling
    Given the released relation needs a context not present in the submitted selection
    When Linker evaluates the combination
    Then Linker does not infer the missing context from child history or free text
    And the result is deterministic under the released relation rules
