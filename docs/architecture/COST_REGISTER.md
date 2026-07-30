# Cost Register

Review date: `2026-07-29`

This register records runtime, export, seat, MAU, request, storage/egress and
free-tier exposure for implementation work. `Owner Approval` remains mandatory
before creating a paid account, starting a trial, entering payment details,
enabling auto-upgrade, calling a paid API or exceeding a free-tier quota.

## Classification vocabulary

- `FREE_OPEN_SOURCE`: no license fee; infrastructure/runtime cost may still
  exist when deployed.
- `FREE_WITH_LIMITS`: free tier or quota exists and must be monitored.
- `PAID_OPTIONAL`: paid capability is optional and not enabled by default.
- `PAID_REQUIRED`: approved behavior cannot operate without paid service.
- `SPIKE_REQUIRED`: cost or license cannot yet be accepted.

## TASK-IH-MOB-001 / F-001

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter code and existing `ap_motion` native implicit animations run on the user device and use existing bootstrap ports; no new hosted service | `FREE_OPEN_SOURCE` | No provider call from widget |
| Export/build | Flutter native golden renderer and installed SDK only | `FREE_OPEN_SOURCE` | No paid editor/export service |
| Seat | No account or collaboration SaaS added | `FREE_OPEN_SOURCE` | Local repository tooling |
| MAU | No MAU-priced SDK or analytics provider added | `FREE_OPEN_SOURCE` | Existing provider-neutral telemetry port only |
| Request | F-001 adds no direct network request or paid API | `FREE_OPEN_SOURCE` | Coordinator/foundation boundary remains authoritative |
| Storage | Forty current local PNG review candidates plus superseded local evidence; no production object storage | `FREE_OPEN_SOURCE` | Files remain under `goldens/pending` |
| Egress | No production upload/download path added | `FREE_OPEN_SOURCE` | Runtime font fetching is prohibited |
| Font | Official Be Vietnam Pro variable TTF, `185196` bytes, bundled under OFL-1.1; Material Icons from Flutter SDK | `FREE_OPEN_SOURCE` | Pinned commit/checksum; no seat, MAU, request, storage-service, export or egress fee |
| Motion | Existing Flutter SDK and internal `ap_motion` primitives only | `FREE_OPEN_SOURCE` | No Rive, Lottie, video, paid editor, hosted runtime or export fee |

Net incremental paid cost for F-001: `0`. This assessment does not authorize a
future production backend, telemetry vendor, app-store account or CI runner.

## TASK-IH-MOB-001 / F-003

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter form, state and motion primitives on device | `FREE_OPEN_SOURCE` | No provider call from widget |
| Export/build | Existing Flutter SDK and local Chrome Headless only | `FREE_OPEN_SOURCE` | No paid editor/export service |
| Seat/MAU | No SaaS account, auth SDK or analytics vendor added | `FREE_OPEN_SOURCE` | Provider-neutral Core API boundary |
| Request | Dev/staging fixture is local; production adapter is unavailable by default | `FREE_OPEN_SOURCE` | No paid API or direct client-provider call |
| Storage/egress | Local pending PNG evidence only | `FREE_OPEN_SOURCE` | No production upload or runtime asset fetch |

Net incremental paid cost for F-003: `0`.

## TASK-IH-MOB-001 / F-004

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter UI and provider-neutral passkey port execute on device | `FREE_OPEN_SOURCE` | Production adapter is unavailable by default; no direct provider call |
| Export/build | Existing Flutter SDK, local fonts and golden renderer only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, authentication vendor SDK or MAU-priced analytics added | `FREE_OPEN_SOURCE` | Internal telemetry port uses an allowlist and no-op default |
| Request | Synthetic development verification is local; the production Core API seam is not composed in this slice | `FREE_OPEN_SOURCE` | No paid API, trial or free-tier exposure |
| Storage/egress | 48 local pending PNG candidates; proof values are neither stored nor logged | `FREE_OPEN_SOURCE` | No production upload, object storage or egress |

Net incremental paid cost for F-004: `0`. A future platform passkey adapter
requires a separate license, privacy and cost review before installation.

