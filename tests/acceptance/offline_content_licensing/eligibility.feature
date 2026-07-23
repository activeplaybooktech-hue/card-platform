@documentation @offline @eligibility
Feature: Offline pack discovery and eligibility

  Background:
    Given an authenticated adult has a selected Household and registered device
    And pack, entitlement, compatibility and recall facts have explicit versions

  Scenario: A pack projection keeps rights and local state distinct
    Given a published pack is eligible but not installed
    When the adult lists offline packs
    Then the pack is shown as eligible and not installed
    And no Download Job, Installed Pack or Offline License is inferred

  Scenario: One expired source does not erase another valid source
    Given subscription access expired
    And an independently owned source still grants the same capability
    When Effective Entitlement is resolved
    Then the pack remains eligible from the owned source
    And the expired source is not presented as the reason for access

  Scenario: A Household change removes only the prior grant scope
    Given a pack is owned by the adult account
    And its prior HouseholdAccessGrant no longer applies
    When eligibility is refreshed in a new Household
    Then ownership remains unchanged
    And shared Household access is denied until an approved grant exists

  Scenario Outline: Ineligible pack is explained without leaking internal facts
    Given the pack is <condition>
    When eligibility is requested
    Then the result is <result>
    And the response contains only an allowlisted reason category

    Examples:
      | condition | result |
      | not published | unavailable |
      | distribution paused | temporarily unavailable |
      | incompatible with the app | app update required |
      | incompatible with the device | device unsupported |
      | recalled | safety blocked |

  Scenario: A stale cached allow loses to a newer recall
    Given the device cached an allow at recall version 4
    And recall version 5 affects the pack
    When eligibility is reconciled
    Then the affected capability is denied
    And unrelated sources and packs remain independently evaluated
