# OCL-IMP-API-03 — Delivery Intent, References and Device Acknowledgements

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-003..010`
- Business Rules: download, storage, integrity, install acknowledgement, update, rollback, runtime reconciliation and recall acknowledgement BRs
- Screen / State: `F-026` download/storage/install/update/rollback states
- APIs: `API-OCL-FAM-006/007/009..012/014..018/020`
- Errors: download, storage, integrity, activation, recall acknowledgement and reconciliation errors
- Events: `EV-OCL-008..018/025/027/031..039/042`
- Entities/transitions: server Download Intent and device projections; `DownloadJob` remains local
- Gherkin: download, storage, integrity, install, update, rollback, runtime and recall feature files
- Screenshot/golden: relevant `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/002/004/005/006/009/010/012`
- NFR: `OCL-NFR-003/004/006/007/009/011/013..015`

## Deliverable

Provider-neutral download authorization/reference refresh and idempotent device receipt/report boundaries.

## Definition of Ready

`DOR-BASE`; delivery and acknowledgement contracts released.

## Definition of Done

`DOD-BASE`; acknowledgements cannot grant rights or clear recall; reference refresh preserves exact lineage; every POST is idempotent and correlated.
