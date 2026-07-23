# OCL-IMP-FLT-08 — Update and Rollback Coordinator

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-007/008`
- Business Rules: `BR-UPDATE-001..005; BR-ROLLBACK-001..004; BR-INSTALL-002..004; BR-RECALL-001/002`
- Screen / State: `F-026 DEFAULT/LOADING/ERROR_RECOVERABLE/ERROR_BLOCKING/CONFIRMATION/SUCCESS`
- APIs: `API-OCL-FAM-001/002/011/018`
- Errors: update, rollback, activation and safe-fallback errors
- Events: `EV-OCL-016/017/018/035/037/038`
- Entities/transitions: `PACK_UPDATE_PLAN; PACK_ROLLBACK_PLAN`; active-to-LKG and atomic slot switch
- Gherkin: update, rollback and activation-race scenarios
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/004/005/006/009/012`
- NFR: `OCL-NFR-006/007/009/014/015`

## Deliverable

Full immutable target update, deferred activation and atomic rollback to an eligible verified LKG.

## Definition of Ready

`DOR-BASE`; minimum-safe-version and exact recall/revocation inputs available.

## Definition of Done

`DOD-BASE`; no delta in P0; old active/LKG survives until commit; failed/unsafe/recalled target never becomes active.
