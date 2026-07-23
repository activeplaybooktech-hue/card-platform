@documentation @offline @rollback
Feature: Pack rollback and safe fallback

  Background:
    Given an installed pack has a current version and retained candidates

  Scenario Outline: A valid trigger can request rollback
    Given rollback is requested because of <trigger>
    And a candidate is verified, compatible, authorized and not recalled
    When rollback commits
    Then the candidate becomes active atomically
    And a Pack Rollback Record is written

    Examples:
      | trigger |
      | a post-update crash |
      | an integrity health failure |
      | a release suspension |
      | an authorized operator command |

  Scenario: Recalled target cannot be restored
    Given the only retained old version is recalled
    When rollback target validation runs
    Then ROLLBACK_TARGET_INVALID is returned
    And the recalled version does not become active

  Scenario: Target below minimum safe version is rejected
    Given the retained target is below the current minimum-safe-version
    When rollback is evaluated
    Then the target is rejected
    And no pointer change occurs

  Scenario: Rollback failure preserves a consistent pointer
    Given a valid target was selected
    When the atomic rollback commit fails
    Then the registry resolves one prior consistent active state or no usable state
    And it never exposes a partial target

  Scenario: No safe target produces approved fallback
    Given no retained or downloadable safe target is available
    When runtime requests affected content
    Then SAFE_FALLBACK or SAFE_STOP_REQUIRED is returned
    And Child Play enters SCREEN_HANDOFF without technical detail
