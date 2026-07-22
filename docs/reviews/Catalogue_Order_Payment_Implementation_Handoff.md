# Catalogue, Order & Payment — Implementation Handoff

## Handoff status

`DOCUMENTATION_HANDOFF_READY_WITH_BLOCKERS; NO_PRODUCTION_IMPLEMENTATION`

This handoff describes future implementation work. It does not authorize or claim changes to application code, services, workers, production OpenAPI, database migrations, RLS, infrastructure or a payment provider.

## Authority and source order

Future implementers must resolve ambiguity in this order:

1. Approved Catalogue, Order & Payment FRS and approved Product Owner decisions.
2. Approved Identity & Household and Ownership & Entitlement baselines, including ADR-002.
3. Module Business Rules, State Transitions, Permission Matrix Delta and Error Catalogue.
4. Versioned API, event and data contracts after their separate approval.
5. Runnable prototype/component and human-approved visual evidence.

The current OpenAPI is a compatibility baseline, not authorization to preserve caller-supplied buyer/amount truth or a provider-named webhook as the target design.

## Mandatory domain sequence

`Product/Offer → Cart → Quote → Checkout → Order → PaymentAttempt → Verified Payment → Fulfillment Request → Ownership/Entitlement Provisioning`

- Cart creates no ownership.
- Order does not mean payment succeeded.
- Return URL is not payment evidence.
- Final amount, currency, buyer and payable balance are derived and verified by the backend.
- One Order may have multiple PaymentAttempts.
- Digital and physical fulfillment have independent state.
- Payment success never writes entitlement directly.
- Child Play contains no commerce or paywall.
- No raw payment-card data is stored.
- No voluntary/change-of-mind or self-service refund flow exists.

## Proposed implementation slices

These slices are sequencing guidance only. Each production slice requires a separately approved task and file scope.

| Slice | Outcome | Allowed behavior | Entry gates | Exit evidence |
|---|---|---|---|---|
| COP-I0 | Decision and contract readiness | Resolve roles, provider profile, reconciliation policy, correction allowlist and contract gaps | Product Owner/Finance/Security/Legal as applicable | Signed decisions; compatibility analysis; versioned API/event/data proposals |
| COP-I1 | Provider-neutral comparison core | Deterministically compare authenticated normalized snapshots and classify match/mismatch/missing fact | COP-I0 comparison tuple and source contract approved | Unit/property tests for ordering, missing facts, duplicate facts and deterministic hashes |
| COP-I2 | Durable reconciliation record | Create versioned records, run evidence and append-only history; no correction apply | Data model, migration/RLS plan, service identity and audit/outbox design approved | Integration tests for idempotency, concurrency, audit fail-closed and replay |
| COP-I3 | Read-only reconciliation queue | Authorized masked list/detail for O-031; no money/rights mutation | Canonical role, API read contract and O-031 human visual approval | Authorization/privacy/accessibility/E2E evidence |
| COP-I4 | Unapplied correction proposal | Record exact proposal and evidence reference only | Proposer role, reason taxonomy and correction allowlist approved | Self-approval denial, stale-version and different-payload idempotency tests |
| COP-I5 | Independent approval and apply | Apply one exact append-only PaymentCorrection through an allowlisted workflow | `OD-COP-018`, accounting semantics, recent-auth, audit/outbox and event contracts approved | Dual-control, at-most-once, rollback/forward-fix and incident recovery evidence |
| COP-I6 | Fulfillment and rights handoff | Emit verified fulfillment/source facts; owning domain evaluates exact rights effect | Versioned MOD-ENT contract and ownership security review approved | Contract tests proving no direct Commerce rights write and owned-core preservation |

No slice may skip directly from client return, webhook receipt or Order creation to fulfillment or rights provisioning.

## Component responsibilities for future tasks

| Component | Responsibility | Must not do |
|---|---|---|
| Commerce domain | Cart/Quote/Order/payment aggregates, normalized verified financial facts and reconciliation records | Trust client totals; store PAN/CVV; write entitlement directly |
| Payment adapter | Provider-specific handoff, status verification and authenticated webhook normalization | Expose provider secret to clients; treat return URL as truth |
| Reconciliation workflow | Bounded runs, source snapshots/hashes, comparison, mismatch queue, controlled correction | Rewrite original transactions; auto-approve its proposal without policy evidence |
| Audit/outbox | Durable actor/service, purpose, before/after safe state, correlation, idempotency and approval evidence | Sample away or silently lose critical mutation evidence |
| Fulfillment workflow | Separate digital and physical request/state with safe retry | Infer rights from Order or payment alone |
| Ownership/Entitlement domain | Evaluate verified, versioned source facts and apply exact rights changes | Accept direct client or Commerce-table rights mutation |
| Operator UI | Masked read, proposal and approval surfaces according to permission and visual contracts | Become an authorization boundary; expose raw provider/customer/card data |

## Contract handoff

The following are gaps, not approved production contracts:

- `API-COP-021`: read verified payment status.
- `API-COP-022`: return navigation only.
- `API-COP-023`: provider webhook compatibility surface; provider selection remains open.
- `API-COP-034`: internal mandatory remedy/correction record; never a public refund endpoint.
- `API-COP-036`: masked reconciliation queue read.
- `API-COP-037`: versioned reconciliation resolution proposal/apply boundary.
- `API-COP-038`: rejected consumer refund surfaces; must remain absent.

