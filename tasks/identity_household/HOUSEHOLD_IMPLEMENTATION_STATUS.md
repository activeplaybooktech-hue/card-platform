# First Household Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_ONLY`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Task: `TASK-IH-BE-002..004`
- Contract subset: `API-IH-HOUSEHOLD-001..003`, `API-IH-INVITE-001..004`, `API-IH-MEMBER-001..003`, `API-IH-CHILD-001..004`, `DB-IH-002`, `RLS-IH-002`, `EVT-IH-HOUSEHOLD-001`, `EVT-IH-INVITE-001`, `EVT-IH-MEMBERSHIP-001`, `EVT-IH-CHILD-001`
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
- Invitation create/read/accept/decline uses token and recipient digests only; raw recipient/proof is absent from response, database audit and outbox.
- Accept consumes the pending invitation and creates the adult membership plus explicit child scope atomically.
- Member list returns the Household projection to Owner/Co-admin and `SELF_ONLY` to Caregiver.
- Owner/Co-admin role boundaries, 15-minute membership-update auth, 5-minute revocation auth and version guards are enforced by `IH-SEC-1.0.0` policy code.
- Role/scope changes and revocation increment both membership version and authorization version; a revoked membership is denied immediately on the next Household request.
- Additive migration `006_identity_household_invite_scope.sql` stores invitation scope through same-Household composite foreign keys, forces RLS and grants no client access.
- ChildProfile create/read/update/archive accepts only nickname, age band and language mode; unknown, credential, exact-birth, photo, voice and free-text fields fail closed before the service boundary.
- A ChildProfile is a dependent record and never creates or links an authentication principal. The deprecated create route delegates to the same minimal boundary with the released `VI` compatibility default.
- Owner/Co-admin can create and update; Caregiver reads require explicit scope and an active child profile; archive requires the approved 15-minute recent-auth window.
- Update/archive use expected versions and idempotency. Archive preserves the record and historical scope while making scoped Caregiver reads fail closed.
- `ChildProfileChanged.v1` contains only family ID, opaque child-profile ID, change type and version; raw child fields are absent from audit metadata and outbox payloads.

## Negative and concurrency evidence

- Concurrent identical creation produces one Household, one Owner membership, one success audit and one event pair.
- Same-key/different-payload creation is rejected without another aggregate.
- Outsider read and Caregiver update are denied; denial is audited without returning Household fields.
- Expired administration authentication returns `AUTH_RECENT_LOGIN_REQUIRED`.
- Two administrators updating the same version produce one winner and one `STALE_RESOURCE_VERSION` loser.
- Direct removal of the last Owner fails with `FAMILY_LAST_OWNER_REQUIRED` and leaves the Owner active.
- Audit or outbox insert failure rolls back Household, membership and idempotency state.
- Wrong invitation proof or recipient binding returns the generic credential error without disclosing invite metadata.
- Same-key invitation create/accept/revoke replays the committed reference without another audit/event side effect.
- Accept versus authorized revoke locks the Household then invitation consistently and commits one terminal state/event.
- Two administrators changing the same membership version produce one winner and one stale loser.
- Co-admin can change/revoke only Caregiver membership; Owner mutation continues to require the ownership-transfer boundary.
- Child creation replay produces one dependent record and no `auth.users` row; unscoped Caregiver read is denied and explicit scope permits only the active record.
- Two administrators updating child version 1 produce one version-2 winner and one stale loser; archive advances to version 3 and denies scoped Caregiver access immediately.
- Child audit/outbox evidence validates against `ChildProfileChanged.v1` and contains no tested nickname value.

## Runtime mapping and compatibility

- Released OpenAPI 1.1 and event schemas are unchanged; BE-004 implements the four published nested ChildProfile operations plus the published deprecated create compatibility route.
- No ChildProfile migration is required: the released minimal columns, version/check constraints, forced RLS and Core-API-only grants already satisfy the slice. Rollback is application-code rollback with no data-destructive step.
- The implementation adds a separate `household` Core API module while reusing the Identity bearer/session validation, HMAC digester, clock and correlation contract.
- Clients retain no direct PostgREST business access; Core API authorization remains authoritative and forced RLS remains defense-in-depth.
- No provider call, plaintext invite token, raw recipient, child authentication data, biometric field, exact birth date, unrestricted preferences or production fixture is introduced.

## Verification evidence

- Core API: 5 files / 37 tests pass, including strict child payload allowlisting and legacy route compatibility.
- Authz: 1 file / 12 tests pass, including explicit Caregiver child scope and 15-minute archive authentication.
- PostgreSQL integration: 2 files / 18 tests pass, including ChildProfile replay, no child principal, scope denial/allow, update race, archive and privacy-safe event evidence.
- `pnpm db:reset` and `pnpm db:test:rls`: all migrations/seeds apply; 4 pgTAP files / 22 tests pass.
- Full repository `lint`, `typecheck`, `test`, `test:contract`, `test:integration`, `test:e2e`, `build`, `generate:check` and `format:check` pass; Flutter analyze/test/build-smoke are included.
- Built `dist/main.js` smoke returns `201/200/200` for create/read/update and advances the Household version to 2; the local database is reset to the clean synthetic seed afterward.
- Gitleaks reports no leak, pnpm audit reports no known vulnerability, and Terraform format/validation pass.
- Strict UTF-8/mojibake and final diff checks are recorded after the final changed-file audit.

## Remaining task boundaries

- OpenAPI 1.1 does not publish `IH_INVITE_REVOKE`; repository/domain support and race evidence exist, but no public route is exposed until a versioned contract and compatibility note are approved.
- Invitation delivery/resend/channel behavior remains `[OWNER DECISION REQUIRED] ODG-020`; BE-003 stores only the one-time proof digest and does not invent a provider workflow.
- Device/session inventory and device revocation/offline paths: `TASK-IH-BE-005` / `TASK-IH-API-003`.
- Outbox publisher/consumer deployment and production provider/runtime controls remain separate operational tasks.
- Mobile/operator UI, deterministic renders and human visual approval remain untouched.
