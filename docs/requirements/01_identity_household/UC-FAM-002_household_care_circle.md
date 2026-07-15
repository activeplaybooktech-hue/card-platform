# UC-FAM-002 — Household Care Circle

- Status: `REQUIREMENT_APPROVED_WITH_BLOCKERS`
- Baseline: `IDENTITY-HOUSEHOLD-1.0`
- Rules: `BR-IAM-004..008`
- Owner Decisions: `OD-004..006`; decomposition and actor vocabulary `[OWNER DECISION REQUIRED]`

## Goal and boundaries

Create a household, maintain minimal child profiles, and invite/change/revoke adult membership without making a child an Auth User. Quotas, number of owners, succession policy, canonical invited-adult actor and whether child/archive/shared-device work is a separate Use Case remain open.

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

Required errors include `FAMILY_INVITE_EXPIRED`, `FAMILY_INVITE_REVOKED`, `FAMILY_INVITE_ALREADY_USED`, `FAMILY_LAST_OWNER_REQUIRED`, `FAMILY_MEMBER_LIMIT`, `FAMILY_ACCESS_DENIED`, `STALE_RESOURCE_VERSION`, `IDEMPOTENCY_KEY_REUSED` and `AUDIT_WRITE_FAILED`. While OD-004 is open, `FAMILY_MEMBER_LIMIT` must not promise an upgrade path; approved recovery copy is `[OWNER DECISION REQUIRED]`.

## UI/state requirement

Household and child-management candidates are Trust Layer screens with provisional IDs. Applicability of `READ_ONLY`, confirmation, destructive confirmation, offline and permission states must be derived from reachable transitions. Prototype/render/manifest are `NOT_STARTED`; human approval is `NOT_REQUESTED`.

## Traceability and readiness

Acceptance: `tests/acceptance/01_identity_household/UC-FAM-002_household_care_circle.feature`. Implementation is blocked on OD-004..006, canonical actor/permission policy and required Use Case decomposition triage.