## TASK-IH-MOB-001 / F-005

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter UI and provider-neutral email-code verification port execute on device | `FREE_OPEN_SOURCE` | Production adapter is unavailable by default; no direct provider call |
| Export/build | Existing Flutter SDK, local fonts and golden renderer only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, email/auth vendor SDK or MAU-priced analytics added | `FREE_OPEN_SOURCE` | Telemetry allowlist excludes email and verification code |
| Request | Synthetic development verification is local; production Core API seam is not composed in this slice | `FREE_OPEN_SOURCE` | No paid API, trial or free-tier exposure |
| Storage/egress | 32 local pending PNG candidates; verification code is neither stored nor logged | `FREE_OPEN_SOURCE` | No production upload, object storage or egress |

Net incremental paid cost for F-005: `0`. A future production Core API/email
delivery adapter requires a separate license, privacy and cost review before
installation.

## TASK-IH-MOB-001 / F-006

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter recovery UI, local state and provider-neutral command ports execute on device | `FREE_OPEN_SOURCE` | Production completion adapter is unavailable by default; no direct provider call |
| Export/build | Existing Flutter SDK, local fonts and golden renderer only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, authentication vendor SDK or MAU-priced analytics added | `FREE_OPEN_SOURCE` | Telemetry allowlist excludes email, proof and opaque recovery identifiers |
| Request | Synthetic development challenge/completion is local; production Core API seam is not composed in this slice | `FREE_OPEN_SOURCE` | No paid API, trial or free-tier exposure |
| Storage/egress | 40 local pending PNG candidates; subject, proof and recovery references are neither persisted nor logged | `FREE_OPEN_SOURCE` | No production upload, object storage or egress |

Net incremental paid cost for F-006: `0`. A future production recovery/provider
adapter requires a separate license, privacy and cost review before
installation.

## TASK-IH-MOB-001 / F-053

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter step-up UI and provider-neutral ports execute on device | `FREE_OPEN_SOURCE` | Production intent/credential adapters remain unavailable by default |
| Export/build | Existing Flutter SDK, local fonts and golden renderer only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, authentication vendor SDK or MAU-priced analytics added | `FREE_OPEN_SOURCE` | Existing telemetry allowlist excludes proof and account/session identifiers |
| Request | Synthetic development intent and verification are deterministic and local | `FREE_OPEN_SOURCE` | No paid API, trial or free-tier exposure |
| Storage/egress | 48 local pending PNG candidates; no proof or identifier persistence | `FREE_OPEN_SOURCE` | No production upload, object storage or egress |

Net incremental paid cost for F-053: `0`. Any production provider or Core API
adapter requires a separate license, privacy and cost review before
installation.

## TASK-IH-MOB-002 / F-007

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter explanation UI and local side-effect-free controller execute on device | `FREE_OPEN_SOURCE` | No consent write or provider call |
| Export/build | Existing Flutter SDK, local fonts and golden renderer only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency added | `FREE_OPEN_SOURCE` | Production analytics-consent behavior remains blocked by `OD-043` |
| Request | Development route and fixtures are local; detailed production choices are unavailable | `FREE_OPEN_SOURCE` | No paid API, trial or free-tier exposure |
| Storage/egress | 44 local pending PNG candidates; no consent record or child data persistence | `FREE_OPEN_SOURCE` | No production upload, object storage or egress |

Net incremental paid cost for F-007: `0`. A future consent command, analytics
provider or detailed-choice implementation requires an approved `OD-043`
decision plus a separate license, privacy and cost review.

## TASK-IH-MOB-002 / F-008

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Native Flutter Household form, controller, internal JSON client and SDK `dart:io` HTTPS transport execute on device | `FREE_OPEN_SOURCE` | Core API only; missing bearer credential fails closed before transport |
| Export/build | Existing Flutter SDK, local fonts and golden renderer only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency added | `FREE_OPEN_SOURCE` | Existing telemetry allowlist excludes Household name and identifiers |
| Request | Development creation is deterministic and local; production calls the configured first-party Core API only after bearer/correlation/idempotency are present | `FREE_OPEN_SOURCE` | No paid provider API, trial or free-tier exposure is introduced |
| Storage/egress | 40 local pending PNG candidates; no production Household data is persisted by the fixture | `FREE_OPEN_SOURCE` | No production upload, object storage or egress |

