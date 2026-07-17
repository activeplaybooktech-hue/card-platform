# UC-FAM-001 — Adult Account Lifecycle

- Status: `REQUIREMENT_APPROVED`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Actor: authenticated or prospective adult; support/security only through separately authorized workflows
- Rules: `BR-IAM-001..003`
- Owner Decisions: `OD-001..003` approved; canonical command permissions: `IH-SEC-1.0.0`

## Goal and boundaries

Allow an adult to register, authenticate, recover access, manage factors and end sessions without creating child credentials or exposing whether an account exists. Passkey is primary and email OTP is fallback; provider integration remains behind a Core API adapter/registry. Recent-auth TTL follows OD-002.

## Preconditions and postconditions

Registration requires an unconsumed verified challenge. Sensitive commands require server-side recent authentication according to the approved policy. Success creates or updates one adult identity, rotates affected credentials/sessions, writes audit/outbox records and returns a correlation ID. Failure leaves prior credentials and sessions unchanged unless the security policy explicitly requires revocation.

## Main, alternative and exception flows

1. The adult requests a registration/login challenge; the service returns uniform acknowledgement.
2. The adult submits a one-time challenge; the server validates purpose, subject binding, TTL, attempts and replay state.
3. On success the server creates or resumes the adult account and session atomically.
4. Recovery uses a separate purpose-bound challenge and rotates factors/sessions after verification.
5. Logout revokes the current session; revoke-all invalidates every refresh path permitted by policy.

Expired, replayed or rate-limited challenges, duplicate/link collisions, recovery collisions, suspended accounts, stale versions and audit failures return catalogue codes with no duplicate account or partial recovery. User-facing responses do not enumerate accounts.

## Authorization, data and privacy

Backend authorization is mandatory. The actor may operate only on their own account unless an independently authorized support workflow applies. Allowed account data excludes child data. Provider IDs are registry configuration, never domain constants. OTPs and recovery secrets are never logged.

## Idempotency, concurrency, transaction and audit

The shared contract in `IDENTITY_HOUSEHOLD_BASELINE.md` applies. Concurrent identical registration/recovery delivery produces one effect; conflicting factor/recovery changes use version guards. Recovery completion, credential rotation, session invalidation, audit and outbox are one transaction.

## UI/state requirement

Screens include registration, login, verification, recovery, factor management and step-up. They are Trust Layer with canonical IDs. Existing prototype/render/manifest evidence is retained per screen; F-053 remains `NOT_STARTED`. Human visual approval remains `PENDING`.

## Errors and telemetry

Required errors include `AUTH_OTP_EXPIRED`, `AUTH_OTP_REPLAYED`, `RATE_LIMITED`, `AUTH_ACCOUNT_CONFLICT`, `AUTH_RECOVERY_CONFLICT`, `AUTH_RECENT_LOGIN_REQUIRED`, `AUTH_ACCOUNT_SUSPENDED`, `IDEMPOTENCY_KEY_REUSED`, `STALE_RESOURCE_VERSION` and `AUDIT_WRITE_FAILED`. Telemetry records outcome/reason/correlation only, with no secret or account-enumeration attribute.

## Traceability and readiness

Acceptance: `tests/acceptance/01_identity_household/UC-FAM-001_adult_account_lifecycle.feature`. Product/security blockers OD-001..003 and ODG-013 are closed. Code implementation and human visual approval remain downstream gates; no provider ID or visual baseline is approved here.
## Screen design documentation

Screen Requirements: `F-001`, `F-003`, `F-004`, `F-005`, `F-006`, `F-053`, `F-043`, `F-051` tại `docs/requirements/01_identity_household/screens/`.

Prototype shell: `prototypes/identity-household/index.html`. Gallery: `docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md`. Render status: `[BLOCKED: SCREENSHOT_RENDER_TOOL_REQUIRED]`. Human visual approval: `PENDING`.
