@UC-SCAN-001 @phase_1_scan @duplicate
Feature: Duplicate recognition creates one selection effect

  @UC-SCAN-001.03 @BR-SCAN-003
  Scenario: Repeated camera recognition is ignored
    Given a PhysicalCardID is active in the current CardSelectionSet
    When the scanner recognizes the same PhysicalCardID again within the versioned debounce context
    Then no second CardSelection is created
    And the CardSelectionSet version does not increase for the duplicate
    And the screen calmly says the card is already selected

  @UC-SCAN-001.03 @BR-SCAN-003 @BR-SCAN-P1-003
  Scenario: Concurrent camera and manual add has one winner
    Given camera and manual flows try to add the same validated PhysicalCardID to the same set version
    When both commands are evaluated concurrently
    Then at most one active selection is committed
    And the other outcome returns duplicate or current-version recovery
    And only one domain event is emitted if the set is persisted

  @UC-SCAN-001.03 @BR-SCAN-003
  Scenario: Explicit remove permits a later approved re-add
    Given a selected card is explicitly removed and the new set version is committed
    When the caregiver later adds the same validated card under the current debounce policy
    Then exactly one new active selection may be created
    And the prior removed record is not silently reactivated
