# Ownership & Entitlement Implementation Package

- Package status: `PLANNING_APPROVED; IMPLEMENTATION_NOT_STARTED`
- Requirement baseline: `OWNERSHIP-ENTITLEMENT-1.0`
- Product approval: Product Owner
- Package-plan approval phrase received: `Kế hoạch implementation package được duyệt.`
- Candidate OpenAPI/event version: `1.2.0-rc.1`
- Production runtime: `NOT_PRESENT`
- Human visual approval: `PENDING_EXPLICIT_GATE`

## Purpose

This package decomposes the approved Ownership & Entitlement baseline into implementation tasks. It does not change the FRS, Business Rules, Owner Decisions, state machines, error catalogue, OpenAPI candidate or event schemas, and it contains no production code.

Every task uses the metadata contract in `TASK_METADATA_CONTRACT.md` and the canonical row in `IMPLEMENTATION_TASK_REGISTER.csv`. A task summary in an individual plan is not complete without its register row.

## Package documents

1. `BACKEND_TASK_BREAKDOWN.md`
2. `FLUTTER_TASK_BREAKDOWN.md`
3. `OPERATOR_CONSOLE_TASK_BREAKDOWN.md`
4. `OPENAPI_CHANGE_PLAN.md`
5. `JSON_SCHEMA_CHANGE_PLAN.md`
6. `DATA_MIGRATION_CHANGE_PLAN.md`
7. `RLS_AUTHORIZATION_PLAN.md`
8. `EVENT_IMPLEMENTATION_PLAN.md`
9. `OFFLINE_LICENSE_IMPLEMENTATION_PLAN.md`
10. `SECURITY_CONTROL_IMPLEMENTATION_PLAN.md`
11. `TEST_IMPLEMENTATION_PLAN.md`
12. `OBSERVABILITY_PLAN.md`
13. `ROLLBACK_COMPENSATION_PLAN.md`
14. `TRACEABILITY_UPDATE.md`
15. `DEPENDENCY_ORDER.md`

Supporting controls:

- `TASK_METADATA_CONTRACT.md`
- `IMPLEMENTATION_TASK_REGISTER.csv`
- `CHANGE_REQUEST_REGISTER.md`
- `change_requests/CR-OE-IMP-001_SUBSCRIPTION_STATE_TERMINOLOGY.md`
- `change_requests/CR-OE-IMP-002_OPERATOR_CONSOLE_SCREEN_SCOPE.md`
- `change_requests/CR-OE-IMP-003_PHASE2_FAMILY_UI_SCOPE.md`
- `docs/traceability/Ownership_Entitlement_Implementation_Traceability.csv`

## Authoritative sources

1. `docs/requirements/02_ownership_entitlement/Ownership_Entitlement_FRS.md`.
2. `docs/requirements/02_ownership_entitlement/Business_Rules.csv`.
3. `docs/requirements/02_ownership_entitlement/State_Transitions.csv`.
4. `docs/requirements/02_ownership_entitlement/Error_Catalogue.csv`.
5. Permission, API, event, data, merge and security matrices in the same requirement directory.
6. Approved and signed-provisional Owner Decision records.
7. `contracts/openapi/ownership-entitlement-1.2.yaml` and versioned event-schema candidates.
8. P0 Screen Requirements, manifests and PNG evidence. These remain review candidates, not approved golden baselines.

## Package-wide hard rules

- Core API remains the business-authorization boundary; no business-critical direct PostgREST writes.
- RLS remains enabled as defense in depth.
- Public Card ID never grants ownership; activation uses the private one-time secret.
- Claimant authority is derived from authenticated server context.
- Every POST/DELETE command is correlation-aware and idempotent; critical mutations use expected versions and atomic audit/outbox.
- OwnershipRight, HouseholdAccessGrant, Subscription, OfflineLicense and Effective Entitlement remain distinct.
- Subscription expiry preserves independently owned core.
- No voluntary/change-of-mind refund operation is introduced.
- Agent actors cannot mutate, approve or publish rights.
- UI visibility never substitutes for backend authorization.
- No task may use `REFUNDED` as a Subscription state while `CR-OE-IMP-001` is unresolved.
- Operator and Phase-2 Family UI tasks remain blocked by their Change Requests.
- Codex does not approve visual evidence or create an accepted golden baseline.

## Package Definition of Ready

- Baseline validator passes with 10/10 subflows, 127/127 Business Rules, 111 valid transitions, 67 recoverable errors, 30 API capabilities/50 operations, 31 event schemas and 56 valid Gherkin scenarios.
- Task references resolve to existing baseline IDs or an explicit `NOT_APPLICABLE_NON_UI`/Change Request marker.
- Architecture, Security, Privacy and applicable Legal/Finance/Safety/Operations release gates are assigned before affected implementation begins.
- Runtime bootstrap is separately authorized because target application/service/database directories are not present.

## Package Definition of Done

- Every task-specific DoD is evidenced and linked through implementation traceability.
- Contract, migration, RLS, security, integration, performance, recovery and rollback gates pass.
- No High/Critical security finding remains.
- Human visual approval is real and recorded before any golden baseline is accepted.
- No approved requirement or Owner Decision was silently changed by implementation.
