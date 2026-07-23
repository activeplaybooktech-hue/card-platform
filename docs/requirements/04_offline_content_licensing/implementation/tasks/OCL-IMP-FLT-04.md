# OCL-IMP-FLT-04 — Background Download Platform Coordination

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-003/007`
- Business Rules: `BR-DOWNLOAD-005/006/008; BR-UPDATE-001/003/004`
- Screen / State: `F-026 LOADING/OFFLINE/PERMISSION_REQUIRED/PERMISSION_DENIED/ERROR_RECOVERABLE`
- APIs: `API-OCL-FAM-006/007/016/017`
- Errors: network, Wi-Fi, metered, background restriction, interruption and update-blocked errors
- Events: `EV-OCL-009/010/031/032/033`
- Entities/transitions: Download waiting states; update download/waiting states
- Gherkin: download concurrency/resume and update scenarios
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-002/006/009/010/012`
- NFR: `OCL-NFR-003/004/010/013/014`

## Deliverable

Android/iOS background scheduler ports that preserve domain state while accurately reporting platform restrictions.

## Definition of Ready

`DOR-BASE`; platform capability ADR and synthetic OS lifecycle harness available.

## Definition of Done

`DOD-BASE`; restriction is a waiting state; lineage survives termination; no fake success/failure or repeated metered consent.
