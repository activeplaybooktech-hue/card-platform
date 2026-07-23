# OCL-IMP-API-04 — Recall, Trust Bundle and Reconciliation

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-009/010/012`
- Business Rules: `BR-OFFRUN-001..008; BR-RECALL-001..005; BR-OFFOPS-003/004/007`
- Screen / State: `F-026 OFFLINE/SESSION_EXPIRED/ERROR_BLOCKING`; security workflows non-UI
- APIs: `API-OCL-FAM-012/013/019/020; API-OCL-OPS-008/010/013/014`
- Errors: recall/revoke, trust/key, reconciliation and audit errors
- Events: `EV-OCL-023..030/040..042`
- Entities/transitions: revocation entry pending CR; `SIGNING_KEY; INTEGRITY_INCIDENT; INSTALLED_PACK_SLOT`
- Gherkin: recall, activation race, key compromise, security negative and offline runtime scenarios
- Screenshot/golden: `F-026` recall/offline candidates `PENDING_HUMAN_REVIEW`; non-UI security evidence
- Security: `SC-OCL-001/002/003/006/007/008/009/010/012`
- NFR: `OCL-NFR-015/016/018`

## Deliverable

Exact-scope signed recall/trust distribution, acknowledgement and device reconciliation services.

## Definition of Ready

`DOR-BASE`; recall/trust/event/state CRs accepted.

## Definition of Done

`DOD-BASE`; higher observed version wins; acknowledgement cannot clear recall; stale reconciliation blocks freshness-required starts.
