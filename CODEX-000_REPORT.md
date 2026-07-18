# CODEX-000 Bootstrap Report

Date: 2026-07-18
Branch: `codex/CODEX-000-repository-bootstrap-4223`
Starting commit: `36993aee66be1db2a160c905485fc96c72a9d9c8`
Checkpoint tag: `codex/CODEX-000-pre-bootstrap-36993ae`
Overall status: **FOUNDATION IMPLEMENTED — LOCAL BASELINE AND REMOTE CI VALIDATED**

Remote publication is limited by Owner direction to the bootstrap branch `codex/CODEX-000-repository-bootstrap-4223` for non-production CI. No merge, deployment, production connection, production credential, real-person data, or business feature was created by this task. Human visual approval is `NOT_REQUESTED` for the technical evidence-only renders; no visual baseline was created.

## 1. Delivered foundation

The bootstrap added 328 new files and modified two tracked governance files without moving, renaming, or deleting source documents.

| Area                 | Delivered output                                                                                                                                                                           |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Repository           | pnpm/Turborepo workspace, Dart Pub Workspace declaration, strict TypeScript, ESLint, Prettier, Windows-compatible Node orchestration, environment example, ignore and editor policies      |
| Applications         | Flutter Family shell plus Android/iOS native runners using `com.activeplaybook.family`; Next.js Operator shell with Refine; Next.js Public shell with no commerce implementation           |
| API and workers      | NestJS/Fastify Core API with only `/health` and `/ready`; Temporal smoke workflow/fake activity; provider-free workflow, media, audio, and prepress worker shells                          |
| TypeScript packages  | contracts, API client, domain, errors, deny-by-default authz, telemetry, testing, generated design tokens, Calm Wonder web primitives, shared configs                                      |
| Dart packages        | foundation, design system, motion, networking, persistence, auth, scanner, content runtime, dynamic player, telemetry, and testing abstractions/mocks                                      |
| Contracts/codegen    | Deterministic OpenAPI, JSON Schema/event, TypeScript/CSS, and Dart token generation; drift check; Dart client generation boundary documented                                               |
| Local infrastructure | Local-only Supabase configuration, technical RLS probe migration and pgTAP harness; provider-free Terraform validation shell; no backend or cloud resources                                |
| Tests and CI         | Unit, contract, component/a11y, integration and Playwright smoke foundations; Flutter/Dart tests; pinned-SHA Android APK and macOS iOS no-codesign CI smoke with no deployment/credentials |
| Documentation        | Source index, dependency register, architecture guides, runbooks, ADR-002 through ADR-011, prerequisites, and bootstrap screen requirements                                                |
| UI evidence          | Three screen manifests and 36 deterministic PNG renders for O-001, O-002, and the provisional Public Web shell ID; technical evidence only, with no visual baseline requested              |

Key output locations:

- `apps/`, `services/`, `workers/`, `temporal/`
- `packages/ts/` and `packages/dart/`
- `supabase/` and `infrastructure/terraform/`
- `tests/`, `tools/`, and `.github/workflows/ci.yml`
- `docs/architecture/`, `docs/runbooks/`, `docs/adr/`
- `docs/requirements/00_bootstrap/screens/CODEX-000_WEB_SHELLS.md`
- `design/screens/bootstrap/`

## 2. Validation results

### Passed

| Command/check                       | Result                                                                                                                                                   |
| ----------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `pnpm install --frozen-lockfile`    | PASS — all 20 workspace projects, lockfile current                                                                                                       |
| `pnpm exec prettier --check .`      | PASS                                                                                                                                                     |
| `pnpm generate:check`               | PASS — generated files current                                                                                                                           |
| `pnpm lint:ts` / forced Turbo rerun | PASS — root tooling/tests plus 17 executable workspace targets                                                                                           |
| `pnpm typecheck`                    | PASS — root test/config project plus 17 executable workspace targets                                                                                     |
| `pnpm turbo run test:unit --force`  | PASS — 17 executable targets                                                                                                                             |
| `pnpm test:contracts`               | PASS — 5 checks, including OpenAPI, 33 JSON Schemas, event mappings, generated types, and 3 screen manifests                                             |
| `pnpm test:integration`             | PASS — 1 local configuration integration test                                                                                                            |
| `pnpm test:web`                     | PASS — 3 UI component/a11y tests; application packages intentionally have no separate unit files yet                                                     |
| `pnpm test:e2e`                     | PASS — 2 Playwright smoke tests                                                                                                                          |
| `pnpm turbo run build --force`      | PASS — 17 executable TypeScript/Next build targets                                                                                                       |
| `pnpm storybook:build`              | PASS                                                                                                                                                     |
| `pnpm render:web`                   | PASS — production builds and 36 deterministic evidence renders                                                                                           |
| `pnpm mobile:check:native`          | PASS — Android/iOS runner files, identifiers, display name and no-debug-release-signing guard                                                            |
| `pnpm mobile:build:android-debug`   | PASS — generated `app-debug.apk` with Android SDK 36                                                                                                     |
| GitHub Actions run `29639596650`    | PASS — TypeScript/Web, Flutter/Android, iOS `macos-15` no-codesign and Gitleaks jobs at implementation commit `691261d7d014dd1fd6a0dd7834f678f3cf8ac2b2` |
| `pnpm security:audit`               | PASS — no known pnpm vulnerabilities                                                                                                                     |
| Heuristic credential scan           | PASS — no private-key, common token, live Stripe, AWS, GitHub, Slack, or service-role signature found                                                    |
| `git diff --check`                  | PASS; only expected line-ending notices for two existing tracked files                                                                                   |

