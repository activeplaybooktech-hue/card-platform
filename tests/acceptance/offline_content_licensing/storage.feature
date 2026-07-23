@documentation @offline @storage
Feature: Storage reservation and deterministic eviction

  Scenario: Reservation includes safe overhead
    Given a pack payload has a known estimated size
    When storage is preflighted
    Then staging, verification, index and required LKG overhead are included
    And free space is rechecked before materialization

  Scenario: Insufficient storage does not delete content silently
    Given the device lacks required safe space
    When the download is prepared
    Then STORAGE_INSUFFICIENT is returned
    And no active, pinned or required LKG content is removed automatically

  Scenario: Active session content is protected
    Given a session pins Installed Pack generation A
    When an eviction plan is applied
    Then generation A is not an eviction candidate
    And the session continues to an approved safe boundary

  Scenario: Sole required rollback version is protected
    Given generation B is the only valid LKG
    When storage pressure occurs
    Then generation B is retained
    And the adult is shown other safe choices

  Scenario: Manual pack removal preserves rights
    Given an adult confirms removal of an unpinned non-active pack
    When local removal commits
    Then local bytes and device status are updated
    And ownership, entitlement and activation ledger are unchanged

  Scenario: OS-deleted files are detected
    Given the operating system removed a local pack file
    When the health check runs
    Then the affected generation is not usable
    And a valid LKG or safe fallback is selected

  Scenario: A stale eviction plan loses to a new session pin
    Given an eviction plan was created before a session started
    When the plan revalidates its version and pins
    Then it aborts with PACK_IN_USE
    And deletes nothing from the pinned generation
