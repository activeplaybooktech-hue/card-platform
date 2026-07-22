# Catalogue, Order & Payment — Phase 7 Decision & Contract Readiness Review

## Outcome

`PRODUCT_BASELINE_SELECTED; RELEASE_COSIGNS_AND_VISUAL_APPROVAL_PENDING; PRODUCTION_NOT_AUTHORIZED`

- Review date: `2026-07-22`
- Scope: documentation, acceptance and review evidence only
- Decision package: `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_7_DECISION_PACKAGE.md`
- Signed provisional decision: `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md`
- Research review: `docs/reviews/Catalogue_Order_Payment_Phase_7_Research_and_Implementation_Decision.md`
- Contract proposal: `docs/requirements/03_catalogue_order_payment/Reconciliation_Contract_Proposal_v1.md`
- Visual review packet: `docs/reviews/O-031_Human_Visual_Review_Packet.md`

The Product baseline is selected by direct task directive. This does not fabricate Finance, Security, Legal, Safety, Architecture or human visual approval; their release co-signs remain pending.

## Readiness reconciliation

| Requested outcome | Phase 7 evidence | Status |
|---|---|---|
| Finance Operator and Finance Approver | Role semantics, command boundaries and service apply boundary in signed provisional decision | `PRODUCT_BASELINE_SELECTED; FINANCE_SECURITY_COSIGN_PENDING` |
| Mandatory dual approval and thresholds | Every non-zero money or accounting/fulfillment/rights effect; no numeric bypass | `PRODUCT_BASELINE_SELECTED; FINANCE_SECURITY_COSIGN_PENDING` |
| Recent-auth and SoD | 15-minute review/proposal, 5-minute exact-proposal approval, immediate risk override | `PRODUCT_BASELINE_SELECTED; SECURITY_COSIGN_PENDING` |
| Settlement source | Authenticated merchant-bank/acquirer settlement plus separate provider, Order and ledger facts | `PRODUCT_BASELINE_SELECTED; FINANCE_SECURITY_COSIGN_PENDING` |
| Schedule/timezone/cutoff | Event-triggered + 15-minute incremental + 06:30 D-1 daily close in Asia/Ho_Chi_Minh | `PRODUCT_BASELINE_SELECTED; FINANCE_OPERATIONS_COSIGN_PENDING` |
| Late arrival/rerun/backfill | Seven-day rolling reread and linked immutable rerun/backfill | `PRODUCT_BASELINE_SELECTED; FINANCE_OPERATIONS_COSIGN_PENDING` |
| Aging/escalation/SLA | P0–P3 internal pilot SLO; not customer promise | `PRODUCT_BASELINE_SELECTED; OPERATIONS_SECURITY_COSIGN_PENDING` |
| Correction allowlist | Eleven exact categories, effects, accounting treatment and approval gates | `PRODUCT_BASELINE_SELECTED; FINANCE_LEGAL_SECURITY_SAFETY_COSIGN_PENDING` |
| No voluntary/self-service refund | Explicit exclusion in decision, contract, API and acceptance artefacts | `PASS_LOCKED_POLICY` |
| Provider strategy | Provider-neutral gateway; payOS offline profile only because no separate sandbox is documented; no production provider selected or installed | `PREFLIGHT_FAIL_CLOSED_NO_PAYOS_SANDBOX; PROVIDER_DUE_DILIGENCE_PENDING` |
| Reconciliation API | Versioned documentation proposal covering run/read/review/propose/decide/apply/close | `PROPOSAL_COMPLETE` |
| Create/match/review/close events | `EVT-COP-033..036` proposed with minimum payload and effect boundary | `PROPOSAL_COMPLETE` |
| Idempotency conflict | `RECONCILIATION_IDEMPOTENCY_CONFLICT` proposed as no-effect 409 | `PROPOSAL_COMPLETE` |
| Data/concurrency/audit/outbox | Aggregate, uniqueness, expected-version and atomicity contract documented | `PROPOSAL_COMPLETE` |
| O-031 human visual review | 26 existing PNG entered into a named-human checklist | `PENDING_HUMAN_REVIEW` |
| Adjustment provisional boundary | No status, manifest, screenshot or requirement promotion | `PASS` |

