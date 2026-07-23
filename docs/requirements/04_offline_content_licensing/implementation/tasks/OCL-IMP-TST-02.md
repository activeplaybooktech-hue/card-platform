# OCL-IMP-TST-02 — Core API, Data and RLS Integration Tests

- Status: `PLANNED`
- Capability / Feature / Use Cases: `CAP-08 / PACK-001 / UC-PACK-001; OCL-SF-001..012`
- Business Rules: all server-applicable BRs
- Screen / State: permission/read-only/error states; Operator blocked; non-UI explicit
- APIs: `API-OCL-FAM-001..020; API-OCL-OPS-001..014`
- Errors: authorization, audit, reconciliation and all domain errors
- Events: all approved server events
- Entities/transitions: server aggregates, idempotency, outbox, audit and RLS
- Gherkin: all API-backed scenarios, especially eligibility/license/operator/recall/security
- Screenshot/golden: `F-026` permission/error candidates; non-UI migration/RLS evidence
- Security: `SC-OCL-001/002/006/008/010/012`
- NFR: `OCL-NFR-016/018`

## Deliverable

Integration suites for authorization, RLS, constraints, idempotency mismatch, outbox atomicity, audit failure and migration recovery.

## Definition of Ready

`DOR-BASE`; future migrations, policies and APIs are available with synthetic principals.

## Definition of Done

`DOD-BASE`; positive/negative RLS and SoD pass; no direct business-critical PostgREST write; rollback/forward-fix verified.
