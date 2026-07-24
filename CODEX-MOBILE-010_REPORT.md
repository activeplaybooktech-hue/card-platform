# CODEX-MOBILE-010 Implementation Report

- Date: `2026-07-23`
- Branch: `codex/CODEX-MOBILE-010`
- Starting HEAD: `9868420251405c4273693d31f36ecf621b5ab058`
- Scope: provider-free Mobile Platform Core
- Human visual approval: `PENDING`
- Push/merge: none

## Deliverables

- Reused the existing Flutter app, Pub Workspace, `ap_foundation`,
  `ap_telemetry` and common screen-state model.
- Added internal pure-Dart packages:
  - `ap_runtime_config`;
  - `ap_feature_flags`;
  - `ap_security`.
- Added typed dev/staging/prod configuration and Dart entrypoints.
- Added Android product flavors with distinct application identifiers.
- Added the single bootstrap coordinator, branch-specific outcomes, global
  error boundaries and lifecycle coordinator.
- Expanded result, cancellation, page, operation, refresh and pagination
  foundations.
- Added typed safe-default kill switches and numeric semantic-version update
  decisions.
- Expanded provider-neutral logs, metrics, spans, breadcrumbs, crash reporting,
  consent routing and recursive privacy redaction.
- Added integrity/recent-auth policy ports without native SDKs or client-only
  hard blocking.
- Added adaptive window, accessibility, reduced-motion, text-scale, focus and
  touch-target policies.
- Added config/flag/telemetry test fakes and a deterministic environment builder.
- Added toolchain manifest and mobile doctor.
- Added mobile architecture/security/performance/test documentation, MASVS
  planning matrix, MASTG backlog and ADR-012.
- Updated CI, mobile governance, dependency register and native checks.

## Dependencies

No external dependency was added and no network package command was run.
`flutter pub get --offline` resolved only workspace packages using the existing
lock/cache. No SPIKE_REQUIRED package, font, provider SDK or production
credential was installed.

## Commands and evidence

Passed:

- direct Dart format for `apps/family_mobile`, `packages/dart` and mobile doctor;
- scoped Dart analyze for Family Mobile, all Dart packages and mobile doctor;
- Family Mobile Flutter tests: pass; golden candidates remain skipped pending
  human review;
- design-system Flutter tests: pass;
- adaptive/accessibility policy tests: 4 pass;
- pure-Dart foundation/config/flags/security/player/network/scanner/telemetry
  tests: pass;
- `ap_testing` Flutter tests: pass;
- native mobile configuration check: pass;
- generated design-token check: pass;
- `git diff --check`: pass;
- mobile doctor: Git, Flutter, Dart, JDK, ADB, workspace, lock, localization,
  tokens and font-blocker files pass;
- scoped Gitleaks scans for Family Mobile, Dart packages, mobile documentation
  and tools: no leaks.

Full-repository Gitleaks still reports the pre-existing synthetic
`idempotencyKey` fixture in
`services/core_api/test/identity.service.test.ts:128`, outside this task.

Root-wide Dart analysis still sees pre-existing
`prototypes/ownership-entitlement` import/symbol failures. Scoped mobile and
package analysis is clean.

## Build status

Android dev and staging debug flavors build successfully offline:

```text
gradlew.bat assembleDevDebug --offline
gradlew.bat assembleStagingDebug --offline
```

Artifacts:

- `build/app/outputs/apk/dev/debug/app-dev-debug.apk`;
- `build/app/outputs/apk/staging/debug/app-staging-debug.apk`.

The first Flutter-wrapper attempt timed out without diagnostics. Direct Gradle
then completed dev in 137 seconds and staging in 20 seconds.

Prod release bundle was attempted offline and failed because the Flutter
release embedding/ABI artifacts for engine revision
`83675ed27633283e7fc296c8bca22e841224c096` were not present in the local Gradle
cache. No network fallback was attempted. Gradle also reports pre-existing
Kotlin/AGP deprecation warnings and an SDK XML tool-version mismatch.

## Known limitations and blockers

- iOS dev/staging/prod schemes and distinct bundle identifiers require
  implementation/verification on macOS/Xcode; the current baseline iOS runner
  remains intact.
- Environment-specific app-icon badges require approved supplied assets.
  No logo/icon was generated or recolored.
- Prod Android release build remains blocked on Flutter release-engine
  artifacts not present in the approved offline cache.
- The production runtime endpoint default is a non-routable `.invalid` value.
- Secure storage, database, remote config, analytics, crash, integrity,
  permission, camera, audio and media providers are not connected.
- Consent and session restoration are deterministic shells only.
- MASVS/MASTG version currency was not checked online; the matrix is explicitly
  a planning artifact, not a compliance claim.
- Performance harness existence is verified, but production performance remains
  unmeasured until real-device profile-mode runs.
- Human visual approval and golden baseline approval remain `PENDING`.
- The repository remains `UNLICENSED`.

## Deferred spikes

- Platform attestation/Play Integrity/App Attest.
- Root/jailbreak signals.
- Certificate-pinning decision.
- Native permission/camera testing and Patrol evaluation.
- Production observability/crash provider.
- Official mobile font acquisition and licensing.

## Next-task recommendation

Run a focused `CODEX-MOBILE-011` native flavor verification task on macOS and a
known-good Android build host. Complete iOS schemes/bundle IDs, provide approved
environment app-icon assets, run dev/staging/prod build smoke and record
real-device profile measurements without adding business behavior.

## Git summary

The task changes 66 tracked/untracked files across the app, three new internal
packages, existing foundation/design/telemetry/testing packages, CI/tooling,
governance, ADR and mobile documentation. No commit, push or merge was created.
