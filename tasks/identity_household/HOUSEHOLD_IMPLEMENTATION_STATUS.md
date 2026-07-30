# First Household Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_F008_F009_F039_MOBILE_PENDING_HUMAN_REVIEW`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Task: `TASK-IH-BE-002..004`
- Contract subset: `API-IH-HOUSEHOLD-001..003`, `API-IH-INVITE-001..004`, `API-IH-MEMBER-001..003`, `API-IH-CHILD-001..004`, `DB-IH-002`, `RLS-IH-002`, `EVT-IH-HOUSEHOLD-001`, `EVT-IH-INVITE-001`, `EVT-IH-MEMBERSHIP-001`, `EVT-IH-CHILD-001`
- UI: the backend tasks in this record did not change UI. F-008, F-009 and
  F-039 are now implemented separately under
  `TASK-IH-MOB-002;TASK-MOBILE-UI-012` with production Core API adapters and
  40/48/56 Flutter candidates respectively under `goldens/pending`; no
  visual-baseline approval is claimed.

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

## F-010 mobile implementation addendum

- `TASK-IH-MOB-002` implements the F-010 ChildProfile create vertical slice in
  `apps/family_mobile/lib/features/household/child_profile_creation/`.
- The adapter uses released OpenAPI 1.1
  `POST /v1/families/{familyId}/child-profiles`, sends required
  idempotency/correlation metadata and accepts success only after a strict HTTP
  `201` response.
- The form exposes only optional nickname, required age band and required
  language mode; no child principal, exact birth date, photo, voice, biometric
  or free-text field is introduced.
- Controller and adapter tests cover review-before-create, duplicate locking,
  exact-intent retry, stale completion, response validation, failure mapping and
  telemetry redaction.
- Widget tests cover the 11 applicable states, 320–1200 logical-pixel reflow,
  keyboard insets, 200% text, reduced motion, protected-state data hiding and
  the user-language gate.
- Forty-four deterministic Flutter PNG v2 candidates are stored under
  `apps/family_mobile/test/goldens/pending/identity_household/`.
- Only a development route with synthetic data is registered. The production
  entry/return route requires an Owner Decision; human visual approval remains
  `PENDING`.

## F-009 and F-039 mobile implementation addendum

- F-009 implements strict invitation preview/accept/decline adapters. The
  one-time proof is header-only, every POST has idempotency/correlation
  metadata, uncertain retry is exact and terminal invitations are read-only.
- F-039 composes strict member projection, role/scope update and revoke
  adapters. Client-side visibility follows the Owner/Co-admin limits but never
  replaces backend authorization, recent-auth, version guards or last-Owner
  protection.
- F-037 development navigation now enters F-009/F-039 without putting invite
  proof in a URL; F-039 enters F-040 and resumes through F-053 when required.
- The released invitation/member projections omit human-readable display
  names. Production uses neutral copy; all named values remain synthetic.
- Adapter/controller/widget suites cover negative states, retries, protected
  copy, 320–1200 logical-pixel reflow, tablet full-background, 200% text and
  reduced motion.
- F-009 has 48 and F-039 has 56 Flutter candidate PNGs. Both remain
  `PENDING_HUMAN_REVIEW`; canonical production entry composition is not
  invented.

## Remaining task boundaries

- OpenAPI 1.1 does not publish `IH_INVITE_REVOKE`; repository/domain support and race evidence exist, but no public route is exposed until a versioned contract and compatibility note are approved.
- Invitation delivery/resend/channel behavior remains `[OWNER DECISION REQUIRED] ODG-020`; BE-003 stores only the one-time proof digest and does not invent a provider workflow.
- Device/session inventory and device revocation/offline paths: `TASK-IH-BE-005` / `TASK-IH-API-003`.
- Outbox publisher/consumer deployment and production provider/runtime controls remain separate operational tasks.
- Remaining blocked Household mobile behavior, operator UI and human visual
  approval remain separate. F-008/F-009/F-039 implementation evidence is
  recorded in `IMPLEMENTATION_STATUS.md` and `TRACEABILITY_UPDATE.md`. F-008's
  production route and Parent-shell success continuation are composed under
  `OD-075`; F-009/F-039 retain their documented production-entry gates. A real
  request still fails closed until the production Identity session supplies
  its opaque bearer credential.
