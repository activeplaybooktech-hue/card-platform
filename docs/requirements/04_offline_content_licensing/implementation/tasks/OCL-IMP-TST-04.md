# OCL-IMP-TST-04 — Gherkin, E2E and Visual Implementation

- Status: `BLOCKED_HUMAN_VISUAL_APPROVAL`
- Capability / Feature / Use Cases: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-001..012`
- Business Rules: all 70 IDs
- Screen / State: all 15 `F-026` states; Operator blocked; non-UI explicit
- APIs: all 34 capability IDs
- Errors: every catalogue/CR-resolved error
- Events: every approved contract/local event
- Entities/transitions: all current and accepted state transitions
- Gherkin: 18 files, 110 scenarios and all `OCL-AC-*` tags
- Screenshot/golden: `F-026` candidates `PENDING_HUMAN_REVIEW`; production and Operator golden blocked
- Security: `SC-OCL-001..012`
- NFR: `OCL-NFR-001..018`

## Deliverable

Executable scenario mappings, cross-component E2E flows and deterministic visual tests.

## Definition of Ready

`DOR-BASE`; step mappings exist; human approval precedes golden; Operator screen CR precedes Operator visual tests.

## Definition of Done

`DOD-BASE`; 110 scenarios execute; visual evidence matches runnable source; approval records contain real human reviewer/timestamp/evidence.
