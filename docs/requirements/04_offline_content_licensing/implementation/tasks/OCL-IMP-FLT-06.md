# OCL-IMP-FLT-06 — Manifest and Integrity Verifier

- Status: `PLANNED`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-005`
- Business Rules: `BR-INTEGRITY-001..006; BR-OFFPACK-003/004/007`
- Screen / State: `F-026 LOADING/SUCCESS/ERROR_RECOVERABLE/ERROR_BLOCKING`
- APIs: `API-OCL-FAM-009/010/019`
- Errors: all manifest, asset, key and trust errors including the signature-name CR
- Events: `EV-OCL-012/013/040/041`
- Entities/transitions: `INTEGRITY_VERIFICATION`; generation `STAGED->VERIFYING->VERIFIED/QUARANTINED`
- Gherkin: integrity, mix-and-match/path and key-compromise scenarios
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-002/003/004/006/008/010/012`
- NFR: `OCL-NFR-001/005/012/018`

## Deliverable

Bounded manifest parser, signature verifier, path normalizer, all-asset checksum verifier and immutable verification receipt.

## Definition of Ready

`DOR-BASE`; versioned schema, Trust Bundle and golden vectors released.

## Definition of Done

`DOD-BASE`; signature is checked before trusting descriptors; every required asset passes; invalid target is quarantined; no partial pack is visible.
