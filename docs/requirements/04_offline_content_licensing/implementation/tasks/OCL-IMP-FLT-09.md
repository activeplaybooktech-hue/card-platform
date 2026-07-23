# OCL-IMP-FLT-09 — Recall Projection, Runtime and Session Lease

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-009/010`
- Business Rules: `BR-OFFRUN-001..008; BR-RECALL-001..005; BR-STORAGE-003; BR-UPDATE-003`
- Screen / State: `F-026 OFFLINE/SESSION_EXPIRED/ERROR_BLOCKING/REDUCED_MOTION/LARGE_TEXT`
- APIs: `API-OCL-FAM-004/005/011..013/019/020`
- Errors: license/time/corrupt/fallback/recall/revoke/reconciliation errors
- Events: `EV-OCL-021..028/042`
- Entities/transitions: Offline License; slot suspension/fallback; SessionContentLease pending CR
- Gherkin: runtime, child fallback, recall, activation-race and UI safety scenarios
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/002/005/006/007/008/009/010/011/012`
- NFR: `OCL-NFR-008/010/012/015..018`

## Deliverable

Runtime decision projection and exact-generation session lease implementing recall severity without deleting in-use content.

## Definition of Ready

`DOR-BASE`; recall/session transition CR accepted and Safety projection contract available.

## Definition of Done

`DOD-BASE`; Child Runtime receives only `ACTIVE_USABLE`, `SAFE_FALLBACK` or `SAFE_STOP_REQUIRED`; no paywall, technical dump, AI, autoplay or missing handoff.
