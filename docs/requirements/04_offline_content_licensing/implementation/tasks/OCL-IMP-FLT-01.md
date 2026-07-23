# OCL-IMP-FLT-01 — Device-Local Persistence Registry

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-002..010`
- Business Rules: all device-local license/download/storage/integrity/install/update/rollback/runtime/recall BRs
- Screen / State: `F-026` projections; raw aggregate states never exposed to Child Runtime
- APIs: `API-OCL-FAM-004..020`
- Errors: filesystem, in-use, corruption, reconciliation and TP-02..10 errors
- Events: `EV-OCL-009..028/031..039/042`
- Entities/transitions: all device-local aggregates; missing lifecycles gated by `CR-OCL-IMP-005`
- Gherkin: download, storage, install, update, rollback, runtime and recall feature files
- Screenshot/golden: `F-026 PENDING_HUMAN_REVIEW`; local registry uses non-UI sequence evidence
- Security: `SC-OCL-002/004/005/006/008/009/010/011/012`
- NFR: `OCL-NFR-004/006..010/012..015/017`

## Deliverable

Versioned local schema and ports for job, part, receipt, slot, generation, verification, activation, update/rollback, lease, trusted state and outbox records.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-005/008` accepted; crash-consistent primitive selected by ADR.

## Definition of Done

`DOD-BASE`; migrations/health checks pass; active pointer and receipt are atomic; token storage is separated and redacted.
