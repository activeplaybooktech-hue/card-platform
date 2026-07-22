# Catalogue, Order & Payment — Reconciliation Review

## Status

`REVIEW_COMPLETE; READY_FOR_IMPLEMENTATION_PLANNING_WITH_BLOCKERS; PRODUCTION_NOT_AUTHORIZED`

- Review date: `2026-07-21`
- Scope: `UC-COM-001 / COP-SF-012`
- Canonical Operator screen: `O-031`
- Related provisional screen: `SCREEN-COP-OP-ADJUSTMENT`
- Product boundary: no voluntary/change-of-mind or self-service refund in consumer v1

## Outcome

The requirement chain is internally consistent for a provider-neutral reconciliation capability. It preserves the authoritative commerce sequence:

`Product/Offer → Cart → Quote → Checkout → Order → PaymentAttempt → Verified Payment → Fulfillment Request → Ownership/Entitlement Provisioning`

Reconciliation verifies and compares provider, Order, payment and settlement facts. It does not replace backend/provider verification, infer payment from a return URL, create fulfillment by itself or write ownership/entitlement directly. A mismatch remains non-applied until an authorized workflow has verified evidence, an exact correction and the required independent approval.

The read-only comparison and review portions are suitable for implementation planning. Final correction/remedy mutation is blocked by unresolved authority, contract and operational-policy decisions.

## Sources reconciled

1. `Catalogue_Order_Payment_FRS.md`, especially sections 11, 12, 15, 17, 18, 20, 21 and 25.
2. `Business_Rules.csv`: `BR-PAY-003..009`, `BR-RECON-001..002`, `BR-REMEDY-001..004`, `BR-COM-OPS-002..003`.
3. `State_Transitions.csv`: `PAYMENT_ATTEMPT`, `PAYMENT_WEBHOOK_RECEIPT` and `RECONCILIATION_RECORD`.
4. `Permission_Matrix_Delta.csv`: `PERM-COP-012`, `PERM-COP-013`, `PERM-COP-017`, `PERM-COP-018`, `PERM-COP-021`, `PERM-COP-022`, `PERM-COP-023`.
5. `Error_Catalogue.csv`: payment verification/mismatch errors, `RECONCILIATION_MISMATCH`, `RECONCILIATION_STATE_CONFLICT`, `MANUAL_ADJUSTMENT_APPROVAL_REQUIRED`, `AUDIT_WRITE_FAILED`, `SERVICE_PERMISSION_DENIED`.
6. `API_Gap_Matrix.csv`: `API-COP-021..023`, `API-COP-034`, `API-COP-036..038`.
7. `Event_Matrix.csv`: `EVT-COP-012`, `EVT-COP-014..016`, `EVT-COP-029`, `EVT-COP-031..032`.
8. `Data_Impact_Matrix.csv`: `PaymentAttempt`, `PaymentTransactionReference`, `PaymentWebhookReceipt`, `ReconciliationRecord`, `MandatoryRemedyAdjustmentReference`.
9. `O-031.md`, `SCREEN-COP-OP-ADJUSTMENT.md`, Visual Batch D evidence and acceptance tests.
10. ADR-002 Ownership & Entitlement boundary, ADR-011 observability baseline and the Security/Payment review.

## Requirement cross-check

| Concern | Locked requirement | Evidence | Review result |
|---|---|---|---|
| Payment truth | Only authenticated backend/provider verification or trusted reconciliation evidence can establish verified payment | `BR-PAY-003..006`; `API-COP-021..023` | Consistent |
| Return navigation | Return URL is navigation only and cannot mark an Order paid | `API-COP-022`; payment acceptance | Consistent |
| Webhook handling | Signature, timestamp and replay validation precede normalization; processing is idempotent | `BR-PAY-004..005`; webhook states/events | Consistent |
| Financial tuple | Amount, currency, merchant account, Order reference and payable balance are server-verified | `BR-PAY-006`; FRS §11 | Consistent |
| Duplicate success | A second success does not fulfill twice; it enters reconciliation/security handling | `BR-PAY-007`; `EVT-COP-016`; FRS §11 | Consistent |
| Unknown outcome | `UNKNOWN` blocks unsafe retry and schedules reconciliation | `BR-PAY-008`; `EVT-COP-014` | Consistent |
| Reconciliation record | Match/mismatch is durable, versioned and linked to source snapshot/hash and run | `BR-RECON-001`; `ReconciliationRecord` | Consistent |
| Correction | No silent overwrite; correction is linked, append-only, idempotent and independently approved | `BR-RECON-002`; `EVT-COP-032` | Consistent but mutation blocked |
| Audit/outbox | Critical mutation fails closed if durable audit cannot be written | `BR-COM-OPS-002..003`; `AUDIT_WRITE_FAILED` | Consistent |
| Rights boundary | Payment success and payment correction do not write ownership/entitlement directly | FRS §12; ADR-002; `EVT-COP-012` | Consistent |
| Remedy boundary | Order problem is inert; verified mandatory remedy is an exception, not a refund feature | `BR-REMEDY-001..004`; `EVT-COP-030..031` | Consistent |
| Operator UX | O-031 exposes masked evidence and proposal flow; final-effect states stay blocked | O-031; Adjustment; Batch D review | Consistent; human review pending |

## Reconciliation invariants

The future implementation must preserve all of the following:

