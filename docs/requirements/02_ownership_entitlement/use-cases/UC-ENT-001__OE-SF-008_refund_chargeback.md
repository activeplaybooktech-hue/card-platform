# UC-ENT-001 / OE-SF-008 — Mandatory remedy, financial correction and chargeback

## 1. Document metadata

- Status `APPROVED`; baseline `OWNERSHIP-ENTITLEMENT-1.0`; Phase 2 requirement/contract readiness complete; production runtime not implemented.
- Product Owner signed the no-voluntary-refund policy and the related Ownership & Entitlement decisions on 2026-07-21. Legal, Finance and Security release review remains an explicit implementation gate where applicable.

## 2. Capability ID

`CAP-05; CAP-06; CAP-17`.

## 3. Feature ID

`COM-001; ENT-001` dependency.

## 4. Use Case ID

Canonical entitlement context `UC-ENT-001`; Subflow `OE-SF-008`. Commerce owns the monetary transaction; this subflow owns only the deterministic entitlement effect of a verified mandatory remedy, correction or chargeback fact.

## 5. Module owner

Financial source `MOD-COMMERCE`; legal obligation `MOD-LEGAL`; entitlement effect `MOD-ENT`; audit `MOD-AUDIT`.

## 6. Primary and secondary actors

Customer reporting an order problem, verified Commerce/reconciliation service, Legal/Finance decision owner, Support proposer and independent approver. A customer, Support operator or Agent cannot create a financial completion fact or directly mutate ownership.

## 7. Business goal

Áp dụng biện pháp khắc phục bắt buộc, correction hoặc chargeback đã được xác minh lên quyền bằng ledger bất biến; không cung cấp voluntary/change-of-mind refund và không suy diễn từ redirect hoặc trạng thái client.

## 8. Trigger

Verified mandatory-remedy decision, provider correction/reversal, confirmed chargeback or reconciliation discrepancy. A customer report creates only a privacy-safe case and never changes money or entitlement.

## 9. Preconditions

Verified order/payment/ownership references; trusted financial or legal source; exact approved effect; current entitlement, activation, transfer and recall versions; idempotency and correlation IDs; required independent approval present.

## 10. Success postconditions

Exactly one linked `MandatoryRemedyAdjustment` or chargeback outcome is committed with its approved entitlement effect, immutable ledger/audit/outbox and resolver refresh. Physical ownership and owned digital core change only when the verified mandatory decision explicitly requires it.

## 11. Minimum guarantee on failure

No financial fact is double-applied; no partial ownership, grant or offline-license change; current rights remain explainable; provider payload, payment secret, fraud evidence and ChildProfile data are excluded from user-facing responses and telemetry.

## 12. In scope

Order-problem intake, verified mandatory remedy/correction, pending/completed/reversed adjustment, chargeback review/suspend/reinstate, conflict guards, appeal and append-only compensation.

## 13. Out of scope

Voluntary or change-of-mind refund, self-service refund approval, provider-specific implementation, tax/legal interpretation and production database/API implementation. Mandatory statutory or contractual remedies are never disabled by the Product Owner policy.

## 14. Main flow

1. Receive a signed verified remedy/correction/chargeback fact from the allowlisted Commerce, Legal or reconciliation boundary.
2. Normalize and deduplicate the source; a browser redirect is evidence only and cannot complete the flow.
3. Load order, ownership, subscription, grant, license, transfer and recall versions.
4. Validate the approved effect, required authorization and independent approval.
5. Append `MandatoryRemedyAdjustment` and the linked entitlement-ledger entry.
6. Apply only the exact approved source/right/grant/license transition.
7. Commit mutation, audit, outbox and idempotency outcome atomically, then re-resolve access.

## 15. Alternative flows

A customer order-problem report creates an unchanged-rights case; a pending verified remedy blocks conflicting transfer; a confirmed chargeback opens bounded review; a resolved chargeback reinstates access through a new corrective entry; a correction links to the original record instead of rewriting it.

## 16. Exception flows

Unverified or replayed provider event, amount/reference mismatch, missing approval, stale ownership version, transfer/recall conflict, Support self-approval, audit failure or client redirect attempt all fail closed without an entitlement effect and return a recoverable case or reconciliation path.

## 17. Business Rules

`BR-REFUND-001..010`, retained as compatibility IDs but defined as mandatory-remedy/correction rules; `BR-COM-002..005`; `BR-OWN-010..012`; `BR-ENT-005`.

## 18. Field validations

Opaque adjustment/order/payment/ownership IDs; verified source uniqueness; amount/currency/order snapshot consistency; reason allowlist; approved effect version; no PAN, CVV, raw provider payload, activation secret or ChildProfile data.

## 19. Authorization

Only an allowlisted Commerce/Legal/reconciliation workflow applies a verified source fact. Support may propose or escalate; an independent human approves high-impact adjustment classes; the workflow service applies the exact approved transition. Customer and Agent are denied direct application.

## 20. Recent-auth requirement

