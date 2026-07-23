@documentation @offline @security @negative
Feature: Offline content and licensing security negatives

  Scenario: Public identifiers and local bytes do not grant rights
    Given a device possesses a public card ID and copied pack bytes
    When it requests offline access
    Then no OwnershipRight, Effective Entitlement or Offline License is inferred

  Scenario: Copied license fails on another device
    Given a valid license for device A is copied to device B
    When device B verifies it
    Then OFFLINE_LICENSE_DEVICE_MISMATCH is returned
    And no active license lineage is created on B

  Scenario: Clock rollback cannot extend validity
    Given the device previously observed a later trusted server time
    And its wall clock is moved backwards
    When license validity is evaluated
    Then the earlier wall clock does not extend expiry
    And approved degraded or refresh-required behavior applies

  Scenario Outline: Unsafe manifest path is rejected
    Given a manifest contains <path_type>
    When validation runs
    Then ASSET_PATH_INVALID is returned
    And no file is written outside the validated staging root

    Examples:
      | path_type |
      | an absolute path |
      | a parent traversal |
      | an alternate-separator traversal |
      | a reserved path |
      | a duplicate normalized path |

  Scenario: Mix-and-match pack is rejected
    Given assets individually match digests from different manifest versions
    When the complete target is verified
    Then the file-set or release identity check fails
    And the target is quarantined

  Scenario: Stale signed metadata cannot downgrade safety
    Given a higher minimum-safe or recall version was observed
    When older otherwise valid signed metadata is replayed
    Then it cannot restore the older allow state

  Scenario: Secrets and child data are absent from logs
    When license, download, integrity and recall workflows run
    Then logs contain no raw license token, signed URL, activation secret, private key or child PII

  Scenario: Audit failure fails a server mutation closed
    Given mandatory audit or outbox persistence is unavailable
    When publish, license issue, revoke or recall mutation is attempted
    Then AUDIT_WRITE_FAILED is returned
    And no partial domain effect commits
