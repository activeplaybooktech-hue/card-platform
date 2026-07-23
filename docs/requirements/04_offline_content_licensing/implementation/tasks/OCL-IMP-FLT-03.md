# OCL-IMP-FLT-03 — Download Manager, Resume and Concurrency

- Status: `PLANNED`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-003`
- Business Rules: `BR-DOWNLOAD-001..008`
- Screen / State: `F-026 LOADING/ERROR_RECOVERABLE/OFFLINE/PERMISSION_REQUIRED/PERMISSION_DENIED/CONFIRMATION`
- APIs: `API-OCL-FAM-006/007/016/017`
- Errors: all Download domain errors
- Events: `EV-OCL-008..011/031..034`
- Entities/transitions: complete `DOWNLOAD_JOB`; exact `DownloadPart`; transport-only `DownloadReceipt`
- Gherkin: `download_resume.feature`; `download_concurrency_recovery.feature @OCL-AC-DL-001..006`
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/002/004/006/010/012`
- NFR: `OCL-NFR-003/004/011/013`

## Deliverable

One-active-job transport coordinator with exact-object HTTP Range resume, idempotent commands and durable recovery.

## Definition of Ready

`DOR-BASE`; provider-neutral Download Intent/reference contract and range identity approved.

## Definition of Done

`DOD-BASE`; restart/reboot/resume/cancel/mismatch/race tests pass; `DOWNLOADED` never produces verification or activation.
