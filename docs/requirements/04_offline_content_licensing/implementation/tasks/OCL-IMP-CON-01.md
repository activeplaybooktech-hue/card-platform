# OCL-IMP-CON-01 — Versioned OpenAPI Change

- Status: `PLANNED`
- Capability / Feature: `CAP-08` / `PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001..012`
- Business Rules: all 70 IDs in `Business_Rules.csv`
- Screen / State: `F-026` all states; Operator `BLOCKED_CR-OCL-IMP-006`; non-UI states explicit
- APIs: `API-OCL-FAM-001..020; API-OCL-OPS-001..014`
- Errors: all catalogue errors plus `CR-OCL-IMP-004`
- Events: `EV-OCL-001..042`; existing `PackActivated` collision guard
- Entities/transitions: every server-facing aggregate; `API-OCL-FAM-017` remains device-local
- Gherkin: all 18 files / 110 scenarios
- Screenshot/golden: `F-026` 60 candidate renders `PENDING_HUMAN_REVIEW`; Operator `NOT_STARTED`; non-UI `NOT_APPLICABLE_NON_UI`
- Security: `SC-OCL-001/002/003/006/007/008/010/012`
- NFR: `OCL-NFR-001..018`

## Deliverable

Plan and later implement an additive OpenAPI version with exact capability-to-operation mapping, request/response/error semantics, idempotency/correlation headers, authorization scopes, compatibility notes and generated TypeScript/Dart contracts.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-001..005` accepted; contract version owner assigned.

## Definition of Done

`DOD-BASE`; 34 capability IDs map exactly once; candidate Offline License is reconciled; `FAM-017` is not exposed accidentally; released contracts remain unchanged.

## Forbidden

No OpenAPI edit in the planning package, no invented endpoint/version and no reuse of physical `PackActivated` for Installed Pack activation.
