# Catalogue, Order & Payment — Phase 8 Release Gate Packet

## 1. Status and authority

- Module: Catalogue, Order & Payment.
- Phase: 8 — Release Gate Closure & Sandbox Readiness.
- Current status: `PRODUCT_DOCUMENTATION_BASELINE_APPROVED; CONTRACT_CANDIDATE_DOCUMENTATION_COMPLETE; AWAITING_EXTERNAL_COSIGNS_AND_HUMAN_VISUAL_REVIEW`.
- Production status: `NOT_AUTHORIZED`.
- Integrated baseline: Phase 1–7 is merged into `master` at `4158105` from documentation commit `d279442`.
- Product Owner documentation authority is recorded in `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_8_PRODUCT_OWNER_DOCUMENTATION_DECISION_2026-07-23.md`. Codex may verify repository facts and apply that Product decision, but cannot fabricate Finance, Security, Operations, Legal, Safety or Architecture co-signs or approve a human visual baseline.

Phase 8 does not authorize production code, production OpenAPI, database migration/RLS, provider installation, production credential use, live-money testing, fulfillment execution or Ownership/Entitlement provisioning.

## 2. Mandatory sequence

| Order | Gate | Current result | Exit condition |
|---|---|---|---|
| 1 | Integrate Phase 1–7 documentation | `PASS` | Merge commit exists on `master`, worktree is clean and the merge contains only authorized paths. |
| 2 | Real release co-signs | `PENDING` | Named Finance, Security, Operations, Legal, Safety and Architecture reviewers each record an explicit decision with date and evidence. |
| 3 | O-031 human visual review | `SOURCE_REMEDIATED; HUMAN_DECISION_PENDING` | A named human records `APPROVE`, `REVISE` or `REJECT` for every applicable remediated render. |
| 4 | Contract candidate review | `DOCUMENTATION_CANDIDATE_COMPLETE; BLOCKED_BY_GATE_2_AND_3` | External reviewers approve or revise the complete API, event, concurrency, audit, outbox and compatibility candidate. Production OpenAPI remains unchanged. |
| 5 | Provider non-production preflight | `PREFLIGHT_FAIL_CLOSED_NO_PAYOS_SANDBOX` | A provider offers a separately isolated non-production environment, non-production credentials and no-money test instruments. |
| 6 | COP-I1 GO/NO-GO | `NO_GO_PENDING_GATES` | Authorized humans decide whether a provider-neutral comparison core with a fake adapter may be implemented after all predecessor gates close. |

No later gate may be reported as passed while an earlier gate is pending, revised or rejected.

## 3. Required human co-signs

### 3.1 Finance

Finance must confirm:

- Finance Operator proposes and a different Finance Approver decides;
- every non-zero money effect and every accounting, fulfillment or rights effect requires dual approval, with no numeric bypass;
- authenticated settlement evidence, Order facts and ledger facts remain distinct sources;
- the `15-minute` incremental comparison, `06:30 Asia/Ho_Chi_Minh` D-1 close and rolling seven-day reread are operationally and financially acceptable;
- the correction allowlist and accounting treatment are complete;
- voluntary/change-of-mind and self-service refund remain out of scope; verified mandatory remedies and chargebacks remain controlled, audited exceptions.

Required record: reviewer name, organizational role, decision, review time, evidence reference and blocking actions.

### 3.2 Security

Security must confirm:

- provider/backend verification is authoritative; return URL is not payment evidence;
- webhook signature, timestamp/replay protection, secret rotation and idempotent processing controls are adequate;
- same-key/different-payload conflicts fail closed;
- recent-auth maxima of 15 minutes for review/proposal and 5 minutes for approval of the exact proposal are adequate;
- separation of duties, service authorization, audit integrity and outbox boundaries are adequate;
- raw payment-card data, provider secrets and production credentials are excluded from repository, fixtures and logs.

### 3.3 Operations

Operations must confirm:

- schedule ownership, timezone, cutoff and on-call ownership;
- late-arrival handling, immutable rerun/backfill behavior and seven-day reread;
- aging thresholds, escalation route and internal operating SLO;
- retry, timeout, partial failure and manual-review runbooks can be operated without silently changing money, fulfillment or rights.

### 3.4 Legal

