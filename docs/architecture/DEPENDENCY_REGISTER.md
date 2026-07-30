# Dependency Register

Review date: `2026-07-29`
Approval source: Owner approval of the CODEX-000 plan plus task-specific
decisions recorded in `operations/Owner_Decision_Register.csv`.
Policy: exact direct dependency versions; transitive versions are locked by `pnpm-lock.yaml` and Dart Pub Workspace resolution.

| Package/tool | Purpose | Scope | Exact version | License | Repository | Release activity | Alternatives | Security/runtime concern | Impact | Exit strategy | Status |
|---|---|---|---:|---|---|---|---|---|---|---|---|
| Node.js | Runtime/tooling | Root | `22.16.0` | MIT | nodejs/node | Installed LTS line | Bun/Deno not approved | Runtime supply chain | Server/tool runtime | Standard JS APIs | APPROVED |
| pnpm | Package manager | Root | `10.33.0` | MIT | pnpm/pnpm | Installed/current | npm workspaces | Lifecycle scripts | Dev only | Standard package manifests | APPROVED |
| turbo | TS build graph | Root | `2.10.5` | MIT | vercel/turborepo | 2026-07 | pnpm filters | Cache correctness | Dev/CI only | Remove task graph | APPROVED |
| typescript | Strict compiler | TS | `5.9.3` | Apache-2.0 | microsoft/TypeScript | Active 5.x line | None | 6.x is outside openapi-typescript and Storybook adapter peer ranges | Dev only | Pin compatible compiler | APPROVED |
| eslint / typescript-eslint | Static analysis | TS | `10.7.0` / `8.64.0` | MIT | eslint/eslint; typescript-eslint/typescript-eslint | 2026-07 | Biome | Parser/compiler compatibility | Dev only | Flat config is portable | APPROVED |
| prettier | Deterministic formatting | Repo | `3.9.5` | MIT | prettier/prettier | 2026-07 | Biome | Broad formatting scope | Dev only | Scoped ignore file | APPROVED |
| vitest | Unit/component tests | TS/Web | `4.1.10` | MIT | vitest-dev/vitest | 2026-07 | Node test/Jest | Worker resource use | Dev/CI only | Tests use standard assertions | APPROVED |
| Testing Library / jsdom | Web component semantics | Web test | React `16.3.2`; jest-dom `6.9.1`; jsdom `29.1.1` | MIT | testing-library; jsdom/jsdom | Active | Playwright-only component tests | DOM emulation differs from browsers | Dev/CI only | Keep browser smoke coverage | APPROVED |
| Next.js / React | Web shells | Web | `16.2.10` / `19.2.7` | MIT | vercel/next.js; facebook/react | 2026-07 / 2026-06 | Vite/React | Next package/build size | Web runtime | Keep domain outside framework | APPROVED |
| PostCSS override | Patch vulnerable Next transitive | Web build | `8.5.19` | MIT | postcss/postcss | 2026-07 | Wait for Next transitive update | Compatibility with Next build pipeline | Build/runtime dependency | Remove override when upstream resolves to patched range | APPROVED_SECURITY_OVERRIDE |
| Refine Core | Operator headless resources | Operator | `5.0.12` | MIT | refinedev/refine | 2026-04 | Custom resource hooks | API coupling | Operator only | Adapter around Refine | APPROVED |
| Radix Dialog | Accessible primitive | UI web | `1.1.19` | MIT | radix-ui/primitives | 2026-07 | React Aria/native dialog | Portal/focus behavior | Small runtime | ui-web wrapper | APPROVED |
| TanStack Query/Table | Async/table primitives | Operator | `5.101.2` / `8.21.3` | MIT | TanStack/query; TanStack/table | Active | Refine adapters/custom | Cache/data leakage if mis-keyed | Operator runtime | Repository/query ports | APPROVED |
| React Hook Form / Zod | Form/boundary validation | Web/API | `7.81.0` / `4.4.3` | MIT | react-hook-form; colinhacks/zod | Active | Native forms/AJV | Duplicate validation rules | Small runtime | Contracts remain canonical | APPROVED |
| Storybook / addon-a11y | Component gallery | Web dev | `10.5.2` | MIT | storybookjs/storybook | 2026-07 | Custom gallery | Large dev graph | Dev/CI only | Stories are portable fixtures | APPROVED |
| Playwright | Deterministic render/E2E | Web test | `1.61.1` | Apache-2.0 | microsoft/playwright | 2026-06 | Browser MCP/manual | Browser download size | Dev/CI only | Standard screenshots/tests | APPROVED |
| NestJS / Fastify | Core API shell | API | `11.1.28` / `5.10.0` | MIT | nestjs/nest; fastify/fastify | 2026-07 | Fastify direct | Decorator/reflection coupling | Server runtime | Application ports/modules | APPROVED |
| reflect-metadata / RxJS / tsx | Nest runtime metadata, streams and local TS runner | API/workers | `0.2.2` / `7.8.2` / `4.23.1` | Apache-2.0 / MIT | rbuckton/reflect-metadata; ReactiveX/rxjs; privatenumber/tsx | Active | Compiled-only execution | Decorator metadata and dev runner supply chain | Small runtime/dev | Compile to standard ESM | APPROVED |
| Kysely / pg | SQL boundary | API | `0.29.3` / `8.22.0` | MIT | kysely-org/kysely; brianc/node-postgres | 2026-07 / 2026-06 | SQL direct | Node >=22; query safety | Server runtime | Repository ports/SQL migrations | APPROVED |
| Pino | Structured local logging | API/workers | `10.3.1` | MIT | pinojs/pino | 2026-02 | Console logger | PII leakage | Server runtime | ApLogger interface | APPROVED |
| OpenTelemetry JS | Trace abstraction/export | Server/workers | API `1.9.1`; SDK/exporter `0.220.0` | Apache-2.0 | open-telemetry/opentelemetry-js | Active 2026 | Structured logs only | Version families must align | Server runtime | Telemetry interfaces | APPROVED |
| Temporal TypeScript SDK | Hello workflow/worker | Temporal | `1.20.3` | MIT | temporalio/sdk-typescript | 2026-07 | Queue/custom scheduler | Determinism constraints | Worker runtime | Workflow ports | APPROVED |
| AJV / formats | JSON Schema 2020-12 | Contracts | `8.20.0` / `3.0.1` | MIT | ajv-validator/ajv | Active | Hyperjump | Format behavior | Dev/runtime validation | Validator adapter | APPROVED |
| Swagger Parser | OpenAPI validation | Contracts | `12.1.0` | MIT | APIDevTools/swagger-parser | Active | Redocly CLI | External ref resolution | Dev/CI only | Replace validator | APPROVED |
| openapi-typescript | Type generation | Contracts | `7.13.0` | MIT | openapi-ts/openapi-typescript | 2026-02 | Orval/openapi-generator | Types only, not client behavior | Generated code | Regenerate with another tool | APPROVED |
| json-schema-to-typescript | JSON Schema type generation | Contracts | `15.0.4` | MIT | bcherny/json-schema-to-typescript | Active | Quicktype/manual types | Generated names may require normalization | Generated code | Regenerate with another tool | APPROVED |
| Flutter / Dart | Family app runtime | Mobile | `3.44.6` / `3.12.2` | BSD-3-Clause | flutter/flutter; dart-lang/sdk | 2026-07 | None approved | SDK installed and pinned; native release signing intentionally absent | Mobile runtime | Platform abstraction packages | APPROVED_INSTALLED_NATIVE_DEBUG_VALIDATED |
| flutter_riverpod / go_router | DI/state/routing | Mobile | `3.3.2` / `17.3.0` | MIT / BSD-3-Clause | rrousselGit/riverpod; flutter/packages | 2026-06 | Provider/Navigator | Navigation/state coupling | Mobile runtime | App/domain ports | APPROVED |
| dio | HTTP adapter | Mobile | `5.10.0` | MIT | cfug/dio | 2026-06 | package:http | Retry/auth leakage | Not used for production calls in CODEX-000 | ApApiClient port | APPROVED |
| freezed/json_serializable/build_runner | Immutable/codegen | Dart | `3.2.5` / `6.14.0` / `2.15.2` | MIT/BSD-3-Clause | respective upstream repos | Active | Manual classes | Generator drift | Build time | Generated headers/drift tests | APPROVED |
| Dart test | Pure-Dart unit test runner | Dart packages | `1.31.0` | BSD-3-Clause | dart-lang/test | Active | flutter_test for Flutter packages | Pinned to `test_api 0.7.11` required by Flutter 3.44.6 | Dev only | Standard test APIs | APPROVED |
| drift | Future offline DB | Mobile | `2.34.2` | MIT | simolus3/drift | 2026-07 | sqlite3/direct SQL | Native/runtime size | Not installed in CODEX-000 | Persistence port | PROVISIONAL_DEFERRED |
| connectivity_plus | Connectivity signal | Mobile | `7.3.0` | BSD-3-Clause | fluttercommunity/plus_plugins | 2026-07 | Platform reachability probes | Connectivity != Internet | Not installed in CODEX-000 | Resolver port | PROVISIONAL_DEFERRED |
| mobile_scanner | Future card scan | Mobile | `7.3.0` | BSD-3-Clause | juliansteenbakker/mobile_scanner | 2026-07 | Native camera APIs | Camera/privacy/binary size | Not installed | CardScanner port | PROVISIONAL_NO_INSTALL |
| video_player | Future approved media | Mobile | `2.13.0` | BSD-3-Clause | flutter/packages | 2026-07 | Native players | Codec/autoplay/privacy | Not installed | ApMotionPlayer | PROVISIONAL_NO_INSTALL |
| lottie | Future renderer | Mobile | `3.5.1` | MIT | xvrh/lottie-flutter | 2026-07 | Native animation | Asset/runtime size | Not installed | MotionRouter | PROVISIONAL_NO_INSTALL |
| rive | Future interactive renderer | Mobile | `0.14.9` | MIT | rive-app/rive-flutter | 2026-06 | Deterministic 2D | Runtime/binary evaluation required | Not installed | MotionRouter | SPIKE_REQUIRED |
| golden_toolkit | Golden helper | Mobile test | `0.15.0` | MIT | eBay/flutter_glove_box | Inactive/incompatible | Flutter native golden | Dart SDK `<3.0.0` | None | Native matchesGoldenFile | REJECTED |
| sqlite3_flutter_libs | Native SQLite bundle | Mobile | `0.6.0+eol` | MIT | simolus3/sqlite3.dart | EOL | Modern sqlite3 hooks | EOL | None | Re-evaluate with Drift task | REJECTED |
| @fontsource/be-vietnam-pro | Web typography | Web | `5.2.8` | OFL-1.1 | fontsource/font-files | Active | CDN/system font | Font payload/license notice | Web asset only | Platform adapter | APPROVED |
| Be Vietnam Pro variable TTF | Canonical mobile typography | Mobile build asset | upstream commit `804e62d81abbbcdcce5686069c69b41b8c245192`; SHA-256 `2E7F074803B2252224A55EBC3112D19E2E844B5EDEE4DCF1E91E254F78E69F4C` | OFL-1.1 | bettergui/BeVietnamPro | Pinned official source | Platform fallback | App size `185196` bytes; replacement requires checksum/license review | Mobile runtime asset; no request/MAU/seat cost | Remove pubspec font declaration and restore reviewed fallback | APPROVED_OWNER_AUTHORIZED |
| Supabase CLI | Local Postgres stack | Local dev | `2.109.1` | MIT | supabase/cli | 2026-07 | PostgreSQL containers | Docker required | Dev only | SQL-first migrations | APPROVED_INSTALLED |
| Supabase Auth `/auth/v1` HTTP boundary | Adult email OTP and recovery provider | Core API provider adapter | No client SDK; deployment must pin its Supabase Auth image/service release | Apache-2.0 for `supabase/auth`; hosted service terms apply separately | supabase/auth and Supabase hosted Auth | Reviewed 2026-07-29 | Self-hosted Supabase Auth or another `IdentityProviderRegistry` adapter | Hosted MAU/email quota; email deliverability; passkeys experimental | Server-side adapter only; no direct mobile provider call | Set `AP_IDENTITY_PROVIDER_MODE=DISABLED`; local sessions remain fail-closed | APPROVED_EMAIL_OTP_RECOVERY_CONFIGURATION_REQUIRED |
| Temporal CLI | Local Temporal server | Local dev | `1.8.0` | MIT | temporalio/cli | 2026-07 | Docker Temporal | Local dev persistence only | Dev only | SDK tests/fake workflow | APPROVED_INSTALLED |
| Docker Desktop | Local containers | Local dev | `4.82.0` | Docker subscription terms | docker/desktop | 2026-07 | Podman compatible stack | Organization license; daemon privilege | Dev only | Container-compatible alternative | INSTALLED_PROVISIONAL_LEGAL_REVIEW |
| Terraform | IaC validation | Infrastructure | `1.15.8` | BUSL-1.1 | hashicorp/terraform | 2026-07 | OpenTofu | License review; no provider selected | Dev/CI only | HCL/OpenTofu compatibility | INSTALLED_PROVISIONAL_LEGAL_REVIEW |
| Gitleaks | Secret scanning | Security | `8.30.1` | MIT | gitleaks/gitleaks | 2026-03 | TruffleHog | False positives | Dev/CI only | Replace scanner | APPROVED_INSTALLED |
| GitHub Actions foundations | Checkout, Node, Java and Flutter | CI | checkout `34e1148`; setup-node `49933ea`; setup-java `c1e3236`; flutter-action `1a44944` | MIT | upstream GitHub repositories | Tags resolved 2026-07-17 | Self-hosted scripts | Third-party CI execution; macOS runner usage for iOS smoke | CI only | Full SHA pins and read-only permissions | APPROVED |
| Gitleaks release CLI | Secret scan without an action-specific organization gate | CI | `8.30.1`; Linux x64 archive SHA-256 `551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb` | MIT | official Gitleaks GitHub release | Version and archive digest pinned 2026-07-18 | Local Gitleaks CLI | Release download availability | CI only | HTTPS download plus SHA-256 verification before execution | APPROVED |

