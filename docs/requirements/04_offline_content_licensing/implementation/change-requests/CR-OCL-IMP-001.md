# CR-OCL-IMP-001 — Versioned OpenAPI Surface

- Status: `OPEN_REQUIRES_CONTRACT_OWNER_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER`
- Baseline affected: `OFFLINE-CONTENT-LICENSING-1.0`
- Owners: Architecture; API Contract Owner; MOD-PACK; MOD-ENT; MOD-SAFETY
- Requirement change: `NONE_REQUESTED`

## Gap

`API_Gap_Matrix.csv` defines 20 Family/Device and 14 Operator capabilities, but the released OpenAPI baseline does not provide their complete semantics. Offline License candidate 1.2 is not released. `API-OCL-FAM-017` is local-only and must not be accidentally exposed as an HTTP command.

## Requested decision

Approve a new additive OpenAPI version and resource layout that maps every `API-OCL-FAM-001..020` and `API-OCL-OPS-001..014` capability without mutating `platform-api-1.1`, duplicating Offline License operations or reusing physical `PackActivated` semantics.

## Required outputs

- Version and compatibility strategy.
- Request/response/error mapping.
- POST idempotency and correlation requirements.
- Authentication, Household/device/resource scope and SoD enforcement points.
- Generated TypeScript/Dart plan.
- Release, deprecation and forward-fix notes.

## Acceptance

All 34 capability IDs map exactly once; `FAM-017` remains explicitly local unless separately approved; no operation creates ownership, resolves entitlement in MOD-PACK, clears recall by acknowledgement or exposes raw security/provider data.
