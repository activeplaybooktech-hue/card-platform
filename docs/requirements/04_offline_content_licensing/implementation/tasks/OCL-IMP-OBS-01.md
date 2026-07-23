# OCL-IMP-OBS-01 — Observability, Audit and Provenance

- Status: `PLANNED`
- Capability / Feature / Use Cases: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-001..012`
- Business Rules: `BR-OFFOPS-005` and every audit/provenance/idempotency BR
- Screen / State: user-safe progress/error states; Operator blocked; metrics otherwise non-UI
- APIs: all 34 capability IDs
- Errors: `AUDIT_WRITE_FAILED; DEVICE_CONTENT_RECONCILIATION_FAILED` and retryable reason categories
- Events: all approved events after CR classification
- Entities/transitions: outbox/audit/provenance across all aggregates; telemetry is never state authority
- Gherkin: all audit, correlation, redaction, retry and reconciliation assertions
- Screenshot/golden: `F-026` telemetry-linked states `PENDING_HUMAN_REVIEW`; non-UI evidence
- Security: `SC-OCL-002/006/008/010/012`
- NFR: `OCL-NFR-003..018`

## Deliverable

Allowlisted correlation, state/reason, latency/size bucket, provenance and replay telemetry without forbidden data.

## Definition of Ready

`DOR-BASE`; purpose and allowlist defined; retention remains configurable under `OCL-OD-021`.

## Definition of Done

`DOD-BASE`; raw token/URL/key/child data/fingerprint absent; replay bounded; telemetry never grants access or changes active state.