## CODEX-MOBILE-000 reviewed dependency entries

Review date: `2026-07-23`. Packages marked `APPROVED_PENDING_INSTALL` remain uninstalled until their owning adapter is implemented and the installation gate is rerun. Rive remains uninstalled.

| Package | Exact version | Publisher/repository | License | Owning package | Alternative | Primary risk | Status |
|---|---:|---|---|---|---|---|---|
| riverpod_annotation | `4.0.3` | Riverpod / dash-overflow.net | MIT | Family app application layer | Manual providers | Generator/runtime family alignment | APPROVED_PENDING_INSTALL |
| riverpod_generator | `4.0.4` | Riverpod / dash-overflow.net | MIT | Family app dev tooling | Manual providers | Analyzer/build compatibility | APPROVED_PENDING_INSTALL |
| riverpod_lint | `3.1.4` | Riverpod | MIT | Workspace dev tooling | Standard analyzer rules | custom_lint compatibility | APPROVED_PENDING_INSTALL |
| custom_lint | `0.8.1` | Invertase | Apache-2.0 | Workspace dev tooling | Analyzer-only rules | Analyzer plugin compatibility | APPROVED_PENDING_INSTALL |
| freezed_annotation | `3.1.0` | dash-overflow.net | MIT | Model-owning package | Manual sealed classes | Generated-code drift | APPROVED_PENDING_INSTALL |
| json_annotation | `4.12.0` | google.dev | BSD-3-Clause | Serialization boundary owner | Manual codecs | Generator version alignment | APPROVED_PENDING_INSTALL |
| flutter_secure_storage | `10.3.1` | steenbakker.dev | BSD-3-Clause | `ap_auth` | Native keychain/keystore API | Android min SDK, migration and platform configuration | APPROVED_PENDING_INSTALL |
| permission_handler | `12.0.3` | Baseflow | MIT | Platform permission adapter | Native permission APIs | Manifest/Info.plist privacy declarations | APPROVED_PENDING_INSTALL |
| just_audio | `0.10.5` | Ryan Heise | MIT | `ap_dynamic_player` | Native audio API | Audio focus and lifecycle | APPROVED_PENDING_INSTALL |
| flutter_animate | `4.5.2` | flutter_animate project | MIT | `ap_motion` | Flutter native animations | Feature import leakage | APPROVED_PENDING_INSTALL |
| intl | `0.20.2` | Dart team | BSD-3-Clause | Family app localization | SDK-only formatting | Flutter SDK compatibility | APPROVED_INSTALLED |
| flutter_localizations | Flutter SDK `3.44.6` | Flutter team | BSD-3-Clause | Family app localization | None | SDK coupling | APPROVED_SDK |
| drift_dev | `2.34.2+1` | simonbinder.eu | MIT | `ap_persistence` dev tooling | Manual SQL | Generator/runtime alignment | APPROVED_PENDING_INSTALL |
| very_good_analysis | `10.3.0` | verygood.ventures | MIT | Workspace dev tooling | Repository lint rules | Rule churn | APPROVED_PENDING_INSTALL |
| mocktail | `1.0.4` | verygood.ventures | MIT | Test-only | Hand-written fakes | Dynamic mocking | APPROVED_PENDING_INSTALL |
| integration_test | Flutter SDK `3.44.6` | Flutter team | BSD-3-Clause | Family app tests | Device harness | Native runner availability | APPROVED_SDK |

