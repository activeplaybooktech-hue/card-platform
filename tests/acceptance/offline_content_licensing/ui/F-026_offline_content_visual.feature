@documentation @offline @ui @F-026 @calm-wonder
Feature: F-026 Offline Content Center visual and trust behavior

  Background:
    Given F-026 uses deterministic synthetic fixtures
    And F-026 is a Parent Trust Layer surface

  @OCL-AC-UI-001
  Scenario Outline: Every applicable F-026 state has deterministic visual evidence
    When F-026 is rendered in <state> at <viewport>
    Then the screenshot is a PNG with the exact viewport dimensions
    And the screen has no horizontal overflow
    And the user-facing language gate passes
    And the evidence remains PENDING_HUMAN_REVIEW until a human approves it

    Examples:
      | state | viewport |
      | DEFAULT | 390x844 |
      | LOADING | 390x844 |
      | EMPTY | 390x844 |
      | SUCCESS | 390x844 |
      | ERROR_RECOVERABLE | 390x844 |
      | ERROR_BLOCKING | 390x844 |
      | OFFLINE | 390x844 |
      | PERMISSION_REQUIRED | 390x844 |
      | PERMISSION_DENIED | 390x844 |
      | SESSION_EXPIRED | 390x844 |
      | READ_ONLY | 390x844 |
      | CONFIRMATION | 390x844 |
      | DESTRUCTIVE_CONFIRMATION | 390x844 |
      | REDUCED_MOTION | 390x844 |
      | LARGE_TEXT | 390x844 |
      | DEFAULT | 360x800 |
      | DEFAULT | 430x932 |
      | DEFAULT | 1024x1366 |

  @OCL-AC-UI-002
  Scenario: Download success does not claim activation too early
    Given transferred bytes are complete but verification or activation is not complete
    When F-026 renders the download state
    Then it does not say the pack is ready
    And Child Runtime receives no partial pack

  @OCL-AC-UI-003
  Scenario: Failed update tells the truth about the old active version
    Given a new target fails verification
    When F-026 renders ERROR_RECOVERABLE
    Then the copy says the new version is not in use
    And the copy says the previous safe version remains active when that fact is true

  @OCL-AC-UI-004
  Scenario: Recall guidance contains no technical jargon or paywall
    Given a recall blocks the selected pack
    When F-026 renders ERROR_BLOCKING
    Then it offers approved safety guidance
    And it exposes no checksum, signature, key, license code, price or upsell

  @OCL-AC-UI-005
  Scenario: Destructive confirmation protects active sessions and rights
    Given an adult chooses to remove a local pack
    When F-026 renders DESTRUCTIVE_CONFIRMATION
    Then it says removal waits for an active Child Play session
    And it says ownership and access rights are not deleted

  @OCL-AC-UI-006
  Scenario: Offline Child Play recovery remains outside the Parent technical surface
    Given Child Play cannot open affected content offline
    When the child-safe projection is rendered
    Then it uses an approved local fallback or SCREEN_HANDOFF
    And it contains one primary action
    And it contains no paywall, autoplay, generative AI or technical error detail
