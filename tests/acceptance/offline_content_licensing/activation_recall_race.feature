@documentation @offline @activation @recall @concurrency
Feature: Atomic activation under recall, revocation and crash races

  Background:
    Given version A is the complete verified active pack
    And version B is a complete staged candidate

  @OCL-AC-ACT-001
  Scenario: Recall observed before commit blocks the target
    Given version B passed integrity verification
    When an effective recall covering version B is observed before activation commit
    Then activation of B is rejected
    And version A remains active if it is outside the recall scope
    And B is never visible to Child Runtime

  @OCL-AC-ACT-002
  Scenario: Recall committed concurrently cannot be overwritten by activation
    Given activation evaluated recall version 30
    When recall version 31 commits before activation compare-and-swap
    Then activation fails its expected-version guard
    And cached authorization cannot restore version 30

  @OCL-AC-ACT-003
  Scenario: Crash before atomic pointer commit preserves A
    When the process crashes after B is verified but before the durable pointer commit
    Then startup recovery resolves only version A as active
    And B remains staged or quarantined

  @OCL-AC-ACT-004
  Scenario: Crash after atomic pointer commit resolves B
    When the active pointer and activation receipt for B commit atomically
    And the process crashes before acknowledgement
    Then startup recovery resolves only version B as active
    And acknowledgement retries idempotently
    And version A is retained as last-known-good

  @OCL-AC-ACT-005
  Scenario: Rollback cannot select a recalled or revoked target
    Given version A is last-known-good
    When version A becomes recalled, revoked or lower than the signed minimum-safe version
    Then rollback to A is rejected
    And an approved safe fallback and SCREEN_HANDOFF are used

  @OCL-AC-ACT-006
  Scenario Outline: Recall severity controls an active session
    Given an active session holds a SessionContentLease on affected version A
    When a <severity> recall is observed
    Then the runtime performs <action>
    And it never autoplays replacement content

    Examples:
      | severity | action |
      | CRITICAL | an immediate calm safe stop |
      | HIGH | a stop at the next approved safe boundary |
      | STANDARD | a block on the next affected start |
