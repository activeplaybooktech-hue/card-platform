# F-010 Screen Review — Tạo hồ sơ trẻ tối thiểu

- Review scope: static BA references, runnable Flutter implementation, Core API adapter/controller/widget tests and deterministic PNG candidates.
- Screen: `F-010` — `CANONICAL_APPROVED`.
- Plane/layer: `PARENT / TRUST`.
- Flutter source: `apps/family_mobile/lib/features/household/child_profile_creation/`.
- Render method: `FLUTTER_GOLDEN`.
- Coverage: 44 existing BA PNG v1 + 44 Flutter pending candidates (11 applicable states × 4 viewports).
- Viewports: `360×800`, `390×844`, `430×932`, `1024×1366`; widget reflow checks additionally cover 320–1200 logical px.
- Fixture: deterministic synthetic profile `Mây`; no network or production data is used by visual tests.
- Review status: `PENDING_HUMAN_REVIEW`.
- Human reviewer: `UNASSIGNED`.

## Screen and state disposition

Applicable and rendered:

- `DEFAULT`, `LOADING`, `SUCCESS`;
- `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`;
- `PERMISSION_DENIED`, `SESSION_EXPIRED`;
- `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`.

Not applicable:

- `EMPTY`: this is a create form, not a collection.
- `PERMISSION_REQUIRED`: F-010 requests no operating-system permission.
- `READ_ONLY`: an unavailable create command is represented by its actual denied, expired, offline or blocking state.
- `DESTRUCTIVE_CONFIRMATION`: creating a minimal dependent profile is not destructive.

## Contract and production boundary

- The adapter uses released OpenAPI 1.1 operation `POST /v1/families/{familyId}/child-profiles`.
- It sends bearer authentication, `Idempotency-Key` and `X-Correlation-Id`; the body contains only optional `nickname` plus required `age_band` and `language_mode`.
- A success state requires HTTP `201` and a strict, same-family `ChildProfile` response. Malformed or cross-resource responses fail closed.
- Authentication, authorization, minimum-data, idempotency, audit, timeout, offline and unavailable outcomes map to explicit screen states.
- Same-intent retry reuses the exact command metadata; duplicate submission is locked and stale async completion is ignored.
- The repository does not yet define the canonical production entry/return route for F-010. No production route was invented; the development route uses deterministic synthetic data only.
- Human visual approval remains pending; PNG candidates are not an approved regression baseline.

## User-facing language review

- Copy explains why age band and language are needed and states that nickname is optional.
- Confirmation says that nothing has been saved; success appears only after the committed response.
- Error, offline, denied and expired states say what happened, the safe next action and whether a profile was created.
- No internal state, role, API, payload, telemetry, session, schema, identifier or Owner Decision terminology appears on the user surface.
- Automated visible and semantics copy gate: `PASSED`; manual screen-reader language review remains pending.

## Accessibility pre-review

- Labels, helper text, inline validation and radio-group semantics are connected to the controls.
- Back, help and action controls use shared minimum touch targets; reading order follows header → explanation → form/summary → assurance → actions.
- Status uses symbol plus text and never relies on color or motion alone.
- `LARGE_TEXT` at 200% reflows language choices to one column and remains scroll-reachable.
- `REDUCED_MOTION` removes state-transition duration without removing information.
- Widget evidence covers keyboard insets, full-viewport tablet background, 320–1200 px resizing and protected-state data hiding.
- Pending: human keyboard, switch-control and screen-reader verification.

## Responsive and visual pre-review

- The Trust background paints the complete viewport; only the content rail is constrained.
- Tablet uses a centered 560 logical-pixel body rail and adaptive header padding, without a fixed phone canvas or split background.
- Mobile language choices remain three compact choices at normal text sizes and become a vertical list for narrow/large-text contexts.
- No screen-specific absolute positioning or device-model assumption is used.
- Representative `DEFAULT` mobile/tablet, `CONFIRMATION`, `SUCCESS` and `LARGE_TEXT` candidates were inspected after the final render.
- A separate non-update Flutter run compared all 44 candidates cleanly.

## Trust, child-safety and ethics

- The form allowlist excludes exact birth date, child credentials, photos, voice, biometrics and free text.
- Permission-denied and session-expired states hide locally entered child data.
- The child receives no authentication account and no behavioral-advertising choice is introduced.
- Telemetry breadcrumbs contain outcome/reason classes only, without nickname, raw selections or household/profile IDs.
- No advertising, paywall, score, ranking, streak, autoplay, infinite feed, quota promise, upsell, urgency, scarcity or fake trust badge exists.
- F-010 is an adult Trust surface; `SCREEN_HANDOFF` is not applicable.

## Evidence

- Requirement: `docs/requirements/01_identity_household/screens/F-010.md`
- Manifest: `design/screens/identity-household/F-010/screen-manifest.json`
- BA references: `design/screens/identity-household/F-010/`
- Flutter candidates: `apps/family_mobile/test/goldens/pending/identity_household/F-010__*__v2.png`
- Flutter tests: `apps/family_mobile/test/features/household/child_profile_creation/`
- Route tests: `apps/family_mobile/test/app_test.dart`
- Checklist: `docs/reviews/F-010_SCREEN_REVIEW_CHECKLIST.csv`
- Acceptance: `tests/acceptance/identity_household/ui/UC-FAM-002_household_visual.feature`

## Verification

- F-010 adapter/controller/widget suite: 47 executed tests passed.
- F-010 golden comparison: 44/44 candidates passed in a separate non-update run.
- Family App analyzer: no issue.
- Family App regression: 436 executed tests passed; review-gated golden tests remained skipped by default.
- Shared design-system regression: 18 tests passed.
- Repository lint, typecheck, unit/web/Flutter tests and contract/schema tests passed with the pinned Node 22/pnpm 10.33 toolchain.
- Strict UTF-8/mojibake scan passed for all changed text files.
- Scoped secret scans passed for F-010 source/tests, Family App source, route test and shared design-system source/tests.
- PostgreSQL integration could not start because the local Docker daemon and Supabase port `127.0.0.1:54322` were unavailable. No Docker service or database reset was started by this UI task.

## Outcome

- Flutter development slice and released create-command adapter: implemented and tested.
- Production navigation: blocked only by the missing canonical entry/return route decision and remains unregistered.
- Static and Flutter visual evidence: ready for human review.
- Human visual approval: `PENDING`.
