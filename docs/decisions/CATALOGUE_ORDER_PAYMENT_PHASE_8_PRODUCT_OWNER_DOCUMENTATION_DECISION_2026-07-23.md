# Catalogue, Order & Payment — Phase 8 Product Owner Documentation Decision

## 1. Record

| Field | Value |
|---|---|
| Decision date | `2026-07-23` |
| Authority source | Direct task directive from the user acting as Product Owner |
| Scope | Catalogue, Order & Payment documentation baseline only |
| Product decision | `APPROVED_FOR_DOCUMENTATION_BASELINE` |
| Release decision | `NOT_APPROVED; EXTERNAL_GATES_PENDING` |
| Production implementation | `NOT_AUTHORIZED` |
| Production payment provider | `NONE_SELECTED` |
| Voluntary/self-service refund | `EXCLUDED` |

This record closes Product Owner ambiguity for the documentation choices below. It does not create Finance, Security, Operations, Legal, Safety, Architecture or named-human visual approval and does not authorize production implementation.

For this module, this record supersedes the earlier research-only or provisional Product-status labels for `OD-010`, `ODG-011` and `OD-COP-018/020..023`. Programme-wide gap registers remain historical input; they do not override this module decision. External co-sign and production-provider fields in those registers remain open exactly as stated here.

## 2. Approved documentation baseline

1. The canonical business flow remains:
   `Product/Offer → Cart → Quote → Checkout → Order → Payment Attempt → Verified Payment → Fulfillment Request → Ownership/Entitlement Provisioning`.
2. Cart creates no ownership. Order does not prove payment. Browser return is not payment evidence. Payment truth requires backend/provider verification.
3. The server is the price authority and stores the accepted Order pricing snapshot. One Order may have multiple payment attempts.
4. Webhooks require authenticated integrity checks, freshness/replay controls and idempotent processing.
5. Digital and physical fulfillment have independent states. Payment success does not write OwnershipRight or Entitlement directly.
6. Child Play contains no commerce or paywall. Raw payment-card or sensitive authentication data is not stored.
7. Consumer v1 contains no voluntary, change-of-mind or self-service refund entity, command, event, state or UI. Mandatory remedy, correction, recall and chargeback remain verified, allowlisted, independently controlled and audited exception workflows.
8. O-031 uses a deterministic metadata-only zero-money example: a duplicate payment notification is proposed as “no effect”; money effect is `0 VND`, no accounting entry is created, fulfillment and rights remain unchanged, and original history remains immutable.
9. Reconciliation commands use atomic idempotency claims, stable operation IDs, expected versions for existing aggregates, bounded backfill proof, mandatory audit and transactional outbox.
10. Existing reconciliation event contracts remain unchanged. The documentation candidate introduces explicit successor types `ReconciliationMismatchDetected.v2` and `PaymentCorrectionApplied.v2`.

## 3. Provider strategy

- The domain and reconciliation contract remain provider-neutral.
- payOS remains an offline documentation/fixture profile only. Official payOS guidance says it has no separate sandbox/staging and connected testing uses production API and real transactions; this task forbids those actions.
- VNPAY is recorded only as a future non-production conformance candidate because its official documentation exposes separate sandbox endpoints, checksum validation, server-to-server IPN and retry behavior.
- Recording VNPAY as a candidate does not select it for production, authorize credentials, approve commercial terms or authorize a connected test.
- A production provider decision still requires Finance, Security and Legal/Procurement evidence covering fees, settlement, reconciliation, mandatory-remedy capability, availability, key rotation, incident response, privacy/DPA and support.

## 4. O-031 disposition

- Product behavior and copy direction: `APPROVED_FOR_DOCUMENTATION`.
- Runnable source and deterministic render: required and permitted.
- Human visual result: remains `PENDING`.
- Visual baseline: remains `NOT_CREATED`.
- `SCREEN-COP-OP-ADJUSTMENT`: remains `PROVISIONAL_PENDING_ODG_009`; no promotion is authorized.
- Destructive/final-effect state: remains blocked until the exact release-authorized effect, canonical actor propagation and required Finance/Security control evidence exist.

## 5. Contract disposition

The provider-neutral reconciliation package may be labeled `CONTRACT_CANDIDATE_DOCUMENTATION_COMPLETE` after the following are internally consistent:

- API catalogue status and superseded endpoint mapping;
- atomic concurrent idempotency behavior;
- `If-Match` applicability;
- backfill dry-run hash/count and independent approval reference;
- explicit v2 successor event types;
- data, audit, privacy, outbox and compatibility rules;
- acceptance and traceability references.

This label means ready for external Architecture/API/Event/Data review. It is not an approved production contract and does not modify production OpenAPI.

## 6. Gates that this decision cannot close

| Gate | Required authority | Status |
|---|---|---|
| Reconciliation/accounting and settlement operating model | Finance | `PENDING_REAL_COSIGN` |
| Signature/replay/recent-auth/workload identity and abuse controls | Security | `PENDING_REAL_COSIGN` |
| Schedule, cutoff, rerun/backfill, aging and on-call readiness | Operations | `PENDING_REAL_COSIGN` |
| Consumer wording, mandatory-remedy duties, DPA and provider terms | Legal/Procurement | `PENDING_REAL_COSIGN` |
| Recall/safety correction categories | Safety | `PENDING_REAL_COSIGN` |
| Versioned contract, compatibility and future physical design | Architecture/API/Event/Data | `PENDING_REAL_COSIGN` |
| O-031 accessibility/trust/language visual decision | Named human reviewer | `PENDING_HUMAN_REVIEW` |

## 7. Explicit non-authorization

This decision does not authorize:

- production code, OpenAPI, generated contract, migration, RLS or infrastructure changes;
- provider installation, credential issuance, live webhook configuration or money movement;
- payOS production testing or use of personal identity/bank accounts;
- fulfillment execution or Ownership/Entitlement provisioning;
- voluntary/self-service refund behavior;
- AI/Codex approval of a visual baseline, release or provider.
