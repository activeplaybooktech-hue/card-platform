# Platform API 1.1.0 compatibility analysis

- Previous contract: `contracts/openapi/platform-api-1.0.yaml`
- New contract: `contracts/openapi/platform-api-1.1.yaml`
- Release date: `2026-07-17`
- Scope: `UC-FAM-001`, `UC-FAM-002`, `UC-FAM-003`, Identity/Household slice of `UC-SEC-001`
- Compatibility result: `ADDITIVE_PLUS_REQUIRED_COMMAND_HEADER_TIGHTENING`

## Compatible changes

- Existing paths and operation IDs remain present.
- `display_name` on legacy `POST /v1/families` is relaxed from required to optional.
- New Identity, Household, device/session and security operations are additive.
- Every 1.1 POST command requires both `Idempotency-Key` and `X-Correlation-ID`, including operations inherited from 1.0. This intentionally tightens the 1.1 command contract to satisfy the platform baseline.
- New error responses use the versioned Error Catalogue and return a correlation ID.

## Compatibility boundary

The new paths and schemas are additive, but requiring `X-Correlation-ID` on inherited POST operations is not wire-compatible with a 1.0 caller that omitted the formerly optional header. Therefore rollout must keep the 1.0 validator/handler contract available for existing clients during the migration window; a client is moved to 1.1 only after it generates a UUID correlation ID for every POST. The server must not silently invent a correlation ID for a request that declares the 1.1 contract.

## Deprecated operation

`POST /v1/child-profiles` remains available but is deprecated. It cannot express the approved explicit `language_mode` requirement without breaking existing clients. New clients use `POST /v1/families/{familyId}/child-profiles`, whose request rejects additional properties and requires both `age_band` and `language_mode`.

## Privacy and security impact

The contract contains no direct provider ID, raw OTP, invite token in a URL, refresh token, precise location or unrestricted child field. Invitation proof travels in a protected header and is never returned. Business access remains behind Core API; the OpenAPI release does not grant PostgREST permissions.

## Rollout

1. Generate and test 1.1 clients alongside 1.0; generated 1.1 clients must require both command headers.
2. Route/validate existing clients against 1.0 until telemetry proves they send correlation IDs; do not enforce the 1.1 header on undeclared 1.0 traffic.
3. Enable new operations by server feature flag after migration/RLS verification.
4. Move family clients from the legacy child create operation to the nested operation.
5. Observe deprecation usage before any future removal; removal requires a major contract revision.
6. On rollback, disable new routes and keep 1.0 behavior; do not roll back committed audit, revocation or ownership data.
