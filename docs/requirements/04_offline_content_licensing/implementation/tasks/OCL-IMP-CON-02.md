# OCL-IMP-CON-02 — JSON Schema, Event and Error Contracts

- Status: `PLANNED`
- Capability / Feature: `CAP-08` / `PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001..012`
- Business Rules: all 70 IDs
- Screen / State: `F-026` where user-visible; Operator blocked; non-UI evidence otherwise
- APIs: `API-OCL-FAM-001..020; API-OCL-OPS-001..014`
- Errors: 62 catalogue IDs plus four names under `CR-OCL-IMP-004`
- Events: `EV-OCL-001..042` and 35 transition signals awaiting classification
- Entities/transitions: manifest, license, trust, recall and all payload-bearing aggregate transitions
- Gherkin: integrity, security, key-compromise and all contract-backed scenarios
- Screenshot/golden: `F-026 PENDING_HUMAN_REVIEW`; non-UI state evidence
- Security: `SC-OCL-002/003/004/006/008/010/012`
- NFR: `OCL-NFR-001/005/018`

## Deliverable

Versioned schemas, event/error canonicalization, compatibility report and deterministic RFC 8785/Ed25519/SHA-256 vectors.

## Definition of Ready

`DOR-BASE`; `CR-OCL-IMP-002..005` accepted.

## Definition of Done

`DOD-BASE`; all schemas and vectors pass; every event/error name resolves once; unsupported required semantics fail closed; no production key exists.