## CODEX-MOBILE-010 internal package disposition

Review date: `2026-07-23`. No new external dependency was installed.

| Package | Source/license | Owner | Purpose | Native/network access | Exit strategy | Status |
|---|---|---|---|---|---|---|
| `ap_runtime_config` | Repository internal / `UNLICENSED` | Mobile platform | Typed public config and validation | None | Keep config contract provider-neutral | IMPLEMENTED_INTERNAL |
| `ap_feature_flags` | Repository internal / `UNLICENSED` | Mobile platform | Typed safe flags and update decisions | None | Replace source behind port | IMPLEMENTED_INTERNAL |
| `ap_security` | Repository internal / `UNLICENSED` | Mobile security | Integrity and recent-auth policy ports | None | Replace provider behind port | IMPLEMENTED_INTERNAL |

`ap_telemetry` remains the observability owner and `ap_foundation` remains the
common UI-state owner. Duplicate `ap_observability` and `ap_ui_state` packages
were intentionally not created.

## Repository license

The repository has no approved `LICENSE`. Root `package.json` therefore uses `UNLICENSED`. Adding an open-source or commercial license remains an Owner/legal decision and is not inferred by CODEX-000.

## TASK-IH-MOB-001 / F-001 dependency disposition

Review date: `2026-07-24`. Classification: `FREE_OPEN_SOURCE`. No new direct
package, SDK, service, account, trial or paid API was added.

