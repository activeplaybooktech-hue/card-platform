@ui @identity_household @draft
Feature: Identity screen documentation and visual evidence

  Scenario: An applicable Identity screen state has traceable visual evidence
    Given an approved Identity and Household FRS
    And a canonical F-* screen ID with documented remaining review gates
    When the screen prototype is rendered for an applicable state
    Then the PNG name includes screen, state, viewport and version
    And the Screen Requirement links the real PNG
    And human visual approval remains PENDING until a human review occurs

  Scenario: Screenshot tooling is unavailable
    Given the runnable static prototype exists
    When no approved screenshot renderer is available
    Then the state is marked BLOCKED_TOOLING
    And no screenshot path or visual approval is fabricated

  # SECURITY_SETTINGS_F043_F051_BEGIN
Scenario: F-043 keeps sign-in secrets hidden across states
    Given deterministic sign-in method data for F-043
    When any applicable F-043 state is rendered
    Then Passkey is explained as a device-verified sign-in method
    And no secret recovery value or internal identifier is visible
    And destructive confirmation keeps a safe cancel action

  Scenario: F-051 separates device permission from other preferences
    Given deterministic settings data for F-051
    When permission required or denied is rendered
    Then only device notifications are described as affected
    And text size captions motion and data saving remain independent
    And analytics consent is not inferred or preselected
  # SECURITY_SETTINGS_F043_F051_END
