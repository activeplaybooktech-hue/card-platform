@documentation @offline @operator
Feature: Operator offline pack build and distribution

  Background:
    Given operators use backend-enforced permissions and separation of duties

  Scenario: Only a Published Release can start a build
    Given the selected release is draft or merely approved
    When a pack build is requested
    Then the command is denied
    And no distributable manifest is created

  Scenario: Build freezes exact inputs
    Given an exact Published Release and released asset groups
    When the build starts
    Then its input digest and versions are frozen
    And later source changes require a new pack build version

  Scenario: Validation failure blocks review approval
    Given manifest, asset or compatibility validation fails
    When the candidate is submitted
    Then it cannot become READY_FOR_REVIEW or APPROVED
    And the failure report is auditable

  Scenario: Builder cannot approve own candidate
    Given an operator created or changed the candidate
    When the same actor attempts distribution approval
    Then the command is denied by separation of duties

  Scenario: Agent cannot approve or publish
    Given an Agent built or evaluated a candidate
    When it attempts approval, publish, revoke or recall
    Then every command is denied and audited

  Scenario: Approval binds an exact candidate digest
    Given an independent human approved candidate digest A
    And the candidate changes to digest B
    When publish is attempted
    Then the approval does not apply to B
    And a new review is required

  Scenario: Canary failure halts distribution
    Given approved rollout stop criteria are exceeded
    When telemetry is evaluated
    Then distribution is halted or paused by authorized policy
    And no unapproved automatic content mutation occurs

  Scenario: Rebuild preserves semantic provenance
    Given a technical rebuild uses the same semantic Published Release
    When the new pack is built
    Then it has a new build/version and provenance
    And it does not overwrite the prior published manifest