1. Missing required comparison facts are a mismatch, never an implicit match.
2. A run records source identity/version, bounded comparison window, snapshot or content hash, run reference and observed timestamps.
3. Provider evidence is authenticated before it is eligible for comparison.
4. A successful comparison may close a reconciliation record; it does not itself create a new charge, Order, fulfillment or entitlement.
5. A mismatch cannot silently update the original Order, PaymentAttempt or transaction reference.
6. Expected-version checks guard assignment, proposal, approval, apply and close.
7. Same idempotency key and same payload returns the original outcome. Same key with a different payload is rejected without an effect; the exact error contract remains open.
8. Proposer and approver are different authorized identities whenever independent approval is required.
9. Support and Agent identities cannot apply money- or rights-impacting corrections.
10. A correction applies at most once, links to the original immutable transaction and emits through an outbox only after the required durable audit evidence commits.
11. Any ownership/entitlement effect is an exact, source-scoped, separately authorized handoff to `MOD-ENT`; Commerce does not write rights directly.
12. Raw PAN, CVV, provider secrets or unnecessary raw payment payloads are never persisted or logged.

## Findings and disposition

| ID | Severity | Finding | Disposition |
|---|---:|---|---|
| COP-REC-001 | Blocking | Product has selected `FINANCE_OPERATOR`, different `FINANCE_APPROVER`, four-eyes scope and 15/5-minute recent-auth maxima; canonical role propagation and Finance/Security release co-signs remain open. | Keep final correction/remedy apply disabled until co-signs, formal permission contract and runtime proof exist. |
| COP-REC-002 | Blocking | OD-010 stays provider-neutral; payOS is an offline documentation/fixture profile only because no separate sandbox is documented, while VNPAY may be researched later as a non-production conformance candidate. The production provider and cryptographic/operational profile remain open under `ODG-011`. | No provider endpoint or verifier may be treated as production-approved; no connected payOS test is permitted in this phase. |
| COP-REC-003 | Blocking | Product has selected authenticated bank/acquirer settlement truth, 15-minute increments, `06:30 Asia/Ho_Chi_Minh` D-1 close, rolling seven-day reread and immutable rerun/backfill; Finance/Operations co-sign and source contract remain open. | Do not schedule production runs until co-signs, contracted source availability and runtime controls are approved. |
| COP-REC-004 | Blocking | Product has selected the exact correction allowlist and accounting-effect categories; Finance/Legal/Security/Safety release co-signs remain open. | Read, compare and unapplied proposal planning may proceed under separate task; apply remains blocked. |
| COP-REC-005 | High | Phase 7 now catalogues proposal-level `ReconciliationRecordCreated`, `ReconciliationMatched`, `ReconciliationReviewStarted` and `ReconciliationClosed` events. | Formal versioned event-schema and compatibility approval remain required; no runtime event is approved by this review. |
| COP-REC-006 | High | Phase 7 now catalogues proposal-level `RECONCILIATION_IDEMPOTENCY_CONFLICT` for same-key/different-payload rejection. | Formal error-contract approval and contract tests remain required; no runtime code is authorized. |
| COP-REC-007 | High | Run partitioning, uniqueness, locking and concurrent close/apply constraints are not defined in an approved data contract. | Data design, migration/RLS plan and concurrency proof are required in a separately authorized implementation task. |
| COP-REC-008 | Medium | Raw webhook-body retention is decision-gated. | Default future design to normalized facts plus body hash; storing raw bodies requires Security/Privacy/Finance approval and encryption controls. |
| COP-REC-009 | Medium | O-031 awaits human visual approval; Adjustment is provisional and its final-effect states are blocked. | A future read-only Operator slice may use O-031 only after visual approval. Do not promote the provisional Adjustment ID. |
| COP-REC-010 | Pass | No refund endpoint, aggregate, event, state, queue, CTA or acceptance flow exists in the target module. | Preserve. Mandatory remedy/correction and external chargeback remain controlled exceptions. |

## Security and negative-path result

- Invalid, replayed, unverified, missing or mismatched provider facts cannot mark an Order paid or create fulfillment.
- Late and out-of-order facts are reconciled against current server state and do not reverse a terminal decision silently.
- Cross-account and unnecessary provider/customer data are absent from the Operator projection.
- Stale version, duplicate apply, self-approval, Support/Agent apply, missing audit and different-payload idempotency reuse all fail without financial, fulfillment or rights effects.
- Critical financial/audit telemetry is not sampled away; exact production telemetry policy remains governed by ADR-011 and programme decisions.

## Review conclusion

`COP-SF-012` is documentation-complete for implementation planning, not implementation-ready for production mutation. The next authorized work may prepare a versioned contract proposal and a provider-neutral, read-only comparison slice. Production scheduling, provider integration, schema/migration/RLS work, correction apply, fulfillment or entitlement provisioning require separate task authorization and the blockers above to be closed.

## Phase 7 addendum

Phase 7 converts the contract gaps identified above into `COP-RECON-CONTRACT-1.0.0-PROPOSAL`: API 039–045, `EVT-COP-033..036`, `RECONCILIATION_IDEMPOTENCY_CONFLICT` and the run/source/comparison/proposal/decision/outbox data boundaries are now catalogued as proposals.

The provisional Product decision in `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md` selects the operating values, Finance maker-checker authority and correction allowlist: authenticated merchant-bank/acquirer settlement truth, 15-minute incremental comparison, `06:30 Asia/Ho_Chi_Minh` D-1 close, rolling seven-day reread and immutable linked rerun/backfill. Finance, Security, Legal, Safety and Architecture release co-signs remain pending where applicable. This review therefore remains a documentation review, not approval to schedule reconciliation or apply a correction in production.
