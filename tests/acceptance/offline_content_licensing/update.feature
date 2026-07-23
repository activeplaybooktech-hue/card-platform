@documentation @offline @update
Feature: Offline pack update

  Background:
    Given an Installed Pack has an active verified version
    And a newer Published Pack Release is discoverable

  Scenario: Optional update can be deferred
    Given server policy marks the update optional
    When the adult defers it
    Then the current version remains active
    And no false failure or urgency message is shown

  Scenario: Required update policy is versioned
    When the device evaluates a required update
    Then the decision references the approved policy version
    And the client does not derive required status from a hard-coded version

  Scenario: Update downloads while old version remains usable
    Given the current version is still authorized and safe
    When the target update downloads and verifies
    Then the current version remains active
    And no target asset is visible to Child Runtime

  Scenario: Activation waits for affected session
    Given an active session pins the current version
    And the target is verified
    When the update plan reaches activation
    Then it enters WAITING_FOR_ACTIVATION
    And switches only after the approved safe boundary

  Scenario: Failed target leaves previous version safe
    Given target verification or activation fails
    When the failure is recorded
    Then the prior version remains active if still safe
    And the parent can retry without panic-oriented copy

  Scenario: Delta update requires exact base
    Given a delta targets a different base digest than the installed version
    When compatibility is checked
    Then the delta is blocked
    And a full update may be selected only by approved policy

  Scenario: Update re-resolves an expired source
    Given the source that allowed the current pack expired
    When the target update needs a new license
    Then Effective Entitlement is evaluated across all current sources
    And the installed old bytes do not grant target access
