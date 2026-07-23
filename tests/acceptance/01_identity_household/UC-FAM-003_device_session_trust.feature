@baseline_IDENTITY-HOUSEHOLD-1.1 @UC-FAM-003 @backend_implemented @ui_pending
Feature: Device and session trust

  Scenario: Revocation races with refresh
    Given a device session is active at authorization version 7
    When revocation commits version 8 while refresh is attempted
    Then no token valid under version 7 is issued after the revocation commit
    And the revocation audit and outbox event share the command correlation ID

  Scenario: Identical device revocation is replayed
    Given a device has been revoked by an idempotent command
    When the identical command is delivered again
    Then the original successful outcome is returned
    And no duplicate revocation side effect is emitted

  Scenario: Current session is revoked
    Given an adult is authorized to revoke the current session
    When the revoke command succeeds
    Then the response is completed
    And every subsequent refresh is denied with SESSION_REVOKED

  Scenario: Support lacks an approved device permission
    Given canonical support device permissions are not approved
    When a support actor attempts to revoke a family device
    Then the backend denies the command with SERVICE_PERMISSION_DENIED
    And frontend visibility cannot override the denial

  Scenario: An offline device reconnects after revocation
    Given the server committed a newer authorization version while the device was offline
    When that device requests synchronization or a new offline authorization
    Then the old authorization is rejected
    And no new offline authorization is issued from the stale version
