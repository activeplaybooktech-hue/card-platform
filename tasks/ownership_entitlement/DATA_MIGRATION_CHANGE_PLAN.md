# Data and Migration Change Plan

`Data_Impact_Matrix.csv` is a logical model, not permission to choose final tables. Physical schema design requires Architecture/DB review and must preserve the approved domain separation.

| Task ID | Migration slice | Required invariants | Order |
|---|---|---|---|
| `TASK-OE-DB-001` | Command primitives | Idempotency intent/outcome, correlation/causation, expected version, immutable audit reference, transactional outbox | 1 |
| `TASK-OE-DB-002` | Ownership core | OwnershipRight belongs to adult PersonAccount; EntitlementSource remains typed; ledger append-only | 2 |
| `TASK-OE-DB-003` | Activation and Household access | HMAC/digest credential metadata only; unique one-winner claim; max one active grant; atomic transaction support | 3 |
| `TASK-OE-DB-004` | Resolver projection/versioning | Immutable evaluation inputs, policy/auth/revoke/projection versions, bounded cache/invalidation metadata | 4 |
| `TASK-OE-DB-005` | Subscription, Gift and Transfer | Independent source lifecycles; participant binding; no ChildProfile-history relationship | 5 |
| `TASK-OE-DB-006` | Offline License | Signed artifact reference, device/source/scope/expiry/revoke versions, lineage/replacement and device cap | 6 |
| `TASK-OE-DB-007` | Dispute, Remedy, Recall and Support | Case-scoped evidence metadata; exact-effect adjustments; recall versions; SoD identities; append-only correction links | 7 |
| `TASK-OE-DB-008` | Legacy backfill and cutover | Provenance-preserving mapping, dual-read comparison, reconciliation, validated constraints and feature-flag cutover | 8 |

## Migration execution order

1. Bootstrap database tooling and approved extensions without changing business semantics.
2. Expand with nullable/new structures and indexes; do not route traffic yet.
3. Add foundational idempotency/audit/outbox constraints.
4. Add aggregates in dependency order: ownership → activation/grant/resolver → lifecycle sources → offline → controlled adjustments.
5. Apply RLS and safe projections before any application traffic.
6. Backfill only records that map with deterministic provenance. Quarantine ambiguous generic entitlements for review; do not promote them to ownership.
7. Run shadow/dual-read comparison and reconciliation.
8. Validate constraints/indexes, enable versioned routes, then observe before deprecating legacy reads.

## Rollback and forward-fix

- Pre-traffic migrations may have guarded down scripts where data is not material.
- Post-traffic ownership, ledger, adjustment, recall and audit facts are never deleted or rewritten.
- Incorrect facts receive a linked correction/new version and a compensating event.
- Rollback disables new routing and consumers while preserving committed facts and outbox evidence.
- Every migration includes restore/reconciliation queries, execution budget, lock analysis and synthetic-data tests.

## Explicit Change Request gate

`CR-OE-IMP-001` blocks any migration enum/check constraint that would either add or silently discard Subscription `REFUNDED` semantics.
