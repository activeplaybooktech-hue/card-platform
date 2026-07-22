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
    And payOS provider-connected non-production readiness remains fail-closed
    And COP-I1 remains "NO_GO_PENDING_GATES"

  Scenario: O-031 requires source remediation and named-human review
    Given O-031 DEFAULT CONFIRMATION and SUCCESS lack exact selected-record and proposal-effect context
    And no named human has approved every applicable state and viewport
    When visual gate status is evaluated
    Then the affected source rows are marked "REVISE_REQUIRED_EXACT_EFFECT_CONTEXT"
    And no human_result is filled by Codex
    And O-031 remains "PENDING_HUMAN_REVIEW"
    And no human-approved visual baseline is created
    And SCREEN-COP-OP-ADJUSTMENT remains provisional

  Scenario: Contract proposal requires deterministic concurrent idempotency
    Given two same-key same-request commands arrive concurrently
    When the idempotency claim is made atomically
    Then exactly one request becomes the executor
    And the other request observes the same stable in-progress operation
    And a same-key different-request command is rejected with "RECONCILIATION_IDEMPOTENCY_CONFLICT"
    And no duplicate domain audit outbox or external effect is created

  Scenario: Contract proposal distinguishes creation from aggregate mutation
    Given a new reconciliation run has no existing aggregate version
    When the run is created
    Then idempotency and bounded-window source uniqueness protect creation
    And If-Match is required only when an existing record or proposal aggregate is mutated

  Scenario: Backfill carries independent dry-run evidence
    Given a reconciliation backfill is requested beyond the normal rolling window
    When API-COP-039 is evaluated
    Then the bounded range reason dry-run result hash and counts are required
    And a different Finance approval reference is required
    And the backfill cannot automatically apply a correction

  Scenario: Reused events require explicit successor versions
    Given EVT-COP-029 and EVT-COP-032 already have unversioned payloads
    When proposed fields are added
    Then explicit successor event type and schema versions are required
    And existing consumers are not silently changed

  Scenario: Contract candidate review does not change production contracts
    Given all earlier Phase 8 gates have closed
    And all Phase 8 contract findings are resolved
    When COP-RECON-CONTRACT-1.0.0-PROPOSAL is reviewed
    Then API event concurrency audit and outbox compatibility are reviewed together
    And production OpenAPI is not modified by the documentation review
    And database migration and RLS are not modified by the documentation review

  Scenario: payOS non-production preflight fails closed without a sandbox
    Given official payOS documentation states there is no separate sandbox or staging environment
    And the documented test approach uses production API and real transactions
    When the payOS non-production preflight is evaluated
    Then provider-connected payOS conformance is "FAIL_CLOSED_NO_PAYOS_SANDBOX"
    And no payOS endpoint credential bank account identity or live-money transaction is used
    And only fake-adapter and offline-fixture evidence may be prepared after the ordered gates close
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
