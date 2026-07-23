# OCL-IMP-FLT-07 — Atomic Install and Activation

- Status: `PLANNED`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-006`
- Business Rules: `BR-INSTALL-001..005; BR-INTEGRITY-002/003/005/006; BR-STORAGE-003/004`
- Screen / State: `F-026 LOADING/SUCCESS/ERROR_RECOVERABLE`
- APIs: `API-OCL-FAM-009/011/018`
- Errors: `PACK_INSTALL_FAILED; PACK_ATOMIC_ACTIVATION_FAILED; PACK_IN_USE; PACK_VERIFICATION_FAILED`
- Events: `EV-OCL-014/015/035/036`
- Entities/transitions: generation staging/verify/activate; slot CAS; activation record
- Gherkin: `install_activation.feature`; `activation_recall_race.feature @OCL-AC-ACT-001..004`
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/004/005/006/009/012`
- NFR: `OCL-NFR-006/007/009`

## Deliverable

Crash-consistent expected-version pointer swap with activation receipt and independent acknowledgement replay.

## Definition of Ready

`DOR-BASE`; persistence primitive and verification receipt are proven.

## Definition of Done

`DOD-BASE`; crash before commit keeps old; crash after commit exposes only new; disagreement fails closed; no activation acknowledgement grants rights.
