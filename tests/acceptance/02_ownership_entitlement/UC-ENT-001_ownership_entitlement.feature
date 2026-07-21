@ownership_entitlement @approved_requirement_baseline @security
Feature: Ownership and entitlement core approved invariants

  @happy @OE-SF-001
  Scenario: Consumer ownership belongs to the authenticated adult PersonAccount
    Given an authenticated adult has a verified ownership source
    When an OwnershipRight is returned or created
    Then its owner is the server-derived PersonAccount
    And no Household role membership device or ChildProfile is treated as the owner

  @negative @authorization @OE-SF-001
  Scenario: Household Owner role does not prove ownership
    Given an adult is R-OWNER of a Household
    And an OwnershipRight belongs to another PersonAccount
    When the adult requests that OwnershipRight
    Then the request is denied without confirming the resource exists
    And no ownership or access data is disclosed

  @alternative @OE-SF-003
  Scenario: Revoking Household membership preserves owned core
    Given an OwnershipRight belongs to an adult PersonAccount
    And access is currently supplied through a HouseholdAccessGrant
    When a Household membership is revoked
    Then dependent effective access is recalculated
    And the OwnershipRight and owned digital core are not deleted

  @happy @alternative @deterministic @OE-SF-001
  Scenario: Multiple active sources merge independently
    Given the same immutable evaluation snapshot contains more than one active entitlement source
    When sources are evaluated in every possible enumeration order
    Then the normalized capability and scope result is identical
    And all contributing source categories remain explainable

  @security @safety @OE-SF-001
  Scenario: A scoped safety deny affects only its exact capability
    Given an active source allows several capabilities
    And an approved safety restriction denies one exact resource capability
    When effective entitlement is resolved
    Then that capability is denied
    And unrelated capabilities and independent active sources remain evaluated

  @negative @OE-SF-001
  Scenario: Unknown source conflict fails closed only for the affected capability
    Given source versions conflict for one capability
    When the resolver cannot establish a deterministic fact
    Then that capability is denied and requires revalidation
    And unrelated owned rights are not revoked or suppressed

  @happy @idempotency @OE-SF-002
  Scenario: Pack activation commits one atomic outcome
    Given an authenticated adult submits an eligible private activation secret
    And the request has idempotency and correlation identifiers
    When activation commits
    Then credential consumption Pack claim OwnershipRight optional explicitly confirmed grant ledger audit outbox and idempotency result commit together
    And no partial outcome is visible

  @alternative @idempotency @OE-SF-002
  Scenario: Same activation intent returns the committed result
    Given an activation intent committed but its response was lost
    When the same adult retries the same intent and idempotency identifier
    Then the same committed outcome is returned
    And no duplicate OwnershipRight grant or event is created

  @negative @concurrency @OE-SF-002
  Scenario: Concurrent pack claims have one winner
    Given two different authenticated adults submit the same valid private credential concurrently
    When both transactions contend for the authoritative claim state
    Then exactly one transaction commits
    And the loser receives a generic conflict without claimant identity

  @negative @security @OE-SF-002
  Scenario: Caller cannot choose the claimant account
    Given the activation request contains an account reference different from the authenticated adult
    When the server authorizes the command
    Then claimant identity is derived from the authenticated context
    And the caller-provided account reference grants no authority

  @negative @security @OE-SF-002
  Scenario: Public Card ID cannot activate ownership
    Given a Public Card ID is submitted as an activation secret
    When activation validates the purpose-bound credential
    Then the request is rejected without an ownership side effect
    And no public identifier is accepted as ownership proof

  @security @privacy @OE-SF-002
  Scenario: Activation secret is absent from all operational evidence
    Given a synthetic private activation input exercises success and failure paths
    When access logs application logs traces exceptions analytics audit and support exports are inspected
    Then plaintext secret digest and raw request body are absent
    And only approved opaque references and result categories remain

  @security @privacy @OE-SF-002
  Scenario: Claim dispute projections do not reveal another claimant
    Given an adult requests help for a pack claimed by another account
    When requester Support and Security projections are produced
    Then each projection contains only its field allowlist and assigned scope
    And claimant identity Household device order payment ChildProfile and exact claim time are not disclosed

  @happy @OE-SF-003
  Scenario: Co-admin proposal requires ownership holder confirmation
    Given a Co-admin can read an allowed Household projection
    When the Co-admin proposes a HouseholdAccessGrant change
    Then the proposal changes no grant until the OwnershipRight holder confirms it
    And Household role is not treated as OwnershipRight ownership

  @negative @authorization @OE-SF-003
  Scenario: Co-admin cannot directly apply a Household access change
    Given a Co-admin has submitted a valid proposal
    When the Co-admin calls a create change or revoke command without holder confirmation
    Then the mutation is denied and audited
    And the current HouseholdAccessGrant and OwnershipRight remain unchanged

  @security @OE-SF-003
  Scenario: ChildProfile and Household role cannot become ownership principals
    Given a ChildProfile is included in an allowed Household access scope
    When any ownership or grant command presents the ChildProfile or Household role as the actor
    Then authorization fails before resource detail is disclosed
    And no child authentication identity or owner record is fabricated

  @security @privacy @OE-SF-006
  Scenario: Ownership transfer never carries ChildProfile history
    Given an approved transfer reaches its atomic completion boundary
    When recipient ownership projection and transfer events are built
    Then no ChildProfile identifier learning history play history progress or prior Household activity is included or linked
    And only the minimum ownership and source provenance required to establish title is returned

  @alternative @OE-SF-004
  Scenario: Subscription expiry keeps independent owned digital core
    Given an adult has an owned source and a subscription source for the same product
    When the subscription source expires
    Then the subscription source contributes no further allow
    And the active owned source continues to provide its approved capabilities

  @negative @separation_of_duties @OE-SF-010
  Scenario: Support cannot self-approve or directly apply ownership adjustment
    Given a Support operator proposed an ownership-impacting adjustment
    When the same operator tries to approve or directly write the right
    Then the action is denied and audited
    And an allowlisted workflow remains the only possible application boundary after independent approval
