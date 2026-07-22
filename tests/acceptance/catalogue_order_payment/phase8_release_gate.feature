Feature: Catalogue Order Payment Phase 8 release gates
  Phase 8 records release evidence without authorizing production behavior.

  Background:
    Given Phase 1 through Phase 7 documentation is merged into master at "4158105"
    And production implementation is not authorized

  Scenario: Repository integration precedes human release gates
    When the Phase 8 gate packet is opened
    Then Gate 1 is recorded as passed by repository evidence
    And every changed path in the Phase 1 through Phase 7 merge is authorized
    And Finance Security Operations Legal Safety and Architecture co-signs remain pending

  Scenario Outline: Codex cannot close a human co-sign
    Given the "<authority>" co-sign has no named human reviewer
    When an AI-generated decision is presented
    Then the co-sign remains "AWAITING_REAL_COSIGN"
    And Gate 2 remains open

    Examples:
      | authority    |
      | Finance      |
      | Security     |
      | Operations   |
      | Legal        |
      | Safety       |
      | Architecture |

  Scenario: Missing co-sign blocks later gates
    Given at least one required Gate 2 co-sign is pending revised or rejected
    When Phase 8 status is reconciled
    Then O-031 review cannot close Gate 2
    And the reconciliation proposal is not promoted to contract candidate
    And payOS sandbox readiness is not approved
    And COP-I1 remains "NO_GO_PENDING_GATES"

  Scenario: O-031 requires named-human review
    Given O-031 renders are ready for review
    And no named human has approved every applicable state and viewport
    When visual gate status is evaluated
    Then O-031 remains "PENDING_HUMAN_REVIEW"
    And no human-approved visual baseline is created
    And SCREEN-COP-OP-ADJUSTMENT remains provisional

  Scenario: Contract candidate review does not change production contracts
    Given all earlier Phase 8 gates have closed
    When COP-RECON-CONTRACT-1.0.0-PROPOSAL is reviewed
    Then API event concurrency audit and outbox compatibility are reviewed together
    And production OpenAPI is not modified by the documentation review
    And database migration and RLS are not modified by the documentation review

  Scenario: Sandbox readiness excludes production access and real money
    Given the contract candidate gate has closed
    When a payOS sandbox scorecard and conformance plan are prepared
    Then only sandbox endpoints and provider test instruments are allowed
    And production credentials are forbidden
    And live-money transactions are forbidden
    And payOS is not described as a selected production provider

  Scenario: COP-I1 decision is limited to an inert comparison slice
    Given all Phase 8 predecessor gates have closed
    When authorized humans record a GO decision for COP-I1
    Then the authorized scope is provider-neutral comparison logic with a fake adapter
    And the slice cannot move money
    And the slice cannot create fulfillment
    And the slice cannot grant revoke or mutate Ownership or Entitlement

  Scenario: No refund flow is introduced by Phase 8
    When Phase 8 evidence is reconciled
    Then voluntary change-of-mind and self-service refund remain absent
    And verified mandatory remedy and chargeback remain controlled audited exceptions
