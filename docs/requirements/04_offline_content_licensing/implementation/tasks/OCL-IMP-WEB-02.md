# OCL-IMP-WEB-02 — Operator Recall, Key and Integrity Incident Console

- Status: `BLOCKED_CHANGE_REQUEST`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-010/012`
- Business Rules: `BR-RECALL-001..005; BR-OFFOPS-001/003/004/007; BR-INTEGRITY-001..006`
- Screen / State: `BLOCKED_CR-OCL-IMP-006`
- APIs: `API-OCL-OPS-008..011/013/014`
- Errors: recall, key, trust and audit errors
- Events: `EV-OCL-024/029/030/040/041`
- Entities/transitions: `SIGNING_KEY; INTEGRITY_INCIDENT`; recall lifecycle pending CR
- Gherkin: recall, key-compromise and security-negative scenarios
- Screenshot/golden: `NOT_STARTED`; canonical screen and human visual approval required
- Security: `SC-OCL-001/002/003/006/008/010/012`
- NFR: `OCL-NFR-005/015/018`

## Deliverable

Trust Layer security operations surface with exact-scope recall, dual-control key actions, impact analysis and incident reconciliation.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-006` accepted; Safety/Security UX review and Screen Requirement complete.

## Definition of Done

`DOD-BASE`; no raw token/key/child data, no Agent approval affordance, dual control enforced, all states and human-approved golden complete.
