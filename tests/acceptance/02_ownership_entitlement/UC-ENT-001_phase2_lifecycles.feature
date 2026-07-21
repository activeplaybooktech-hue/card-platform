@ownership_entitlement @approved_requirement_baseline @phase2
Feature: Ownership and entitlement lifecycle acceptance

  Rule: OE-SF-004 Subscription

    @happy @OE-SF-004
    Scenario: Verified subscription activation contributes subscription access
      Given an authenticated adult has a verified subscription source for the current period
      When the source transitions to ACTIVE with a unique provider event
      Then subscription capabilities are added within the exact plan scope
      And no OwnershipRight is created by the subscription

    @alternative @OE-SF-004
    Scenario: Seven day grace preserves independently owned core
      Given an adult has an owned source and a subscription in PAST_DUE
      When the signed seven day grace begins and later expires without renewal
      Then the subscription source expires at the server-derived grace end
      And the independently owned digital core remains available

    @negative @OE-SF-004
    Scenario: Stale renewal cannot restore an expired subscription source
      Given a subscription has a newer EXPIRED version
      When an older renewal event is received
      Then the event is rejected as stale
      And no subscription or owned capability is changed

    @security @OE-SF-004
    Scenario: Client redirect cannot activate subscription entitlement
      Given a browser redirect reports payment success without a verified Commerce source
      When effective entitlement is resolved
      Then the redirect contributes no capability
      And the rejected attempt is correlated without storing payment secrets

  Rule: OE-SF-005 Gift

    @happy @OE-SF-005
    Scenario: Bound adult claims an unexpired gift atomically
      Given an unclaimed gift is bound to an authenticated adult and is within thirty days
      When the adult submits the one-time claim intent
      Then gift claim ownership ledger audit outbox and idempotency outcome commit together
      And the purchaser cannot inspect the recipient Household or activity

    @alternative @OE-SF-005
    Scenario: Purchaser revokes an unclaimed gift
      Given a gift offer has not committed a recipient claim
      When the verified purchaser revokes it
      Then the invitation becomes REVOKED
      And the recipient gains no ownership or Household access

    @negative @OE-SF-005
    Scenario: Expired gift cannot be claimed
      Given the server-derived thirty day gift expiry has passed
      When the bound recipient attempts to claim it
      Then the request returns GIFT_EXPIRED
      And no right grant ledger or ownership event is created

    @security @OE-SF-005
    Scenario: Possessing an invitation does not reveal recipient or purchaser data
      Given an authenticated adult is not a gift participant
      When the adult probes the gift reference
      Then resource existence and participant identity are not disclosed
      And no Household ChildProfile device payment or activity data is returned

  Rule: OE-SF-006 Ownership transfer

    @happy @OE-SF-006
    Scenario: Two authenticated adults complete one approved transfer
      Given the current owner has remaining self-service transfer allowance
      And the bound adult recipient independently accepts within forty eight hours
      When the transfer workflow revalidates all conflict guards
      Then exactly one new active owner is committed
      And old grants and offline licenses are revoked or replaced atomically

    @alternative @OE-SF-006
    Scenario: Unaccepted transfer expires without changing owner
      Given a transfer offer is still unaccepted after forty eight hours
      When the workflow expires the offer
      Then the original OwnershipRight returns to ACTIVE
      And no recipient ownership or access is created

    @negative @OE-SF-006
    Scenario: Pending verified remedy blocks transfer completion
      Given a verified mandatory remedy or chargeback review affects the OwnershipRight
      When the recipient attempts to complete the transfer
      Then the transfer returns TRANSFER_NOT_ALLOWED
      And the current owner and all unrelated rights remain unchanged

    @security @privacy @OE-SF-006
    Scenario: Transfer exposes no ChildProfile or previous Household history
      Given an approved transfer completes
      When the recipient projection and events are serialized
      Then no ChildProfile play learning progress Household activity device or payment history is present
      And prior participant identities are disclosed only where legally required in restricted audit

  Rule: OE-SF-007 Offline license

    @happy @OE-SF-007
    Scenario: Eligible device receives a signed bounded offline license
      Given an adult has an active effective entitlement and fewer than five registered devices
      When the license service issues an artifact for the trusted device
      Then the artifact contains exact capability device subject source expiry and version claims
      And its signature verifies without creating ownership

    @alternative @OE-SF-007
    Scenario: Owned and shared sources receive different offline expiry
      Given the same trusted device can use one owned source and one Household shared source
      When bounded offline licenses are issued
      Then owned access expires no later than thirty days
      And Household shared access expires no later than fourteen days

    @negative @OE-SF-007
    Scenario: Expired or revoked license fails closed and can recover online
      Given an offline license has expired or its revocation version is stale
      When the device attempts protected offline use
      Then the affected capability is denied
      And reconnecting performs authoritative revalidation without deleting ownership

    @security @OE-SF-007
    Scenario: Tampered signed artifact grants no access
      Given any signed claim or signature byte is modified
      When offline authorization validates the artifact
      Then validation returns OFFLINE_LICENSE_SIGNATURE_INVALID
      And no unsigned override or hidden indefinite cache is accepted

  Rule: OE-SF-008 Mandatory remedy and chargeback

    @happy @OE-SF-008
    Scenario: Verified mandatory remedy applies one exact entitlement effect
      Given Commerce or Legal supplies a signed mandatory decision with independent approval
      When the entitlement workflow revalidates the affected source versions
      Then one MandatoryRemedyAdjustment and its exact effect commit with ledger audit and outbox
      And independently owned rights outside that effect remain unchanged

    @alternative @OE-SF-008
    Scenario: Customer reports an order problem without changing money or rights
      Given an authenticated adult references an owned order
      When the adult submits an allowed issue category and bounded evidence references
      Then a privacy-safe case is returned
      And reporting alone changes neither money nor entitlement

    @negative @OE-SF-008
    Scenario: Voluntary refund command is unavailable
      Given an adult asks for a change-of-mind refund after purchase
      When the public Ownership and Entitlement operations are inspected or invoked
      Then no voluntary refund operation is available
      And the adult may only report a genuine order problem without a financial or right effect

    @security @OE-SF-008
    Scenario: Forged webhook and redirect cannot create a mandatory remedy
      Given a source has an invalid signature or only a browser redirect result
      When the workflow validates the financial fact
      Then MANDATORY_REMEDY_SOURCE_UNVERIFIED is returned
      And no amount provider payload fraud signal money or entitlement effect is exposed or committed

  Rule: OE-SF-009 Recall

    @happy @OE-SF-009
    Scenario: Independently approved recall blocks only its exact scope
      Given a MOD-SAFETY author prepared a recall and a different authorized human approved it
      When the allowlisted workflow activates the signed version
      Then only affected capabilities packs caches and offline licenses are invalidated
      And ownership provenance and unrelated capabilities remain

    @alternative @OE-SF-009
    Scenario: New approved recall version supersedes an active version
      Given an active recall has a newer independently approved replacement
      When the workflow applies the replacement version
      Then the old recall becomes SUPERSEDED and remains immutable
      And entitlement is recalculated from the new exact scope

    @negative @OE-SF-009
    Scenario: Unapproved recall cannot affect entitlement
      Given a recall lacks an independent approver or has a stale signature version
      When activation is attempted
      Then RECALL_APPROVAL_REQUIRED or RECALL_SOURCE_UNVERIFIED is returned
      And no ownership entitlement or license state changes

    @security @OE-SF-009
    Scenario: Support and Agent cannot author approve or apply recall
      Given a Support operator or Agent has an incident reference
      When that actor attempts a recall mutation or approval
      Then the action is denied and audited
      And only a masked case projection may be read by assigned Support

  Rule: OE-SF-010 Support adjustment

    @happy @OE-SF-010
    Scenario: Different humans propose and approve an allowlisted adjustment
      Given assigned Support proposes an exact case resource action and evidence set
      And a different authorized human approves the current version
      When the owning domain workflow applies the proposal before expiry
      Then only the approved effect commits with ledger audit outbox and idempotency outcome
      And the proposal cannot be reused for another resource or action

    @alternative @OE-SF-010
    Scenario: Insufficient evidence asks for only the missing safe evidence
      Given an assigned case lacks required proof
      When Support submits the proposal for review
      Then SUPPORT_EVIDENCE_INSUFFICIENT returns the approved missing categories
      And no activation secret ChildProfile media payment secret or ownership change is requested

    @negative @separation_of_duties @OE-SF-010
    Scenario: Proposer cannot approve the same adjustment
      Given a Support operator proposed an ownership-impacting action
      When the same identity attempts approval
      Then SUPPORT_SELF_APPROVAL_DENIED is returned and audited
      And the right remains unchanged

    @security @OE-SF-010
    Scenario: Agent and break glass cannot grant ownership
      Given an Agent or a platform break-glass identity targets an OwnershipRight
      When it attempts to grant transfer approve or apply an adjustment
      Then the action is denied even during an incident
      And the denied attempt contains no secret or unrelated customer data