| Reused dependency | Version/source | License | Cost class | F-001 use | Status |
|---|---|---|---|---|---|
| Flutter / Dart | Existing pinned workspace SDK | BSD-3-Clause | `FREE_OPEN_SOURCE` | Runtime, localization, widget and golden tests | REUSED_APPROVED |
| `flutter_riverpod` | Existing `3.3.2` | MIT | `FREE_OPEN_SOURCE` | Bootstrap controller/provider injection | REUSED_APPROVED |
| `go_router` | Existing `17.3.0` | BSD-3-Clause | `FREE_OPEN_SOURCE` | Named bootstrap and safe-exit routes | REUSED_APPROVED |
| `ap_foundation`; `ap_design_system`; `ap_motion`; `ap_testing` | Repository internal / `UNLICENSED` | Internal | `FREE_OPEN_SOURCE` tooling boundary; repository remains `UNLICENSED` | Exhaustive state model, canonical components/tokens, native state/transform motion with zero-duration accessibility fallback, deterministic fixtures/render harness | REUSED_INTERNAL |

The golden review uses the owner-authorized Be Vietnam Pro Variable binary
pinned with license, source commit and SHA-256 in `design/fonts/`, plus the
Material Icons file already shipped in the installed Flutter SDK. No font or
motion asset is downloaded at runtime. F-001 uses native Flutter implicit
animation through the existing internal `ap_motion` package; it adds no Rive,
Lottie, video, editor or export dependency.

