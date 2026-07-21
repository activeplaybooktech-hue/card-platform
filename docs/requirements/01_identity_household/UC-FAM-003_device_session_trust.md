# UC-FAM-003 — Device and Session Trust

- Status: `REQUIREMENT_APPROVED`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Priority: `P0 — mandatory Identity/Household release gate`
- Owner Decisions: `OD-002`, `OD-003`, `ODG-007`, `ODG-013`, `ODG-015` approved

## Goal and boundaries

Register, inspect and revoke a device or session and invalidate related offline authorization. This requirement does not treat IP/GPS as an ownership key. Limits are three trusted devices/account and ten/Household. Support has no direct device/session command permission; security access requires the approved workflow.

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

Device/session control is Trust Layer with canonical Screen IDs. F-041, F-042 and F-044 have deterministic evidence recorded in their manifests; F-055 remains `NOT_STARTED` and is also blocked by OD-016 for offline grace behavior. Human visual approval remains `PENDING`.

## Traceability and readiness

Acceptance: `tests/acceptance/01_identity_household/UC-FAM-003_device_session_trust.feature`. Product/security/priority blockers are closed. Contract, migration and RLS artefacts are released; executable service code and human visual approval remain downstream gates.
## Screen design documentation

Screen Requirements: `F-041`, `F-042`, `F-044`, `F-055` tại `docs/requirements/01_identity_household/screens/`.

Prototype shell: `prototypes/identity-household/index.html`. Gallery: `docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md`. F-041 render method: `STATIC_HTML_CHROME_HEADLESS`; visual status: `PENDING_HUMAN_REVIEW`. Human visual approval: `PENDING`.
