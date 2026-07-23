@documentation @offline @security @license @time
Feature: Trusted time and exact Offline License binding

  Background:
    Given MOD-ENT is the only authority that issues an Offline License
    And the Offline module does not create OwnershipRight or EffectiveEntitlementDecision

  @OCL-AC-LIC-001
  Scenario: License claims are minimal and exact
    Given EffectiveEntitlementDecision allows the requested capability
    When MOD-ENT issues an Offline License
    Then it binds an opaque lineage, device, pack, pack version, capability, audience, issuer, expiry, authorization version and revocation version
    And it contains no child nickname, birth data, activity history, contact, payment data or unrestricted device fingerprint

  @OCL-AC-LIC-002
  Scenario: Same-boot monotonic time cannot extend server expiry
    Given the license contains a server-derived expiry
    And the device has a securely persisted last observed server time
    When same-boot monotonic evidence advances beyond the expiry
    Then the license cannot remain valid because of a wall-clock value
    And the affected new start enters REFRESH_REQUIRED

  @OCL-AC-LIC-003
  Scenario: Reboot with insufficient time evidence blocks a new affected start
    Given the device rebooted after storing a last observed server time
    And current wall-clock evidence conflicts with the stored observation
    When a new affected offline start is evaluated
    Then CLOCK_SKEW_DETECTED is returned
    And the pack bytes and ownership provenance remain unchanged
    And an active session is preserved unless recall severity requires a stop

  @OCL-AC-LIC-004
  Scenario: Copied license does not authorize another device or pack version
    Given a valid Offline License for device A and pack version 3
    When the credential is evaluated on device B or for pack version 4
    Then exact binding fails
    And no new entitlement or ownership is inferred

  @OCL-AC-LIC-005
  Scenario: Newer revocation wins a refresh race
    Given refresh for license lineage L started at revocation version 20
    When revocation version 21 commits before the refresh replacement
    Then the stale refresh cannot replace version 21
    And the affected start is denied