The TypeScript lint rerun deliberately bypassed Turbo cache. It exposed and then verified fixes for a NestJS module-class lint exception and the synchronous OpenTelemetry SDK start contract.

### Workstation and local-runtime validation

| Command/check                                                                              | Result                                                                                                                                  |
| ------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------- |
| `pnpm run doctor`                                                                          | PASS — all required tools, Docker daemon, Flutter doctor, Git/Windows long paths, and Gitleaks detected                                 |
| `pnpm run bootstrap`                                                                       | PASS — pnpm frozen install, Dart workspace resolution, and generated-file drift check                                                   |
| `pnpm run format:check`                                                                    | PASS — Prettier and Dart formatter                                                                                                      |
| `pnpm run lint`                                                                            | PASS — TypeScript lint and Flutter analyze; no issues                                                                                   |
| `pnpm run typecheck`                                                                       | PASS                                                                                                                                    |
| `pnpm run test`                                                                            | PASS — TypeScript unit/contract/web plus all Dart/Flutter tests, including no-autoplay and mandatory handoff                            |
| `pnpm run build`                                                                           | PASS — 17 TypeScript/Next targets plus a platform-neutral Flutter debug bundle                                                          |
| `pnpm clean -- --dry-run` / `pnpm clean`                                                   | PASS — only generated local build/test artifacts selected and removed                                                                   |
| Direct local `/health` and `/ready` requests                                               | PASS — HTTP 200 with `ok`/`ready` bodies and propagated correlation IDs                                                                 |
| `pnpm db:reset`                                                                            | PASS against local Docker/Postgres only; technical migration and synthetic seed applied                                                 |
| `pnpm test:db` / `pnpm db:test:rls`                                                        | PASS — one pgTAP file, five tests each                                                                                                  |
| `terraform fmt -check -recursive` / `terraform init -backend=false` / `terraform validate` | PASS — provider-free configuration valid                                                                                                |
| Temporal dev server / `temporal operator cluster health`                                   | PASS — local server reported `SERVING`; local persistence removed from Git scope                                                        |
| `pnpm run security:secrets`                                                                | PASS — Gitleaks 8.30.1 found no leaks                                                                                                   |
| `pnpm run security:audit`                                                                  | PASS — no known pnpm vulnerabilities                                                                                                    |
| Android native package                                                                     | PASS — debug APK built; package/activity/SDK metadata and debug signature verified with Android build-tools                             |
| Android `adb` target                                                                       | NO TARGET — adb server responds, but no physical device/AVD is connected and firmware virtualization is off                             |
| iOS native package                                                                         | PASS — runner/config valid on Windows and debug `--no-codesign` build passed on GitHub `macos-15`, run `29638774076`, job `88065594062` |

`PREREQUISITES.md` records the installed versions, paths, persistent environment, and remaining legal-review notes.

## 3. Dependency and supply-chain notes

- Exact JavaScript and Dart versions, licenses, purposes, alternatives, concerns, and exit strategies are recorded in `docs/architecture/DEPENDENCY_REGISTER.md`.
- TypeScript was held at `5.9.3` because the selected OpenAPI and Storybook adapter toolchain does not yet declare TypeScript 6 support.
- A root `pnpm` override pins `postcss` to `8.5.19`, removing the transitive vulnerability present in the initial Next.js graph.
- pnpm blocked the transitive `protobufjs` lifecycle script. No approval was granted because the current foundation does not require it.
- `tsconfck@3.1.6` is a deprecated transitive Storybook adapter dependency and is tracked for later replacement/update.
- The Storybook development graph emits a non-blocking large-chunk warning, primarily from Storybook/axe tooling.
- GitHub Actions are immutable-SHA pinned. Secret scanning runs the Gitleaks 8.30.1 Linux CLI from its versioned release after verifying SHA-256 `551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb`; it does not depend on the `gitleaks-action` runtime or organization-license gate.

