# OCL-IMP-DAT-01 — Physical Data and Migration

- Status: `PLANNED`
- Capability / Feature: `CAP-08` / `PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001..012`
- Business Rules: all 70 IDs
- Screen / State: `NOT_APPLICABLE_NON_UI`
- APIs: `API-OCL-FAM-001..020; API-OCL-OPS-001..014`
- Errors: domain errors; `AUDIT_WRITE_FAILED`; `DEVICE_CONTENT_RECONCILIATION_FAILED`
- Events: all approved server events and transactional outbox mappings
- Entities/transitions: server aggregates from `Data_Impact_Matrix.csv`; device-local aggregates explicitly excluded
- Gherkin: all persistence, idempotency, audit and reconciliation scenarios
- Screenshot/golden: `NOT_APPLICABLE_NON_UI`; data-flow and migration evidence
- Security: `SC-OCL-001/002/006/007/008/010/012`
- NFR: `OCL-NFR-016/018`

## Deliverable

Physical schema, constraints, expand–migrate–contract order, outbox/idempotency/audit, backfill and rollback/forward-fix implementation plan.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-007` accepted; retention remains configurable until `OCL-OD-021`.

## Definition of Done

`DOD-BASE`; constraints, migrations, reset, RLS, outbox and restoration tests pass; no server record is treated as proof of local installation or ownership.
