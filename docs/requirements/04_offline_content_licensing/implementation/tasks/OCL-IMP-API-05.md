# OCL-IMP-API-05 — Operator Command and Query Services

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-011/012`
- Business Rules: `BR-OFFOPS-001..007; BR-INTEGRITY-001..006`
- Screen / State: Operator `BLOCKED_CR-OCL-IMP-006`; service states non-UI
- APIs: `API-OCL-OPS-001..014`
- Errors: approval/publish CR errors, audit, key and trust errors
- Events: `EV-OCL-001..007/029/030/040/041`
- Entities/transitions: `OFFLINE_PACK_RELEASE; SIGNING_KEY; INTEGRITY_INCIDENT`
- Gherkin: `operator_distribution.feature`; `key_rotation_compromise.feature`; `security_negative.feature`
- Screenshot/golden: Operator `NOT_STARTED`; non-UI sequence evidence
- Security: `SC-OCL-001/002/003/008/010/012`
- NFR: `OCL-NFR-001/002/005/018`

## Deliverable

Authorized operator pack, distribution, recall, key, trust and integrity-incident services with SoD and dual control.

## Definition of Ready

`DOR-BASE`; contract/event/error CRs accepted and canonical roles bound.

## Definition of Done

`DOD-BASE`; builder cannot approve; Agent/Support cannot mutate; dual control and audit-failure fail-closed tests pass.
