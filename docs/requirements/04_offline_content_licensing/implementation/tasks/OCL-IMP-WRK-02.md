# OCL-IMP-WRK-02 — Validator and Signing Orchestration Ports

- Status: `PLANNED`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-005/011/012`
- Business Rules: `BR-INTEGRITY-001..006; BR-OFFOPS-001/003/004/007`
- Screen / State: `NOT_APPLICABLE_NON_UI`
- APIs: `API-OCL-OPS-004/011/013/014`
- Errors: manifest/signature/key/trust/audit errors, including `CR-OCL-IMP-004`
- Events: `EV-OCL-003/029/030/040/041`
- Entities/transitions: `SIGNING_KEY` and `INTEGRITY_INCIDENT`
- Gherkin: integrity, key rotation/compromise and security-negative scenarios
- Screenshot/golden: `NOT_APPLICABLE_NON_UI`; signing and incident state evidence
- Security: `SC-OCL-002/003/004/008/010/012`
- NFR: `OCL-NFR-005/018`

## Deliverable

Provider-neutral validation and signer ports, deterministic canonicalization vectors and key-compromise orchestration.

## Definition of Ready

`DOR-BASE`; schema/event/error contracts and synthetic test-key profile accepted.

## Definition of Done

`DOD-BASE`; RFC 8785/Ed25519/SHA-256 vectors pass; private keys never enter repo/client/database/log; compromised keys bypass overlap.
