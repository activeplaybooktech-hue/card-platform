# Identity / Household module completion audit — 2026-07-29

## Outcome

Status: `CONTRACT_AND_RUNTIME_SLICE_IMPLEMENTED_WITH_DEPLOYMENT_GATES`.

The additive 1.2 slice closes the requested production contract/runtime gaps:

- F-044: in-app `NEW_DEVICE` alert read and acknowledge;
- F-051: account-synced text size, reduce motion, captions, language and data
  saver; OS notification permission remains device-local and analytics is
  excluded;
- F-055: resolved `ODG-016`, versioned API/data/event/error/permission/state
  contract, Core API read/enable/enter/exit/disable routes, dedicated Flutter
  production adapter/controller/route and 56 review candidates;
- Household directory: minimal adult display names and masked pending-invite
  recipient hints;
- ChildProfile collection: backend-authorized active profile list;
- adult authentication/recovery: server-side Supabase email-OTP adapter and
  Core API opaque bearer issuance.

OpenAPI 1.1 remains unchanged. OpenAPI 1.2 is additive and has a compatibility
analysis. Business routes accept only the opaque Core API bearer; clients do
not call provider or PostgREST business boundaries directly.

## Security and state boundaries

- Every new POST requires idempotency and correlation identifiers.
- Existing-resource commands use expected version.
- F-055 Owner alone configures mode; each adult uses their own account.
- Caregiver, Family Admin and Owner may enter/exit Parent Mode with their own
  active account; only Owner may enable/disable.
- Entering Parent Mode requires authentication within five minutes.
- Parent Mode has a 300-second effective inactivity lock.
- Disable consumes a one-time `SHARED_DEVICE_DISABLE` step-up intent.
- Offline commands are denied and never queued; absence of a signed bounded
  authorization artifact fails closed.
- Audit, domain mutation and outbox event commit in one transaction.
- New tables use forced RLS and grant no direct `anon`/`authenticated` access.
- ChildProfile remains dependent/minimal and never becomes an authentication
  principal.

## Verification completed

- generated contract freshness: passed;
- TypeScript workspace lint: passed;
- TypeScript workspace typecheck: passed;
- monorepo unit tests: passed;
- Core API unit/HTTP tests: 56 passed;
- OpenAPI/JSON Schema contract tests: 6 passed;
- Flutter/Dart analyze for changed production packages: passed;
- targeted F-055/recent-auth adapter, controller, route and UI tests: 15 passed;
  56 F-055 golden candidates skipped by the human-approval gate;
- full Identity/Household Flutter suite: 348 passed, 428 pending golden
  candidates skipped by the human-approval gate;
- dependency audit at High/Critical threshold: passed after pinning
  `find-my-way` 9.7.0 and `brace-expansion` 5.0.8;
- secret scan: passed; the historical prose-only “compromised keys” false
  positive is recorded by its exact immutable fingerprint in `.gitleaksignore`;
- local Supabase reset: all migrations through
  `20260729001000_identity_household_v1_2.sql` and synthetic seed applied;
- pgTAP/RLS: 5 files and 30 tests passed, including the 1.2 contract suite;
- PostgreSQL integration: 2 files and 21 tests passed;
- Playwright E2E: 2 web-shell tests passed;
- strict UTF-8/mojibake scan: passed;
- scoped Prettier and Dart format checks for changed code: passed. The
  repository-wide `pnpm format:check` remains red on 586 pre-existing files,
  primarily captured Chrome profiles under `tmp-ui-audit`; this task did not
  rewrite those unrelated artifacts;
- `git diff --check`: passed.

The integration run exposed and fixed one projection inconsistency: the first
successful invite acceptance now reloads the canonical member projection
inside the transaction, so its display name and child scope are identical to
an idempotent replay.

## Remaining production/deployment gates

These are not represented as completed:

- human visual approval for every module candidate, including F-055;
- trusted-device elevation/attestation provider;
- durable scheduled timeout reconciler for F-055; device revocation now
  atomically changes linked mode to `REVOKED` and emits
  `SharedDeviceModeChanged`;
- signed offline-authorization issuer;
- native OS notification-permission adapter for F-051;
- canonical Parent/Account entry and return decisions for the context-protected
  Household screens; notably F-038 invitation delivery, F-039 member detail,
  F-010 create-child, F-054 child management and the F-043 security entry;
- released F-043 factor list/remove/recovery-code contracts, F-007 detailed
  consent choices under OD-043, and F-054 restore/retention behavior under
  OD-036/OD-041;
- approved Supabase project/configuration, SMTP/email delivery, quota alarms
  and pinned provider release;
- Passkey production ceremony, which remains experimental/fail-closed;
- durable secure mobile session persistence; the current opaque bearer store is
  process-memory only;
- external outbox delivery and deployed-environment integration/E2E evidence.

## 2026-07-29 completion addendum

- Fixed the authorization ordering defect that incorrectly denied Caregiver
  `IH_SHARED_DEVICE_ENTER_PARENT`/safe exit.
- Fixed the F-055 projection so Caregiver receives `USE`, not `READ_ONLY`.
- Added `SHARED_DEVICE_DISABLE` to F-053 and a strict runtime Core API adapter
  for `POST /v1/auth/step-up-intents`.
- Added F-055 domain, strict Core API gateway, controller, localized Trust
  presentation, production/dev routes and recent-auth return-context handling.
- Added adapter/controller/widget/route tests, 14 applicable states, responsive
  checks from 320 logical px through tablet, 200% text and 56 deterministic
  Flutter candidates. Human visual status remains `PENDING`.
- Linked device revocation to F-055 inside the same PostgreSQL transaction,
  clearing active-adult/expiry/offline fields and writing the versioned outbox
  event. Integration evidence validates all four resulting device/session/
  shared-mode events against canonical schemas.

No paid service, trial, remote project or production secret was created by
this implementation.
