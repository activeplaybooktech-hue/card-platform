# UC-FAM-002 — Household Care Circle

- Status: `REQUIREMENT_APPROVED`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Rules: `BR-IAM-004..008`
- Owner Decisions: `OD-004..006` approved; decomposition and actor vocabulary approved by `ODG-013..014`

## Goal and boundaries

Create a Household, maintain minimal child profiles, and invite/change/revoke adult membership without making a child an Auth User. A Household has exactly one Owner, at most one Co-admin and four active Caregivers. `INVITED_ADULT` is canonical; child/archive and shared-device work remain subflows, not new Use Cases.

## Preconditions and postconditions

The initiating adult is authenticated and authorized by the backend. A successful create produces one household and its initial owner membership atomically. A successful invite creates one expiring, single-use token. Acceptance consumes it and creates at most one membership. Revocation increments authorization version and prevents new refresh/offline grants immediately.

## Flows and recovery

- Create household and initial membership as one idempotent command.
- Create a child profile using only optional nickname, age band and language mode.
- Invite an adult with explicit requested role/scope; accept or decline using a purpose-bound one-time token.
- Change role/scope with a resource version guard and recent-auth when policy requires it.
- Revoke membership and propagate session/offline revocation through the outbox.
- Archive a child profile without deleting immutable audit/history.

Expired, revoked, already-used and concurrently accepted invitations have deterministic terminal outcomes. Last-owner removal/transfer is denied unless an Owner-approved succession transition applies. Concurrent quota checks, duplicate create, stale membership update and audit failure have no partial side effects.

## Authorization and child safety

Every command joins actor, active membership, role, resource scope and authorization version at the backend. UI visibility is not authorization. Canonical role/permission mappings remain blocked; negative tests therefore assert deny-by-default for any absent mapping. Child inputs follow the baseline allowlist and explicitly reject exact DOB, credential, photo, voice and free text.

## Transaction, audit and telemetry

The shared baseline contract applies. Invite acceptance, membership creation and token consumption are one transaction. Membership changes write before/after allowlisted role/scope values. Child telemetry never contains nickname or raw profile fields.

## Errors and copy

Required errors include `FAMILY_INVITE_EXPIRED`, `FAMILY_INVITE_REVOKED`, `FAMILY_INVITE_ALREADY_USED`, `FAMILY_LAST_OWNER_REQUIRED`, `FAMILY_MEMBER_LIMIT`, `FAMILY_ACCESS_DENIED`, `FAMILY_CHILD_SCOPE_INVALID`, `STALE_RESOURCE_VERSION`, `IDEMPOTENCY_KEY_REUSED` and `AUDIT_WRITE_FAILED`. `FAMILY_MEMBER_LIMIT` directs the adult to review current Caregivers and never promises an upgrade path.

## UI/state requirement

Household and child-management candidates are Trust Layer screens with provisional IDs. Applicability of `READ_ONLY`, confirmation, destructive confirmation, offline and permission states must be derived from reachable transitions. `F-007` có full BA evidence và `F-008` có first-direction `DEFAULT / 390×844`; các screen còn lại vẫn `NOT_STARTED`. Human approval vẫn `PENDING` và không có visual baseline được phê duyệt.

## Traceability and readiness

Acceptance: `tests/acceptance/01_identity_household/UC-FAM-002_household_care_circle.feature`. Product/security/decomposition blockers are closed. Code implementation, open retention decisions for F-054 and human visual approval remain downstream gates.
## Screen design documentation

Screen Requirements: `F-007`, `F-008`, `F-038`, `F-009`, `F-037`, `F-039`, `F-040`, `F-010`, `F-054` tại `docs/requirements/01_identity_household/screens/`.

Prototype shell: `prototypes/identity-household/index.html`. Gallery: `docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md`. Render status: `F-007 = 44 PNG`; `F-008 = 1 first-direction PNG`; các state/viewport còn lại giữ blocker thật. Human visual approval: `PENDING`.
