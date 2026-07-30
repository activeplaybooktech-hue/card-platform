# First Identity Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_F001_F003_F004_F005_F006_F007_F008_F009_F010_F037_F038_F039_F040_F041_F042_F043_F044_F051_F053_F054_F055_MOBILE_PENDING_HUMAN_REVIEW`
- Baseline: `IDENTITY-HOUSEHOLD-1.2` (additive over 1.1)
- Tasks: `TASK-IH-BE-001`, `TASK-IH-API-001`, `TASK-IH-DB-001`, `TASK-IH-RLS-001`, `TASK-IH-EVT-001`
- UI: `TASK-IH-MOB-001;TASK-IH-MOB-002;TASK-IH-MOB-003` implement F-001,
  F-003, F-004, F-005, F-006, F-007, F-008, F-009, F-010, F-037, F-038,
  F-039, F-040,
  F-041, F-042, F-043, F-044, F-051, F-054 and F-053 development
  slices; deterministic Flutter candidate renders and render harnesses live
  under `goldens/pending`; no visual-baseline approval is claimed.
- F-055 API/data/event/permission/state contract, Core API routes, production
  mobile adapter/controller/route, recent-auth return flow and device-revoke
  linkage are implemented under `OD-076` / resolved `ODG-016`. Fifty-six
  deterministic Flutter candidates remain pending human visual review.
- The authenticated Parent root now uses the implemented
  `SCREEN-IH-PARENT-HOME` Editorial Family Hub instead of the development
  foundation menu. It composes `GET /v1/me`, the adult Household collection,
  the authorized directory and ChildProfile collection through Core API,
  routes to production F-010/F-037/F-041/F-051/F-054 boundaries, and fails
  closed when more than one Household exists without an approved active
  selection. Forty-four Flutter candidates cover 11 applicable states at
  `390x844`, `430x932`, `1024x1366` and `1440x900`. The direction was selected
  by the Product Owner; the Flutter parity baseline and canonical `F-*` screen
  allocation remain pending human decision.

## Mobile F-001 boundary

- `IdentityBootstrapController` maps the existing bootstrap coordinator result
  to the exhaustive `ApScreenState<T>` model without exposing raw failures.
- `IdentityBootstrapView` composes the shared Trust Launch family,
  `ApStateView<T>`, canonical logo and design-token controls; visible and
  accessibility copy is localized in Vietnamese and English. Stateful portal
  geometry remains owned by the F-001 feature.
- State copy/status and portal geometry use shared `ap_motion` primitives with
  the canonical 280 ms component duration and ease-out curve. There is no loop
  or autoplay; system Reduce Motion resolves transitions to zero duration while
  preserving the underlying error/offline meaning and actions.
- The root named route presents F-001 while bootstrap runs. Authenticated
  completion routes to Parent Home. Public entry keeps the F-001 “Tiếp tục”
  action and routes to F-003 only after the tap; offline safe-exit remains
  separate.
- Unit/widget evidence covers authenticated, unauthenticated, degraded and
  fatal bootstrap outcomes, retry/safe actions, canonical motion, zero-duration
  reduced motion with semantic preservation, large text, prohibited copy and 48
  logical-pixel targets.
- Under `OD-072` and `ADR-013`, the same F-001 source runs through the local
  Web development runner for phone-free interaction. Windows runner source is
  present and checked, but native build remains fail-closed until the reviewed
  Visual Studio C++ toolchain is available. Neither runner changes screen
  states, contracts or visual approval.
- Forty current `__v3.png` implementation candidates cover 10 applicable
  states at `360x800`, `390x844`, `430x932` and `1024x1366`; `__v1.png` and
  `__v2.png` artifacts are retained only as superseded evidence. V3 uses the
  owner-authorized, pinned Be Vietnam Pro Variable binary from the shared
  design system and has no runtime font fetch.

## Mobile F-003 boundary

- F-003 defaults to adult login, switches to registration in-place, and maps
  `LOGIN|REGISTER × PASSKEY|EMAIL_OTP` without changing the released OpenAPI.
- Passkey is the primary action; email OTP is the fallback under `OD-001` and
  `OD-074`. Child profiles never receive authentication accounts.
- Every command carries a fresh correlation ID and idempotency key. The
  dev/staging fixture is deterministic and local-only; production fails closed
  when the Core API adapter is absent.
