@documentation @offline @security @keys
Feature: Offline signing-key rotation and compromise

  @OCL-AC-KEY-001
  Scenario: A rotated non-compromised key remains verify-only for supported installed packs
    Given signing key A is ACTIVE and signs manifest A
    And a supported installed pack depends on manifest A
    When signing key B becomes ACTIVE through dual control
    Then signing key A becomes VERIFY_ONLY
    And new manifests are not signed by key A
    And the supported installed pack can still verify against key A

  @OCL-AC-KEY-002
  Scenario: A retired key cannot sign or verify newly distributed packs
    Given signing key A is VERIFY_ONLY
    And no supported pack depends on key A
    When the authorized retirement command commits with audit
    Then signing key A becomes RETIRED
    And a new pack referencing key A fails closed

  @OCL-AC-KEY-003
  Scenario: A compromised key bypasses ordinary overlap
    Given signing key A is ACTIVE or VERIFY_ONLY
    When an independently approved compromise action covers key A
    Then signing key A becomes COMPROMISED
    And an Integrity Incident identifies affected manifests, releases and pack versions
    And exact revoke, recall or supersede actions are evaluated
    And affected devices receive a monotonic signed trust state

  @OCL-AC-KEY-004
  Scenario: Compromised-key content cannot be restored by stale metadata
    Given the device observed trust bundle version 12 marking key A COMPROMISED
    When trust bundle version 11 and a valid old manifest signed by key A are replayed
    Then the device rejects the trust-bundle downgrade
    And SIGNING_KEY_COMPROMISED blocks the affected start

  @OCL-AC-KEY-005
  Scenario: An unknown key refreshes trust once and then quarantines
    Given a manifest references a key absent from the active trust bundle
    When the device refreshes and verifies the newest monotonic signed trust bundle
    And the key remains unknown
    Then SIGNING_KEY_UNKNOWN is returned
    And the target is quarantined
    And the old verified active version remains unchanged

  @OCL-AC-KEY-006
  Scenario: An Agent cannot approve a signing-key transition
    Given an Agent proposes or evaluates a key candidate
    When the Agent attempts activation, retirement or compromise
    Then authorization is denied
    And no key or trust-bundle state changes