Net incremental paid cost for F-008: `0`. Production endpoint hosting and the
Identity provider/session implementation remain deployment dependencies and
require their own approved license, privacy and cost records; no provider is
selected or enabled by this F-008 adapter.

## Local VS Code mobile workflow

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Existing Flutter SDK runs the dev flavor on a local Android target | `FREE_OPEN_SOURCE` | No production provider or hosted runtime |
| Export/build | Existing local Android debug build only | `FREE_OPEN_SOURCE` | No paid editor/export service |
| Seat | Official Dart/Flutter VS Code extensions are free and require no extension-specific account | `FREE_OPEN_SOURCE` | Exact reviewed version `3.138.0`; local developer profile only |
| MAU/request | No analytics SDK, network request or paid API added | `FREE_OPEN_SOURCE` | Local analyzer and test processes only |
| Storage/egress | One-time marketplace extension download plus local source, test output and APK | `FREE_OPEN_SOURCE` | No hosted application storage or production upload path |
| Telemetry/privacy | Dart Code documents basic editor/SDK usage analytics when VS Code telemetry is enabled | `FREE_OPEN_SOURCE` | Extension honors VS Code telemetry opt-out; no application telemetry provider added |

Net incremental paid cost for the local VS Code workflow: `0`.

## TASK-MOBILE-PLATFORM-011 / Windows and Web development runners

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Local Flutter Web/Windows development process only; no hosted application runtime | `FREE_OPEN_SOURCE` | `main_dev.dart` and synthetic bootstrap services only |
| Web build/export | Existing Flutter SDK compiles local Web output; Chrome is already installed under its product terms | `FREE_WITH_LIMITS` | CanvasKit resolves from local build output; no hosting, CDN, account, trial, paid API or production upload |
| Windows build/export | Flutter runner source is free; required Visual Studio C++ toolchain is absent and its applicable license/cost has not been accepted | `SPIKE_REQUIRED` | Do not install or claim a Windows build until toolchain review |
| Seat | No new SaaS seat or application account | `FREE_OPEN_SOURCE` | Local developer workstation only |
| MAU/request | No MAU-priced SDK, backend request or analytics vendor added | `FREE_OPEN_SOURCE` | Existing provider-neutral ports remain authoritative |
| Storage/egress | Local build artifacts only | `FREE_OPEN_SOURCE` | Build output stays ignored; no production object storage |
| Brand assets | Generated template icons removed; no app-icon export purchased or generated | `FREE_OPEN_SOURCE` | Production app icon remains an Owner Decision |

Net incremental paid cost for the implemented Web runner and checked-in
Windows runner source: `0`. Windows native toolchain cost/legal acceptance
remains unresolved and no installation is authorized by this record.

## TASK-MOBILE-UI-012 / adaptive window layout

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Existing Flutter layout/render primitives on the user device | `FREE_OPEN_SOURCE` | No provider or direct network call |
| Export/build | Existing Flutter golden runner and local Chrome Headless | `FREE_OPEN_SOURCE` | No paid editor/export service |
| Seat/MAU/request | No account, SaaS seat, MAU SDK or paid request | `FREE_OPEN_SOURCE` | Repository-local tooling only |
| Storage | 40 prototype v5 and 40 Flutter v4 review candidates plus immutable superseded evidence | `FREE_OPEN_SOURCE` | Local `design/screens` and `goldens/pending`; no object storage |
| Egress | No production upload or runtime asset download | `FREE_OPEN_SOURCE` | Local Be Vietnam Pro and brand assets |

Net incremental paid cost: `0`. This does not approve hosting, app-store
distribution, a device farm or any future paid visual tooling.

## TASK-IH-MOB-002 / F-038

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter form/controller and provider-neutral Core API adapter run on device | `FREE_OPEN_SOURCE` | Production route remains unavailable until its entry/projection is approved |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Mobile telemetry excludes recipient and Household/invite/child IDs |
| Request | Development fixture is local; production adapter targets the configured first-party Core API | `FREE_OPEN_SOURCE` | No external delivery provider is called or selected |
| Storage/egress | 44 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Existing BA PNGs remain unchanged design references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-038: `0`. Email/link delivery, hosting and any
provider-specific SDK/API remain unapproved future costs and must receive a
separate dependency, privacy and cost review.

