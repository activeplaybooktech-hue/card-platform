# OCL-IMP-TST-01 — Contract and State-Machine Tests

- Status: `PLANNED`
- Capability / Feature / Use Cases: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-001..012`
- Business Rules: all 70 IDs
- Screen / State: all `F-026` states; Operator blocked; every aggregate state
- APIs: all 34 capability IDs
- Errors: all catalogue and CR-resolved error IDs
- Events: all approved external and classified internal/device events
- Entities/transitions: all 101 current transitions plus accepted CR additions
- Gherkin: 18 files / 110 scenarios
- Screenshot/golden: `F-026 PENDING_HUMAN_REVIEW`; Operator blocked; non-UI evidence explicit
- Security: `SC-OCL-001..012`
- NFR: `OCL-NFR-001..018`

## Deliverable

Schema compatibility, generated type parity, state-machine valid/invalid transition, idempotency and cryptographic vector suites.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-003/004/005` accepted and contracts generated.

## Definition of Done

`DOD-BASE`; every transition and contract rule has positive/negative coverage; no test changes business behavior.
