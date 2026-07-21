@ui @ownership_entitlement @approved_requirement_baseline
Feature: Ownership and entitlement trust-layer visual states

  @security @offline
  Scenario: F-020 does not make a false promise after network loss
    Given an activation request may be in flight or committed
    When F-020 displays OFFLINE
    Then the copy says the outcome has not been confirmed
    And it does not claim the request was not sent or that no right changed
    And the next action reconciles the same intent instead of asking for another code

  @security
  Scenario: Leaving F-020 loading does not claim to cancel the server command
    Given F-020 is waiting for an activation outcome
    When the adult uses the secondary navigation action
    Then the copy explains that leaving the screen does not cancel the request
    And no cancelled server outcome is displayed without authoritative evidence

  @privacy
  Scenario: F-023 keeps claimant and support planes separate
    Given an authenticated adult sees the claimed-by-other state
    When F-023 renders
    Then its actor is the family-side authenticated adult only
    And claimant identity Household device order payment ChildProfile and exact claim time are absent
    And Support uses a separate case-scoped projection outside this parent screen

  @happy
  Scenario: F-025 separates ownership from Household access
    Given approved deterministic ownership and access fixtures
    When F-025 DEFAULT renders
    Then the adult account ownership card is distinct from Household access
    And shared access does not say the Household owns the pack
    And source explanations preserve independent provenance

  @privacy
  Scenario: F-025 read-only access hides owner identity
    Given an adult member receives access through a valid Household grant
    When F-025 READ_ONLY renders
    Then the screen explains the family access source
    And owner identity payment proof and unrelated Household data are absent

  @accessibility
  Scenario: F-022 already-self has large-text and reduced-motion evidence
    Given the stable already-activated-by-self outcome
    When REDUCED_MOTION or LARGE_TEXT renders
    Then the receipt still says no duplicate right was created
    And the primary action remains available without clipped content

  @negative @evidence
  Scenario: Every applicable P0 state has evidence without fabricated approval
    Given all Product Owner P0 dependencies are approved or signed provisional
    When visual evidence is generated for the eight P0 screens
    Then every applicable state has four deterministic PNG files and zero state is render blocked
    And human visual approval remains pending with no invented reviewer or approved baseline

  @security
  Scenario: User-facing language gate protects all visual candidates
    Given a rendered Ownership and Entitlement state
    When visible and accessibility copy is scanned
    Then internal code role state trace policy and decision identifiers are absent
    And private activation input claimant identity and raw child data are absent

  @ethics
  Scenario: Trust-layer screens contain no dark pattern
    Given any rendered Ownership and Entitlement state
    When actions and messages are reviewed
    Then there is one dominant action and a safe exit
    And there is no urgency scarcity fake badge forced upsell or commerce directed at a child
