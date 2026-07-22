# First Household Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_ONLY`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Task: `TASK-IH-BE-002`
- Contract subset: `API-IH-HOUSEHOLD-001..003`, `DB-IH-002`, `RLS-IH-002`, `EVT-IH-HOUSEHOLD-001`, `EVT-IH-MEMBERSHIP-001`
- UI: not changed; no screenshot, manifest or visual-baseline claim is created.

## Implemented boundary

- `POST /v1/families` creates the Household and its initial `ACCOUNT_OWNER` membership in one transaction.
- Identical command replay returns the committed `family_id`; the same key with a changed payload returns `IDEMPOTENCY_KEY_REUSED`.
- `GET /v1/families/{familyId}` returns only an active member projection and audits both allowed and denied reads without exposing another Household.
- `PATCH /v1/families/{familyId}` permits only active Owner/Co-admin roles, enforces the approved 15-minute recent-auth window and checks `expected_version`.
- A display-only no-op does not advance the aggregate version or emit a false domain change.
- Household creation emits schema-valid `HouseholdChanged.v1` and `MembershipChanged.v1`; a real update emits `HouseholdChanged.v1`.
- Mandatory audit, idempotency completion and outbox records share the business transaction.
- Policy decisions use `IH-SEC-1.0.0`; quota values are read from `iam.authorization_policy`, not hard-coded in domain logic.
- Database constraints continue to enforce exactly one active Owner, at most one active Co-admin and last-Owner protection.

## Negative and concurrency evidence

- Concurrent identical creation produces one Household, one Owner membership, one success audit and one event pair.
- Same-key/different-payload creation is rejected without another aggregate.
- Outsider read and Caregiver update are denied; denial is audited without returning Household fields.
- Expired administration authentication returns `AUTH_RECENT_LOGIN_REQUIRED`.
- Two administrators updating the same version produce one winner and one `STALE_RESOURCE_VERSION` loser.
- Direct removal of the last Owner fails with `FAMILY_LAST_OWNER_REQUIRED` and leaves the Owner active.
- Audit or outbox insert failure rolls back Household, membership and idempotency state.

## Runtime mapping and compatibility

- Released OpenAPI 1.1, event schemas, migrations and RLS policies are unchanged.
- The implementation adds a separate `household` Core API module while reusing the Identity bearer/session validation, HMAC digester, clock and correlation contract.
- Clients retain no direct PostgREST business access; Core API authorization remains authoritative and forced RLS remains defense-in-depth.
- No provider call, secret, invite token, child data or production fixture is introduced.

## Verification evidence

- Core API: lint/typecheck pass; 5 files / 22 tests pass.
- Authz: 1 file / 6 tests pass, including Household role and 15-minute recent-auth policy.
- PostgreSQL integration: 2 files / 13 tests pass, including event-schema validation, replay, race, denial and rollback paths.
- `pnpm db:reset` and `pnpm db:test:rls`: all migrations/seeds apply; 3 pgTAP files / 17 tests pass.
- Full repository `lint`, `typecheck`, `test`, `test:contract`, `test:integration`, `test:e2e`, `build`, `generate:check` and `format:check` pass; Flutter analyze/test/build-smoke are included.
- Built `dist/main.js` smoke returns `201/200/200` for create/read/update and advances the Household version to 2; the local database is reset to the clean synthetic seed afterward.
- Gitleaks reports no leak, pnpm audit reports no known vulnerability, and Terraform format/validation pass.
- Strict UTF-8/mojibake and final diff checks are recorded after the final changed-file audit.

## Remaining task boundaries

- Invitation and membership lifecycle: `TASK-IH-BE-003`.
- Minimal ChildProfile boundary: `TASK-IH-BE-004`.
- Device/session inventory and device revocation/offline paths: `TASK-IH-BE-005` / `TASK-IH-API-003`.
- Outbox publisher/consumer deployment and production provider/runtime controls remain separate operational tasks.
- Mobile/operator UI, deterministic renders and human visual approval remain untouched.