The screen-manifest contract is versioned `1.1.0`. Its ID pattern change is additive and backward compatible: canonical `O-*` and legacy `OP-*` Operator IDs are now accepted per ODG-009, while existing `F-*`, `FA-*`, and provisional `SCREEN-*` IDs remain valid. No existing manifest is invalidated.

## 4. Blockers and owner decisions

The authoritative closure status and exact Owner response fields are maintained in `docs/decisions/CODEX-000_GATE_CLOSURE.md`.

1. Confirm Docker Desktop organization eligibility and acknowledge Terraform BUSL-1.1 applicability. Technical license screening is recorded, but installation and local verification do not self-approve legal decisions.

Closed during gate audit: ADR-002 through ADR-011 are all `ACCEPTED` and identify the owner-approved CODEX-000 plan as their decision source. The earlier ADR review blocker was stale and has been removed. Owner direction on 2026-07-18 also closed mobile typography with an explicit Flutter system-font fallback and retained the Public Web shell as technical/non-canonical evidence with CODEX-000 product mappings marked not applicable. The Owner-authorized remote run then closed the iOS build gate on GitHub `macos-15` without signing or deployment.

## 5. Known limitations

- The Flutter code, platform-neutral debug bundle, Android debug APK, and Dart/Flutter tests compile, analyze, format, and pass on Flutter 3.44.6 / Dart 3.12.2. Android/iOS runners use `com.activeplaybook.family` with display name `Active Playbook`.
- The Android APK is a 149,117,214-byte universal debug artifact for `armeabi-v7a`, `arm64-v8a` and `x86_64`. SHA-256: `F9FAA48F81F7452E9A70DFBACDD070A64930C8A79A9A28E2C6D0F75F1127398E`.
- `aapt` reports min SDK 24, target/compile SDK 36 and launch activity `com.activeplaybook.family.MainActivity`; `apksigner` verifies APK Signature Scheme v2 with an Android Debug certificate. No release signing is configured.
- `adb devices -l` reported no connected Android device. Firmware virtualization is disabled, so an AVD was not installed; install/launch verification requires a connected physical device or virtualization enabled later.
- iOS runner/configuration validation passes on Windows. Full debug compilation with `--no-codesign` passed on GitHub `macos-15` at commit `494af540709b2907538c47d2c43c597ce93536d4`; no signing, device installation, TestFlight upload or deployment was performed.
- Flutter mobile deliberately uses the platform system-font fallback; `Be Vietnam Pro Variable` remains the canonical token, but no unreviewed TTF/OTF asset is bundled. Web continues to use its registered npm font assets.
- Local Supabase migration/seed/pgTAP/RLS and provider-free Terraform configuration are runtime-validated. Supabase was exercised with the database-only local profile to avoid unnecessary service/resource pressure; no production connection was made.
- The local Supabase images were pruned after validation and the Docker VHD was compacted, returning about 8 GB to D:. Final generated build/test artifacts were also cleaned, and Docker Desktop/WSL were stopped. A later local-stack start will download the required images again.
- Core API exposes no business command endpoint. POST smoke coverage asserts an unimplemented business route returns `404`.
- Public Web contains neither price/claim data nor a functional checkout.
- Auth, scanner, provider, persistence, AI/media, entitlement, activation, release, and manufacturing integrations are ports or mocks only.
- The pre-existing root `MANIFEST.sha256` was not rewritten; it describes the original document baseline, not the CODEX-000 bootstrap branch.

## 6. Recommended next work

1. Open a new terminal when using the installed toolchain so it inherits the persistent user environment; run `pnpm run doctor` before repository work.
2. Connect a physical Android device with USB debugging, then install/launch the debug APK through `adb`; alternatively enable hardware virtualization before provisioning an AVD.
3. Review available disk capacity before starting the complete Supabase service set; database-only migration/RLS validation is already green.
4. If a later task requests a visual-regression/golden baseline, obtain human approval before creating or replacing it; CODEX-000 requests no baseline.
5. If a future Public Web product requirement is approved, assign a canonical Screen ID and product traceability in that task; the CODEX-000 shell is technical evidence only.
6. Only after the above gates pass, schedule a separately approved business vertical slice. CODEX-000 must not be used as authorization for one.

## 7. Git handoff

- The bootstrap foundation is committed only on branch `codex/CODEX-000-repository-bootstrap-4223` for the Owner-authorized CI run.
- Checkpoint tag resolves to the unchanged starting commit.
- Remote `origin` is `https://github.com/activeplaybooktech-hue/card-platform.git`.
- The bootstrap branch is pushed to `origin`; implementation commit `691261d7d014dd1fd6a0dd7834f678f3cf8ac2b2` passed all four remote CI jobs in run `29639596650`.
- No merge into `main` or `master` was performed.
