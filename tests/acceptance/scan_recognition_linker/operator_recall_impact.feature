@PHASE_5 @LINKER @OPERATOR @RECALL
Feature: Assess Linker recall impact without taking recall authority

  @UC-LINK-001.06 @BR-LINK-026
  Scenario: Recall impact preserves exact scope
    Given a trusted recall targets an exact relation, rule, release, pack, edition, asset, or content scope
    When an authorized impact assessment completes
    Then affected and unaffected dependencies are reported separately
    And unaffected resources are not blocked by broad inference

  @UC-LINK-001.06 @BR-LINK-026
  Scenario: Unknown dependency blocks an impact conclusion
    Given one required dependency cannot be verified for the trusted recall version
    When O-008 assesses impact
    Then RECALL_IMPACT_INCOMPLETE is returned
    And no safe, publish, rollback, or recall-clear conclusion is produced

  @UC-LINK-001.06 @BR-LINK-026 @BR-LINK-027
  Scenario: Relation Editor cannot issue or clear recall
    Given an authorized relation editor views a complete recall impact
    When the editor attempts to issue, broaden, narrow, clear, or supersede recall
    Then backend authorization denies the command
    And the trusted recall state remains unchanged

  @UC-LINK-001.06 @BR-LINK-026
  Scenario: Impact analysis hands action to governed workflows
    Given a complete assessment identifies affected released resources
    When the operator selects the approved next step
    Then O-008 hands off evidence to the authorized incident or release workflow
    And O-008 does not choose active-session severity or SCREEN_HANDOFF

  @UC-LINK-001.06 @BR-LINK-026 @BR-LINK-022
  Scenario: Corrected draft cannot override an active recall
    Given a recall affects the currently released relation
    And a corrected draft passes validation and golden tests
    When the draft is viewed in O-008
    Then the recall and active runtime block remain in force
    And only a separately governed compatible publication can change future runtime behavior
