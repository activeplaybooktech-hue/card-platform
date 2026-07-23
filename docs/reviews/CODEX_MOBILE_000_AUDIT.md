# CODEX-MOBILE-000 Independent Audit

- Audit date: `2026-07-23`
- Scope: `apps/family_mobile`, `packages/dart`, mobile manifests, tests, design-token/font documentation, dependency registers, `AGENTS.md`, and mobile skills
- Initial review mode: static, read-only review; this report was the only file created in round one
- Remediation verification: implementation and targeted validation authorized by the Owner on `2026-07-23`
- Approval authority: `HUMAN_ONLY`
- Human visual approval: `PENDING`
- Initial implementation changes: none
- Remediation dependency change: Flutter SDK localization plus `intl 0.20.2`; no Rive or runtime font package
- Push/merge: none

## Current remediation status

The authorized remediation round has addressed all actionable findings from
the initial audit:

| Initial class | Initial count | Remediation evidence present | Remaining open |
|---|---:|---:|---:|
| BLOCKER | 4 | 4 | 0 |
| MAJOR | 8 | 8 | 0 |
| MINOR | 2 | 2 | 0 |
| OBSERVATION | 11 | 11 retained | 0 |

This is an implementation-evidence disposition, not product approval or visual
approval. Golden candidates remain disabled by default and
`PENDING_HUMAN_REVIEW`.

## Initial executive conclusion

The repository is still the small provider-free CODEX-000 shell that existed before the approved CODEX-MOBILE-000 implementation. It has useful safety foundations—package boundaries, synthetic fixtures, no installed Rive/Lottie/video/scanner/database adapter, an autoplay-denying motion policy, telemetry redaction, and a tested mandatory handoff—but it does not yet satisfy the approved mobile-foundation task.

The audit found:

- `4 BLOCKER`
- `8 MAJOR`
- `2 MINOR`
- `11 OBSERVATION`

This report does not approve the implementation or any visual baseline.

## Findings requiring action

### MOB-AUD-001 — BLOCKER — Localization and user-facing language gate are absent

`apps/family_mobile` has no `l10n.yaml`, `app_vi.arb`, or `app_en.arb`, and its pubspec does not enable Flutter localization generation. User-visible and accessibility strings are hard-coded throughout `apps/family_mobile/lib/app.dart:45-284` and `packages/dart/ap_design_system/lib/ap_design_system.dart:303-433`.

Several visible strings expose internal/development vocabulary prohibited by the user-facing language gate, including `SYNTHETIC_NON_PRODUCTION`, `API production`, `shell`, `fixture`, `state`, `placeholder`, `autoplay`, and English component-state names.

Impact:

- Vietnamese/English localization cannot be validated.
- Missing-translation, plural/parameter, long-text, and locale fallback tests cannot exist.
- Current UI is not eligible for screenshot or human visual review.

Related checks: 6, 18.

### MOB-AUD-002 — BLOCKER — Required sealed common state model and renderer do not exist

The required `ApScreenState<T>`, `ApStateView<T>`, `ApActionState`, and `ApActionButton` symbols are absent. The current `ApAsyncView` uses independent `loading` and nullable `error` fields at `packages/dart/ap_design_system/lib/ap_design_system.dart:287-310`, which is the boolean-state pattern the task explicitly prohibits.

Existing panels cover only empty, recoverable error, blocking error, generic offline, and generic permission states. Missing or non-distinct states include:

- initial
- loading presentation model
- content
- offline with cache
- offline without cache
- permission required
- permission denied
- session expired
- read-only

Impact: feature state transitions cannot be exhaustively represented or rendered, and common-state coverage is incomplete.

Related check: 7.

### MOB-AUD-003 — BLOCKER — Golden/localization accessibility matrix is not implemented

`packages/dart/ap_design_system/test/goldens/README.md` explicitly says no PNG baseline exists. There are no `matchesGoldenFile` tests and no golden cases for:

- Vietnamese diacritics
- `360×800`, `390×844`, `430×932`, or applicable `1024×1366`
- text scales `1.0`, `1.3`, and `2.0`
- reduced motion
- common state/header/shell variants

`packages/dart/ap_design_system/test/ap_design_system_test.dart:31-43` verifies only a theme font-size increase and does not exercise Vietnamese text or the required text-scale matrix.

This finding does not request automatic baseline creation. Golden candidates and human approval remain separate; approved visual baselines must stay `PENDING` until a real human review.

Related check: 18.

### MOB-AUD-004 — BLOCKER — Future-mobile anti-duplication governance is missing

