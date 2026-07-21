# Rollback and Compensation Plan

Rollback never authorizes deletion or rewriting of committed ownership, ledger, adjustment, recall or audit facts.

| Task ID | Scope | Strategy |
|---|---|---|
| `TASK-OE-RB-001` | API/client rollout | Versioned routes and consumer feature flags; disable new exposure while legacy reads remain compatible and authorization fail-closed |
| `TASK-OE-RB-002` | Migration/backfill/cutover | Guarded pre-traffic down path; post-traffic forward-fix; restore/reconciliation query and dual-read mismatch quarantine |
| `TASK-OE-RB-003` | Events/projections | Pause consumers, retain outbox, replay idempotently by schema/version, rebuild projections and prove no missing/duplicate effect |
| `TASK-OE-RB-004` | Ownership/activation/grants | Never unconsume/delete silently; correct with linked state/ledger/event; privacy-safe dispute/reconciliation for uncertain outcomes |
| `TASK-OE-RB-005` | Subscription/Gift/Transfer/Offline/Remedy/Recall/Support | Exact state compensation only through approved transition/service; preserve independent owned core and immutable provenance |
| `TASK-OE-RB-006` | Flutter/Operator visual exposure | Withdraw routes/features without mutating rights; restore only a previously human-approved visual baseline; blocked UI remains blocked |

## Compensation matrix

| Failure point | Minimum guarantee | Recovery/compensation |
|---|---|---|
| Before critical transaction commit | No partial business effect | Same-intent retry after cause is resolved |
| Commit succeeds but response is lost | Do not assume failure | Reconcile status/idempotency outcome; return committed result |
| Event delivery fails | Business fact remains committed | Retry outbox; idempotent consumer/replay |
| Projection/cache is stale | Do not rewrite source | Rebuild from versioned facts; fail closed only affected capability |
| Incorrect trusted source fact | Preserve original fact/history | Linked correction/adjustment and versioned event |
| Transfer partially orchestrated | Never allow two active owners | Workflow compensation from committed state; grants/licenses follow exact transition |
| Offline artifact stale/invalid | Ownership remains unchanged | Deny affected offline use; reconnect, refresh or replace |
| Recall source superseded | Do not remove provenance | Apply higher approved version and recalculate exact scope |

## Drill gate

Each rollout slice requires a recorded rollback/replay/forward-fix rehearsal using synthetic data and reconciliation evidence before production exposure.
