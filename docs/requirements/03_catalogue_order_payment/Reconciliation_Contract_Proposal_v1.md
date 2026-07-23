# Catalogue, Order & Payment — Reconciliation Contract Proposal v1

## Contract control

| Field | Value |
|---|---|
| Contract ID | `COP-RECON-CONTRACT-1.0.0-PROPOSAL` |
| Status | `CONTRACT_CANDIDATE_DOCUMENTATION_COMPLETE; ARCHITECTURE_FINANCE_SECURITY_REVIEW_PENDING` |
| Production OpenAPI | `UNCHANGED` |
| Database/migration/RLS | `UNCHANGED` |
| Provider | `NEUTRAL; NONE SELECTED` |
| Compatibility | Additive internal proposal; no runtime consumer |

This document is the Product-selected versioned documentation baseline, not production OpenAPI, code or schema. Runtime implementation remains blocked by Architecture/Finance/Security review and a separately authorized production task.

## 1. Invariants

1. Reconciliation compares authenticated immutable facts; it does not turn an unverified payment into success.
2. The original Order, payment, provider, settlement and accounting facts remain immutable and correction-linked.
3. Same command replay returns the first stable outcome. Reusing the same key with a different request has no effect and returns `RECONCILIATION_IDEMPOTENCY_CONFLICT`.
4. Expected-version conflict has no effect and returns `RECONCILIATION_STATE_CONFLICT`.
5. Money or rights-impacting correction requires an allowlisted category, verified evidence, exact effect, different authorized approver, recent authentication and current policy version.
6. Correction result, required audit and outbox commit atomically or the correction remains explicitly unapplied.
7. Commerce emits a verified source command/event. MOD-ENT alone evaluates and provisions Ownership/Entitlement.
8. No endpoint, schema, event or state in this proposal is a voluntary or self-service refund contract.

## 2. Common envelope

### 2.1 Required request context

| Field/header | Requirement |
|---|---|
| `Authorization` | Authenticated human or workload identity; deny by default |
| `Idempotency-Key` | Required for every POST command; scoped to caller + command |
| `X-Correlation-ID` | Required opaque correlation ID |
| `If-Match` | Required for commands that mutate an existing record/proposal aggregate; omitted for first run creation, which is protected by idempotency and bounded-window/source uniqueness |
| `X-Purpose` | Allowlisted purpose; never UI authority |
| Body `reason_code` | Versioned allowlisted reason, not free-form authority |

Responses expose opaque IDs, safe state, version, timestamps and masked references only. They never expose PAN/CVV, provider secrets, unrestricted raw payload, full cross-account identity, full address or ChildProfile data.

### 2.2 Selected operating window

- Event-trigger immediately on verified/unknown/duplicate/mismatched payment facts.
- Incremental run every 15 minutes.
- Daily D-1 close at `06:30 Asia/Ho_Chi_Minh`.
- Rolling seven-day late-arrival reread; longer bounded backfill requires independent Finance approval.
- Cash settlement source is an authenticated merchant-bank/acquirer statement or contracted settlement API; provider webhook/query and internal Order/ledger facts remain separate evidence sources.

### 2.3 Command result

```json
{
  "data": {
    "id": "opaque-id",
    "state": "UNDER_REVIEW",
    "version": 3,
    "effect_status": "UNAPPLIED"
  },
  "correlation_id": "opaque-correlation-id",
  "contract_version": "1.0.0-proposal"
}
```

The example is structural and contains synthetic values only.

## 3. Proposed API surface

| ID | Method/path | Purpose | Authorization | Command constraints |
|---|---|---|---|---|
| `API-COP-036` | `GET /internal/v1/reconciliation-records` | Read masked queue with run/state/category/aging cursor filters | Finance Operator/Approver according to assignment and purpose | Read-only; no raw provider payload |
| `API-COP-039` | `POST /internal/v1/reconciliation-runs` | Start bounded incremental/daily/backfill run | Allowlisted reconciliation scheduler or Finance-authorized backfill initiator | Window, source refs, policy version, idempotency/correlation; backfill dry-run result hash/counts and independent approval reference when required |
| `API-COP-040` | `GET /internal/v1/reconciliation-records/{id}` | Read one masked comparison and evidence references | Assigned Finance Operator/Approver | Resource guard and access audit |
| `API-COP-041` | `POST /internal/v1/reconciliation-records/{id}/reviews` | Start/assign review | Finance Operator | Expected version, assignment, purpose, reason, idempotency |
| `API-COP-042` | `POST /internal/v1/reconciliation-records/{id}/correction-proposals` | Create one exact unapplied allowlisted proposal | Finance Operator | Category, exact effect, evidence refs/hashes, accounting treatment, policy version; cannot approve/apply |
| `API-COP-043` | `POST /internal/v1/reconciliation-correction-proposals/{id}/decisions` | Approve or reject exact proposal | Different Finance Approver | Recent auth, proposal hash/version, decision reason; cannot mutate proposal |
| `API-COP-044` | `POST /internal/v1/reconciliation-correction-proposals/{id}/apply` | Apply approved exact proposal | Allowlisted correction workflow only | Approval evidence, expected versions and exact proposal hash; atomic correction/audit/outbox |
| `API-COP-045` | `POST /internal/v1/reconciliation-records/{id}/close` | Close matched/resolved record | Allowlisted reconciliation workflow or authorized Finance Approver | No pending approved/unapplied proposal; terminal result; expected version |
| `API-COP-037` | `POST /internal/v1/reconciliation-records/{id}/resolve` | Phase 1 aggregate placeholder | Not approved for implementation | Superseded in this proposal by 041–045; retain only for compatibility analysis |

