# Identity & Household Implementation Package

- Package status: `IDENTITY_AND_HOUSEHOLD_APPROVED_SLICES_IMPLEMENTED_WITH_GATES`
- Requirement baseline: `IDENTITY-HOUSEHOLD-1.2` (1.1 remains compatible)
- Scope: approved task briefs plus released OpenAPI/error/event/state contracts,
  logical model, migration, RLS and rollback. `TASK-IH-BE-001..005` implement
  the released Identity, Household, invitation, membership, ChildProfile and
  device/session backend boundaries. Contract 1.2 adds F-044, F-051 and F-055,
  complete Household directory/ChildProfile projections, production routes and
  the server-side Supabase email-OTP/recovery adapter. F-055 now has dedicated
  Flutter UI/evidence, strict production adapter/recent-auth route and atomic
  device-revoke linkage; its visual baseline remains pending human approval.
  Operator UI is not approved in baseline 1.1, and every visual candidate still
  requires human approval.
- Owner-decision gates `OD-001..006`, `OD-065..067`, `OD-073..078`,
  `ODG-007`, `ODG-009`, `ODG-010` and `ODG-013..016` are closed for this
  slice. Unrelated decisions remain governed by the Owner Decision Register.

## Package documents

1. `BACKEND_TASK_BREAKDOWN.md`
2. `MOBILE_TASK_BREAKDOWN.md`
3. `OPERATOR_TASK_BREAKDOWN.md`
4. `OPENAPI_CHANGE_PLAN.md`
5. `DATA_MIGRATION_CHANGE_PLAN.md`
6. `RLS_POLICY_PLAN.md`
7. `EVENT_IMPLEMENTATION_PLAN.md`
8. `TEST_IMPLEMENTATION_PLAN.md`
9. `ROLLBACK_PLAN.md`
10. `TRACEABILITY_UPDATE.md`
11. `IMPLEMENTATION_STATUS.md`
12. `HOUSEHOLD_IMPLEMENTATION_STATUS.md`
13. `MODULE_COMPLETION_AUDIT_2026-07-28.md`
14. `MODULE_COMPLETION_AUDIT_2026-07-29.md`

## ID and approval rules

- `API-IH-*`, `EVT-IH-*`, `DB-IH-*`, `RLS-IH-*` and `TASK-IH-*` remain trace IDs; normative wire contracts are additive OpenAPI 1.2 (with 1.1 retained), Event Catalogue/schema and the Identity/Household state-transition contract.
- `F-*` and `O-*` are canonical screen namespaces; `FA-*`/`OP-*` are legacy aliases only. `SCREEN-ID-REQUIRED` means no operator UI was approved in this slice.
- Identity/Household error IDs referenced by this package are published in `operations/Error_Catalogue.csv`.
- A Gherkin reference uses `feature-file :: scenario-name`.
- No task may implement behaviour behind an unrelated open Owner Decision. Approved baseline values must be server-side, versioned and deny-by-default.

## Package-level Definition of Done

- Every implementation task has Use Case, Business Rule, Screen, API, Error, Event and Gherkin references plus a task-specific DoD.
- Contract changes are versioned and have compatibility analysis before implementation.
- Every POST command enforces idempotency and correlation IDs.
- Transactions include mandatory audit and transactional outbox writes.
- RLS stays enabled and has positive, cross-household, revoked-member and service-role negative tests.
- Child data is restricted to the approved allowlist and redacted from logs/events.
- UI tasks cannot be `DONE` without runnable source, deterministic evidence, accessibility/trust review and human visual approval.
- No task marks an Owner Decision or visual baseline approved.