## TASK-IH-MOB-001 / F-003 dependency disposition

Review date: `2026-07-27`. Classification: `FREE_OPEN_SOURCE`. F-003 reuses
Flutter, Riverpod, GoRouter and the internal `ap_foundation`,
`ap_design_system`, `ap_motion` and `ap_testing` packages already registered
above. The Spatial Identity hero is native Flutter geometry; the feature adds
no SDK, provider client, hosted service, Rive/Lottie asset, account, trial or
paid API. Development fixtures are deterministic and local-only; production
fails closed until the Core API adapter is composed.

## TASK-IH-MOB-001 / F-004 dependency disposition

Review date: `2026-07-27`. Classification: `FREE_OPEN_SOURCE`. F-004 reuses
the pinned Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_auth`,
`ap_foundation`, `ap_design_system`, `ap_motion`, `ap_telemetry` and
`ap_testing` packages. `PasskeyCredentialPort` is a provider-neutral platform
seam; no WebAuthn/passkey vendor SDK, direct provider client, hosted service,
account, trial, paid API, Rive/Lottie asset or runtime download was added.

## TASK-IH-MOB-001 / F-005 dependency disposition

Review date: `2026-07-27`. Classification: `FREE_OPEN_SOURCE`. F-005 reuses
the pinned Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_telemetry` and `ap_testing` packages.
The email-code proof is isolated behind a provider-neutral Core API seam; no
email delivery/auth vendor SDK, direct provider client, hosted service,
account, trial, paid API, Rive/Lottie asset or runtime download was added.

The device-passage hero is native Flutter geometry. Golden evidence uses the
already registered Be Vietnam Pro and Material Icons binaries. Synthetic
credential and verification gateways are deterministic, local-only and never
retain proof values. Production uses unavailable adapters and therefore fails
closed until a separately reviewed platform integration is approved.

## TASK-IH-MOB-001 / F-006 dependency disposition

Review date: `2026-07-27`. Classification: `FREE_OPEN_SOURCE`. F-006 reuses
the pinned Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_telemetry` and `ap_testing` packages.
The Safe Return Path hero is native Flutter geometry. Recovery challenge and
completion are isolated behind existing provider-neutral Core API seams; no
auth vendor SDK, direct provider client, hosted service, account, trial, paid
API, Rive/Lottie asset or runtime download was added.

Golden evidence uses the registered Be Vietnam Pro and Material Icons
binaries. Synthetic challenge/completion gateways are deterministic,
local-only and do not retain subject, proof or opaque recovery references.
Production uses unavailable adapters and fails closed until a separately
reviewed Core API integration is approved.

## TASK-IH-MOB-001 / F-053 dependency disposition

Review date: `2026-07-27`. Classification: `FREE_OPEN_SOURCE`. F-053 reuses
the pinned Flutter/Dart SDK, Riverpod, GoRouter and the existing internal
`ap_auth`, `ap_foundation`, `ap_design_system`, `ap_motion`, `ap_telemetry`
and `ap_testing` packages. It introduces no package, provider SDK, hosted
service, service account, trial, paid API, Rive/Lottie asset or runtime
download.

Purpose-bound step-up creation, Passkey verification and the email-code
alternative reuse existing provider-neutral seams. Deterministic fixtures are
local-only; production uses unavailable adapters and fails closed. Golden
evidence uses only the registered Be Vietnam Pro and Material Icons binaries.

## TASK-IH-MOB-002 / F-007 dependency disposition

Review date: `2026-07-27`. Classification: `FREE_OPEN_SOURCE`. F-007 reuses
the pinned Flutter/Dart SDK, Riverpod, GoRouter and the existing internal
`ap_foundation`, `ap_design_system`, `ap_motion` and `ap_testing` packages. It
introduces no package, provider SDK, hosted service, account, trial, paid API,
Rive/Lottie asset or runtime download.

The Transparent Data Map is code-native Flutter geometry. The local controller
has no consent write gateway or telemetry port; production routing and detailed
choices fail closed while `OD-043` remains open. Golden evidence uses only the
registered Be Vietnam Pro and Material Icons binaries.

## TASK-IH-MOB-002 / F-008 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`. F-008 reuses
the pinned Flutter/Dart SDK, Riverpod, GoRouter and the existing internal
`ap_foundation`, `ap_design_system`, `ap_motion`, `ap_networking`,
`ap_runtime_config`, `ap_telemetry` and `ap_testing` packages. The concrete
transport uses SDK `dart:io` on supported mobile/desktop targets and a
fail-closed conditional stub elsewhere. It introduces no third-party package,
provider SDK, hosted service, account, trial, paid API, Rive/Lottie asset or
runtime download.