The required `.agents/skills/active-playbook-mobile-ui/SKILL.md` does not exist. The required `docs/mobile` rule set is also absent, including:

- `MOBILE_ARCHITECTURE.md`
- `MOBILE_UI_RULES.md`
- `COMPONENT_CATALOGUE.md`
- `COMMON_STATE_MODEL.md`
- `MOTION_RULES.md`
- `FONT_AND_LOCALIZATION.md`
- `ROUTE_AND_SHELL_CONVENTIONS.md`
- `DEPENDENCY_REGISTER.md`
- `UI_DUPLICATION_POLICY.md`
- `MOBILE_DEFINITION_OF_DONE.md`

`apps/family_mobile/AGENTS.md` contains only four high-level bullets. It does not enforce catalogue-first reuse, no duplicated headers/states, no token/copy hard-coding, adapter-only imports, no direct `Navigator`, test requirements for shared components, or the complete Child Play/motion rules.

Related check: 25.

### MOB-AUD-005 — MAJOR — Widget directly owns and drives a concrete dynamic player

`apps/family_mobile/lib/app.dart:2` imports `ap_dynamic_player`; `_ChildPlayShellState` constructs `FoundationDynamicPlayer` at line 135 and directly calls `prepare`, `play`, and `complete` at lines 139-141.

This bypasses the required application/controller/provider boundary and violates the rule that widgets must not call a player directly. No Dio, Drift, scanner, or native media package is imported by a feature.

Related checks: 2, 3.

### MOB-AUD-006 — MAJOR — Token pipeline exists, but design primitives still contain hard-coded visual values

Colors, core spacing, radii, and primary motion durations are derived from generated tokens. However, the design system hard-codes values that the task requires to be tokenized:

- elevation `0` and `12`: `ap_design_system.dart:40-42`
- display/headline font sizes `42` and `26`: lines 71 and 78
- line heights `1.08` and `1.5`: lines 73, 85, and 91
- large-text factor `1.25`: line 113
- touch target `Size(48, 48)`: line 128
- progress dimension/stroke `20`/`2`: lines 203-204
- state icon size `40`: line 341
- notice border width `4`: line 406

Required token facades such as `ApColorTokens` and `ApBreakpoints` are absent. The current canonical JSON also lacks enough typography/elevation/breakpoint/component metrics to eliminate these literals.

Related check: 4.

### MOB-AUD-007 — MAJOR — Explicit header and shell architecture is absent

None of the required header variants or shells exists:

- `ApBrandHeader`
- `ApParentAppBar`
- `ApPlayHeader`
- `ApScanOverlayHeader`
- `ApModalHeader`
- `ApTrustCenterHeader`
- `ApParentShell`
- `ApPlayShell`
- `ApScanShell`
- `ApOnboardingShell`
- `ApModalShell`

Instead, `ApScaffold` always creates the same generic `AppBar` at `ap_design_system.dart:159-180`, while Parent and Child shell-like widgets are implemented independently in `app.dart:107-163`.

Impact: plane-specific constraints cannot be enforced and future features are likely to duplicate headers/shell layouts.

Related check: 8.

### MOB-AUD-008 — MAJOR — Navigation uses go_router but lacks the required abstraction

The app correctly uses `MaterialApp.router`, `GoRouter`, and `context.go`, and does not use `Navigator`. However:

- router configuration is embedded in `app.dart:8-48`;
- all paths are string literals;
- `ApRouteNames`, `ApRoutePaths`, and `ApRouteGuards` are absent;
- `ParentShellRoute` and `PlayShellRoute` are absent;
- no parent-gate route abstraction exists;
- no explicit error route exists; only `errorBuilder` is provided.

This is go_router usage, not the approved route/shell abstraction.

Related check: 10.

### MOB-AUD-009 — MAJOR — Reduced-motion support does not reach UI motion rendering

`ReducedMotionResolver` exists at `packages/dart/ap_motion/lib/ap_motion.dart:90-101`, and the golden harness can set `MediaQuery.disableAnimations`. The Motion Lab reads that flag at `apps/family_mobile/lib/app.dart:260`.

However:

- `NativeMotionPlayer.play` validates policy but does not resolve or apply reduced motion;
- `ApMotionPlayer` has no lifecycle pause/resume API;
- required motion widgets/transitions are absent;
- no no-op/reduced-motion player exists;
- only signature asset-ID resolution has a unit test.

The repository therefore has a policy primitive, not end-to-end reduced-motion behavior.

Related check: 11.

### MOB-AUD-010 — MAJOR — Loop policy can admit an unbounded non-decorative loop

