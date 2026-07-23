# OCL-IMP-FLT-02 — Storage Reservation, Sandbox and Eviction

- Status: `PLANNED`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-004`
- Business Rules: `BR-STORAGE-001..007; BR-OFFRUN-008`
- Screen / State: `F-026 ERROR_RECOVERABLE/DESTRUCTIVE_CONFIRMATION/SUCCESS`
- APIs: `API-OCL-FAM-014/015/018`
- Errors: storage, filesystem, in-use and removal CR errors
- Events: `EV-OCL-027/039`
- Entities/transitions: reservation/eviction pending CR; LKG eviction and session lease
- Gherkin: `storage.feature`; `activation_recall_race.feature @OCL-AC-ACT-006`; `@OCL-AC-UI-005`
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-002/004/005/009/011/012`
- NFR: `OCL-NFR-002/009/010/012`

## Deliverable

Platform storage port, measured reservation, sandboxed staging/generation/quarantine roots and explicit deterministic cleanup plan.

## Definition of Ready

`DOR-BASE`; filesystem capabilities and missing state/error CRs accepted.

## Definition of Done

`DOD-BASE`; no path escape or silent eviction; active, LKG and session pins survive pressure/races; no numeric quota is invented.
