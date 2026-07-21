@UC-SEC-001 @security @baseline_IH-SEC-1.0.0
Feature: Backend authorization and RLS defense

  Scenario: Unknown command permission fails closed
    Given an authenticated adult and an active Household membership
    When the Core API cannot find a canonical permission for the requested command
    Then the command is denied with SERVICE_PERMISSION_DENIED
    And no business row, audit success or outbox event is created

  Scenario: Direct client business write is denied
    Given a valid family client access token
    When the client attempts a direct PostgREST write to an Identity or Household table
    Then RLS denies the write
    And using a forged Household identifier does not broaden access

  Scenario: Revoked membership cannot use a stale authorization version
    Given a caregiver membership was revoked at authorization version 8
    When a request presents authorization version 7
    Then the Core API denies the request
    And no new session or offline authorization is issued

  Scenario: AI Agent cannot approve or publish
    Given the caller has the R-AGENT identity
    When it attempts any approve pass publish or grant-rights command
    Then the backend denies the command regardless of client fields
    And the denial is audited

  Scenario: Break-glass requires independent scoped approval
    Given a Security operator requests an emergency grant with a ticket and exact resource scope
    When no independent Platform operator has approved it
    Then the grant is inactive
    When an independent Platform operator approves it
    Then the grant lasts no longer than 30 minutes
    And every use is limited to the approved command and resource and is alerted and audited

  Scenario: Break-glass cannot bypass prohibited approvals
    Given an active scoped break-glass grant
    When the holder attempts to approve or publish content or grant ownership
    Then the command is denied
    And RLS signature and approval gates remain enabled