Before implementation, contract work must define stable request/response schemas, authenticated actor/service identity, resource/purpose guards, idempotency and correlation headers, expected version, privacy-safe errors, compatibility/rollback behavior and a provider-neutral verification envelope.

The Event Matrix must also reconcile the lifecycle events named by State Transitions. `ReconciliationMismatchDetected` and `PaymentCorrectionApplied` already exist as proposals; create/match/review/close coverage remains a contract gap and must not be invented in runtime code.

## Data and transaction handoff

Future data design must prove:

1. One Order/intent supports multiple PaymentAttempts with a unique attempt number.
2. Provider event ID, normalized transaction reference, run/reference comparison key and command idempotency key have appropriate uniqueness scopes.
3. Reconciliation records use expected-version concurrency and deterministic lock order.
4. Same command replay returns the original outcome; same key with different payload has no effect.
5. Correction, audit and outbox commit atomically or remain explicitly unapplied.
6. Original transaction, Order history and reconciliation evidence are immutable/correction-linked.
7. Source snapshots are minimized and protected; raw webhook body retention remains opt-in behind approval.
8. RLS stays enabled as defense in depth and business-critical writes go through Core API.

Migration, RLS, seed, retention, backfill, rollback and forward-fix plans are required future deliverables. None are created by Phase 6.

## Security, privacy and operations gates

- Deny by default and derive buyer/account/resource authority server-side.
- Validate webhook signature, timestamp and replay before normalization.
- Verify the exact financial tuple and source identity.
- Redact secrets, PAN, CVV and unnecessary provider/customer data from storage, fixtures, logs and telemetry.
- Require purpose-bound operator access, recent authentication where policy requires it and different proposer/approver identities.
- Block mutation when durable audit or approval evidence cannot be written.
- Define reconciliation source, cadence, bounded window, timezone/cutoff, watermark, late arrival, rerun/backfill, aging, escalation and source SLA before production scheduling.
- Define observability for run completeness, mismatch aging, duplicate success, unverified source, correction failure, audit/outbox lag and replay without inventing an unapproved SLA.

## Test handoff

At minimum, a future implementation task must add and pass:

- unit/property tests for exact tuple comparison, missing facts, stable normalization/hash and ordering independence;
- contract tests for status verification, webhook authentication, privacy-safe errors, idempotency and version conflicts;
- integration tests for duplicate/out-of-order/late webhooks, concurrent run/apply, audit/outbox failure and retry;
- authorization/RLS negative tests for cross-account access, Support/Agent mutation and self-approval;
- end-to-end tests for unknown payment, mismatch queue, read-only review, proposal, approval/apply and independent digital/physical fulfillment;
- ownership contract tests proving payment/correction does not write entitlement directly and unrelated owned core survives;
- log/fixture scans proving no raw card data or provider secret;
- visual/accessibility tests only after human approval of the corresponding screen evidence.

The acceptance baseline is `tests/acceptance/catalogue_order_payment/`, including the expanded `reconciliation.feature`. Passing documentation Gherkin does not prove runtime implementation.

## Definition of Ready for a production implementation task

- [ ] The task explicitly authorizes its production file scope.
- [ ] `OD-COP-018` is approved with canonical roles and exact approval rules.
- [ ] Provider/adapter verification profile is approved, or the slice is demonstrably provider-neutral and provider-free.
- [ ] Reconciliation operational policy and correction allowlist/accounting semantics are approved.
- [ ] API, event and data contracts are versioned with compatibility analysis.
- [ ] Migration/RLS, retention, backfill and rollback/forward-fix plans are reviewed.
- [ ] Threat model and abuse cases cover webhook forgery/replay, duplicate capture, operator fraud and evidence tampering.
- [ ] O-031 has human visual approval before implementation becomes a visual baseline.
- [ ] No refund flow has been introduced.

## Phase 6 handoff boundary

Phase 6 changes documentation, acceptance and traceability only. It does not install a provider, alter production contracts, create database migrations/RLS, implement APIs/workers/UI, provision infrastructure, approve visuals or close Product Owner decisions.

## Phase 7 handoff addendum

Phase 7 prepares COP-I0 evidence and selects a provisional Product baseline without authorizing production COP-I1 or later:

- `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md` records Product selection of maker-checker roles, 15/5-minute recent-auth maxima, authenticated bank/acquirer settlement truth, 15-minute incremental runs, the `06:30 Asia/Ho_Chi_Minh` D-1 close, rolling seven-day reread and the correction allowlist. Required Finance/Security/Legal/Safety/Architecture release co-signs remain pending.
- `docs/reviews/Catalogue_Order_Payment_Phase_7_Research_and_Implementation_Decision.md` records the provider research and implementation decision. The domain stays provider-neutral; payOS is an offline documentation/fixture profile only because no separate sandbox is documented, and VNPAY may be researched later as a non-production conformance candidate. No production provider is selected.
- `docs/requirements/03_catalogue_order_payment/Reconciliation_Contract_Proposal_v1.md` defines the versioned documentation proposal for API 039–045, event 033–036, idempotency conflict and data/concurrency/audit/outbox boundaries.
- `docs/reviews/O-031_Human_Visual_Review_Packet.md` is ready for a named human; O-031 remains pending and Adjustment remains provisional.

The Event Matrix and Error Catalogue now contain proposal-level coverage for the former Phase 6 gaps. This is not formal production contract approval. Release co-signs, production provider due diligence/selection, formal schemas/OpenAPI, migration/RLS/retention, runtime security evidence, visual approval and production task authority still block production implementation.