- `ApTrustIdentityShell` owns the full viewport; the adaptive rail follows
  `OD-073`. Tests cover width edges, tablet, large text, reduced motion,
  user-facing language, error/offline states and the F-001 → F-003 route.
- Prototype evidence consists of 32 v5 PNG candidates. Flutter golden
  candidates remain under `goldens/pending`; human approval is still required.
- Human visual approval remains `PENDING`; these files are not an approved
  visual regression baseline.

## Mobile F-004 boundary

- F-004 consumes only a valid PASSKEY challenge acknowledgement produced by
  F-003. Direct navigation without that acknowledgement returns to adult
  entry; an EMAIL_OTP acknowledgement is rejected at the feature boundary.
- `PasskeyCredentialPort` isolates the operating-system credential ceremony
  from the application. The separate Core API verification gateway receives
  the opaque proof with a fresh correlation ID and idempotency key. Proof
  values are redacted from string conversion and excluded from telemetry.
- Development and staging use deterministic local-only gateways. Production
  remains fail-closed until an approved platform adapter is composed; the
  mobile client never calls an authentication provider directly.
- The exhaustive view covers the 12 applicable F-004 states, preserves one
  primary action, never imitates the system credential sheet, waits for the
  user after success and offers a safe alternative without autoplay.
- `ApTrustIdentityShell` owns one full-viewport background. Widths from 320 to
  1200 logical pixels, tablet, wide-short windows, large text and reduced
  motion reflow without fixed-device coordinates.
- Forty-eight deterministic Flutter `__v1.png` candidates cover 12 states at
  `360x800`, `390x844`, `430x932` and `1024x1366`. They remain under
  `goldens/pending`; human visual approval is `PENDING`.

## Mobile F-005 boundary

- F-005 accepts only an EMAIL_OTP challenge acknowledgement and keeps the
  one-time code behind a provider-neutral Core API verification gateway.
- Resend is unavailable until the server challenge expiry; code length is not
  invented when the released contract does not define one.
- Error, replay, rate-limit, offline and stale-response paths are exhaustive;
  email/code values are absent from telemetry. Production fails closed without
  an approved adapter.
- Thirty-two deterministic Flutter `__v1.png` candidates cover 8 applicable
  states and four viewports. Human visual approval remains `PENDING`.

## Mobile F-006 boundary

- F-003 `Tôi cần trợ giúp` enters F-006 without displaying or logging the
  normalized subject. Missing route context fails closed to `READ_ONLY`.
- The opening `Bắt đầu` action only presents local confirmation. A second,
  explicit action requests a purpose-bound `RECOVERY` challenge; Passkey is
  primary and F-004 can explicitly switch to the F-005 email alternative.
- Completion accepts only a valid recovery receipt, passes expected version,
  correlation ID and idempotency key to the Core API seam, and waits for an
  explicit success `Tiếp tục` before entering Parent surface.
- `ApTrustRecoveryHeader` uses the canonical horizontal lockup and reflows at
  text scale 200%. `ApTrustIdentityShell` provides one continuous background
  from 320–1200 logical px and tablet, following `ADR-014`.
- Forty deterministic Flutter `__v1.png` candidates cover 10 applicable states
  and four viewports. Production completion remains fail-closed without an
  approved adapter; human visual approval is `PENDING`.

## Mobile F-007 boundary

- F-007 is an informational minimum-data primer. Its controller has no write
  gateway and no telemetry port; opening the screen or the local confirmation
  cannot create a consent record.
- The first CTA only shows `CONFIRMATION`. The second CTA invokes an explicitly
  supplied destination; without one it maps to a blocking safe-stop because
  `OD-043` does not yet define consent categories, defaults or receipts.
- The named route and Parent entry are development-only. Production
  composition does not expose the route while the decision is open.
- `ApTrustDataHeader` reuses the canonical horizontal lockup primitive.
  `ApTrustIdentityShell` owns one continuous background; constraints drive
  reflow from 320–1200 logical px, tablet and wide-short windows.
- Widget tests cover all applicable semantic states, text scale `200%`,
  reduced motion, touch targets, user-language copy and forbidden child-data
  inputs. Forty-four deterministic Flutter `__v1.png` candidates cover 11
  states and four viewports; human visual approval remains `PENDING`.

## Mobile F-008 boundary

- F-008 opens side-effect-free. The controller sends only the released
  optional `display_name` field to the provider-neutral Household gateway;
  region and language remain local setup context and are never invented in the
  command payload.