`ApMotionSpec` has a boolean `loop` but no `maxLoopCount`. `ApMotionPolicy` rejects only `decorative && loop` at `packages/dart/ap_motion/lib/ap_motion.dart:63-69`.

A non-decorative spec—including a loading spec—can set `loop: true` without a bounded count or duration. No actual infinite animation adapter is currently installed or running, but the policy contract does not enforce the task invariant `maxLoopCount = 1` or a bounded loading exception.

Related check: 12.

### MOB-AUD-011 — MAJOR — Shared component and semantics coverage is incomplete

The implemented component set is a small subset of the required catalogue. Important missing families include tertiary/destructive/icon/scan actions, OTP/search/select and selection inputs, banners/snackbar/progress/skeleton, responsive layout primitives, explicit headers/shells, and most common-state widgets.

Some widgets have sound built-in or explicit semantics:

- `ApPrimaryButton`: explicit semantics
- `_ApStatePanel`: semantics container
- `ApTrustNotice`: explicit label
- `ApLogo`: image semantic label

But there is only one semantics-focused widget test, for the loading primary action. There is no systematic semantics test for every shared component, no announcement behavior for state changes, and several hard-coded accessibility strings bypass localization.

Related check: 17.

### MOB-AUD-012 — MAJOR — Dependency register is incomplete for the approved task baseline

All currently installed direct third-party Dart dependencies are represented in `docs/architecture/DEPENDENCY_REGISTER.md`. No unregistered Rive/Lottie/video/scanner/database package is installed.

However, the register does not yet provide individual reviewed entries for several dependencies named by the approved CODEX-MOBILE-000 baseline, including:

- `riverpod_annotation`
- `freezed_annotation`
- `json_annotation`
- `flutter_secure_storage`
- `permission_handler`
- `just_audio`
- `flutter_animate`
- `intl`
- `flutter_localizations`
- `riverpod_generator`
- `riverpod_lint`
- `custom_lint`
- `drift_dev`
- `very_good_analysis`
- `mocktail`
- `integration_test`

These packages are not installed, so this is a readiness/register gap rather than an unauthorized-install finding. Exact version, publisher, license, owning package, alternatives, and risk must be recorded before installation.

Related check: 22.

### MOB-AUD-013 — MINOR — Font blocker is authoritative but task-specific font files are absent

No mobile TTF/OTF is bundled, and no runtime font fetching exists. This is not silent fallback:

- `ApTypography.family` is deliberately `null` at `ap_design_system.dart:63-65`;
- `docs/architecture/DESIGN_TOKEN_PIPELINE.md:15` documents the system-font decision;
- `docs/decisions/CODEX-000_GATE_CLOSURE.md` records owner direction;
- `ap_design_system_test.dart:6-9` tests the fallback.

Therefore the current fallback is explicit and acceptable for the earlier CODEX-000 baseline. The newer task nevertheless requires `design/fonts/FONT_ASSET_REQUIRED.md` and `design/fonts/FONT_LICENSES.md` when official assets are absent; neither file exists.

Related check: 5.

### MOB-AUD-014 — MINOR — Logo wrapper exists but approved brand integration is not demonstrated

`ApLogo` exists and provides an image semantic label at `ap_design_system.dart:148-157`. No Flutter widget directly loads a logo asset outside `ApLogo`, so no bypass was found.

However, the Family app does not render `ApLogo`, its pubspec declares no approved brand assets, and there is no gallery coverage for valid logo variants. `ApLogo` also accepts any `ImageProvider`, so asset allowlisting is not enforced by its public API.

Related check: 9.

## Twenty-five-point audit matrix

