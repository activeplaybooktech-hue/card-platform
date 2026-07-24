@PHASE_4 @OFFLINE @SCAN @MAPPING
Feature: Resolve public cards from verified local mapping

  @UC-SCAN-001.05 @BR-SCAN-005 @BR-OFFRUN-001 @BR-INTEGRITY-001
  Scenario: Active verified mapping resolves a physical card offline
    Given one ACTIVE verified pack generation contains the public-card mapping object
    And the object identity, digest, schema, and release binding match the manifest
    When the local decoder supplies a normalized public-card candidate
    Then the candidate resolves to the released PhysicalCardID and edition references
    And the selection records the exact pack, generation, mapping, and verification versions

  @UC-SCAN-001.05 @BR-SCAN-005 @BR-SCAN-006
  Scenario: Missing local mapping does not produce a guessed identity
    Given the active generation has no mapping for the decoded public reference
    When offline resolution is attempted
    Then OFFLINE_MAPPING_NOT_AVAILABLE is returned
    And no PhysicalCardID or usable selection is created
    And the Caregiver may use the verified local manual library, another card, or stop

  @UC-SCAN-001.05 @BR-SCAN-005 @BR-INTEGRITY-001 @BR-INTEGRITY-003
  Scenario: Tampered mapping object fails closed
    Given a local mapping object digest does not match the verified active manifest
    When Scan attempts to use the object
    Then OFFLINE_MAPPING_INTEGRITY_FAILED is returned
    And the object is not used for recognition, selection, or Linker input

  @UC-SCAN-001.05 @BR-SCAN-006 @BR-RECALL-001
  Scenario: Local manual and camera paths apply the same recall projection
    Given camera and manual candidates refer to the same recalled edition
    When either path validates the card offline
    Then the same highest trusted observed recall version blocks the selection
    And neither path can bypass the block

  @UC-SCAN-001.05 @BR-ENT-001 @BR-SCAN-005
  Scenario: Local mapping and pack bytes grant no ownership
    Given a device has copied pack bytes and a valid public card identifier
    When the mapping resolves offline
    Then recognition grants no OwnershipRight or entitlement
    And protected use still requires an independent effective access decision