- Duplicate submit is locked. Recoverable and offline retry reuse the exact
  idempotency key and correlation ID; stale asynchronous completions cannot
  overwrite a newer intent.
- Success appears only after the gateway reports the atomic Household plus
  initial owner-membership commit. Failure, permission denial and expired
  sign-in copy states exactly what was not changed and never invents a commerce
  path for `FAMILY_MEMBER_LIMIT`.
- `OD-075` registers `/household-creation` for production. A valid `201`
  receipt keeps the explicit SUCCESS state and the existing `Tiếp tục` action
  then opens the Parent shell; no automatic navigation occurs.
- Production composes the runtime-configured JSON Core API adapter with bearer,
  correlation and idempotency interceptors. It sends only `display_name`,
  validates `family_id`, maps released errors and fails closed before transport
  if the Identity session has no bearer credential. Development retains the
  deterministic synthetic gateway.
- `ApTrustHouseholdHeader` and the shared Trust shell preserve one continuous
  background. Constraint-driven layout covers 320–1200 logical px, tablet,
  keyboard/short windows, 200% text and reduced motion.
- Adapter/controller/widget/router tests cover bearer and command headers,
  request shape, 120-character limit, response validation, replay identity,
  failure mapping, telemetry allowlist, all applicable states, explicit
  SUCCESS continuation, semantics, touch targets and user-facing language.
  Forty deterministic Flutter `__v1.png` candidates cover 10 states and four
  viewports; human visual approval remains `PENDING`.

## Mobile F-040 boundary

- F-040 loads a complete authorized selection projection before enabling any
  edit. The released OpenAPI has no collection operation for every active
  child-profile summary that may be newly selected, so production read and
  routing fail closed; the development route uses deterministic synthetic data.
- The production write adapter uses released `updateFamilyMember`
  (`PATCH /v1/families/{familyId}/members/{memberId}`) with bearer,
  idempotency, correlation, expected version, `CAREGIVER` role and an explicit
  sorted child-profile allowlist. It rejects malformed or widened responses.
- Selection and confirmation are side-effect-free. Timeout retry reuses the
  exact command intent; stale or invalid scope reloads instead of replaying;
  success appears only after a validated committed receipt.
- Denied, expired and blocking states hide protected data. Offline/read-only
  snapshots cannot be edited, and telemetry excludes names and raw resource
  identifiers.
- Shared Trust shell/layout/motion/localization primitives cover 320–1200
  logical px, full-window tablet background, 200% text and reduced motion.
  Adapter/controller/widget/route tests pass. Fifty-two deterministic Flutter
  `__v1.png` candidates cover 13 states and four viewports; human visual
  approval remains `PENDING`.

## Mobile F-009 boundary

- The production Core API adapter previews, accepts and declines an invitation
  through the released OpenAPI 1.1 operations. Invite proof is carried only in
  `X-Invite-Proof`; it is absent from routes, visible copy, telemetry and logs.
- Accept/decline commands carry idempotency and correlation metadata. An
  uncertain retry reuses the exact command; malformed or widened projections
  fail closed; terminal invitations are read-only.
- The released projection has no inviter or Household display name. Production
  copy is therefore neutral; named values exist only in the synthetic
  development gateway.
- Adapter/controller/widget tests cover secret handling, response allowlists,
  error mapping, exact retry, terminal states, 320–1200 px responsive behavior,
  full tablet background, 200% text and reduced motion.
- Forty-eight Flutter candidates cover 12 states and four viewports under
  `goldens/pending`; the production invite-entry composition and human visual
  approval remain `PENDING`.

## Mobile F-039 boundary

- The production adapter composes the released member-list projection with
  role/scope update and revoke commands. Update uses resource version; revoke
  uses authorization version; both preserve exact retry metadata.
- Owner may manage non-owner targets and Co-admin is limited to Caregiver
  targets in the client fail-closed projection. Core API remains authoritative,
  including recent-auth and last-Owner protection.
- The released projection has no adult display name. Production uses neutral
  copy; “Mai An” remains synthetic development data.
- F-037 enters F-039, F-039 enters F-040 for child scope, and recent-auth
  returns to the pending safe intent on development routes. Canonical
  production entry remains an Owner Decision.
- Adapter/controller/widget tests cover strict payloads, role limits, version
  guards, confirmation/destructive confirmation, exact retry, read-only,
  320–1200 px responsive behavior, full tablet background, 200% text and
  reduced motion.
- Fifty-six Flutter candidates cover 14 states and four viewports under
  `goldens/pending`; human visual approval remains `PENDING`.