| # | Check | Classification | Result |
|---:|---|---|---|
| 1 | Giant `common/utils/helpers` | OBSERVATION | PASS — no prohibited dumping-ground directory found under the mobile app or Dart packages. |
| 2 | Package ownership | OBSERVATION | PASS for installed dependencies; package boundaries are provider-neutral. Planned adapters remain uninstalled. |
| 3 | Direct Dio/Drift/player/scanner imports | MAJOR | FAIL for player: `ChildPlayShell` directly owns/drives `FoundationDynamicPlayer`. No direct Dio/Drift/scanner/native-player package import found. |
| 4 | Hard-coded tokens | MAJOR | FAIL — several typography, elevation, sizing, and component metrics remain literals. |
| 5 | Vietnamese font bundle or clear blocker | MINOR | PARTIAL — no bundle/runtime fetching; approved system fallback is clear, but required task-specific font blocker/license files are missing. |
| 6 | Hard-coded user-facing text | BLOCKER | FAIL — no ARB localization and extensive hard-coded visible/accessibility copy. |
| 7 | Complete common states | BLOCKER | FAIL — sealed model/renderer and multiple required states are absent. |
| 8 | Header/shell duplication | MAJOR | FAIL — explicit variants/shells are absent; generic scaffold and app-local shells are used. |
| 9 | Logo through `ApLogo` | MINOR | PARTIAL — no bypass found, but approved app/gallery integration is absent. |
| 10 | go_router abstraction | MAJOR | PARTIAL — go_router is used, but paths/guards/shell routes are not abstracted. |
| 11 | Reduced motion | MAJOR | PARTIAL — resolver/harness exist; end-to-end renderer/widget/lifecycle behavior is missing. |
| 12 | Infinite loop | MAJOR | POLICY GAP — no running infinite animation found, but non-decorative unbounded loops are accepted by the model. |
| 13 | Lottie repeat outside policy | OBSERVATION | PASS — Lottie is not installed and no Lottie player/repeat call exists. |
| 14 | Rive installed out of scope | OBSERVATION | PASS — Rive is not installed; enum route fails closed. |
| 15 | Video autoplay-next | OBSERVATION | PASS — video adapter is not installed and `autoplayNext` is always false. |
| 16 | `HANDOFF_REQUIRED` test | OBSERVATION | PASS — completion-to-handoff and no-autoplay tests exist. |
| 17 | Common component semantics | MAJOR | PARTIAL — some semantics exist; component set and semantics test coverage are incomplete. |
| 18 | Golden tests with Vietnamese/large text | BLOCKER | FAIL — no golden tests; no Vietnamese-diacritic or required text-scale matrix. |
| 19 | Connectivity used as Internet proof | OBSERVATION | PASS — `connectivity_plus` is not installed or used. |
| 20 | Secure-store value logging | OBSERVATION | PASS for leakage — no secure-storage adapter or value logging exists; telemetry redaction covers secret-like keys. Required adapter remains unimplemented. |
| 21 | Gallery in production route | OBSERVATION | PASS — gallery and Motion Lab routes are conditionally included only when `kDebugMode` is true. |
| 22 | Dependencies missing from register | MAJOR | FAIL for approved future baseline; current installed direct dependencies are registered. Missing entries are listed in MOB-AUD-012. |
| 23 | Business feature outside scope | OBSERVATION | PASS — only synthetic shell/mock behavior exists; no production auth, payment, ownership, Household, scan, or content feature was found. |
| 24 | Production secret or real data | OBSERVATION | PASS by static scan — only synthetic fixture identifiers were found; no production endpoint, credential, token, or real child data found. |
| 25 | AGENTS/Skill duplication rules | BLOCKER | FAIL — mobile skill/docs are absent and the app AGENTS file is insufficient. |

## Positive controls retained

- Dart Pub Workspace contains the intended eleven package boundaries.
- No prohibited global dumping-ground directory exists.
- No Rive, Lottie, video, scanner, Dio, Drift, connectivity, or secure-storage adapter package is currently installed.
- Motion defaults `autoplay` to false and rejects autoplay specs.
- Dynamic playback cannot autoplay the next episode and completion enters `handoffRequired`.
- Lottie/Rive/video renderer selection fails closed.
- Synthetic fixtures are clearly marked in test infrastructure.
- Telemetry redacts keys matching authorization, cookie, password, secret, or token.
- Component Gallery and Motion Lab are debug-gated.
- No direct `Navigator` usage was found.
- No runtime font download was found.
- No production secret or real child data was found in reviewed mobile source.

## Review limitations

- This was a static audit. Tests, builds, generators, package resolution, network access, and device execution were intentionally not run in this review round.
- Absence of a static secret match is not a substitute for the repository’s approved Gitleaks scan.
- No visual quality claim is made because the required Flutter golden candidates and human review record do not exist.
- Findings describe the current checked-out baseline only. They do not approve proposed package versions or future implementation.

## Initial required disposition

Implementation is not ready for CODEX-MOBILE-000 completion or human visual approval. Resolve all BLOCKER and MAJOR findings through a separately authorized implementation round, run the required validation suite, and submit deterministic render candidates for human review. Codex must not mark the visual baseline `APPROVED`.

## Remediation disposition

