@PHASE_4 @OFFLINE @LINKER
Feature: Resolve combinations using released local Linker data

  Background:
    Given one ACTIVE verified pack generation is pinned for the offline resolution

  @UC-LINK-001.05 @BR-LINK-014 @BR-OFFRUN-001 @BR-INTEGRITY-003
  Scenario: Offline Linker reads only the active verified generation
    Given mapping, relation, rules, safety, routing, content, and fallback objects belong to the pinned generation
    When Linker resolves the immutable submitted selection
    Then every local object is read from that ACTIVE generation
    And staging, quarantined, suspended, and retained LKG objects are not used

  @UC-LINK-001.05 @BR-LINK-015 @BR-LINK-008 @BR-OFFRUN-007
  Scenario: Same offline tuple returns the same result
    Given the combination and complete pack, projection, rule, recall, access, and release versions are unchanged
    When the same offline resolution is replayed
    Then the same ResolutionResult and approved local references are returned
    And no duplicate business event is committed

  @UC-LINK-001.05 @BR-LINK-018 @BR-OFFRUN-002
  Scenario: Offline runtime never calls AI or a provider
    Given the active generation has no explicit released relation for the combination
    When offline Linker resolves the selection
    Then the semantic result is UNRESOLVED
    And no generated relation, prompt, episode, provider route, or credential is used

  @UC-LINK-001.05 @BR-LINK-017 @BR-OFFRUN-007
  Scenario: Runtime cannot fill a missing active object from LKG
    Given the active generation lacks a required safety rule object
    And a retained LKG generation contains that object
    When resolution is attempted
    Then LINKER_OFFLINE_DATA_MISSING is returned
    And LKG is not read unless Offline Content atomically activates it as a safe target

  @UC-LINK-001.05 @BR-OFFRUN-008 @BR-LINK-015
  Scenario: Ordinary update does not change a pinned active Session
    Given a Session Content Lease pins the active generation
    When a new verified generation becomes available during the Session
    Then the current resolution continues with the pinned coherent tuple
    And ordinary activation waits for the approved Session boundary