## Mobile F-043 boundary

- The production adapter reads only released `GET /v1/me` and
  `GET /v1/me/permissions`, then adds only `PASSKEY` through released
  `POST /v1/me/authentication-factors`. Every POST carries correlation and
  idempotency metadata and a purpose-bound F-053 step-up intent.
- Account, permission and receipt projections are strict. Unknown fields,
  missing/duplicate factor-change permissions, wrong account receipt, stale
  version or invalid UUID fail closed.
- The released API does not list enrolled factors and has no factor-removal or
  recovery-code rotation operation. The UI therefore presents supported
  methods without inventing enrollment/verification facts; removal remains a
  deterministic safe-stop with no command.
- Confirmation before F-053 is side-effect-free. F-053 returns with purpose
  `FACTOR_CHANGE`; a validated receipt is required before the add command.
  Uncertain retries reuse the exact command, while stale data reloads.
- Shared Trust shell/header, Be Vietnam Pro, localization, bounded motion and
  static Reduce Motion cover 15 states, 320–1200 logical px, tablet, short
  height and 200% text with one full-window background.
- Development route `/dev/authentication-methods` is deterministic and links
  F-043 → F-053 → F-043. Production routing remains unregistered until the
  canonical Account/Security entry is approved.
- Adapter/controller/widget/route tests pass. Sixty Flutter golden candidates
  remain under `goldens/pending`; BA PNGs are unchanged and human visual
  approval remains `PENDING`.

## Mobile F-044 boundary

- Flutter domain/controller/presentation and a deterministic development route
  `/dev/security-alert` are implemented under
  `apps/family_mobile/lib/features/identity/security_alert/`.
- Contract 1.2 releases the in-app `NEW_DEVICE` alert projection, acknowledge
  command, permission, canonical errors/events and production gateway/route.
  Push, email and SMS delivery remain intentionally excluded.
- Confirmation is side-effect-free; synthetic success requires a matching
  receipt; uncertain retry reuses the exact command and stale version reloads.
  Telemetry excludes alert/device/time/location and command identifiers.
- Tests cover the development F-044 → F-042 route, 13 states, 320–1200 logical
  px, tablet, short height, 200% text, reduced motion and privacy/copy gates.
  Fifty-two Flutter candidates remain under `goldens/pending`; BA PNGs are
  unchanged and human visual approval remains `PENDING`.

## Mobile F-051 boundary

- Flutter domain/controller/presentation and deterministic development route
  `/dev/app-settings` are implemented under
  `apps/family_mobile/lib/features/identity/app_settings/`.
- Six approved catalogue choices are represented: text size, reduced motion,
  captions, language, data saver and device notifications. Notification
  permission is isolated from every other preference.
- Contract 1.2 releases account-synced preference API/permission/data/event/
  error contracts and the production gateway/route. OS notification permission
  remains device-local; analytics remains excluded while OD-043/OD-070 stay
  outside this contract.
- Tests cover side-effect-free review, command metadata, permission isolation,
  fail-closed production, 13 states, 320–1200 px, breakpoint 839/840, short
  height, 200% text, reduced motion, full-window background and copy gate.
  Fifty-two Flutter candidates remain under `goldens/pending`; BA PNGs are
  unchanged and human visual approval remains `PENDING`.

## Mobile F-055 boundary

- A strict runtime-configured adapter reads and commands only `IH-API-027`,
  validates the family/device projection, enforces the 300-second policy and
  discards the opaque offline artifact after validating its bounded shape.
- Owner configures; active Owner, Family Admin and Caregiver can enter/exit
  Parent Mode with their own account. Disable resumes through F-053 with a
  purpose-bound `SHARED_DEVICE_DISABLE` intent.
- Confirmation is side-effect-free; uncertain retry reuses the exact command;
  no command is queued offline. Safe exit locks locally before transport and
  states clearly when the server outcome is not confirmed.
- Device revoke now changes the linked shared-device row to `REVOKED`, clears
  active-adult/expiry/offline fields and emits a canonical event in the same
  transaction.
- Flutter source covers 14 applicable states, 320–1024 px responsive checks,
  200% text, reduced motion and one full-window Trust background. Fifty-six
  deterministic `__v1.png` review candidates exist; human visual approval is
  `PENDING`.

## Implemented boundary

