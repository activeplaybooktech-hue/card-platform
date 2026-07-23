@documentation @phase7 @product_baseline @contract_proposal @release_gate @no_production
Feature: Catalogue Order Payment decision and contract readiness
  Phase 7 must record the selected Product baseline and make contracts reviewable
  without treating it as release approval or adding a refund flow.

  Background:
    Given the Phase 7 provisional Product decision is signed by direct task authority
    And required Finance Security Legal Safety or Architecture release co-signs remain pending
    And production implementation is not authorized

  Scenario: Finance authority uses the selected maker-checker baseline but remains release-gated
    When the OD-COP-018 Product baseline is reviewed
    Then Finance Operator may only review and propose an unapplied exact effect
    And a different Finance Approver is required for a sensitive effect
    And an allowlisted workflow applies only the approved proposal version
    And Finance and Security release co-signs remain pending

  Scenario: Selected v1 threshold has no monetary self-approval bypass
    Given a proposal has a non-zero money effect
    When its approval requirements are evaluated
    Then independent Finance approval is required by the selected Product baseline
    And the proposer cannot approve it

  Scenario: Metadata-only repair cannot widen into a money or rights effect
    Given an allowlisted evidence-link repair has zero money accounting fulfillment and rights effect
    When an authorized reviewer records the repair
    Then the repair is fully audited
    And no Order price payment transaction fulfillment ownership or entitlement changes

  Scenario: Reconciliation uses explicit authenticated sources
    When Order payment provider settlement and accounting facts are compared
    Then every source has identity version observed time and evidence hash
    And one source never silently overwrites another

  Scenario: Late fact creates linked evidence instead of rewriting a closed run
    Given a source fact arrives after its initial reconciliation window
    When a rerun or bounded backfill is authorized
    Then a new linked run records the late fact
    And the original run and snapshots remain immutable
    And no correction is automatically applied by the backfill

  Scenario: D-1 close accounts for delayed overnight settlement posting
    Given authenticated provider or bank facts may post after the overnight transfer window
    When the scheduled D-1 reconciliation close is evaluated
    Then it runs at 06:30 Asia/Ho_Chi_Minh
    And incremental comparison runs every 15 minutes
    And the previous seven days are reread on a rolling basis
    And a late fact is linked without rewriting a closed run

  Scenario: Same reconciliation command replay is stable
    Given a reconciliation command completed for an idempotency key
    When the same caller repeats the same canonical request with that key
    Then the original stable outcome is returned
    And no second transition event correction audit or outbox effect is created

  Scenario: Different request with the same reconciliation key is rejected
    Given a reconciliation command completed for an idempotency key
    When the same caller sends a different canonical request with that key
    Then the response is 409 RECONCILIATION_IDEMPOTENCY_CONFLICT
    And no money accounting fulfillment ownership or entitlement effect occurs

  Scenario: Reconciliation lifecycle events are versioned proposals
    When a record is created matched reviewed and closed
    Then the proposal identifies ReconciliationRecordCreated version 1
    And the proposal identifies ReconciliationMatched version 1
    And the proposal identifies ReconciliationReviewStarted version 1
    And the proposal identifies ReconciliationClosed version 1
    And no runtime event schema is claimed to be deployed

  Scenario: Mismatch and correction events use explicit documentation successors
    Given the existing EVT-COP-029 and EVT-COP-032 definitions remain unchanged
    When the documentation-complete contract candidate is reviewed
    Then EVT-COP-037 identifies ReconciliationMismatchDetected version 2
    And EVT-COP-038 identifies PaymentCorrectionApplied version 2
    And production consumer migration remains subject to Architecture approval

  Scenario: Correction apply is atomic and fail closed
    Given an exact correction has independent approval
    When audit or outbox evidence cannot commit with the correction reference
    Then the effect does not apply or remains explicitly unapplied
    And the original transaction remains unchanged

  Scenario: Payment correction cannot write entitlement directly
    Given an approved correction has a potential rights consequence
    When the allowlisted workflow records the Commerce result
    Then it emits a versioned verified source reference
    And MOD-ENT independently evaluates the rights effect
    And Commerce does not write OwnershipRight or Entitlement directly

  Scenario: Provider remains neutral while production selection is gated
    Given OD-010 requires a provider-neutral gateway
    And ODG-011 records a provider-named compatibility path
    When the adapter-pilot strategy is reviewed
    Then payOS is only an offline documentation and fixture profile
    And provider-connected payOS conformance is blocked while no separate sandbox exists
    And VNPAY is only the second adapter-conformance candidate
    And no provider is treated as approved for production
    And no production contract or adapter is changed

  Scenario: Voluntary and self-service refund remain absent
    When the Phase 7 decisions APIs events errors data and screens are reviewed
    Then there is no voluntary change-of-mind or self-service refund command
    And mandatory remedy and chargeback remain verified audited controlled exceptions

  Scenario: O-031 cannot be approved by documentation automation
    Given O-031 has 26 reviewable PNG files
    And destructive confirmation is render blocked
    When the Phase 7 review packet is prepared
    Then its remediated source is ready for named-human review
    And human visual approval remains pending
    And no visual baseline is created
    And the Adjustment screen remains provisional
