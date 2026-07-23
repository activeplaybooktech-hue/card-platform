# OCL-IMP-API-02 — Offline-License Service

- Status: `PLANNED`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-002`
- Business Rules: `BR-OFFLIC-001..008`
- Screen / State: `F-026 OFFLINE/SESSION_EXPIRED/ERROR_BLOCKING/READ_ONLY`
- APIs: `API-OCL-FAM-003/004/005`
- Errors: all Offline License, revocation-state and clock errors
- Events: `EV-OCL-019/020/021/022`
- Entities/transitions: complete `OFFLINE_LICENSE` lifecycle; refresh lineage; revocation entry pending CR
- Gherkin: `offline_license.feature`; `time_and_license_binding.feature @OCL-AC-LIC-001..005`
- Screenshot/golden: matching `F-026` candidates `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/002/003/006/007/008/012`
- NFR: `OCL-NFR-016/017`

## Deliverable

MOD-ENT issue, refresh, status and revoke behavior using a current Effective Entitlement Decision and minimal signed claims.

## Definition of Ready

`DOR-BASE`; candidate 1.2 reconciled; trusted-time, signing and revocation contracts released.

## Definition of Done

`DOD-BASE`; monotonic lineage and stale-refresh race tests pass; copied license fails; no ownership mutation or child PII.
