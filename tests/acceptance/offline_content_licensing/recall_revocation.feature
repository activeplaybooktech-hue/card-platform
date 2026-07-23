@documentation @offline @recall @revocation
Feature: Pack revocation and recall

  Background:
    Given an authoritative versioned revoke or approved recall may affect offline content

  Scenario Outline: Recall applies exact scope
    Given recall scope is <scope>
    When the device observes the recall
    Then only the matching installed/runtime capability is suspended
    And unrelated valid sources and resources remain independently evaluated

    Examples:
      | scope |
      | an entire pack |
      | one pack version |
      | one asset capability |
      | one physical batch or edition mapping |

  Scenario: Recall wins over cached entitlement
    Given cached Effective Entitlement allowed the capability
    And a newer effective recall denies it
    When a new session is requested
    Then the recall wins
    And the cached allow and stale Offline License cannot override it

  Scenario: Offline device applies recall after reconnect
    Given the device did not receive recall while offline
    When it reconnects and observes the newer recall version
    Then it applies the exact action before a new affected start
    And sends an idempotent acknowledgement

  Scenario: Active session follows approved severity policy
    Given recall arrives during an active pinned session
    When the action is evaluated
    Then the result is determined by the approved Safety severity matrix
    And the pack bytes are not deleted during an active read

  Scenario: Recall preserves ownership and avoids invented remedy
    When a claimed pack is recalled
    Then OwnershipRight provenance remains
    And compensation or replacement is shown only from an approved Legal and Safety outcome

  Scenario: Support and Agent cannot clear recall
    When Support or an Agent attempts to clear an effective recall
    Then the command is denied and audited
    And the effective version remains unchanged
