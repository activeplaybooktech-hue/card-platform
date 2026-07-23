# OCL-IMP-FLT-05 — Offline-License Verifier and Trusted Time

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-002/009/010`
- Business Rules: `BR-OFFLIC-001..008; BR-OFFRUN-001/004/005/006; BR-RECALL-001/002`
- Screen / State: `F-026 OFFLINE/SESSION_EXPIRED/ERROR_BLOCKING/READ_ONLY`
- APIs: `API-OCL-FAM-003/004/005/013/019`
- Errors: Offline License, clock, revocation and trust errors
- Events: `EV-OCL-019..023/029/041`
- Entities/transitions: `OFFLINE_LICENSE`; trusted-time and revocation records pending contract/CR
- Gherkin: license, time/binding and security clock/copy scenarios
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/002/003/006/007/008/010/012`
- NFR: `OCL-NFR-016/017`

## Deliverable

Signed claim verifier, secure token-handle boundary and rollback-resistant trusted-time evaluator.

## Definition of Ready

`DOR-BASE`; license/trust schemas and secure-store adapter accepted.

## Definition of Done

`DOD-BASE`; copied token fails; clock manipulation cannot extend; stale refresh loses; no local entitlement computation or raw token logging.
