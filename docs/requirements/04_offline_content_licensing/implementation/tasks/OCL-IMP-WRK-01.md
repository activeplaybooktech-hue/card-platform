# OCL-IMP-WRK-01 — Provider-Neutral Offline Pack Builder

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001/005/011`
- Business Rules: `BR-OFFPACK-001..007; BR-INTEGRITY-001..005; BR-OFFOPS-001/002/005/006`
- Screen / State: `NOT_APPLICABLE_NON_UI`
- APIs: `API-OCL-OPS-001/002/003/004/012`
- Errors: unpublished release, manifest/asset/path and audit errors
- Events: `EV-OCL-001/002/003`
- Entities/transitions: `OFFLINE_PACK_RELEASE DRAFT->BUILDING->BUILT->VALIDATING`
- Gherkin: pack build/freeze/rebuild scenarios in `operator_distribution.feature`; `integrity.feature`
- Screenshot/golden: `NOT_APPLICABLE_NON_UI`; FRS §4 and state-transition evidence
- Security: `SC-OCL-002/003/004/008/010/012`
- NFR: `OCL-NFR-001/002/005/018`

## Deliverable

Idempotent worker workflow that freezes an exact Published Release, Media and Linker input set and emits immutable per-asset candidate/provenance outputs.

## Definition of Ready

`DOR-BASE`; versioned manifest schema and deterministic synthetic release fixtures exist.

## Definition of Done

`DOD-BASE`; rebuild is reproducible, does not publish, transcode or alter released masters, and makes no real provider call.
