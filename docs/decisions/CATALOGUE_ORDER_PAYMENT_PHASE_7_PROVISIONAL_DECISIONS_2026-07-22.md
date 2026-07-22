# Catalogue, Order & Payment — Phase 7 Provisional Implementation Decisions

## Decision authority

- Authority: Product Owner via direct task directive: “Chuyên gia hãy nghiên cứu và quyết định triển khai”.
- Decision date: `2026-07-22`.
- Effective scope: Catalogue, Order & Payment FRS and implementation-planning baseline only.
- Status: `PROVISIONAL_PRODUCT_OWNER_SIGNED; RELEASE_COSIGNS_PENDING`.
- Production authorization: `NOT_GRANTED`.
- Human visual approval: `NOT_GRANTED`.
- Supersedes: the unsigned Product-choice status in `CATALOGUE_ORDER_PAYMENT_PHASE_7_DECISION_PACKAGE.md`; it does not supersede Finance, Security, Legal, Safety, Architecture or named-human review gates.

## 1. Decision outcome

| Decision | Selected baseline | Effective status |
|---|---|---|
| `OD-COP-018` | `FINANCE_OPERATOR` reviews and proposes one exact unapplied effect; a different `FINANCE_APPROVER` approves/rejects; an allowlisted workload applies exactly the approved version. Every non-zero money effect and every accounting, fulfillment or rights-impacting effect requires four-eyes control. Metadata-only zero-effect repair is the only one-reviewer exception. Review/proposal recent-auth maximum is 15 minutes; approval maximum is 5 minutes and bound to the exact proposal hash/version. | `PROVISIONAL_PRODUCT_OWNER_SIGNED; FINANCE_SECURITY_COSIGN_PENDING` |
| `OD-COP-020` | Cash-settlement truth comes from an authenticated merchant-bank/acquirer statement or contracted settlement API; provider webhook/query supplies payment status; immutable Order snapshot supplies expected amount/currency; Finance ledger supplies posting state. Reconciliation is event-triggered, incremental every 15 minutes and daily-closes at `06:30 Asia/Ho_Chi_Minh` for D-1 while preserving each source's native cutoff. | `PROVISIONAL_PRODUCT_OWNER_SIGNED; FINANCE_OPERATIONS_SECURITY_COSIGN_PENDING` |
| `OD-COP-021` | Re-read a rolling seven-day window. Late facts are appended with observed/ingested timestamps. Rerun/backfill creates a linked run and never rewrites a closed run. Backfill beyond seven days requires bounded range, reason, dry-run count and different Finance approval; it cannot auto-apply a correction. | `PROVISIONAL_PRODUCT_OWNER_SIGNED; FINANCE_OPERATIONS_COSIGN_PENDING` |
| `OD-COP-022` | Adopt the P0–P3 internal operating targets in the Phase 7 Decision Package. They are internal pilot SLOs, not public or contractual customer SLAs. Operations must validate staffing, calendar and alert routing before production. | `PROVISIONAL_PRODUCT_OWNER_SIGNED; OPERATIONS_FINANCE_SECURITY_COSIGN_PENDING` |
| `OD-COP-023` | Adopt the exact correction allowlist in the Phase 7 Decision Package. Original financial facts remain immutable. Finance approves every money/accounting effect; Legal, Security and Safety co-sign the categories marked for them. Voluntary/change-of-mind and self-service refund remain excluded. | `PROVISIONAL_PRODUCT_OWNER_SIGNED; FINANCE_LEGAL_SECURITY_SAFETY_COSIGN_PENDING` |
| `OD-010 / ODG-011` | Keep the domain and internal contract provider-neutral. Use payOS only as the first offline documentation/fixture profile because the repository already carries a payOS-named compatibility path and payOS publicly documents signed requests, signed webhooks and payment-request lookup. Official payOS guidance states there is no separate sandbox/staging, so provider-connected conformance is blocked by the no-production/no-live-money boundary. VNPAY remains a later non-production conformance candidate; MoMo is deferred. | `PROVIDER_NEUTRAL_LOCKED; PAYOS_OFFLINE_PROFILE_ONLY; CONNECTED_TEST_BLOCKED_NO_SANDBOX; PRODUCTION_PROVIDER_NOT_SELECTED` |

## 2. Why the daily close is 06:30, not 02:30

