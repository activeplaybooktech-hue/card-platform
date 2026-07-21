# Test Implementation Plan

All fixtures are synthetic. Requirement Gherkin remains acceptance intent; runtime step definitions and evidence are separate implementation work.

| Task ID | Test layer | Required coverage |
|---|---|---|
| `TASK-OE-TEST-001` | Domain/state/property | 111 approved transitions, illegal transitions, invariants, idempotency fingerprints, expected versions and deterministic source permutations |
| `TASK-OE-TEST-002` | OpenAPI/JSON Schema | 50 operations, 67 errors, 31 event payload schemas, generated types, examples, 1.1 compatibility and no claimant override |
| `TASK-OE-TEST-003` | Database/migration/RLS | Reset/migrate/backfill/reconcile, unique/append-only constraints, positive least privilege and cross-scope/revoked/unknown negative cases |
| `TASK-OE-TEST-004` | Activation/security/fault | One-winner races, replay, timeout-after-commit, audit/outbox/DB failures, secret redaction and claimant non-enumeration |
| `TASK-OE-TEST-005` | Phase-2 lifecycle/compensation | Subscription owned-core preservation; Gift privacy; Transfer history exclusion; Remedy/Chargeback; Recall; Support SoD |
| `TASK-OE-TEST-006` | Offline crypto/time | Signature/key rotation, tamper/skew, TTL/device cap, stale versions, revoke/replace/refresh/reconnect and key-unavailable behavior |
| `TASK-OE-TEST-007` | Flutter UI/accessibility | Approved P0 states, recovery copy, focus/labels/touch targets, large text, reduced motion and deterministic widget renders |
| `TASK-OE-TEST-008` | Operator UI | Blocked until `CR-OE-IMP-002`; then keyboard/a11y/privacy/permission/session/error and SoD E2E |
| `TASK-OE-TEST-009` | Observability/performance | Redaction across all sinks; correlation/outbox traces; resolver p95 ≤250 ms; command acknowledgement p95 ≤2 s |
| `TASK-OE-TEST-010` | Rollback/replay/reconciliation | Route rollback, event pause/replay, forward-fix, dual-read mismatch and no-loss/no-duplicate evidence |

## Gherkin hard gate

Implementation binds all 56 scenarios from:

- `tests/acceptance/02_ownership_entitlement/UC-ENT-001_ownership_entitlement.feature`;
- `tests/acceptance/02_ownership_entitlement/UC-ENT-001_phase2_lifecycles.feature`;
- `tests/acceptance/02_ownership_entitlement/ui/UC-ENT-001_ownership_entitlement_visual.feature`.

Each task register row names exact applicable scenarios. Scenario syntax passing alone is not runtime evidence.

## Required command families after bootstrap

- `pnpm lint`, `pnpm typecheck`, `pnpm test`.
- `pnpm test:contract`, `pnpm test:integration`, `pnpm test:e2e`.
- `pnpm db:reset`, `pnpm db:test:rls`.
- `flutter analyze`, `flutter test`.
- Contract/schema compatibility and security scans defined by the bootstrapped workspace.

## Visual gate

BA candidate screenshots are references. Flutter/Operator goldens are accepted only after the exact implementation render has a recorded human visual approval. `TASK-OE-TEST-008` cannot start UI validation until its Change Request is approved.
