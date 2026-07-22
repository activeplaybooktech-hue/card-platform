# Catalogue, Order & Payment — Phase 7 Decision Package

## Control status

| Field | Value |
|---|---|
| Package version | `COP-P7-DECISION-1.0.0-PROPOSAL` |
| Prepared date | `2026-07-22` |
| Scope | `UC-COM-001 / COP-SF-012 / COP-SF-013` |
| Status | `PRODUCT_BASELINE_SELECTED; RELEASE_COSIGNS_PENDING` |
| Production authorization | `NOT_GRANTED` |
| Voluntary or self-service refund | `EXCLUDED` |
| Decision overlay | `CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md` |

This package supplied the exact choices used by the signed provisional Product decision on `2026-07-22`. Product choice is now selected by direct task directive. Finance, Security, Legal, Safety, Architecture and named-human visual co-signs remain pending and production remains unauthorized.

## 1. Locked boundary inherited by every choice

1. `Product/Offer → Cart → Quote → Checkout → Order → PaymentAttempt 1..n → Verified Payment → FulfillmentRequest → Verified Fulfillment → Ownership/Entitlement Provisioning` remains the required sequence.
2. Cart creates no ownership. Order does not mean payment succeeded. A payment return URL is navigation only.
3. Payment is accepted only from backend/provider verification; webhooks are authenticated and idempotent.
4. The client is never final amount authority. The server snapshots the Order price and terms.
5. Digital and physical fulfillment can have different states. Payment success never writes entitlement directly.
6. No commerce or paywall exists in Child Play. The platform stores no raw payment-card data.
7. Original Order, payment, settlement and accounting facts are immutable; corrections are linked and append-only.
8. There is no voluntary, change-of-mind or self-service refund flow. Mandatory remedies and chargebacks are controlled exceptions and do not create a Refund domain.

## 2. OD-COP-018 — finance authority and separation of duties

### 2.1 Recommended role semantics

| Role | May | Must not |
|---|---|---|
| `FINANCE_OPERATOR` | Read assigned masked reconciliation evidence; start review; classify a mismatch; prepare one exact unapplied correction proposal; withdraw its own unapplied proposal | Approve or apply its own proposal; change the original transaction; write entitlement; view raw card data or unrestricted provider payload |
| `FINANCE_APPROVER` | Read the exact proposal and evidence; approve or reject it with reason and policy version | Be the proposer; alter the proposal while approving; apply an effect directly; approve without current evidence and recent authentication |
| Allowlisted correction workflow | Apply exactly one approved proposal using the approved version; atomically persist result, audit and outbox | Propose, approve, widen the effect, retry with a different payload under the same key, or write Ownership/Entitlement tables |
| `R-SUPPORT` | Intake, triage and read the masked customer/problem projection allowed by purpose | Approve or apply any money, accounting or rights effect |
| `R-AGENT` | Produce analysis or a candidate only where separately allowed | Propose final money movement, approve, apply or grant rights |

Recommended canonical model: two-person control means one `FINANCE_OPERATOR` proposer plus one different `FINANCE_APPROVER`; execution is performed only by an allowlisted service workflow. Human identities are distinct, active and purpose-authorized at both decision and apply time.

### 2.2 Recommended mandatory independent approval matrix

| Effect/risk class | Independent Finance approval | Additional gate | Recommended v1 threshold |
|---|---|---|---|
| Non-zero customer or merchant money effect | Required | Legal when statutory/contractual remedy; Security when fraud/source integrity is involved | Every non-zero amount; no numeric bypass tier |
| Currency, payable balance or accounting-document effect | Required | Finance/Tax for invoice or tax treatment | Every case |
| Ownership, entitlement or fulfillment-source effect | Required | Owning domain evaluates a versioned source command; Legal/Safety/Security as applicable | Every case |
| Chargeback outcome | Required | Verified provider dispute source; Security for suspected abuse | Every case |
| Safety/recall mandatory remedy | Required | Safety and Legal exact-scope approval | Every case |
| Metadata-only evidence-link repair with zero money, accounting, fulfillment and rights effect | One authorized reviewer; separate approval not required | Full audit and expected-version guard | Allowlisted fields only |

The proposed v1 baseline intentionally avoids an amount below which a monetary correction can be self-approved. A later amount/risk tier requires a new versioned decision supported by observed fraud, error and staffing data.

### 2.3 Recommended recent-auth and SoD controls