The Shared Home Blueprint is code-native Flutter geometry. Household creation
uses the provider-neutral authenticated Core API gateway in production;
development retains deterministic synthetic data. Bearer credentials remain an
opaque Identity-session input and are never read from public runtime
configuration. Golden evidence uses only the registered Be Vietnam Pro and
Material Icons binaries.

## Local VS Code mobile workflow

Review date: `2026-07-24`. Classification: `FREE_OPEN_SOURCE`. The repository
change adds launch/task configuration. The current Windows development
workstation also received the two reviewed official VS Code extensions; no
service account or application runtime dependency was added.

| Reused dependency | Version/source | License | Cost class | Workflow use | Status |
|---|---|---|---|---|---|
| Flutter / Dart | Existing pinned workspace SDK `3.44.6` / `3.12.2` | BSD-3-Clause | `FREE_OPEN_SOURCE` | Android dev launch, analyzer and test runner | REUSED_APPROVED |
| Node.js / pnpm | Existing pinned workspace tooling `22.16.0` / `10.33.0` | MIT | `FREE_OPEN_SOURCE` | Cross-platform VS Code tasks call canonical root scripts | REUSED_APPROVED |
| Dart Code / Flutter VS Code extensions | Official `Dart-Code.dart-code@3.138.0` / `Dart-Code.flutter@3.138.0` | MIT | `FREE_OPEN_SOURCE` | Dart debug adapter, device selection, hot reload and Flutter DevTools integration | APPROVED_INSTALLED_LOCAL_DEV |

The extensions are installed only in the current user's VS Code profile and
are not vendored or auto-installed by the repository. They collect documented
basic analytics when VS Code telemetry is enabled and honor VS Code telemetry
opt-out settings. `.vscode/launch.json` remains inert on another workstation
until that editor provides the reviewed Dart debug adapter.

## TASK-MOBILE-PLATFORM-011 / Windows and Web development runners

Review date: `2026-07-25`. Owner decision: `OD-072`. No new Dart package,
provider SDK, hosted service, account or paid API was added.

| Dependency/tool | Version/source | License/terms | Cost class | Runner use | Status |
|---|---|---|---|---|---|
| Flutter Web compiler and runner template | Existing pinned Flutter `3.44.6` | BSD-3-Clause | `FREE_OPEN_SOURCE` | Build and serve the existing `main_dev.dart` application in a browser | REUSED_APPROVED |
| Chrome | Existing local `150.0.7871.182` | Google Chrome Terms | `FREE_WITH_LIMITS` | Local interactive Web debug target; no app-specific account or hosted service | REUSED_INSTALLED_LOCAL_DEV |
| Flutter Windows embedding and runner template | Existing pinned Flutter `3.44.6` | BSD-3-Clause | `FREE_OPEN_SOURCE` | Checked-in native runner source for the existing app | IMPLEMENTED_SOURCE |
| Visual Studio `Desktop development with C++` | Not installed | Microsoft product terms depend on edition/organization/use | `SPIKE_REQUIRED` | Required to compile the Windows runner | BLOCKED_NOT_INSTALLED |

The Web bootstrap resolves CanvasKit from the exact files already
served/bundled by the pinned Flutter SDK (`canvaskit/`). It adds no CDN,
external runtime host, dependency version, account or service.

Generated Flutter placeholder icons were removed because they are not approved
brand masters. No icon-generation, conversion, editor or export dependency was
added. Windows/Web production signing, hosting and distribution remain outside
this approval.

## Install audit notes

- `pnpm install` blocked the transitive `protobufjs@7.6.5` lifecycle script because it is not in `onlyBuiltDependencies`. Published Temporal artifacts compile and test without granting that script; approval remains denied unless a later runtime failure demonstrates a reviewed need.
- `tsconfck@3.1.6` is a deprecated transitive dependency of the approved Storybook Next adapter. It is not imported by application code; removal depends on the upstream adapter update.
- The Fontsource web package exposes the CSS family `Be Vietnam Pro`, while the
  canonical token is `Be Vietnam Pro Variable`; the web adapter alias avoids
  token mutation. The historical CODEX-000 platform fallback is superseded for
  the active mobile baseline by the owner-authorized, pinned variable TTF in
  `ap_design_system`. The Flutter bundle performs no runtime font fetch.

## TASK-MOBILE-UI-012 / adaptive window layout