## Contract consistency findings

### Closed at proposal level

1. State transitions named reconciliation create, match, review and close events that were missing from the Event Matrix. Phase 7 assigns proposed IDs `EVT-COP-033..036` without changing runtime schemas.
2. Same-key/different-payload behavior now has the proposed error `RECONCILIATION_IDEMPOTENCY_CONFLICT`; the command remains side-effect free.
3. The former single `API-COP-037 resolve` placeholder is decomposed into review, proposal, independent decision, service apply and close commands. `API-COP-037` remains only a compatibility placeholder pending a formal OpenAPI task.
4. Run, source snapshot, deterministic comparison, proposal, decision and outbox concepts are now traceable without creating a production schema.

### Still open by authority

1. `OD-COP-018` is Product-selected provisionally; Finance/Security co-sign and canonical programme-role propagation remain open.
2. Schedule, cutoff, late window, aging and service targets are the selected internal pilot baseline, not production policy or public SLA until Operations/Finance/Security co-sign.
3. Correction categories and accounting treatments require the release co-signs shown in the Decision Package.
4. OD-010 keeps the gateway provider-neutral. payOS is only an offline documentation/fixture profile; current official guidance offers no separate sandbox, so connected conformance is blocked. No provider has passed the production scorecard and ODG-011 remains a compatibility/governance gap.
5. O-031 has source/render evidence but no named human approval or visual baseline.
6. Production OpenAPI, JSON Schema, database, migration, RLS, services, workers, apps, infrastructure and provider integration remain untouched and unauthorized.

## Security and trust conclusion

- Backend/provider verification remains the only payment proof; return navigation is not proof.
- Authenticated webhooks and settlement sources are normalized before comparison and replay is idempotent.
- The client never supplies the final charge. Order price and terms remain server snapshots.
- Reconciliation and correction preserve original history and fail closed on authorization, version, approval or audit failure.
- The proposer cannot approve. Support and Agent cannot apply. The allowlisted workflow cannot invent or widen a proposal.
- No raw payment-card data, provider secret or unrestricted source payload belongs in application storage, fixtures, logs or UI.
- Payment/correction emits source evidence only; it never writes entitlement directly.

## Visual review conclusion

O-031 remains `PENDING_HUMAN_REVIEW`. Its existing deterministic source provides 13 applicable reviewable states at `1440x1024` and `1280x800` (26 PNG). `PERMISSION_REQUIRED` is `NOT_APPLICABLE`; `DESTRUCTIVE_CONFIRMATION` remains `RENDER_BLOCKED`. The human reviewer must complete keyboard, screen-reader, 200% zoom, contrast, trust, privacy and language checks before approval.

`SCREEN-COP-OP-ADJUSTMENT` remains `PROVISIONAL_PENDING_ODG_009`. Its `SUCCESS`, `CONFIRMATION` and `DESTRUCTIVE_CONFIRMATION` states remain blocked and it is not eligible for baseline promotion in Phase 7.

## Handoff

The next authorized action is release co-sign, formal contract work and named-human review, not production implementation:

1. Finance/Security/Legal/Safety/Operations review and co-sign or issue a versioned objection to the selected Product baseline.
2. A named human completes the O-031 checklist and records approval or rejection without editing provisional Adjustment status.
3. Architecture/API/Event/Data owners either approve `COP-RECON-CONTRACT-1.0.0-PROPOSAL` into a formal contract task or issue a new version.
4. Only after those gates may a separate task authorize a smallest provider-neutral production slice.

No missing decision, review or contract may be inferred from this review.