| Action | Recommended recent-auth maximum | Override |
|---|---|---|
| Open masked assigned evidence / start review | 15 minutes | Step up immediately after account recovery, new device, privilege change or security risk event |
| Submit or withdraw an unapplied proposal | 15 minutes | Same immediate step-up rule |
| Approve or reject an exact effect | 5 minutes | Approval challenge is bound to actor, action, resource ID, proposal hash and version |
| Service apply | No human session TTL; short-lived workload identity | Requires unexpired approval evidence, exact proposal hash, current expected version and allowlisted service identity |

Required SoD invariants: proposer and approver cannot match; approval cannot be delegated to the proposal service; no shared operator account; permission changes invalidate pending approval authority; Support and Agent remain denied; break-glass cannot waive independent approval and must create a separately reviewed security incident.

### 2.4 Human decision record

| Authority | Decision | Name | Date | Signature/reference |
|---|---|---|---|---|
| Product Owner | `PROVISIONAL_SIGNED` | Direct task directive | `2026-07-22` | `CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md` |
| Finance Owner | `PENDING` |  |  |  |
| Security Owner | `PENDING` |  |  |  |
| Legal/Safety where applicable | `PENDING` |  |  |  |

`OD-COP-018` is selected as the provisional Product baseline. Correction apply remains blocked until Finance/Security and any category-specific Legal/Safety co-signs, formal contracts and production task authority exist.

## 3. Reconciliation operating policy proposal

### 3.1 Source authority

| Fact | Proposed authoritative source | Required evidence |
|---|---|---|
| Expected buyer, amount, currency, tax, fee and line composition | Immutable server Order/Quote snapshot | Snapshot/version/hash and correlation |
| Payment lifecycle fact | Authenticated provider verification normalized by the selected adapter | Provider identity, transaction reference, verified timestamp, verification profile version |
| Cash settlement fact | Authenticated provider/acquirer settlement statement or API | Statement/run identity, settlement window, source checksum and ingestion evidence |
| Internal payment history | Append-only PaymentIntent/PaymentAttempt/verified event history | Stable IDs, versions and source lineage |
| Accounting treatment | Finance-approved ledger/document system | Accounting reference, treatment code and policy version |
| Rights consequence | MOD-ENT evaluation of a verified fulfillment/remedy source | Source command/result ID; never a direct Commerce table write |

No source silently overwrites another. Divergence creates or updates a versioned `ReconciliationRecord` with minimized source snapshots and evidence hashes.

### 3.2 Decision-ready schedule

Selected Product pilot baseline, still requiring Finance/Operations/Security release co-sign:

- trigger immediate comparison after an authenticated provider fact, payment `UNKNOWN`, duplicate success, amount/currency mismatch or correction result;
- run incremental reconciliation every 15 minutes;
- run daily close at `06:30 Asia/Ho_Chi_Minh` for the preceding local calendar day, after the reviewed payOS 22:00–05:00 delayed-posting window;
- retain each provider statement's native timezone/cutoff and normalize it into an explicit comparison window rather than assuming the platform day equals the provider day;
- use a rolling seven-day reread window for late facts; create a new linked run for rerun/backfill and never mutate a closed run;
- backfills greater than seven days require an approved incident/change reference, bounded date range and Finance authorization.

### 3.3 Recommended aging, escalation and service targets

| Class | Example | Proposed first response | Proposed escalation |
|---|---|---|---|
| `P0_INTEGRITY` | Forged/unverified source, cross-account evidence, repeated duplicate capture | Immediate automated block and Security page; human acknowledgement within 15 minutes | Security + Finance incident commander |
| `P1_MONEY` | Verified duplicate/incorrect amount, paid but fulfillment blocked, settlement materially missing | Finance acknowledgement within 1 business hour; daily owner update while open | Finance Owner at 4 hours; Product/Legal at one business day when customer remedy is implicated |
| `P2_SETTLEMENT` | Fee/timing/classification mismatch without customer or rights effect | Review within one business day | Finance Operations at two business days |
| `P3_METADATA` | Allowlisted zero-effect evidence-link issue | Review within three business days | Queue owner at five business days |

These values are selected internal pilot SLOs, not customer promises. Operations must confirm staffing, holiday calendar, business-hour definition, alert destinations, source delivery SLA and public wording before production.

### 3.4 Late arrival, rerun and backfill rules

1. A late fact is appended with its source-observed and ingested timestamps; it never rewrites the original snapshot.
2. A rerun is deterministic for the same input snapshot set and policy version. The result links to the superseded run.
3. A backfill requires bounded start/end, reason, initiator, approver, source versions and dry-run counts. It cannot apply corrections automatically.
4. Closing a record requires no unapplied approved proposal, complete audit/outbox evidence and a terminal match or resolved reference.