Review date: `2026-07-25`. Owner decision: `OD-073`. Classification:
`FREE_OPEN_SOURCE`.

No package, SDK, service, account, trial or paid API was added. The change
reuses Flutter `MediaQuery`, `LayoutBuilder`, `SafeArea`, existing design-token
generation, Chrome Headless and the installed Flutter golden renderer.
Prototype and Flutter both load the already approved local Be Vietnam Pro
binary; there is no runtime font or network fetch. New implementation evidence
is local only: 40 prototype v5 PNG and 40 Flutter v4 PNG candidates.

## TASK-IH-MOB-002 / F-038 dependency disposition

Review date: `2026-07-29`. Classification: `FREE_OPEN_SOURCE`.

F-038 adds no package, SDK, cloud service, account, trial, paid API, Rive/Lottie
asset or runtime download. It reuses the pinned Flutter/Dart SDK, Riverpod,
GoRouter and internal `ap_foundation`, `ap_design_system`, `ap_motion`,
`ap_networking`, `ap_runtime_config` and `ap_telemetry` packages. Production
traffic is limited to the existing first-party Core API contract; development
uses deterministic synthetic data. Delivery provider/channel selection remains
unimplemented and requires a separate license, privacy and cost review.

## TASK-IH-MOB-002 / F-037 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-037 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production adapter targets only
the existing first-party Core API member operation; development uses
deterministic synthetic data. Golden evidence uses the registered local Be
Vietnam Pro and Material Icons binaries.

## TASK-IH-MOB-002 / F-040 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-040 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production write adapter targets
only the released first-party Core API membership PATCH operation; the missing
read projection fails closed. Development uses deterministic synthetic data.
Golden evidence uses the registered local Be Vietnam Pro and Material Icons
binaries.

## TASK-IH-MOB-002 / F-010 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-010 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production adapter targets only
the released first-party Core API child-profile create operation; no direct
PostgREST or provider call is present. Development uses deterministic synthetic
data. Golden evidence uses the registered local Be Vietnam Pro and Material
Icons binaries.

## TASK-IH-MOB-002 / F-054 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-054 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production adapter targets only
the released first-party Core API ChildProfile GET, PATCH and archive
operations; no direct PostgREST or provider call exists. F-010 and F-054 now
share the same minimal-field domain/form boundary. Development uses
deterministic synthetic data and golden evidence uses registered local Be
Vietnam Pro and Material Icons binaries.

## TASK-IH-MOB-003 / F-041 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-041 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production adapter targets only
the released first-party Core API device-list operation. Motion is native
Flutter geometry with a reduced-motion stop; development uses deterministic
synthetic data. Golden evidence uses registered local Be Vietnam Pro and
Material Icons binaries.

## TASK-IH-MOB-003 / F-042 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-042 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production adapter targets only
the released first-party Core API device/session list and revoke operations.
Motion is one bounded native Flutter transition with a static reduced-motion
variant. Development data and 52 golden candidates are local and synthetic.

## TASK-IH-MOB-003 / F-043 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-043 adds no package, SDK, cloud service, account, trial, paid API, hosted
storage, Rive/Lottie asset or runtime download. It reuses the pinned
Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages. The production adapter targets only
released first-party account, permission and add-authentication-factor Core API
operations; no platform credential provider, direct PostgREST or external
provider call is added. Development data and 60 golden candidates are local
and synthetic; Be Vietnam Pro and Material Icons use registered local binaries.

## TASK-IH-MOB-003 / F-044 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-044 adds no package, SDK, notification provider, cloud account, trial, paid
API, hosted storage, Rive/Lottie asset or runtime download. It reuses the
pinned Flutter/Dart SDK and internal networking/runtime packages. Production
uses the released first-party Core API read/acknowledge adapter and route.
V1 is deliberately `IN_APP / NEW_DEVICE`; no push, email, SMS, background
delivery or OS notification dependency is selected. Development data and 52
golden candidates remain local and synthetic.

## TASK-IH-MOB-003 / F-055 contract disposition

Review date: `2026-07-29`. Classification: `FREE_OPEN_SOURCE`.

F-055 1.2 adds only first-party Core API, PostgreSQL/RLS, JSON Schema event and
existing TypeScript contract code; no package, SDK, platform authenticator,
cloud account, trial, paid API or runtime asset is added. `ODG-016`,
`IH-API-027`, permission and state contracts are resolved. Dedicated Flutter
UI/render evidence reuses the installed Flutter SDK, internal packages,
Be Vietnam Pro and Material Icons; no new dependency was installed.
Trusted-device elevation plus a durable scheduled timeout reconciler remain
deployment boundaries. A future offline
authorization signer or device-attestation provider remains `SPIKE_REQUIRED`;
the current projection returns no offline artifact and fails closed.

## TASK-IH-MOB-001 / F-051 dependency disposition

Review date: `2026-07-29`. Classification: `FREE_OPEN_SOURCE`.

