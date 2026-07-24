@UC-SCAN-001 @phase_1_scan @edition @safety
Feature: Edition recall and compatibility are checked before use

  @UC-SCAN-001.02 @BR-SCAN-004 @BR-ENT-008
  Scenario: Recalled edition is blocked
    Given a public or manual card resolves to a Physical Edition with an applicable recall
    When validation is performed
    Then no usable CardSelection is created
    And the adult receives a calm instruction to stop using the affected card
    And no Linker or episode operation is called

  @UC-SCAN-001.02 @BR-SCAN-004
  Scenario Outline: Non-runtime edition does not pass
    Given a card resolves to an edition with status "<status>"
    When the runtime validates the edition
    Then the edition is not treated as released
    And the card does not become a usable selection

    Examples:
      | status        |
      | DESIGN        |
      | IN_PRODUCTION |
      | SUSPENDED     |
      | RECALLED      |

  @UC-SCAN-001.02 @BR-SCAN-004
  Scenario: Incompatible edition is blocked deterministically
    Given an edition is released but outside the current digital release compatibility bounds
    When the same edition release and policy versions are evaluated
    Then the result is incompatible every time
    And the caregiver can choose another card or follow approved update guidance

  @UC-SCAN-001.02 @BR-SCAN-004 @BR-ENT-008
  Scenario: Stale cache cannot hide a newer recall
    Given a cached mapping says an edition is released
    And a newer authoritative recall projection applies
    When the card is validated
    Then the cached released status is not used to bypass the recall
    And validation fails closed
