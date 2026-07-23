# OCL-IMP-WEB-01 — Operator Pack Lifecycle Console

- Status: `BLOCKED_CHANGE_REQUEST`
- Capability / Feature / Use Case: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-011`
- Business Rules: `BR-OFFOPS-001/002/005/006; BR-OFFPACK-001..007`
- Screen / State: `BLOCKED_CR-OCL-IMP-006`
- APIs: `API-OCL-OPS-001..007/012`
- Errors: approval/publish CR errors, manifest validation and audit errors
- Events: `EV-OCL-001..007`
- Entities/transitions: full `OFFLINE_PACK_RELEASE`; `DistributionRollout`
- Gherkin: all `operator_distribution.feature` scenarios
- Screenshot/golden: `NOT_STARTED`; canonical Screen Requirement and human approval required
- Security: `SC-OCL-001/002/003/008/010/012`
- NFR: `OCL-NFR-001/002/018`

## Deliverable

Trust Layer lifecycle console for definition, build, validation, independent approval, publish, pause/resume/revoke/retire and comparison.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-006` accepted; full Screen Requirement and deterministic fixture approved.

## Definition of Done

`DOD-BASE`; all applicable states, accessibility, SoD and audit evidence pass; production golden has a real human approval record.

## Stop condition

No route, component, prototype, screenshot or invented Screen ID may be created before the CR is accepted.
