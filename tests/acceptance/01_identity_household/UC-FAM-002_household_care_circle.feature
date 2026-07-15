@baseline_IDENTITY-HOUSEHOLD-1.0 @UC-FAM-002
Feature: Household care circle

  Scenario: Household creation is delivered twice
    Given an authorized adult has no committed result for the command
    When identical create-household commands use the same Idempotency-Key
    Then exactly one household and one initial owner membership are committed
    And exactly one audit and outbox event lineage exists

  Scenario: Accept and revoke race on a one-time invitation
    Given an active one-time invitation
    When acceptance and revocation execute concurrently
    Then exactly one terminal invitation transition wins
    And membership exists only when ACCEPTED is the committed transition
    And the losing command returns a deterministic conflict

  Scenario: Two administrators update one membership version
    Given two authorized commands read the same membership version
    When both submit different role or scope changes
    Then only one update commits
    And the other returns STALE_RESOURCE_VERSION without partial authorization change

  Scenario: Removing the last owner is denied
    Given a household has one active owner
    When a command attempts to revoke or demote that owner without an approved succession transition
    Then the command is denied with FAMILY_LAST_OWNER_REQUIRED
    And the household remains controllable

  Scenario Outline: Child profile rejects data outside the allowlist
    Given an authorized adult creates or edits a child profile
    When the payload includes <field>
    Then the backend rejects the field
    And telemetry and audit do not contain its raw value

    Examples:
      | field              |
      | exact_date_of_birth|
      | child_credential   |
      | photo              |
      | voice              |
      | free_text          |

  Scenario: Member limit copy does not invent commerce behaviour
    Given OD-004 remains open
    When FAMILY_MEMBER_LIMIT is shown
    Then the recovery does not promise an upgrade path
    And the affected CTA remains marked OWNER DECISION REQUIRED