## TASK-IH-MOB-002 / F-037

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter read-only directory/controller and first-party Core API member adapter execute on device | `FREE_OPEN_SOURCE` | Incomplete production projection fails closed; no provider call |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes Household, account, member, invite and recipient identifiers |
| Request | Development fixture is local; production can call only the configured first-party member endpoint | `FREE_OPEN_SOURCE` | No pending-invite endpoint is invented or externally sourced |
| Storage/egress | 48 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Existing BA PNGs remain references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-037: `0`. A future versioned combined member
and pending-invitation projection uses the first-party Core API but still
requires contract compatibility, privacy and deployment-cost review.

## TASK-IH-MOB-002 / F-040

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter selection/controller and provider-neutral Core API adapter execute on device | `FREE_OPEN_SOURCE` | Production read fails closed until the first-party projection is versioned |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes names and raw Household/member/child identifiers |
| Request | Development fixture is local; production write targets the configured first-party Core API | `FREE_OPEN_SOURCE` | No direct provider call and no invented child-list endpoint |
| Storage/egress | 52 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Existing BA PNGs remain references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-040: `0`. A future authorized child-summary
collection projection remains a first-party contract/deployment change and
requires compatibility, privacy and operational-cost review before production
routing is enabled.

## TASK-IH-MOB-002 / F-010

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter form/controller and provider-neutral Core API adapter execute on device | `FREE_OPEN_SOURCE` | Production navigation remains unregistered until the canonical route is decided |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes nickname, raw selections and Household/profile identifiers |
| Request | Development fixture is local; production adapter targets the configured first-party Core API | `FREE_OPEN_SOURCE` | No direct PostgREST, paid API or external provider call |
| Storage/egress | 44 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Existing BA PNGs remain references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-010: `0`. A future production route decision
does not authorize hosting, device-farm, provider or distribution spending.

## TASK-IH-MOB-002 / F-054

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter read/update/archive controller and provider-neutral Core API adapter execute on device | `FREE_OPEN_SOURCE` | Production navigation remains unregistered until the canonical route is decided |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes nickname, raw fields and Household/profile identifiers |
| Request | Development fixture is local; production adapter targets the configured first-party Core API | `FREE_OPEN_SOURCE` | No direct PostgREST, paid API or external provider call |
| Storage/egress | 52 local Flutter candidate PNGs mirrored as review evidence; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Candidates remain local and `PENDING_HUMAN_REVIEW` |

Net incremental paid cost for F-054: `0`. This does not approve hosting,
device-farm, provider, app-store distribution, restore/retention processing or
paid legal/privacy services.

## TASK-IH-MOB-003 / F-041

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter read-only list/controller and provider-neutral Core API adapter execute on device | `FREE_OPEN_SOURCE` | Production entry remains unregistered until its canonical route is approved |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes names, raw identifiers, IP and location |
| Request | Development fixture is local; production adapter targets configured first-party `GET /v1/me/devices` | `FREE_OPEN_SOURCE` | No direct PostgREST, provider or paid API call |
| Storage/egress | 56 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Existing BA design PNGs remain unchanged references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-041: `0`. F-042 is assessed below; F-044,
hosting, device-farm testing, notification delivery and app-store distribution
remain separate unapproved cost boundaries.

## TASK-IH-MOB-003 / F-042

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter detail/controller and provider-neutral Core API adapter execute on device | `FREE_OPEN_SOURCE` | Production entry remains unregistered until its canonical route is approved |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes names, raw device/session identifiers, IP and location |
| Request | Development fixture is local; production targets configured first-party device/session list and revoke paths | `FREE_OPEN_SOURCE` | No direct PostgREST, provider or paid API call |
| Storage/egress | 52 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | Existing BA design PNGs remain unchanged references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-042: `0`. Hosting, device-farm testing,
notification delivery, app-store distribution and any future trust provider
remain separate unapproved cost boundaries.

## TASK-IH-MOB-003 / F-043

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter controller/UI and provider-neutral first-party Core API adapter execute on device | `FREE_OPEN_SOURCE` | No direct authentication provider, PostgREST or paid API call |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | Telemetry excludes account, intent, credential, code and command identifiers |
| Request | Development fixture is local; production targets configured first-party account/permission/add-factor paths | `FREE_OPEN_SOURCE` | Missing list/remove/rotation contracts fail closed |
| Storage/egress | 60 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | BA design PNGs remain unchanged; candidates stay under `goldens/pending` |