No consumer reconciliation mutation endpoint is proposed. `API-COP-038` remains rejected.

## 4. Idempotency and conflict contract

The server computes a canonical request hash after authorization-safe normalization and stores `(caller_identity, command_name, idempotency_key_hash, request_hash, stable_outcome_reference)`.

| Condition | Result | Side effect |
|---|---|---|
| First valid key/request | Execute once and persist stable outcome | At most one aggregate transition |
| Same key and same canonical request | Return original status/body reference | None |
| Same key and different canonical request | `409 RECONCILIATION_IDEMPOTENCY_CONFLICT` | None; security/audit record required |
| Current version differs from `If-Match` | `409 RECONCILIATION_STATE_CONFLICT` | None; return current safe version |
| Required audit unavailable | `503 AUDIT_WRITE_FAILED` | No effect or explicit `UNAPPLIED` state |

Idempotency and expected-version checks occur before external money/rights effects. A provider retry reference is also unique within its provider/merchant/account scope.

### 4.1 Concurrent first-use behavior

The command boundary atomically claims the unique `(caller_identity, command_name, idempotency_key_hash)` before executing domain work.

1. Exactly one same-key/same-request caller becomes the executor and creates an `IN_PROGRESS` operation reference.
2. A concurrent same-key/same-request caller observes that same operation reference and returns a stable `202`/in-progress result; it does not execute the command again.
3. A same-key/different-request caller returns `409 RECONCILIATION_IDEMPOTENCY_CONFLICT` with no effect even while the first request is in progress.
4. Recovery of an abandoned execution reuses the original operation/command ID and request hash. It never creates a new external command ID or widens the payload.
5. Completion atomically binds the stable outcome to the idempotency record in the same local transaction as the required domain result, audit and outbox records.

## 5. Event contracts

All events use the canonical domain-event envelope, outbox delivery and at-least-once consumer handling. Consumers deduplicate by `event_id` and enforce aggregate version ordering.

| Event ID/type | Trigger | Minimum normalized payload | Effect boundary |
|---|---|---|---|
| `EVT-COP-033 / ReconciliationRecordCreated.v1` | A comparison record is committed | `record_id`, `run_id`, `comparison_key_hash`, `source_window`, `policy_version`, `created_at`, `correlation_id` | No money/rights effect |
| `EVT-COP-034 / ReconciliationMatched.v1` | Exact approved tuple matches | `record_id`, `run_id`, `match_profile_version`, `matched_at`, `version`, `correlation_id` | No correction |
| `EVT-COP-037 / ReconciliationMismatchDetected.v2` | Versioned facts diverge | `record_id`, `run_id`, `mismatch_category`, `mismatch_taxonomy_version`, `affected_reference_hashes`, `amount_hash`, `detected_at`, `version`, `correlation_id` | Opens controlled review only |
| `EVT-COP-035 / ReconciliationReviewStarted.v1` | Authorized review is assigned/started | `record_id`, `assignment_ref`, `reason_code`, `version`, `started_at`, `correlation_id` | No correction |
| `EVT-COP-038 / PaymentCorrectionApplied.v2` | Exact approved correction commits | `correction_id`, `record_id`, `proposal_id`, `proposal_hash`, `approval_id`, `policy_version`, `original_transaction_reference`, `exact_effect_hash`, `amount`, `currency`, `accounting_reference`, `applied_at`, `version`, `correlation_id` | Original transaction remains; no direct entitlement write |
| `EVT-COP-036 / ReconciliationClosed.v1` | Matched/resolved record closes | `record_id`, `terminal_result`, `resolution_ref`, `version`, `closed_at`, `correlation_id` | No new correction |

Create/match/review/close events are new proposals. Existing event types are not silently changed; schema updates require compatibility review and versioned consumers.

`EVT-COP-029 / ReconciliationMismatchDetected` and `EVT-COP-032 / PaymentCorrectionApplied` remain unchanged for compatibility. This documentation candidate assigns new successor IDs/types `EVT-COP-037 / ReconciliationMismatchDetected.v2` and `EVT-COP-038 / PaymentCorrectionApplied.v2`; no producer may silently publish v2 fields under a v1/unversioned type. Production rollout, dual-publish/consumer migration and retirement rules remain subject to Architecture/API/Event/Data approval.

## 6. Proposed data contracts

