@PHASE_4 @OFFLINE @MISSING_DATA
Feature: Handle missing local mapping, rules, content, and fallback safely

  @UC-SCAN-001.05 @BR-SCAN-005 @BR-LINK-018
  Scenario: Missing edition status prevents local card use
    Given a mapping resolves a public card
    But the active generation lacks the required Physical Edition status projection
    When offline validation continues
    Then no usable selection is created
    And the user may choose another verified local card or stop

  @UC-LINK-001.05 @BR-LINK-018 @BR-LINK-007
  Scenario: Absent relation entry differs from a missing relation object
    Given the verified relation object is present and compatible
    But it has no explicit entry for the combination
    When Linker resolves offline
    Then the semantic result is UNRESOLVED
    And no runtime generation occurs

  @UC-LINK-001.05 @BR-LINK-018 @BR-LINK-011
  Scenario: Missing relation object is an offline data failure
    Given the active generation lacks the required RelationProjection object
    When Linker attempts to load local rules
    Then LINKER_OFFLINE_DATA_MISSING is returned
    And the failure is not mislabeled as a semantic UNRESOLVED result

  @UC-LINK-001.05 @BR-LINK-013 @BR-LINK-018
  Scenario: Valid semantic result survives missing episode
    Given truth and safety resolve a released FACTUAL relation
    But no compatible released local episode is present
    When ResolutionResult is composed
    Then the semantic result remains FACTUAL
    And content availability is reported separately
    And only an approved local fallback or safe stop may follow

  @UC-LINK-001.05 @BR-LINK-018 @BR-OFFRUN-004
  Scenario: No approved fallback ends safely
    Given required local content is unavailable
    And no approved compatible fallback exists in the active generation
    When the Caregiver closes the activity
    Then no synthetic prompt, unrelated episode, autoplay, score, or shame state appears
    And Play Session reaches a natural safe stop

  @UC-LINK-001.05 @BR-LINK-018 @BR-OFFRUN-004
  Scenario: Child surface receives no technical or commerce detail
    Given local data is missing because of integrity, version, license, or recall
    When the outcome is presented in the child-assisted flow
    Then the child sees a calm safe action or request to ask an adult
    And no checksum, license code, raw error, price, or paywall is shown
