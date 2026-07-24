# Dependency Register

Review date: `2026-07-17`
Approval source: Owner approval of the CODEX-000 plan in this task.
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
| @fontsource/be-vietnam-pro | Web typography | Web | `5.2.8` | OFL-1.1 | fontsource/font-files | Active | CDN/system font | Font payload/license notice | Web asset only; mobile explicitly uses platform system font | System fallback | APPROVED |
| Supabase CLI | Local Postgres stack | Local dev | `2.109.1` | MIT | supabase/cli | 2026-07 | PostgreSQL containers | Docker required | Dev only | SQL-first migrations | APPROVED_INSTALLED |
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

## Install audit notes

- `pnpm install` blocked the transitive `protobufjs@7.6.5` lifecycle script because it is not in `onlyBuiltDependencies`. Published Temporal artifacts compile and test without granting that script; approval remains denied unless a later runtime failure demonstrates a reviewed need.
- `tsconfck@3.1.6` is a deprecated transitive dependency of the approved Storybook Next adapter. It is not imported by application code; removal depends on the upstream adapter update.
- The Fontsource web package exposes the CSS family `Be Vietnam Pro`, while the canonical token is `Be Vietnam Pro Variable`. The documented web adapter alias avoids token mutation. Flutter deliberately uses the platform system font for CODEX-000 and bundles no mobile TTF/OTF asset; a future brand-font task requires a separately reviewed source.