F-051 adds no package, SDK, notification provider, analytics provider, cloud
account, trial, paid API, hosted storage, Rive/Lottie asset or runtime
download. It reuses the pinned Flutter/Dart SDK and internal Core API adapter.
Text size, reduce motion, captions, language and data saver now use the
account-synced 1.2 preference contract. OS notification permission stays
device-local behind an unavailable platform port; analytics is excluded.
Future platform-permission or analytics SDK selection remains `SPIKE_REQUIRED`.

## Identity provider production boundary

Review date: `2026-07-29`.

- Core API uses the existing Node `fetch` runtime to call Supabase Auth
  `/auth/v1/otp`, `/auth/v1/verify` and `/auth/v1/user`; no Supabase SDK was
  installed in Flutter or Core API.
- Classification is `FREE_OPEN_SOURCE` for self-hosted `supabase/auth`
  (Apache-2.0) and `FREE_WITH_LIMITS` when using Supabase hosted Auth.
- Email OTP and recovery are approved through the provider registry. Passkeys
  remain `SPIKE_REQUIRED` and fail closed because the Supabase feature is
  experimental.
- Production deployment must provide a pinned provider release, project URL,
  publishable key, SMTP/delivery configuration, quota alerts and rollback.
  This task created no account, trial, paid project or billable request.

## TASK-IH-MOB-002 / F-009 and F-039 dependency disposition

Review date: `2026-07-28`. Classification: `FREE_OPEN_SOURCE`.

F-009 and F-039 add no package, SDK, cloud service, provider account, trial,
paid API, hosted storage, Rive/Lottie asset or runtime download. They reuse the
pinned Flutter/Dart SDK, Riverpod, GoRouter and internal `ap_foundation`,
`ap_design_system`, `ap_motion`, `ap_networking`, `ap_runtime_config`,
`ap_telemetry` and `ap_testing` packages.

Production adapters call only released first-party Core API invitation and
membership operations. Development data is local and synthetic. The 48 F-009
and 56 F-039 candidate PNGs use registered local Be Vietnam Pro and Material
Icons binaries. No direct PostgREST, invite-delivery provider, analytics SDK,
notification service or runtime font/image download is introduced.

## 2026-07-29 transitive security patch disposition

Classification: `FREE_OPEN_SOURCE`.

- `find-my-way` is pinned from 9.6.0 to 9.7.0 through the existing pnpm
  override boundary (MIT, no runtime fee) to remediate
  `GHSA-c96f-x56v-gq3h`.
- `brace-expansion` is pinned to 5.0.8 across the workspace through the
  existing pnpm override boundary (MIT, no runtime fee) to remediate
  `GHSA-mh99-v99m-4gvg`.
- No package family, SDK, provider, account, trial, build script or cloud
  service was added. Rollback is removal of the two exact overrides followed
  by lockfile regeneration, subject to security approval.

## Family App staging and real-device gate

Review date: `2026-07-29`.

- Repository preflight, JSON/env parsing, Flutter
  `--dart-define-from-file`, Java `Properties`, Android Gradle signing and
  Node's built-in test runner add no third-party dependency:
  `FREE_OPEN_SOURCE`.
- Local-real Chrome networking uses `package:web` `1.1.1` (BSD-3-Clause,
  Dart-maintained browser bindings) and `@fastify/cors` `11.2.0` (MIT,
  already pinned transitively by `@nestjs/platform-fastify`):
  `FREE_OPEN_SOURCE`. `package:web` becomes a direct `ap_networking`
  dependency; no hosted service, runtime fee or account is added.
- Hosted Supabase staging remains `FREE_WITH_LIMITS`; no project, plan, trial,
  billing method or remote request was created by the repository change.
- Core API hosting, custom SMTP and external outbox delivery remain
  `SPIKE_REQUIRED` until the Owner selects the provider, region, quota and
  retention policy.
- Google Play distribution and Apple Developer distribution are
  `PAID_REQUIRED` where their current account agreements require payment.
  No account or agreement is created or accepted by Codex.
- Passkey platform integration and Play Integrity are `SPIKE_REQUIRED` until
  RP domain, app association, provider version, quota and fallback contracts
  are approved.
- Android upload signing uses the installed JDK `keytool`; the key and
  passwords are Owner-controlled and excluded from Git.

No runtime SDK or direct provider call was added to the mobile client.

## TASK-IH-MOB-PARENT-HOME

Review date: `2026-07-29`. Classification: `FREE_OPEN_SOURCE`.

The Parent Home implementation adds no package, SDK, hosted service, provider
account, trial or runtime download. It reuses the pinned Flutter/Dart SDK,
Riverpod, GoRouter and the internal `ap_foundation`, `ap_design_system`,
`ap_motion`, `ap_networking`, `ap_runtime_config`, `ap_telemetry` and
`ap_testing` packages. Be Vietnam Pro and Material Icons are loaded only from
the existing local binaries. Production data is read only through the
first-party Core API; no direct PostgREST or provider call is introduced.