The payOS FAQ states that transfers from 22:00 to 05:00 may only be recorded the following morning. A 02:30 close would predictably classify valid late-night payments as missing. The selected daily close is therefore `06:30 Asia/Ho_Chi_Minh`, with a seven-day rolling reread and immutable late-arrival handling. This is an inference from the provider's documented posting window, not a claim that every bank settles identically.

## 3. Provider decision

### Selected implementation strategy

1. Build one provider-neutral `PaymentProviderAdapter` and normalized verification envelope.
2. Implement a fake adapter first for contract/property tests.
3. Use payOS documentation only for offline adapter-profile fixtures. Do not run a connected payOS pilot while no separate sandbox exists; obtaining an isolated provider environment or selecting another sandbox candidate requires a later decision.
4. Require webhook signature verification before normalization; return/cancel URL remains display/navigation input only.
5. Verify ambiguous outcomes through provider query and settlement reconciliation; never blind-retry a charge.
6. Keep VNPAY as the second adapter conformance candidate because its official documentation distinguishes Return URL from server IPN and provides QueryDr.
7. Defer MoMo until the first adapter and reconciliation core pass; its official query API requires a signed request and documents a minimum 30-second timeout, which must be isolated inside the adapter.

### Why payOS is not yet a production selection

The public payOS material documents HMAC-SHA256 signatures, webhooks, payment-request lookup and idempotent payout requests, but the reviewed public documentation does not establish the contracted merchant settlement feed, delivery SLA, webhook retry/replay contract, key-rotation process, DPA or incident obligations required by this FRS. It also states that no separate sandbox/staging is currently provided and that suggested tests use production API and real transactions. Absence from the reviewed public pages is not proof that payOS lacks a contractual capability, but the documented environment is a fail-closed blocker for this phase.

## 4. Implementation disposition

### GO — next separately authorized planning/implementation tasks

- `COP-I1`: provider-neutral deterministic comparison core with fake adapter and no external money/rights effect.
- Formalize `COP-RECON-CONTRACT-1.0.0` from the current proposal through Architecture/API/Event/Data review.
- Prepare `COP-I2` migration/RLS/retention/rollback design, but do not apply a migration until its own production task is approved.
- Maintain the payOS non-production preflight scorecard and offline fixture plan; connected conformance remains blocked until an isolated no-money environment exists.

### NO-GO — remains blocked

- live provider integration, production credentials, webhook routing or money movement;
- provider-connected payOS testing while the only documented environment uses production API and real transactions;
- reconciliation production scheduler;
- correction proposal/approval/apply runtime;
- database migration/RLS, production OpenAPI, services, workers, apps or infrastructure;
- direct Commerce write to Ownership/Entitlement;
- O-031 visual baseline or Adjustment-screen promotion;
- voluntary/change-of-mind or self-service refund.

## 5. Release co-signs

| Authority | Required evidence | Status |
|---|---|---|
| Finance | Settlement source/statement sample, accounting treatment, allowlist and internal SLO staffing | `PENDING` |
| Security | Provider signature/replay/key rotation, workload identity, recent-auth and operator abuse tests | `PENDING` |
| Legal/Procurement | DPA, commercial terms, mandatory-correction capability and consumer wording | `PENDING` |
| Safety | Safety/recall exact-scope correction categories | `PENDING` |
| Architecture/API/Event/Data | Formal versioned production contract, compatibility and migration/RLS/retention design | `PENDING` |
| Named human visual reviewer | O-031 accessibility/trust/language review | `PENDING` |

A pending co-sign keeps the affected production capability disabled; it does not reopen the selected Product baseline or authorize an invented fallback.

## 6. Locked exclusions

- Cart creates no ownership.
- Order does not mean payment succeeded.
- Return URL is not payment proof.
- Backend/provider verification is required.
- Webhook verification and idempotency are mandatory.
- Client never controls the final amount; Order uses a server snapshot.
- One Order may have many PaymentAttempts.
- Digital and physical fulfillment remain independent.
- Payment/correction never writes entitlement directly.
- Child Play has no commerce/paywall.
- Raw card data and sensitive authentication data are not stored.
- Corrections/chargebacks are workflow/audit controlled.
- No provider is production-approved by this record.
- No voluntary/change-of-mind or self-service refund exists.
