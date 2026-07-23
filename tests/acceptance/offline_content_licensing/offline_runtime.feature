@documentation @offline @runtime
Feature: Offline runtime availability and reconnect

  Background:
    Given a caregiver has an authorized child scope
    And the device has an ACTIVE verified pack generation

  Scenario: App starts without network
    Given the matching Offline License is locally valid
    When the app starts offline
    Then the offline library is built from the active immutable generation
    And no provider or server call is required for released local content

  Scenario: Local scan and Linker use released data
    When the caregiver scans or selects supported cards offline
    Then resolution uses only the released local Linker projection
    And it cannot infer new truth with generative AI

  Scenario: Local episode always reaches handoff
    Given an approved local dynamic episode is available
    When it is played once
    Then the next state is SCREEN_HANDOFF
    And no next episode autoplays

  Scenario: Missing local combination uses caregiver fallback
    Given the active pack lacks a released relation or episode for a combination
    When resolution is attempted
    Then the runtime returns an approved static or caregiver fallback
    And it does not present a technical error to the child

  Scenario: Local session summary queues safely
    When a session ends while offline
    Then a minimal summary and allowed events are stored in a bounded queue
    And no child score, raw voice, camera frame or unnecessary child data is queued

  Scenario: Reconnect reconciles before new affected start
    Given entitlement, license or recall state changed while offline
    When the device reconnects
    Then current versions are synchronized
    And pending telemetry is deduplicated
    And stale authorization cannot start a new affected session
