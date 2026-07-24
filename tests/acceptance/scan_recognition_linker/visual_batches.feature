@PHASE_6 @VISUAL @SCAN @LINKER @OPERATOR
Feature: Visual review candidates preserve Scan, Linker, Play Session and Operator boundaries

  @BATCH_A @UC-SCAN-001.01 @UC-SCAN-001.04 @BR-SCAN-001 @BR-SCAN-002
  Scenario: Scan surfaces preserve privacy and a manual path
    Given a caregiver opens a deterministic Scan review candidate
    When the camera permission, recognized, or recoverable state is shown
    Then the copy never claims that a camera frame is stored or that scanning grants ownership
    And manual card selection remains visible without a child paywall

  @BATCH_B @UC-LINK-001.02 @UC-LINK-001.03 @BR-LINK-002 @BR-LINK-004 @BR-LINK-005
  Scenario: Linker results distinguish reality without deciding an open confirmation policy
    Given a deterministic factual, contextual, or imaginary result candidate
    When the result is rendered
    Then everyday visible text distinguishes the applicable reality meaning
    And the imaginary result has no direct play action while confirmation policy is unapproved
    And no episode or activity starts automatically

  @BATCH_C @UC-LINK-001.02 @UC-LINK-001.05 @BR-LINK-006 @BR-LINK-014 @BR-ENT-008
  Scenario: Safety recall and offline states fail safely
    Given a deterministic safety, recall, entitlement, or offline review candidate
    When trustworthy compatible data is missing or use is blocked
    Then no play action bypasses the blocking outcome
    And the copy offers a safe exit without a direct child paywall

  @BATCH_D @UC-LINK-001.06 @BR-LINK-020 @BR-LINK-022 @BR-LINK-026 @BR-LINK-027
  Scenario: Operator evidence never impersonates approval or recall authority
    Given an authorized operator views relation, golden, unresolved, comparison, or recall-impact evidence
    When a deterministic Operator review candidate is rendered
    Then validation is described as evidence rather than approval or publication
    And recall decisions remain with the governed safety workflow
