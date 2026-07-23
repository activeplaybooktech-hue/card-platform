# First Identity Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_ONLY`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Tasks: `TASK-IH-BE-001`, `TASK-IH-API-001`, `TASK-IH-DB-001`, `TASK-IH-RLS-001`, `TASK-IH-EVT-001`
- UI: not changed; no screenshot, manifest or visual-baseline claim is created.

## Implemented boundary

- Core API adult projections: `GET /v1/me`, `GET /v1/me/permissions`, `GET /v1/me/families`.
- Provider-neutral challenge request/verification with passkey primary and email OTP fallback seam.
- Purpose-bound step-up, factor addition, recovery completion, current logout and revoke-all.
- Required idempotency/correlation headers, uniform non-enumerating errors and five-minute recent-auth enforcement.
- HMAC-only subject/provider/idempotency digests; no raw proof, bearer token or provider secret is stored or logged.
- Transactional audit/outbox for committed account, factor, recovery and session changes.
- Whitelisted OpenTelemetry success/failure spans contain route, handler, correlation and error code only; request bodies, identifiers, proofs and tokens are excluded.
- Forced RLS and least-privilege `core_api_identity`; no anonymous/authenticated direct business access.
- Synthetic local-only seed/provider configuration. Production remains fail-closed until an approved provider adapter and deployment secrets are supplied.

## Runtime mapping and compatibility

- Released OpenAPI 1.1 and event schemas are unchanged; generated types remain current.
- Released data migrations/policies are copied byte-for-byte into the Supabase runtime and are not edited in place.
- Step-up and recovery use purpose-bound `iam.auth_challenge` lifecycle fields. Step-up is consumed by the bound high-risk command, not by an audit-log read.
- The final local migration grants role membership only to local `postgres`; production membership belongs to infrastructure.

## Verification evidence

- `pnpm db:reset`: migration and synthetic seed pass.
- `pnpm db:test:rls`: 4 pgTAP files / 23 tests pass.
- `pnpm test:contract`: OpenAPI and JSON Schema tests pass.
- `pnpm test:integration`: replay/conflict, forged session, factor/step-up, recovery/session rotation, audit rollback and event-schema checks pass.
- Core API unit/HTTP tests cover validation, required headers, uniform challenge response, provider bypass on completed replay and recent-auth denial.
- `pnpm build` and a real `dist/main.js` smoke pass against local Supabase; authenticated projections and identical request/verification replay return the committed result.

## Remaining task boundaries

- Household aggregate create/read/update is implemented under `TASK-IH-BE-002`; evidence is recorded in `HOUSEHOLD_IMPLEMENTATION_STATUS.md`.
- Invitations, membership lifecycle and ChildProfile commands are implemented under `TASK-IH-BE-003..004`; evidence is recorded in `HOUSEHOLD_IMPLEMENTATION_STATUS.md` and `TRACEABILITY_UPDATE.md`.
- Device/session inventory, registration and revocation are implemented under `TASK-IH-BE-005`; evidence and remaining trust/offline boundaries are recorded in `DEVICE_SESSION_IMPLEMENTATION_STATUS.md`.
- Privacy/deactivation workflows, production provider adapter, outbox publisher/consumer deployment and operational rate limiter require their approved follow-on tasks.
- Mobile/operator UI, deterministic renders and human visual approval remain untouched.
