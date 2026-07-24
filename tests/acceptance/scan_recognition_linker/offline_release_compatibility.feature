@PHASE_4 @OFFLINE @COMPATIBILITY
Feature: Keep offline mapping, rules, release, and content compatible

  @UC-SCAN-001.05 @UC-LINK-001.05 @BR-LINK-015 @BR-OFFPACK-007
  Scenario: Complete exact version tuple is compatible
    Given the active pack, mapping, edition status, relation, rule, safety, routing, fallback, and release versions match
    And app, device, format, minimum-safe, and access guards allow the capability
    When the OfflineScanLinkerContext is validated
    Then the context becomes READY
    And its exact input versions are retained for result provenance

  @UC-LINK-001.05 @BR-LINK-015 @BR-LINK-017
  Scenario: Compatible app and pack cannot hide a Linker rule mismatch
    Given app and device compatibility pass
    But the local RelationProjection references a different LinkerRuleSet release
    When offline compatibility is evaluated
    Then LINKER_RELEASE_MISMATCH is returned
    And no relation, episode, or fallback is selected from the mixed tuple

  @UC-SCAN-001.05 @BR-SCAN-005 @BR-LINK-015
  Scenario: Mapping release mismatch blocks selection before Linker
    Given the local mapping belongs to a different release from the active edition and Linker bundle
    When the scanned card is validated
    Then no usable CardSelection is created
    And the Caregiver receives a safe local-data mismatch path

  @UC-LINK-001.05 @BR-LINK-017 @BR-LINK-018
  Scenario: Cross-pack combination remains blocked without an approved contract
    Given selected cards are covered only by different installed packs or release generations
    And no explicit released cross-pack compatibility contract exists
    When offline resolution is requested
    Then the input is treated as missing or incompatible local data
    And no cross-pack relation is inferred
    And ODG-OFF-003 remains unresolved

  @UC-LINK-001.05 @BR-LINK-014 @BR-INTEGRITY-001
  Scenario: Generic file presence is insufficient semantic compatibility
    Given all required file paths exist
    But the manifest contract lacks a verifiable required semantic version binding
    When the runtime validates the Linker bundle
    Then the bundle fails closed as unsupported or incompatible
    And file presence alone does not establish a valid rule version
