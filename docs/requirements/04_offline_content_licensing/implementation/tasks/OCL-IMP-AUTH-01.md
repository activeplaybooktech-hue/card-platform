# OCL-IMP-AUTH-01 — Backend Authorization and RLS

- Status: `PLANNED`
- Capability / Feature: `CAP-08` / `PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001/002/003/010/011/012`
- Business Rules: `BR-OFFLIC-001..005; BR-DOWNLOAD-001/002; BR-RECALL-001..005; BR-OFFOPS-001..004/007`
- Screen / State: `F-026 READ_ONLY/PERMISSION_REQUIRED/PERMISSION_DENIED/ERROR_BLOCKING`; Operator blocked
- APIs: all `API-OCL-FAM-*` and `API-OCL-OPS-*`
- Errors: authorization, entitlement, audit and denial errors
- Events: license, recall, approval, publish and signing-key events
- Entities/transitions: exact actor/Household/device/resource scope and dual-control transitions
- Gherkin: eligibility, license, operator, recall and security-negative authorization scenarios
- Screenshot/golden: `F-026` permission/read-only/error candidates `PENDING_HUMAN_REVIEW`; Operator blocked
- Security: `SC-OCL-001/002/006/008/010/012`
- NFR: `OCL-NFR-016/018`

## Deliverable

Core API guards and RLS defense-in-depth plan for adults, Household roles, registered devices, Release/Safety/Security roles, Support, Agent and ChildProfile.

## Definition of Ready

`DOR-BASE`; Permission Matrix delta and `CR-OCL-IMP-006/007` accepted where applicable.

## Definition of Done

`DOD-BASE`; positive/negative authorization and RLS tests pass; Agent/Support/ChildProfile denials are enforced server-side; no UI-only authorization.
