@PHASE_5 @LINKER @OPERATOR @COMPARE
Feature: Compare exact Linker rule and release tuples

  @UC-LINK-001.06 @BR-LINK-025
  Scenario: Complete comparison pins both sides
    Given an authorized operator selects two exact rule, projection, and release tuples
    When comparison completes
    Then the result records both approval, golden, recall, and compatibility contexts
    And fields are classified as added, removed, changed, unchanged, or unknown

  @UC-LINK-001.06 @BR-LINK-025
  Scenario: Missing evidence is not treated as equality
    Given one comparison side lacks required approval or recall evidence
    When the comparison is requested
    Then RULE_RELEASE_COMPARE_INCOMPLETE is returned
    And the missing fields remain explicitly unknown

  @UC-LINK-001.06 @BR-LINK-025
  Scenario: Comparison cannot select an active release
    Given a complete read-only comparison shows differences
    When the operator reviews the result in O-008
    Then no publish, activation, rollback, or routing command is available from the comparison
    And the active release remains unchanged

  @UC-LINK-001.06 @BR-LINK-025 @BR-LINK-027
  Scenario: Restricted comparison evidence is permission filtered
    Given an operator may view release metadata but not restricted safety evidence
    When the comparison is loaded
    Then restricted detail is omitted or represented as unavailable
    And backend authorization is audited without exposing the hidden content

  @UC-LINK-001.06 @BR-LINK-025
  Scenario: New recall version makes a cached comparison stale
    Given a comparison was complete for an earlier recall version
    When a newer trusted applicable recall version is observed
    Then the prior comparison is marked stale for the affected scope
    And it cannot support a current safety or release conclusion