- Core API adult projections: `GET /v1/me`, `GET /v1/me/permissions`, `GET /v1/me/families`.
- Provider-neutral challenge request/verification with passkey primary and email OTP fallback seam.
- Purpose-bound step-up, factor addition, recovery completion, current logout and revoke-all.
- Required idempotency/correlation headers, uniform non-enumerating errors and five-minute recent-auth enforcement.
- HMAC-only subject/provider/idempotency digests; no raw proof, bearer token or provider secret is stored or logged.
- Transactional audit/outbox for committed account, factor, recovery and session changes.
- Whitelisted OpenTelemetry success/failure spans contain route, handler, correlation and error code only; request bodies, identifiers, proofs and tokens are excluded.
- Forced RLS and least-privilege `core_api_identity`; no anonymous/authenticated direct business access.
- Synthetic local-only seed/provider configuration plus a server-side Supabase
  email-OTP/recovery adapter. Deployment remains fail-closed until approved
  provider URL/key, SMTP/email delivery and quota monitoring are supplied.

## Runtime mapping and compatibility

- OpenAPI 1.2 is additive over unchanged 1.1; generated types and event schemas
  are current.
- Released data migrations/policies are copied byte-for-byte into the Supabase runtime and are not edited in place.
- Step-up and recovery use purpose-bound `iam.auth_challenge` lifecycle fields. Step-up is consumed by the bound high-risk command, not by an audit-log read.
- The final local migration grants role membership only to local `postgres`; production membership belongs to infrastructure.

## Verification evidence

- `pnpm mobile:check:native`: Android, iOS, Web and Windows runner
  structure/configuration pass; unapproved generated placeholder icons are
  absent.
- `pnpm mobile:build:web`: `lib/main_dev.dart` compiles successfully; local
  Web server returns HTTP 200 and connects to Chrome.
- `pnpm mobile:build:windows`: expected toolchain gate is confirmed; build does
  not proceed because Visual Studio C++ is not installed.
- `pnpm db:reset`: migration and synthetic seed pass.
- `pnpm db:test:rls`: 5 pgTAP files / 30 tests pass, including the additive
  Identity/Household 1.2 contract.
- `pnpm test:contract`: OpenAPI and JSON Schema tests pass.
- `pnpm test:integration`: 2 files / 21 tests pass, including replay/conflict,
  forged session, factor/step-up, recovery/session rotation, canonical invite
  acceptance replay, membership race, audit rollback and event-schema checks.
- Core API unit/HTTP tests cover validation, required headers, uniform challenge response, provider bypass on completed replay and recent-auth denial.
- `pnpm build` and a real `dist/main.js` smoke pass against local Supabase; authenticated projections and identical request/verification replay return the committed result.

## Remaining task boundaries

- Household aggregate create/read/update is implemented under `TASK-IH-BE-002`; evidence is recorded in `HOUSEHOLD_IMPLEMENTATION_STATUS.md`.
- Invitations, membership lifecycle and ChildProfile commands are implemented under `TASK-IH-BE-003..004`; evidence is recorded in `HOUSEHOLD_IMPLEMENTATION_STATUS.md` and `TRACEABILITY_UPDATE.md`.
- Device/session inventory, registration and revocation are implemented under `TASK-IH-BE-005`; evidence and remaining trust/offline boundaries are recorded in `DEVICE_SESSION_IMPLEMENTATION_STATUS.md`.
- Privacy/deactivation workflows, provider deployment configuration, outbox
  publisher/consumer deployment and operational rate limiter require their
  approved follow-on tasks.
- Operator UI and human visual approval remain assigned to later gates. F-001,
  F-003, F-004, F-005, F-006, F-007, F-008, F-009, F-010, F-037, F-038,
  F-039, F-040, F-041, F-042, F-043, F-044, F-051, F-053, F-054 and F-055
  mobile slices are implemented but remain pending human visual review. F-007
  detailed choices/write behavior remain blocked by
  `OD-043`. F-037/F-040 directory and ChildProfile production reads, F-044
  in-app alert and F-051 account preferences are now wired to contract 1.2.
  F-041's canonical production Account/Security entry remains an Owner
  Decision. OS notification permission remains local and analytics remains
  outside F-051.
  F-043 factor listing/removal/recovery-code rotation and its canonical
  production Account/Security route remain blocked by released-contract and
  entry-point gaps.
  F-055 still requires attestation/trusted-device elevation, a durable
  scheduled timeout reconciler and a signed bounded offline-authorization
  issuer before those optional deployment capabilities can be claimed.
