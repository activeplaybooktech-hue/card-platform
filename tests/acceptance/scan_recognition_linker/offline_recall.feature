@PHASE_4 @OFFLINE @RECALL
Feature: Apply offline recall with exact scope and approved severity

  @UC-SCAN-001.05 @UC-LINK-001.05 @BR-LINK-016 @BR-RECALL-001
  Scenario: Highest trusted observed recall wins cached allow
    Given the active pack, mapping, and Offline License allow an affected card
    And the device has observed a newer trusted exact-scope recall
    When a new offline resolution is requested
    Then the recall blocks the affected selection or result
    And cached allow, active pointer, and present bytes cannot override it

  @UC-SCAN-001.05 @BR-RECALL-002 @BR-LINK-016
  Scenario: Recall blocks only the exact affected scope
    Given one edition in the active generation is recalled
    And another selected edition is outside the recall scope
    When local validation evaluates both cards
    Then the affected edition is blocked
    And the unrelated edition remains independently evaluable

  @UC-LINK-001.05 @BR-LINK-016 @BR-LINK-019 @BR-OFFRUN-006
  Scenario: Reconnect reconciliation precedes a new affected start
    Given the device was offline with an older recall projection
    When it reconnects and observes a newer trusted recall version
    Then the new version is applied before a new affected resolution or play start
    And any acknowledgement is idempotent

  @UC-LINK-001.05 @BR-RECALL-004 @BR-OFFRUN-008
  Scenario Outline: Active Session delegates the approved recall action
    Given a Session Content Lease is active
    And a recall with severity <severity> is observed
    When the affected Session applies the safety decision
    Then behavior is <expected_action>
    And Linker does not independently implement SCREEN_HANDOFF

    Examples:
      | severity                  | expected_action                                      |
      | CRITICAL_IMMEDIATE        | an immediate child-safe stop through Play Session   |
      | HIGH_SAFE_BOUNDARY        | progress only to the next approved safe boundary    |
      | STANDARD_BLOCK_NEXT_START | preserve the pinned Session and block the next start |

  @UC-LINK-001.05 @BR-LINK-016 @BR-RECALL-001
  Scenario: Offline UI does not claim globally current recall status
    Given the device is disconnected
    And no numeric freshness policy has been approved
    When local recall evidence is evaluated
    Then runtime uses the highest trusted version already observed
    And it does not claim that no newer recall exists
    And ODG-OFF-002 remains unresolved