| Concept | Stable identity and immutable core | Mutable guarded fields | Key constraints |
|---|---|---|---|
| `ReconciliationRun` | Run ID, mode, bounded source window, source/policy versions, initiator/schedule reference | State/version, watermarks, completion summary | Unique idempotency scope; immutable completed snapshot |
| `ReconciliationSourceSnapshot` | Snapshot ID, run/source identity, observed/ingested times, normalized hash, encrypted evidence ref | Verification status/version only | Unique source fact/version; minimized content |
| `ReconciliationRecord` | Record ID, run ID, comparison key hash, source snapshot refs, first detection | State/version, assignment, terminal resolution ref | Unique run + comparison key; optimistic concurrency |
| `ReconciliationComparison` | Comparison ID, record ID, tuple/policy version, deterministic result hash | None after creation | Append a new comparison for new inputs/policy |
| `PaymentCorrectionProposal` | Proposal ID, record ID, proposer, category, exact effect hash, evidence/accounting/policy refs | State/version, withdrawal/decision refs | One decision applies to one exact proposal version |
| `ApprovalDecision` | Decision ID, proposal hash/version, approver, result, reason, recent-auth evidence, timestamp | None | Approver differs from proposer; append-only |
| `PaymentCorrectionReference` | Correction ID, approved proposal/decision refs, original transaction ref, exact effect | Processing/result refs and guarded state/version | At most one applied correction per approved proposal |
| `IdempotencyRecord` | Caller/command/key hash, request hash, stable operation ID | Guarded `IN_PROGRESS` to terminal outcome binding; expiry by approved retention policy | Unique caller + command + key hash; only one executor |
| `AuditRecord` | Actor/service, purpose, resource, action, safe before/after, reason, approvals, correlation, policy version | None | Append-only; required for sensitive command |
| `OutboxRecord` | Event ID/type/version, aggregate ID/version, payload hash, committed time | Delivery attempts/status | Unique event ID; committed with domain mutation |

This proposal creates no database table or migration. Retention, partitioning, index, encryption, RLS and physical schema remain future reviewed work.

## 7. Transaction and concurrency boundaries

1. Run creation commits run metadata, initial audit and outbox atomically.
2. Comparison record creation/match/mismatch commits record, comparison, audit and lifecycle event atomically.
3. Review/proposal/decision commands lock only their target aggregate in deterministic order and use expected version.
4. Apply verifies current record, proposal, approval, source and policy versions before any provider/accounting/fulfillment command.
5. Internal correction reference, audit and outbox commit in one local transaction. External adapters use a stable command ID and resumable workflow; ambiguous outcomes remain `PROCESSING/UNKNOWN` and reconcile again.
6. A failure after provider acceptance but before local acknowledgement never causes a blind retry with a new command ID.
7. Close fails while an approved proposal is unapplied, an external outcome is unknown or required outbox/audit evidence is incomplete.

## 8. Audit and privacy contract

Every access or command records the authenticated actor/service, purpose, role/policy version, resource, action, safe outcome, reason, correlation and approval references. Sensitive mutation evidence is never sampled away. Normal logs contain IDs/hashes and safe categories only; no PAN, CVV, provider secret, unrestricted raw webhook/statement payload, full address or unnecessary customer identity.

## 9. Compatibility and readiness

- This proposal is additive to documentation and does not alter OpenAPI 1.1.
- `API-COP-037` cannot be implemented as a single opaque resolve command without showing how propose, decide, apply and close preserve SoD and idempotency.
- Provider-specific verification profiles sit behind the gateway and cannot change the normalized domain invariants.
- Event consumers must tolerate additive optional fields and reject unsupported major versions safely.
- A consumer that observes an aggregate-version gap parks/retries the event or triggers a signed snapshot comparison; it does not skip the gap or regress aggregate state.
- payOS publicly documents no separate sandbox/staging environment. Provider-connected payOS conformance is therefore blocked under the no-production/no-live-money Phase 8 boundary; only fake-adapter and offline-fixture validation is permitted.
- A future production contract must supply formal OpenAPI/JSON Schema, schema compatibility analysis, migration/RLS/retention plan, rollback/forward-fix strategy and executable contract tests.

## 10. Approval gates

- Product baseline is signed in `CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md`; Finance/Security co-sign `OD-COP-018` and the operating policy before production.
- Finance/Legal/Security/Safety sign the correction allowlist rows applicable to them.
- Architecture/API/Event/Data owners sign this proposal or issue a superseding version.
- O-031 receives named human visual approval before its evidence can become a visual baseline.
- O-031 now binds the proposal CTA to one selected reconciliation record and shows the exact zero-money effect, accounting treatment, unchanged fulfillment/rights and next controlled step. Its source is `READY_FOR_HUMAN_REVIEW`; human visual approval remains pending.
- `SCREEN-COP-OP-ADJUSTMENT` remains `PROVISIONAL_PENDING_ODG_009` and its final-effect states remain blocked.
- Production implementation requires a separately authorized task.
