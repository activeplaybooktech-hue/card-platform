# Catalogue, Order & Payment — BA Review

## Review outcome

- Review type: requirements consistency and readiness review.
- Date: 2026-07-21.
- Status: `CONDITIONALLY_READY_FOR_OWNER_REVIEW`.
- Production implementation: `NOT_AUTHORIZED`.
- Human approval: not implied.

The documentation package consistently separates Cart, Quote, Order, PaymentAttempt, Verified Payment, Fulfillment and MOD-ENT provisioning. Consumer voluntary/change-of-mind and self-service refund behavior has been removed. Mandatory legal/commercial remedies and chargeback remain controlled exception workflows.

## Baseline checks

- [x] Adult-only Identity and Household authorization is inherited.
- [x] ChildProfile is not an Auth User and Child Play has no commerce.
- [x] OwnershipRight belongs to adult PersonAccount; Household receives access grant only.
- [x] Verified payment and verified fulfillment are separate.
- [x] Commerce never writes OwnershipRight or Entitlement directly.
- [x] Owned digital core survives subscription expiry.
- [x] Public identifiers do not grant ownership.

## No-voluntary-refund propagation

- [x] No RefundRequest/Refund entity in module Data Impact.
- [x] No refund-related Order state or state machine.
- [x] No public/self-service refund endpoint proposal.
- [x] No refund event proposal.
- [x] No refund eligibility/request/status/queue/review screen.
- [x] No `refund.feature` acceptance file.
- [x] Order problem report is inert.
- [x] MandatoryRemedy/PaymentCorrection requires verified source, exact effect, audit and independent approval.
- [x] Chargeback remains a distinct provider dispute.
- [x] UI cannot state an absolute no-money-return claim.

Legacy refund terminology remains outside this task in `operations/**`, `ux/**`, `contracts/**`, `data/**`, approved Ownership artefacts and historical decision evidence. The module FRS records precedence and compatibility debt rather than editing prohibited/historical sources.

## Functional completeness

| Area | Result | Note |
|---|---|---|
| Catalogue/Product/Offer | COMPLETE_FOR_DRAFT | Exact public price/released data Owner-gated |
| Cart/Quote | COMPLETE_FOR_DRAFT | TTL, stacking, stock reservation open |
| Checkout/Order | COMPLETE_FOR_DRAFT | Guest, tax/invoice, shipping open |
| Payment/Webhook | COMPLETE_FOR_DRAFT | Provider/method/contract open |
| Fulfillment | COMPLETE_FOR_DRAFT | Provider/service identity open |
| Subscription | COMPLETE_FOR_DRAFT | Start/retry/proration/cancel details open |
| Gift | COMPLETE_FOR_DRAFT | Contact channel/purpose open |
| Chargeback | COMPLETE_FOR_DRAFT | Provider evidence workflow open |
| Reconciliation | COMPLETE_FOR_DRAFT | Roles/threshold open |
| Order Problem/Mandatory Remedy | COMPLETE_FOR_DRAFT | Legal wording/effect matrix open |
| Operator | BATCH_D_EVIDENCE_READY | 12 requirements/manifests, 302 PNG; 13 final-effect states, role matrix and human review pending |

## Artefact checks

- [x] FRS and two canonical Use Cases exist.
- [x] Business Rules, State Transitions, errors, API/event/data/permission/decision matrices exist.
- [x] Journey diagrams preserve the verified evidence chain.
- [x] Sixteen Gherkin features cover happy, alternative, negative, security, retry, timeout, concurrency and Visual Batch D paths.
- [x] Traceability maps all fourteen subflows.
- [x] Batch A screen requirements evaluate exactly 15 states each.
- [x] Batch A source is deterministic and network-free.
- [x] Batch A renders were created from source at 390×844 and 1440×1024.
- [x] User-facing language gate passed during render.
- [ ] Product/Offer/price/legal content supplied and approved.
- [ ] Human visual review completed.

## Blocking decisions

See `docs/requirements/03_catalogue_order_payment/Owner_Decision_Gaps.csv`. The critical implementation blockers are provider/method, public price/tax/shipping disclosure, quote/cart expiry, stock reservation, tax/invoice, subscription timing, chargeback workflow, Legal remedy wording and operator separation-of-duties thresholds.

## BA verdict

The module is ready for Product Owner/Legal/Security/Finance/UX review as a documentation draft. It is not ready for production implementation until named blockers and contract compatibility work are approved.

## Phase 6 reconciliation and handoff

- [x] Reconciliation rules, states, permissions, errors, API/event/data gaps, O-031, Adjustment and acceptance evidence were cross-checked.
- [x] Missing fact, stale version, different-payload idempotency reuse, self-approval, Support/Agent denial, audit failure, duplicate success, out-of-order webhook and direct-rights-write negatives were added to the acceptance baseline.
- [x] Implementation sequencing and a gate checklist were handed off without changing production code, OpenAPI, database, RLS, infrastructure or provider configuration.
- [ ] `OD-COP-018`, provider verification profile, reconciliation operational policy and correction allowlist/accounting semantics remain unresolved.
- [ ] Reconciliation lifecycle event coverage and the idempotency-conflict error contract remain open contract gaps.
- [ ] O-031 human visual approval remains pending; Adjustment remains provisional and final-effect states remain blocked.

Phase 6 status is `IMPLEMENTATION_HANDOFF_READY_WITH_BLOCKERS; PRODUCTION_NOT_AUTHORIZED`.
