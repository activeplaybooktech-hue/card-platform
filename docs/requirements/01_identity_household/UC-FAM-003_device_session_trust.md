# UC-FAM-003 — Device and Session Trust

- Status: `REQUIREMENT_APPROVED_WITH_BLOCKERS`
- Baseline: `IDENTITY-HOUSEHOLD-1.0`
- Candidate status: programme-derived, pending `ODG-007`
- Owner Decisions: `OD-002`, `OD-003`, canonical device/support permissions and priority `[OWNER DECISION REQUIRED]`

## Goal and boundaries

Register, inspect and revoke a device or session and invalidate related offline authorization. This requirement does not treat IP/GPS as a hard ownership key, approve device limits, assign release priority or authorize support/security actors beyond an approved permission mapping.

## Preconditions and outcomes

The adult is authenticated; trust elevation and revocation require recent authentication when the approved policy says so. Registration binds a device installation to the adult account using non-secret metadata and an integrity signal only as risk input. Revocation increments authorization version, revokes targeted sessions and queues offline-license invalidation atomically.

## Flows and race handling

- List the caller's authorized devices and sessions with minimal metadata.
- Register or elevate a device through a purpose-bound challenge.
- Revoke another session/device; revoking the current session completes the response and then prevents refresh.
- Repeated identical revocation returns the original successful outcome.
- Concurrent refresh/offline issuance checks the committed authorization version; after revocation wins, issuance is denied.
- Offline devices receive revocation on next synchronization; the server never issues a new valid offline authorization from a stale version.

## Authorization, privacy and audit

Backend scope limits an adult to their permitted account/household resources. Support/security access is deny-by-default until canonical permissions are approved. Stored metadata must not include camera frames, precise location or raw integrity tokens. Audit records device/session opaque IDs, action, outcome and correlation without secrets.

## State and errors

Device and session transitions follow the shared baseline. Required errors include `DEVICE_ALREADY_REVOKED`, `SESSION_ALREADY_REVOKED`, `SESSION_REVOKED`, `AUTH_RECENT_LOGIN_REQUIRED`, `DEVICE_LIMIT_REACHED`, `STALE_RESOURCE_VERSION`, `SERVICE_PERMISSION_DENIED`, `IDEMPOTENCY_KEY_REUSED` and `AUDIT_WRITE_FAILED`.

## UI and operational evidence

Device/session control is Trust Layer. Screen IDs remain provisional under ODG-009. Prototype/render/manifest are `NOT_STARTED`; human approval is `NOT_REQUESTED`. The non-UI revocation path requires a sequence/data-flow diagram before implementation evidence is complete.

## Traceability and readiness

Acceptance: `tests/acceptance/01_identity_household/UC-FAM-003_device_session_trust.feature`. Implementation and release planning remain blocked on ODG-007, OD-002/003 and canonical permissions.

