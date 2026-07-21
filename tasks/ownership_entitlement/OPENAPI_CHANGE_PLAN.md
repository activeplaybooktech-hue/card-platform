# OpenAPI Change Plan

Candidate input: `contracts/openapi/ownership-entitlement-1.2.yaml` version `1.2.0-rc.1`. This plan does not edit or promote that contract.

| Task ID | Planned outcome | Scope | Gate |
|---|---|---|---|
| `TASK-OE-API-001` | Architecture/Security/Privacy review and immutable RC fingerprint | 30 `API-OE-*` capability rows mapped to 50 operations | Named reviewers; compatibility report |
| `TASK-OE-API-002` | Command/error/security conformance | Idempotency/correlation, expected version, recent auth, error envelope, privacy-safe request/response and no claimant override | All 67 error mappings; `SEC-OE-001..012` |
| `TASK-OE-API-003` | Generated types and 1.1 compatibility adapter | Server/client types, additive routing, dual-read comparison and legacy activation protection | Contract tests; consumer inventory; feature flags |

## Required contract behavior

- Keep 1.1 unchanged; expose 1.2 additively.
- `POST /v1/packs/activations` never accepts client authority for claimant PersonAccount.
- `GET /v1/effective-entitlements` exposes stable explanation/version fields without raw source secrets or hidden identities.
- Status/retry operations reconcile committed activation outcomes without creating a second effect.
- Public dispute operations return an opaque case and generic next step; Support/Security use separate scoped projections.
- `POST /v1/order-problems` reports only. Only internal verified Commerce/Legal facts may create a MandatoryRemedyAdjustment.
- Internal Recall and Support application operations require allowlisted service identity and prior independent approval.
- Contract examples use synthetic data and contain no activation secret, claimant, ChildProfile or provider payload.

## Change-control gate

Any semantic mismatch found during freeze becomes a Change Request. `CR-OE-IMP-001` must resolve Subscription state terminology before generated enums/state handlers are accepted.
