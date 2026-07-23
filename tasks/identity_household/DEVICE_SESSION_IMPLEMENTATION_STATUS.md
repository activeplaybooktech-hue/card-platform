# Device and Adult Session Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_ONLY`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Tasks: `TASK-IH-BE-005`, `TASK-IH-API-003`, `TASK-IH-DB-003`, `TASK-IH-EVT-003`
- UI: not changed; no screenshot, manifest, visual baseline or human-approval claim is created.

## Implemented boundary

- Core API projections and commands: list/register/revoke devices and list/revoke adult sessions.
- Device registration creates only `UNTRUSTED` state. Trust elevation remains an approved provider seam and is not inferred from client input.
- Installation references are HMAC-digested before persistence. Optional integrity references are reduced to a boolean audit signal and are never stored or emitted.
- The current adult session is bound to the registered installation without storing access or refresh tokens.
- Device revocation atomically increments device authorization version, revokes every linked active session, writes audit and emits `DeviceTrustChanged` plus `SessionRevoked` events.
- Targeted session revocation increments its authorization version and emits one `SessionRevoked` event.
- Identical command replay returns the committed result even after the calling session has been revoked; a reused key with a changed fingerprint remains rejected.
- Device revoke requires authentication no older than five minutes; targeted session revoke requires authentication no older than fifteen minutes. Purpose-bound step-up intents remain available for both commands.
- Support and Security actors have no direct device/session permission. Self-scope checks prevent cross-account target enumeration.
- Arbitrary client reason text is converted to the allowlisted `UNSPECIFIED` value before audit/event persistence.

## Data, privacy and compatibility

- Released OpenAPI 1.1 operations, event schemas, migrations and RLS policies already contained the required contract, so this slice adds no migration and makes no contract change.
- Existing `iam.device_registration` and `iam.adult_session` tables remain forced-RLS Core-API-only resources.
- No IP address, precise location, camera frame, raw integrity token, access token or refresh token field was introduced.
- Trusted-device capacity continues to be read from the active `iam.authorization_policy`; the database trigger enforces three trusted devices per account and ten per Household.
- `SERVICE_PERMISSION_DENIED` now follows its released HTTP 403 catalogue mapping. Provider availability still needs its own future canonical error instead of overloading a permission denial.

## Verification evidence

- Authz unit tests cover adult self-service allow, Support/Security deny-by-default and five-/fifteen-minute recent-auth boundaries.
- Core API unit tests cover installation-reference redaction, purpose-bound step-up digests and reason allowlisting.
- HTTP tests cover OpenAPI-shaped projections, command headers and strict rejection of IP, precise-location, camera-frame and raw-integrity-token fields.
- PostgreSQL integration tests cover registration replay, minimal persistence, cross-account denial, stale version, terminal state, device/session replay, post-revocation session denial, schema-valid audit/outbox, policy capacity and audit/outbox rollback.
- pgTAP asserts that device/session tables contain no forbidden location, camera, raw-integrity or bearer-token columns; existing forced-RLS and client-denial checks remain active.
- Repository gates pass: lint, typecheck, full unit/contract/web/Flutter tests, 21 integration tests, 23 pgTAP assertions, build, two Playwright smoke tests, Terraform format/validate and secret scan.
- Dependency audit initially found four high-severity Next.js 16.2.10 advisories. Operator/Public Web were updated to patched 16.2.11; build/e2e were rerun and the final audit reports no known vulnerabilities.

## Remaining boundaries

- No approved runtime operation promotes a device from `UNTRUSTED` to `TRUST_PENDING` or `TRUSTED`; an approved provider/task must implement that transition without accepting raw provider evidence.
- Offline grace duration and F-055 behavior remain outside this backend slice and must follow the approved Owner Decision before implementation.
- Mobile/operator UI, deterministic renders and human visual approval remain untouched.
- Production provider adapters, operational rate limiting, outbox delivery and support workflows remain separate tasks.