Net incremental paid cost for F-043: `0`. Platform authenticator integration,
hosting, device-farm testing, provider services, notification/email delivery,
app-store distribution and future factor-removal/recovery-code contracts remain
separate unapproved cost boundaries.

## TASK-IH-MOB-003 / F-044

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter controller/UI plus first-party Core API read/acknowledge adapter | `FREE_OPEN_SOURCE` | In-app NEW_DEVICE only; no delivery provider |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No notification SaaS, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | No provider account, trial or auto-upgrade is created |
| Request | Production uses first-party Core API read/acknowledge requests | `FREE_OPEN_SOURCE` | No direct PostgREST, push, email, SMS or paid API call |
| Storage/egress | 52 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | BA design PNGs remain unchanged; candidates stay under `goldens/pending` |

Net incremental paid cost for F-044: `0`. V1 is fixed to in-app NEW_DEVICE
alerts and introduces no delivery-provider charge. Future push/email/SMS
delivery remains `SPIKE_REQUIRED`.

## TASK-IH-MOB-003 / F-055 contract

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | First-party Core API authorization and PostgreSQL/RLS state transition code | `FREE_OPEN_SOURCE` | No provider SDK or direct client database call |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons render 56 candidates | `FREE_OPEN_SOURCE` | No paid editor/export service; candidates remain pending human review |
| Seat/MAU | No SaaS/provider account or analytics SDK | `FREE_OPEN_SOURCE` | No trial, billing or auto-upgrade |
| Request | Core API read/enable/enter/exit/disable operations | `FREE_OPEN_SOURCE` | No direct PostgREST; no offline command queue |
| Storage/egress | Minimal `shared_device_mode`, audit/outbox rows and 56 local PNG candidates | `FREE_OPEN_SOURCE` | No child credential, production media upload or external egress |

Net incremental paid cost for the F-055 contract: `0` in the existing local/
self-hosted baseline. A future offline signer, device-attestation provider or
durable hosted scheduler remains `SPIKE_REQUIRED`.

## TASK-IH-MOB-001 / F-051

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter UI plus first-party Core API account-preference adapter | `FREE_OPEN_SOURCE` | OS notification permission remains a separate device-local port |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No notification SaaS, analytics SDK or MAU-priced dependency | `FREE_OPEN_SOURCE` | No provider account, trial, billing or auto-upgrade |
| Request | Production preference read/save uses Core API | `FREE_OPEN_SOURCE` | No direct PostgREST, provider or paid API call |
| Storage/egress | 52 local Flutter candidate PNGs; no approved baseline or production upload | `FREE_OPEN_SOURCE` | 52 BA design PNGs remain unchanged references; candidates stay under `goldens/pending` |

Net incremental paid cost for F-051: `0`. Account preference synchronization
uses existing first-party infrastructure. Platform notification permission,
notification delivery, analytics, device-farm testing and distribution remain
separate `SPIKE_REQUIRED` boundaries.

## Identity provider production boundary

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Supabase Auth email OTP/recovery through server-side `/auth/v1` adapter | `FREE_WITH_LIMITS` hosted / `FREE_OPEN_SOURCE` self-hosted | No account or paid project created by this task; deployment approval and quota alarms required |
| Export/build | No SDK or paid editor; uses Node fetch and existing Flutter Core API client | `FREE_OPEN_SOURCE` | Disable provider mode for rollback |
| Seat/MAU | Hosted Supabase Auth may charge or limit by MAU depending selected plan | `FREE_WITH_LIMITS` | Owner must confirm plan and current quota before production launch |
| Request | OTP send/verify and user verification requests | `FREE_WITH_LIMITS` | Rate-limit, anti-enumeration and budget alerts; no SMS provider enabled |
| Storage/egress | Provider auth records plus minimal Core API digests/session rows | `FREE_WITH_LIMITS` | No OTP proof or provider access/refresh token stored in application tables |

Incremental code cost is `0`; production operating cost depends on the selected
Supabase plan, SMTP/email provider and traffic. Passkeys remain
`SPIKE_REQUIRED`; no trial, billing or auto-upgrade was enabled.

