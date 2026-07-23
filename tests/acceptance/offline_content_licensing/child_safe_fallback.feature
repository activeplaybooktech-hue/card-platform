@documentation @offline @child_safety
Feature: Child-safe offline fallback

  Background:
    Given the application is in Child Play

  Scenario Outline: Technical conditions become a safe projection
    Given content is unavailable because of <condition>
    When Child Runtime handles the condition
    Then the child sees a calm fallback or request to ask an adult
    And no technical detail or commerce action is shown

    Examples:
      | condition |
      | an expired Offline License |
      | a checksum failure |
      | insufficient storage |
      | an incompatible app version |
      | a distribution pause |

  Scenario: Recall detail remains in Parent Mode
    Given a recall blocks the selected content
    When Child Play receives SAFE_STOP_REQUIRED
    Then it uses approved neutral copy and a safe stop
    And detailed safety guidance is available only after the Parent gate

  Scenario: Static fallback still hands off
    Given dynamic content is unavailable but an approved static fallback exists
    When the fallback is shown
    Then SCREEN_HANDOFF follows
    And no additional episode autoplays

  Scenario: No local fallback ends gently
    Given no approved local content can be used
    When the caregiver closes the activity
    Then the child receives no failure, score or shame state
    And the session ends at a natural stopping point

  Scenario: Parent gate hides technical content
    When the caregiver opens license or storage recovery
    Then Child Play content is left or obscured appropriately
    And the adult is authenticated according to the approved Parent gate
