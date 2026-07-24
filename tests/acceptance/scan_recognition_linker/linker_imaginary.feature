@PHASE_3 @LINKER @IMAGINARY
Feature: Keep imaginative content distinct from factual reality

  @UC-LINK-001.02 @BR-LINK-005 @BR-LINK-003
  Scenario: Released imaginative relation is clearly classified
    Given an explicit safety-approved imaginative relation in the released projection
    When Linker resolves the exact submitted combination
    Then the resolution type is IMAGINARY
    And visible and accessibility guidance distinguish imagination from a real-world fact
    And no vector or generated output establishes the relation

  @UC-LINK-001.03 @BR-LINK-004 @BR-LINK-005
  Scenario: Story learning mode cannot remove the imaginary distinction
    Given a released IMAGINARY relation
    And an approved story-oriented learning route is eligible
    When age and mode routing selects a presentation
    Then the semantic result remains IMAGINARY
    And the selected content retains the approved reality distinction

  @UC-LINK-001.03 @BR-LINK-005 @BR-LINK-008
  Scenario: Imaginary confirmation behavior remains blocked by owner decision
    Given the canonical RealityMode and caregiver-confirmation policy are not approved
    When a client tries to select imaginary mode
    Then no production mode transition is inferred
    And the request remains blocked by ODG-LINK-001
