# OCL-IMP-API-01 — Pack Catalogue, Eligibility and Compatibility

- Status: `PLANNED`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-001`
- Business Rules: `BR-OFFPACK-001..007; BR-OFFLIC-001..005`
- Screen / State: `F-026 DEFAULT/EMPTY/LOADING/READ_ONLY`
- APIs: `API-OCL-FAM-001/002/008`
- Errors: `OFFLINE_PACK_NOT_FOUND; OFFLINE_PACK_NOT_ELIGIBLE; OFFLINE_PACK_NOT_PUBLISHED; APP_VERSION_INCOMPATIBLE; DEVICE_NOT_COMPATIBLE`
- Events: `EV-OCL-005/006/007/016`
- Entities/transitions: `OFFLINE_PACK_RELEASE; PackCompatibilityDecision; EffectiveEntitlementDecision` read-only reference
- Gherkin: `eligibility.feature`; `@OCL-AC-UI-001`
- Screenshot/golden: matching `F-026` candidate states; `PENDING_HUMAN_REVIEW`
- Security: `SC-OCL-001/002/003/006/012`
- NFR: `OCL-NFR-001/002/017`

## Deliverable

Backend pack list/detail and compatibility decisions with masked explanation. Authorization and compatibility remain independent.

## Definition of Ready

`DOR-BASE`; generated contracts and Entitlement resolver available.

## Definition of Done

`DOD-BASE`; pack bytes/local state never grant eligibility; cached allow loses to recall; no unpublished or cross-scope leak.