## TASK-IH-MOB-002 / F-009 and F-039

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter controllers/UI and first-party Core API adapters execute on device | `FREE_OPEN_SOURCE` | No direct provider or paid API call |
| Export/build | Existing Flutter SDK, local Be Vietnam Pro and Material Icons only | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No SaaS account, invite-delivery provider or analytics SDK | `FREE_OPEN_SOURCE` | No account, trial, billing or auto-upgrade |
| Request | Development fixtures are local; production targets configured first-party invitation/member paths | `FREE_OPEN_SOURCE` | Core API only; no direct PostgREST |
| Storage/egress | 48 F-009 and 56 F-039 local candidate PNGs | `FREE_OPEN_SOURCE` | Candidates remain under `goldens/pending`; no production upload |

Net incremental paid cost for F-009/F-039: `0`. Invite delivery, hosting,
device-farm testing, notification services and app-store distribution remain
separate unapproved or `SPIKE_REQUIRED` cost boundaries.

## 2026-07-29 transitive security patches

The exact `find-my-way` 9.7.0 and `brace-expansion` 5.0.8 overrides are
`FREE_OPEN_SOURCE` (MIT), add no seat/MAU/request/storage/egress/export fee and
introduce no new provider or service account. Net incremental paid cost: `0`.

## Family App staging and real-device gate

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Local configuration/preflight | Node/Dart/Gradle tools already pinned in the repository | `FREE_OPEN_SOURCE` | No new package or hosted request |
| Mobile debug/build | Local Flutter Android debug APK and release AAB compilation | `FREE_OPEN_SOURCE` | Upload/distribution is a separate Owner action |
| Local-real Chrome | Local Flutter Web process, browser transport and explicit Core API CORS allowlist | `FREE_OPEN_SOURCE` | Fixed loopback origin; no hosting or browser credential store |
| Supabase staging | Dedicated hosted database/Auth project | `FREE_WITH_LIMITS` | Owner selects plan and reviews current MAU, storage, egress and request quotas |
| Core API hosting | Public HTTPS runtime, region, logs and egress | `SPIKE_REQUIRED` | No target/provider selected; no deployment or account created |
| Email OTP SMTP | Sender, monthly/request quota and logs | `SPIKE_REQUIRED` / `PAID_OPTIONAL` | Owner selects provider and validates DNS; team-only default is not production-like |
| Android internal testing | Play Console account and applicable registration agreement | `PAID_REQUIRED` where required by current terms | Owner accepts legal/financial terms; no purchase or trial performed |
| iOS device distribution | macOS/Xcode plus applicable Apple Developer membership | `PAID_REQUIRED` for managed device/TestFlight distribution | Owner supplies account, Team ID and signing authority |
| Passkey and attestation | RP hosting, domain association, Play Integrity quota and server verification | `SPIKE_REQUIRED` | Fail closed until domain/account/contracts are approved |
| External outbox/push | Scheduler, delivery request, storage and egress | `SPIKE_REQUIRED` | V1 keeps in-app outbox data only; no provider enabled |

Net incremental paid cost of the repository implementation: `0`. Staging
operating cost is intentionally unknown until the Owner chooses the providers
and current plans; no paid service, trial, card or auto-upgrade was enabled.

## TASK-IH-MOB-PARENT-HOME

| Cost dimension | Assessment | Classification | Control |
|---|---|---|---|
| Runtime | Flutter UI/controller and existing first-party Core API reads | `FREE_OPEN_SOURCE` | No direct provider or paid API |
| Export/build | Existing Flutter SDK, Be Vietnam Pro and Material Icons | `FREE_OPEN_SOURCE` | No paid editor, export service or runtime asset fetch |
| Seat/MAU | No new SaaS account or analytics SDK | `FREE_OPEN_SOURCE` | No account, trial, billing or auto-upgrade |
| Request | Four authorized Core API reads per fresh Parent Home projection | `FREE_OPEN_SOURCE` repository implementation | Deployment quotas remain governed by the existing Core API hosting decision |
| Storage/egress | 44 local Flutter candidate PNGs | `FREE_OPEN_SOURCE` | Files remain under `goldens/pending`; no production upload |

Net incremental paid cost: `0`.
