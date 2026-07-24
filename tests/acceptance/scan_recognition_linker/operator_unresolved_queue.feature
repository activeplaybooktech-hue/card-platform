@PHASE_5 @LINKER @OPERATOR @UNRESOLVED
Feature: Investigate unresolved combinations through a minimized queue

  @UC-LINK-001.06 @BR-LINK-023
  Scenario: Queue projection excludes child and Household data
    Given an authorized operator opens an unresolved work item
    When the Linker-specific projection is returned
    Then it contains only minimized signature, version, aggregate, assignment, and audit references
    And it excludes child, Household, camera, activation, license, and unrestricted Session data

  @UC-LINK-001.06 @BR-LINK-024
  Scenario: Queue observation cannot create relation truth
    Given an unresolved item has repeated authorized observations
    When the item becomes visible to an operator
    Then no relation draft or released relation is created automatically
    And runtime continues to use only a compatible published projection

  @UC-LINK-001.06 @BR-LINK-024 @BR-LINK-028
  Scenario: Linking a draft does not resolve the queue item
    Given an assigned operator has a current unresolved item and draft version
    When the operator links the item to the draft
    Then the link commits with expected versions, idempotency, correlation, and audit
    And the item is not marked semantically resolved

  @UC-LINK-001.06 @BR-LINK-020 @BR-LINK-024
  Scenario: Compatible published release resolves the queue projection
    Given an unresolved item is linked to a valid relation draft
    When a compatible immutable release containing the approved relation is published
    Then the queue projection may observe RESOLVED_BY_PUBLISHED_RELEASE
    And the editor action or prior validation alone did not close it

  @UC-LINK-001.06 @BR-LINK-023 @BR-LINK-024
  Scenario: Queue cannot rank work by child identity
    Given unresolved observations originate from multiple authorized runtime contexts
    When a queue projection is built
    Then no child or Household identity is used for ranking or deduplication
    And priority, threshold, SLA, and closure remain blocked until Owner approval
