@PHASE_3 @LINKER @OPERATOR
Feature: Govern relation and Linker data through human release controls

  @UC-LINK-001.01 @BR-LINK-001 @BR-LINK-011
  Scenario: Released relation is immutable
    Given an authorized operator opens a released relation in O-008
    When the operator proposes a semantic, truth, safety, or routing change
    Then a new draft version is required
    And the released projection remains unchanged

  @UC-LINK-001.02 @BR-LINK-003 @BR-LINK-011
  Scenario: Similarity suggestion cannot approve truth
    Given an operator tool shows a vector or AI-generated relation candidate
    When the candidate has not passed required human review and release gates
    Then it is clearly a proposal
    And runtime does not include it in an eligible relation projection

  @UC-LINK-001.02 @BR-LINK-010 @BR-LINK-011
  Scenario: Safety and development review remain separate from publish
    Given a relation draft includes truth, safety, and age-mode data
    When an authorized reviewer validates only their assigned area
    Then the review does not publish the relation
    And release publication still requires the governed human release workflow

  @UC-LINK-001.04 @BR-LINK-008 @BR-LINK-012
  Scenario: Golden-set execution records exact rule and release versions
    Given an authorized reviewer runs a deterministic synthetic golden set
    When validation completes
    Then each result records the projection, rule, routing, safety, and release versions
    And the test run does not create production content or approve a release

  @UC-LINK-001.01 @BR-LINK-001 @BR-LINK-003
  Scenario: AI Agent cannot approve or publish relation data
    Given an AI Agent has proposed a relation candidate
    When it attempts to approve or publish the candidate
    Then authorization is denied
    And the attempt is audited