| Finding | Disposition | Evidence |
|---|---|---|
| MOB-AUD-001 | REMEDIATED | `l10n.yaml`, Vietnamese/English ARB catalogues, generated delegates, semantic keys, plural/diacritic/large-text tests; application UI copy now comes from localization. |
| MOB-AUD-002 | REMEDIATED | Exhaustive sealed `ApScreenState<T>`, `ApActionState`, `ApStateView<T>`, state panels, and state-model/widget tests. |
| MOB-AUD-003 | REMEDIATED_PENDING_HUMAN_VISUAL_REVIEW | Deterministic golden candidate tests cover Vietnamese, `360×800`, `390×844`, `430×932`, applicable `1024×1366`, text scale `1.0/1.3/2.0`, common states, headers, shells, and reduced motion. Tests stay skipped unless `AP_GOLDEN_REVIEW` is explicitly enabled; no baseline was auto-approved. |
| MOB-AUD-004 | REMEDIATED | Full Family Mobile `AGENTS.md`, ten `docs/mobile` governance documents, and `.agents/skills/active-playbook-mobile-ui` now enforce reuse, ownership, localization, motion, test, and human-approval rules. |
| MOB-AUD-005 | REMEDIATED | UI imports an application controller/provider; only the controller owns `FoundationDynamicPlayer`. Handoff remains mandatory. |
| MOB-AUD-006 | REMEDIATED | Canonical JSON tokens now include typography, elevation, breakpoint, and component metrics; generated Dart/TypeScript/CSS outputs and facade classes consume them. |
| MOB-AUD-007 | REMEDIATED | Explicit Brand, Parent, Play, Scan, Modal, and Trust Center headers plus Parent, Play, Scan, Onboarding, and Modal shells replace generic shell composition. |
| MOB-AUD-008 | REMEDIATED | Router config is separated and uses `ApRouteNames`, `ApRoutePaths`, guards, Parent/Play shell route abstractions, parent gate, not-found, and error handling. No direct `Navigator` use was found. |
| MOB-AUD-009 | REMEDIATED | Motion players expose pause/resume/stop, reduced-motion resolution reaches players and widgets, zero-duration/static fallbacks exist, and reduced-motion tests pass. |
| MOB-AUD-010 | REMEDIATED | Policy rejects autoplay, decorative loops, non-loading loops, and loop counts outside `0..1`; the loading exception is bounded to one loop and tested. |
| MOB-AUD-011 | REMEDIATED | Required shared component families now exist with caller-provided copy, explicit/built-in semantics, live-region handling, large-text behavior, catalogue entries, and expanded widget/semantics tests. |
| MOB-AUD-012 | REMEDIATED | The architecture register now records exact reviewed versions, publisher/repository, license, owner, alternative, risk, and install status for every previously missing baseline dependency. Deferred adapters remain uninstalled. |
| MOB-AUD-013 | REMEDIATED | `design/fonts/FONT_ASSET_REQUIRED.md` and `FONT_LICENSES.md` document the exact missing Be Vietnam Pro assets, system fallback, license/checksum gate, and no-download policy. |
| MOB-AUD-014 | REMEDIATED | All three supplied raster assets are bundled byte-identically, hash-documented, allowlisted through `ApLogoVariant`, rendered only through `ApLogo`, and covered in the development gallery test. |

## Remediation validation

- `dart analyze`: no issues in Family Mobile and the changed design-system package; all Dart packages had no analyzer issues in the package validation pass.
- `flutter test --no-pub`: Family Mobile, design system, motion, and testing harness pass. Golden candidates are reported as skipped while human review is pending.
- `dart test`: foundation, dynamic-player, networking, scanner, and telemetry packages pass.
- `node tools/scripts/generate.mjs --tokens-only --check`: generated token outputs are current.
- `git diff --check`: pass.
- Strict UTF-8 decode and case-sensitive mojibake scan: pass for changed and untracked text files.
- Static policy scan: no dumping-ground directory, direct provider import, direct app `Navigator`, runtime font fetching, or installed Rive/Lottie/video/audio/connectivity dependency.
- Scoped Gitleaks scans for `apps/family_mobile` and `packages/dart`: no leaks. The full-repository scan reports one pre-existing synthetic `test-idempotency-key-0001` fixture in `services/core_api/test/identity.service.test.ts`, outside this remediation scope.
- Brand bundle SHA-256 values match the canonical `design/brand` files.

## Remaining human/tooling gates

- Human visual approval remains `PENDING`; no PNG baseline was generated or approved.
- Official skill `quick_validate.py` could not start because the bundled Python runtime lacks PyYAML. Frontmatter, UI metadata, required files, and referenced mobile docs were validated directly without installing a global Python package.
- No push, merge, commit, or business feature implementation was performed.