## 4. Correction allowlist proposal

| Category | Allowed exact effect | Accounting treatment | Required approval |
|---|---|---|---|
| `DUPLICATE_CAPTURE` | Reverse/credit only the verified duplicate through the approved provider workflow; preserve the valid capture | Linked reversal/credit reference; original remains | Finance + Security when abuse/source anomaly is suspected |
| `OVER_CAPTURED_AMOUNT` | Correct only the verified excess; never rewrite Order price | Linked customer/merchant correction and accounting document | Finance; Legal when mandatory consumer remedy applies |
| `UNDER_CAPTURED_AMOUNT` | Do not silently debit or capture more; hold completion and require a new adult-authorized payment path if policy permits | Record variance; no operator-created receivable without approved policy | Finance + Product/Legal |
| `CURRENCY_OR_MERCHANT_MISMATCH` | No automatic correction; quarantine and investigate before any effect | Exception/suspense treatment selected by Finance | Finance + Security; Legal when customer terms are affected |
| `VERIFIED_PROVIDER_SUCCESS_MISSING_INTERNAL` | Append the verified payment fact and resume idempotent fulfillment request | Link verified transaction to existing Order; no price rewrite | Finance; Security if source integrity was previously uncertain |
| `INTERNAL_SUCCESS_NOT_VERIFIED` | Block fulfillment, preserve evidence and open incident/remedy review | Reverse only through approved accounting/provider treatment | Finance + Security; Legal if customer remedy is required |
| `SETTLEMENT_FEE_OR_TIMING` | Accounting-only classification/period correction | Finance-approved linked journal/document; no customer or rights effect | Finance according to zero-effect metadata rule |
| `CHARGEBACK_OUTCOME` | Apply only the verified source-scoped dispute outcome | Linked dispute accounting reference | Finance + verified provider source; Security/Legal as applicable |
| `MANDATORY_NON_FULFILLMENT_OR_DEFECT_REMEDY` | Apply the exact approved compulsory money/fulfillment effect | Linked mandatory-remedy adjustment; original remains | Finance + Legal; owning fulfillment domain where relevant |
| `SAFETY_OR_RECALL_REMEDY` | Apply exact scope from an approved Safety source | Linked remedy/compensation reference | Finance + Safety + Legal |
| `EVIDENCE_LINK_METADATA` | Repair allowlisted reference/hash/label only | No journal and zero money/rights/fulfillment effect | One authorized reviewer + full audit |

Explicitly not allowlisted: voluntary/change-of-mind refund; self-service refund; goodwill credit without a separately approved product; manual price/Order rewrite; operator-initiated extra debit; deletion of original financial history; direct ownership/entitlement mutation; change to an unrelated source or Household.

## 5. OD-010 and ODG-011 — payment-provider strategy

The effective provisional strategy from `OD-010` is a provider-neutral server-side gateway. `ODG-011` records that the payOS-named OpenAPI path is a compatibility placeholder, not approval of payOS or any other provider.

Phase 7 decision:

- remain provider-neutral;
- do not change production OpenAPI or install a provider;
- require the selected candidate to pass payment/status, signed-webhook, replay, reconciliation, settlement, SLA, DPA, incident, key-rotation and mandatory-correction scorecards;
- version/deprecate any provider-named compatibility path only in a separately approved contract task;
- treat `ODG-011` as the global Commerce provider conflict; do not confuse it with module-prefixed Ownership/Entitlement decision-gap IDs.

payOS is retained only as the first offline documentation/fixture profile. Official payOS guidance states there is no separate sandbox/staging and connected testing uses production API/real transactions, so connected payOS conformance is blocked under the approved boundary. Production provider selection remains `PENDING` until Finance/Commerce, Security and Procurement/Legal complete the scorecard and sign a new versioned provider decision.

## 6. Required signatures and exit condition

The Product implementation baseline is selected when this package is read with the provisional decision record, reconciliation contract proposal and security review. Production release remains blocked until:

- `OD-COP-018` role, SoD, recent-auth and approval policy receive Finance/Security co-sign;
- schedule/cutoff/late-arrival/aging/SLA values receive Finance/Operations/Security co-sign;
- every allowlisted correction category and accounting treatment receives Finance co-sign, with Legal/Security/Safety co-sign where marked;
- provider-neutral strategy and any provider selection are recorded without treating a legacy endpoint as approval;
- a later decision record records names, dates, version and supersession.

No missing signature authorizes a fallback, production implementation or visual approval.
