@P0 @PHASE_3 @LINKER @MULTI_TOPIC
Feature: Linker rules remain topic-agnostic
  The examples map to synthetic cases in fixtures/linker_multi_topic_p0.csv and do not represent released product content.

  @UC-LINK-001.01 @UC-LINK-001.02 @BR-LINK-001 @BR-LINK-008 @BR-LINK-012
  Scenario Outline: Exact released-test tuple is evaluated consistently across topic families
    Given synthetic P0 case "<case_id>" for "<topic_family>"
    And the released-test relation metadata is "<relation_kind>"
    When the deterministic Linker test harness evaluates the exact released-test fixture versions
    Then the result is "<expected_resolution>"
    And the result uses the same normalization, compatibility, and provenance rules
    And no topic name is hard-coded in runtime decision logic

    Examples:
      | case_id   | topic_family          | relation_kind    | expected_resolution |
      | MT-P0-001 | plant development     | CONDITION        | CONTEXTUAL           |
      | MT-P0-002 | early mathematics     | QUANTITY_RELATION | FACTUAL              |
      | MT-P0-003 | self-care routine     | SEQUENCE         | CONTEXTUAL           |
      | MT-P0-004 | social turn-taking    | SOCIAL_CONTEXT   | CONTEXTUAL           |
      | MT-P0-005 | weather observation   | OBSERVATION      | FACTUAL              |
      | MT-P0-006 | imaginary storytelling | STORY            | IMAGINARY            |
      | MT-P0-009 | animal life cycle     | PROCESS          | CONTEXTUAL           |
      | MT-P0-010 | music dynamics        | QUALIFIER        | CONTEXTUAL           |

  @UC-LINK-001.02 @BR-LINK-001 @BR-LINK-007
  Scenario: Unknown cross-topic combination remains unresolved
    Given synthetic P0 case "MT-P0-007" has no explicit released-test relation
    When Linker evaluates the combination
    Then the resolution type is UNRESOLVED
    And no generated relation or topic-specific fallback is invented

  @UC-LINK-001.02 @BR-LINK-006 @BR-LINK-010
  Scenario: Safety remains first across topic families
    Given synthetic P0 case "MT-P0-008" matches a released safety rule
    When Linker evaluates safety and routing
    Then the resolution type is SAFETY_BLOCKED
    And age or mode routing cannot replace the safety outcome

  @UC-LINK-001.03 @BR-LINK-004 @BR-LINK-013
  Scenario: Relation kinds do not change the production resolution enum
    Given CONDITION, PROCESS, SEQUENCE, and STORY are fixture relation metadata
    When multi-topic fixtures are validated
    Then they remain relation-kind metadata
    And the production ResolutionType baseline is unchanged
