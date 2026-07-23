@documentation @offline @license
Feature: Offline License lifecycle

  Background:
    Given Effective Entitlement is evaluated by MOD-ENT
    And the device is registered and the pack is published and compatible

  Scenario Outline: A license is derived from an allowed source
    Given the effective source is <source>
    When an Offline License is issued
    Then it binds the device, pack scope, expiry, policy version and revocation version
    And it creates no OwnershipRight or HouseholdAccessGrant

    Examples:
      | source |
      | owned digital core |
      | active subscription |
      | active Household shared access |

  Scenario: A denied Effective Entitlement cannot issue a license
    Given no authoritative source allows the requested capability
    When the device requests an Offline License
    Then the request is denied with ENTITLEMENT_REQUIRED
    And no signed license artifact or active lineage is created

  Scenario: Refresh after renewal re-evaluates sources
    Given a subscription was renewed by a verified commerce fact
    And the license is expiring
    When refresh is requested
    Then MOD-ENT evaluates the current subscription period and versions
    And a replacement license is issued only after an allow decision

  Scenario: Grant change narrows license scope
    Given a HouseholdAccessGrant child scope was reduced
    When the license is refreshed
    Then the replacement cannot contain the removed scope
    And the old license lineage cannot supersede the newer authorization version

  Scenario: Expired license retains bytes and rights provenance
    Given trusted-time policy proves license expiry while offline
    When a new affected session is requested
    Then the start is blocked or safely degraded by approved policy
    And the Installed Pack and OwnershipRight are not deleted

  Scenario: Reconnect replaces stale state
    Given the device was offline past a revocation change
    When it reconnects
    Then it retrieves current entitlement, policy and revocation versions
    And stale cached authorization cannot win
