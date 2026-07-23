# OCL-IMP-REL-01 — Release, Rollback and Compensation Readiness

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001/005..012`
- Business Rules: release, integrity, install, update, rollback, recall and operator BRs
- Screen / State: `F-026 ERROR_RECOVERABLE/ERROR_BLOCKING/OFFLINE/SUCCESS`; Operator blocked; non-UI operations
- APIs: Family/Device release-state APIs and all Operator APIs
- Errors: publish, integrity, activation, update, rollback, recall, audit and reconciliation errors
- Events: `EV-OCL-001..007/012..018/023..030/035..042`
- Entities/transitions: pack release, key, incident, installed pack, update and rollback lifecycles
- Gherkin: distribution, integrity, activation race, update, rollback, recall and key compromise
- Screenshot/golden: recovery candidates `PENDING_HUMAN_REVIEW`; Operator blocked; non-UI runbook evidence
- Security: `SC-OCL-001..012`
- NFR: `OCL-NFR-005..018`

## Deliverable

Forward-fix, pause, recall, compromise, LKG rollback, reconciliation and child-safe fallback exercises.

## Definition of Ready

`DOR-BASE`; all domain/test evidence and separately approved production rollout policy exist.

## Definition of Done

`DOD-BASE`; exercises prove no unsafe/recalled target is restored and no failure destroys the prior safe active/LKG.