Legal must confirm:

- customer-facing no-voluntary-refund wording and the distinction between voluntary refund, mandatory remedy and chargeback;
- mandatory-remedy obligations are not waived or hidden;
- sandbox/provider commercial terms, data-processing terms and evidence retention expectations are acceptable before provider testing;
- no customer promise is inferred from an internal SLO or provisional provider candidate.

### 3.5 Safety

Safety must confirm:

- mandatory remedy and recall escalation preserve child and household safety obligations;
- Child Play Mode contains no commerce, paywall or payment action;
- correction and remediation paths cannot silently remove durable owned digital core;
- a rejected or delayed financial decision cannot suppress a safety escalation.

### 3.6 Architecture

Architecture must confirm:

- the proposed API/event identifiers, versioning and compatibility strategy;
- reconciliation data, concurrency, idempotency, audit and transactional-outbox boundaries;
- payment success does not write entitlement directly and fulfillment/provisioning remains a separate verified boundary;
- any future production contract, migration, RLS or retention change requires its own authorized implementation and compatibility review.

## 4. Human decision record rules

The authoritative record is `Catalogue_Order_Payment_Phase_8_Release_Gate_Checklist.csv` plus the referenced review evidence.

- Allowed human results are `APPROVE`, `REVISE` and `REJECT`.
- `APPROVE` closes only the named review row; it does not approve another authority's area.
- `REVISE` or `REJECT` keeps Gate 2 open.
- A blank reviewer, role, date or evidence reference cannot close a gate.
- A Codex/AI name or generated signature is invalid.
- Changed evidence invalidates the affected approval until the reviewer confirms the new version.

## 5. O-031 and Adjustment

- The existing 26 O-031 renders are review candidates only.
- `docs/reviews/O-031_Human_Visual_Review_Checklist.csv` remains the per-state review record.
- Phase 8 remediation binds DEFAULT to selected record `Đối soát •••• 204`; CONFIRMATION states the exact zero-money proposal and unchanged effects; SUCCESS shows safe proposal reference `•••• 842`, its unapplied effect and the next independent-review step. The affected source rows are `READY_FOR_HUMAN_REVIEW_AFTER_REMEDIATION`; Codex has not changed any `human_result`.
- O-031 is not an approved visual baseline until all applicable rows are approved by a named human reviewer and the review packet is reconciled.
- `SCREEN-COP-OP-ADJUSTMENT` remains `PROVISIONAL_PENDING_ODG_009`.
- Its final-effect states remain render-blocked and must not be promoted through O-031 approval or Phase 8 documentation.

## 6. Contract and sandbox hold points

`COP-RECON-CONTRACT-1.0.0-PROPOSAL` is documentation-complete as a contract candidate for external review. Until Gates 2 and 3 close and the review board approves it, it remains non-production and must not be copied into production OpenAPI, generated contracts, migrations or runtime code.

Official payOS documentation currently states that payOS has no separate sandbox/staging and that suggested integration testing uses the production API and real transactions. This fails the Phase 8 non-production preflight. No payOS endpoint may be called, no personal/bank identity may be linked and no live-money test may be run under this task. `Catalogue_Order_Payment_payOS_Non_Production_Preflight_Scorecard.csv` records the evidence; payOS remains unselected for production.

## 7. COP-I1 decision boundary

Gate 6 may authorize only a provider-neutral comparison core with a fake adapter. The slice must have no ability to:

- initiate, capture, settle, refund or otherwise move money;
- call a real payment provider;
- create fulfillment requests;
- grant, revoke or mutate Ownership/Entitlement;
- treat Cart, Order, return URL or an unverified webhook as proof of ownership or payment.

Until a complete signed evidence set and all remediation evidence exist, the Phase 8 programme decision is `NO_GO_PENDING_GATES`, not a product rejection and not production authorization.

## 8. Expert research disposition

`Catalogue_Order_Payment_Phase_8_Expert_Assessment.md` records the non-signatory expert review and completed documentation remediation. Its current recommendation is `DOCUMENTATION_REMEDIATION_COMPLETE_READY_FOR_EXTERNAL_REVIEW`; real co-signs and O-031 human approval remain absent, while payOS provider-connected testing remains fail-closed because no separate sandbox is available.