Order-problem submission and sensitive support actions use the server-owned purpose/TTL mapping. Provider processing uses service identity, signature and replay verification rather than UI authentication.

## 21. Rate limit and risk control

Report loops, duplicate events and abnormal chargebacks are rate-limited and audited. Internal risk signals remain hidden; high-impact denial or suspension provides a privacy-safe review/appeal path.

## 22. Privacy

Expose only the permitted case status, verified effect and next step. Hide raw provider payload, fraud signals, reviewer identity, counterpart identity and unrelated Household or ChildProfile information.

## 23. Audit

Record source category and hash, permitted financial values, before/after entitlement state, approval identities in restricted audit, decision/policy versions, correlation/idempotency and correction lineage. Audit cannot contain payment or activation secrets.

## 24. UI screens and states

No P0 refund screen exists because voluntary refund is outside v1. Order-problem or mandatory-remedy messaging belongs to a future Commerce/Support visual batch and must state that reporting alone does not change money or rights.

## 25. Data read/write

Read order/payment/ownership/subscription/grant/license/transfer/recall; write `MandatoryRemedyAdjustment`, approved transitions, ledger, audit/outbox/idempotency. No production schema is prescribed by this requirement baseline.

## 26. Transaction boundary

The entitlement adjustment and mandatory evidence commit atomically. The external monetary transaction remains owned and reconciled by Commerce.

## 27. Locking

Serialize by verified source/adjustment and affected ownership source. Use the published deterministic lock order with transfer, activation and recall workflows.

## 28. Idempotency

A verified event applies once; the same order-problem request returns the current case; correction/reversal creates a new linked entry and never mutates the historical adjustment.

## 29. Concurrency

Remedy, transfer, activation and recall races resolve by expected state/version and the conflict matrix. One terminal fact lineage wins for each source version; losers receive current authorized state and a recovery action.

## 30. API mapping

Versioned candidate operations are `POST /v1/order-problems`, `GET /v1/order-problems/{case_id}` and internal `POST /internal/v1/mandatory-remedy-adjustments`. The candidate contract does not expose a voluntary-refund command.

## 31. Event mapping

Versioned candidate events are `OrderProblemReported`, `MandatoryRemedyVerified`, `MandatoryRemedyApplied`, `MandatoryRemedyReversed`, `ChargebackOpened`, `ChargebackResolved` and `EntitlementAdjusted`.

## 32. Error mapping

`ORDER_PROBLEM_DUPLICATE`, `MANDATORY_REMEDY_NOT_VERIFIED`, `MANDATORY_REMEDY_SOURCE_UNVERIFIED`, `MANDATORY_REMEDY_STATE_CONFLICT`, `CHARGEBACK_REVIEW_REQUIRED`, `TRANSFER_NOT_ALLOWED`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Reconcile the trusted source, retry idempotently, append a linked correction, route the privacy-safe appeal/support path and restore through an approved corrective transition. Never silently edit the ledger or infer success from client state.

## 34. Telemetry

Allow outcome, reason category, amount band, source hash and correlation ID. Exact financial values live only in the restricted financial audit where required. Payment secrets, activation secrets, ChildProfile data and raw fraud evidence are prohibited.

## 35. NFR

Financial idempotency, exact reconciliation, append-only correction, atomic entitlement effect, separation of duties, privacy-safe explanation and deterministic conflict handling.

## 36. Gherkin scenarios

Validated acceptance scenarios cover report-only behavior, verified mandatory application, duplicate event, pending transfer conflict, chargeback suspend/reinstate, unverified source rejection, Support/Agent denial, self-approval denial and audit rollback.

## 37. Negative-security scenarios

Forged webhook, redirect-as-success, replay, amount tamper, customer or Support direct application, Agent action, self-approval, stale transfer race and audit bypass.

## 38. Dependencies

Commerce source verification, legal/finance decision record, ownership/activation/transfer/subscription/recall/support subflows, audit and the versioned Ownership & Entitlement contract candidate.

## 39. Owner Decisions

`OD-012`, `OE-ODG-017`, `OE-ODG-018` are approved. The Product Owner directive excludes voluntary refund while preserving mandatory legal/contractual remedies and append-only correction.

## 40. Traceability

`CAP-05/CAP-06 → COM-001/ENT-001 → UC-ENT-001/OE-SF-008 → BR-REFUND-* → MANDATORY_REMEDY_ADJUSTMENT → TR-OE-P2-008 → tests/acceptance/02_ownership_entitlement/UC-ENT-001_phase2_lifecycles.feature`.

## 41. Definition of Ready

Source verification, conflicts, adjustment model, authorization, recovery, audit and compatibility behavior are explicit; Product Owner dependencies are approved or signed provisional.

## 42. Definition of Done

Requirement and contract-candidate acceptance is testable without deleting provenance, exposing secrets or trusting client state. Production runtime, migration/RLS evidence and Legal/Finance release sign-off remain implementation gates rather than unresolved requirement defects.
