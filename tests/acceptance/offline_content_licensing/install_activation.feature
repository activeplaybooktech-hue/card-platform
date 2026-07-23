@documentation @offline @install @atomicity
Feature: Staged install and atomic activation

  Background:
    Given version A is the verified active Installed Pack
    And version B has a valid Download Receipt

  Scenario: Download completion is not activation
    When the Download Job becomes DOWNLOADED
    Then version B is not ACTIVE
    And the active pointer still references version A

  Scenario: Only a fully verified target can activate
    Given version B has a PASSED Integrity Verification
    And current authorization, recall and compatibility guards pass
    When activation commits atomically
    Then the pointer and activation receipt reference version B
    And version A remains an LKG candidate

  Scenario Outline: Crash before commit preserves the old active version
    Given activation reaches <fault_point>
    When the process crashes before the durable activation commit
    Then startup recovery resolves version A as ACTIVE
    And version B is not reported ACTIVE

    Examples:
      | fault_point |
      | staged materialization |
      | installed registry preparation |
      | authorization revalidation |
      | active pointer preparation |

  Scenario: Crash after commit resolves one complete active version
    Given the durable pointer and activation receipt for B committed
    When the app crashes before remote acknowledgement
    Then startup recovery resolves only B as ACTIVE
    And acknowledgement retries idempotently

  Scenario: Concurrent activation uses expected version
    Given two different targets try to replace version A
    When one compare-and-swap commits first
    Then the loser receives PACK_ATOMIC_ACTIVATION_FAILED or a version conflict
    And it cannot overwrite the committed pointer

  Scenario: Existing session keeps its pinned generation
    Given a session pinned version A before B activated
    When B becomes active for new sessions
    Then the existing session continues with A to a safe boundary
    And cleanup cannot remove A while pinned
