# UC-ENT-001 / OE-SF-004 — Subscription lifecycle

## 1. Document metadata

- Status: `APPROVED`
- Baseline: `OWNERSHIP-ENTITLEMENT-1.0`
- Phase: `PHASE_2`
- Priority: `P0`; visual scope `DEFERRED_NON_P0`; runtime implementation `NOT AUTHORIZED`.

## 2. Capability ID

`CAP-05; CAP-06`.

## 3. Feature ID

`ENT-001`; subscription-specific canonical feature/use-case decomposition remains a programme gap.

## 4. Use Case ID

Canonical `UC-ENT-001`; Subflow `OE-SF-004`. This is not a new canonical Use Case.

## 5. Module owner

`MOD-ENT`, with `MOD-COMMERCE`, `MOD-IAM`, `MOD-AUDIT` dependencies.

## 6. Primary and secondary actors

Primary `ADULT_AUTHENTICATED` subscriber PersonAccount; authorized adult readers, verified commerce workflow, entitlement resolver and audit/outbox are secondary. Household `R-OWNER` is not subscription ownership proof. Caregiver is use-only within scope. Agent cannot grant, apply mandatory remedy or approve.

## 7. Business goal

Quản lý subscription entitlement có thời hạn minh bạch mà không làm mất owned digital core.

## 8. Trigger

Verified initial payment, renewal, past-due signal, grace entry, cancel-at-period-end request, expiry, mandatory correction or termination.

## 9. Preconditions

Adult/account/Household scope valid; product/plan version known; payment source verified server-side; mutation carries idempotency/correlation and required versions.

## 10. Success postconditions

Subscription state, period, source and ledger/audit/outbox commit consistently; resolver re-evaluates access; owned core remains unchanged.

## 11. Minimum guarantee on failure

No partial subscription/entitlement mutation, no duplicate renewal, no owned-core removal and no false success from client redirect.

## 12. In scope

Create, renew, past due, seven-day grace, cancel at period end, expire, mandatory-correction/termination references, upgrade/downgrade impact and multiple-source resolution.

## 13. Out of scope

Provider selection, price/tax implementation, payment API, UI/visual, migration/RLS and exact grace/quota values.

## 14. Main flow

1. Receive verified payment/reconciliation source.
2. Authorize normalized subscription command and resolve idempotency.
3. Validate plan/version/period/account-Household scope.
4. Lock subscription/business source and validate transition.
5. Create/update Subscription and EntitlementSource.
6. Append ledger, audit, outbox and idempotency outcome atomically.
7. Re-resolve effective entitlement across subscription and non-subscription sources.
8. Return state/period/cancel information without provider secret.

## 15. Alternative flows

Renewal replay returns committed period; cancel-at-period-end retains access until approved period end; one source expires while owned/shared source remains; downgrade queues a future effective plan subject to decision.

## 16. Exception flows

Invalid/replayed provider event, stale period, unknown plan, audit failure, mandatory-remedy conflict or Agent/direct-client grant all fail closed.

## 17. Business Rules

`BR-SUB-001..010`, `BR-ENT-003`, `BR-ENT-005`, `BR-ENT-009..014`, `BR-COM-002..005`.

## 18. Field validations

Opaque subscription/account/Household IDs; versioned plan; server-derived period; allowed currency/provider references; monotonic event version; no PAN/CVV/provider secret.

## 19. Authorization

Core API boundary; owner manages own permitted subscription; caregiver cannot change plan; support uses proposal workflow; Agent denied; unknown service denied.

## 20. Recent-auth requirement

Cancel, payment-method and high-impact plan changes use the signed server-side purpose/TTL matrix; the client never hard-codes or selects it.

## 21. Rate limit and risk control

Versioned command/provider-event rate and replay controls; abnormal renewal/correction loops audited; thresholds not exposed.

## 22. Privacy

Return plan/period/source category only; do not expose provider payload, payment credential, other Household data or child-directed commerce.

## 23. Audit

Record actor/service, subscription/source, prior/new state/period, plan version, verified financial reference, outcome and correlation/idempotency refs; exclude payment secrets.

## 24. UI screens and states

Future Visual Batch C uses `F-047` for ACTIVE, PAST_DUE, GRACE, CANCEL_AT_PERIOD_END and EXPIRED/owned-core-retained states. Phase 2 creates no screen/prototype/PNG.

## 25. Data read/write

Read plan/payment source/account/Household/owned sources; write logical Subscription, EntitlementSource, ledger, audit/outbox and idempotency result. No final schema prescribed.

## 26. Transaction boundary

Subscription transition, entitlement-source effect, ledger, audit, outbox and idempotency outcome commit atomically; payment handling remains in Commerce.

## 27. Locking

Serialize by subscription/business source and expected version; exact database mechanism deferred.

## 28. Idempotency

Same provider event and same command intent apply once; reused key with different intent conflicts; renewal period cannot duplicate.

## 29. Concurrency

Renewal/cancel/mandatory-correction/downgrade races resolve by verified event ordering and expected version; a stale action cannot restore an expired or terminated source.

## 30. API mapping

Missing subscription state and cancel-at-period-end boundaries; existing entitlements list is insufficient. Phase 2 only records `API_Gap_Matrix.csv`.

## 31. Event mapping

Candidates: `SubscriptionActivated`, `SubscriptionRenewed`, `SubscriptionPastDue`, `SubscriptionCancelled`, `SubscriptionExpired`; no schema published.

## 32. Error mapping

`SUBSCRIPTION_NOT_FOUND`, `SUBSCRIPTION_PAST_DUE`, `SUBSCRIPTION_EXPIRED`, `SUBSCRIPTION_STATE_CONFLICT`, `PAYMENT_SOURCE_UNVERIFIED`, `RECENT_AUTH_REQUIRED`, `IDEMPOTENCY_KEY_REUSED`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Reconcile verified provider state, retry same intent, refresh version, explain retained owned core and route billing/support without silently editing rights.

## 34. Telemetry

Allow state transition, plan category, period bucket, outcome, provider-reference hash and correlation; prohibit payment/child/secret data.

## 35. NFR

Financial-event idempotency, monotonic period/state, explainable source resolution, owned-core preservation, privacy and atomic audit.

## 36. Gherkin scenarios

Validated acceptance: activate, renew, duplicate event, past due, seven-day grace, cancel at period end, expiry with owned core retained, upgrade/downgrade, mandatory correction and audit failure.

## 37. Negative-security scenarios

Client redirect grants access, forged webhook, replay, caregiver/Agent cancellation, cross-Household lookup, stale event resurrection and payment-secret logging.

## 38. Dependencies

Commerce payment/reconciliation, resolver/ledger, Identity authorization, Mandatory Remedy subflow and signed Owner Decisions.

## 39. Owner Decisions

`OE-ODG-016` grace/downgrade; `OE-ODG-017` mandatory correction; `OD-012`; signed provisional plan/provider decisions `OD-007..013`; `OE-ODG-010` recent-auth mapping.

## 40. Traceability

`CAP-05/CAP-06 → ENT-001 → UC-ENT-001/OE-SF-004 → BR-SUB-* → SUBSCRIPTION → TR-OE-P2-004`.

## 41. Definition of Ready

State/rules/errors/recovery exist; owned-core invariant explicit; numeric/commercial dependencies are approved/signed-provisional and provider authority remains server-side.

## 42. Definition of Done

Subscription lifecycle has validated Gherkin, cannot erase owned core, and is ready for a separately approved runtime implementation task.
