@PHASE_5 @LINKER @OPERATOR
Feature: Edit relation drafts without bypassing release governance

  @UC-LINK-001.06 @BR-LINK-020 @BR-LINK-028
  Scenario: Released relation remains immutable
    Given an authorized operator opens a released relation version
    When the operator proposes a change
    Then a new draft lineage is created with an exact parent version
    And the released projection remains unchanged

  @UC-LINK-001.06 @BR-LINK-020 @BR-LINK-022
  Scenario: Validation does not publish a draft
    Given an exact relation draft passes all available validation
    When the valid result is recorded
    Then only validation evidence and review eligibility may change
    And no runtime projection, approval, or publication changes

  @UC-LINK-001.06 @BR-LINK-028
  Scenario: Stale draft save cannot overwrite a newer version
    Given two authorized editors loaded the same draft version
    And one editor has already committed a new version
    When the other editor saves with the stale expected version
    Then RELATION_DRAFT_VERSION_CONFLICT is returned
    And no field from the newer version is overwritten

  @UC-LINK-001.06 @BR-LINK-027
  Scenario: AI Agent cannot approve or publish a relation
    Given an AI Agent proposed and evaluated a relation candidate
    When the Agent attempts approval or publication
    Then AGENT_APPROVAL_FORBIDDEN is returned
    And the attempt is denied and audited

  @UC-LINK-001.06 @BR-LINK-020 @BR-LINK-028
  Scenario: Governed source change invalidates prior evidence
    Given a valid draft has recorded review evidence
    When a governed source or parent version changes
    Then a new draft version is created
    And dependent validation and review evidence is invalidated
