# F-040 Screen Review — Hồ sơ trẻ người chăm sóc được xem

- Review scope: static BA references, runnable Flutter implementation, adapter/controller/widget/route tests and deterministic PNG candidates.
- Screen: `F-040` — `CANONICAL_APPROVED`.
- Plane/layer: `PARENT / TRUST`.
- Flutter source: `apps/family_mobile/lib/features/household/caregiver_child_access/`.
- Render method: `FLUTTER_GOLDEN`.
- Coverage: 52 existing BA PNG v1 + 52 Flutter pending candidates (13 applicable states × 4 viewports).
- Viewports: `360×800`, `390×844`, `430×932`, `1024×1366`; widget reflow checks additionally cover 320–1200 logical px.
- Token/brand: Flutter `1.1.0`; canonical supplied mark on a light surface.
- Fixture: deterministic synthetic Caregiver and child summaries; no network or production data.
- Review status: `PENDING_HUMAN_REVIEW`.
- Human reviewer: `UNASSIGNED`.

## Screen and state disposition

Applicable and rendered:

- `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`;
- `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`;
- `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`;
- `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`.

Not applicable:

- `PERMISSION_REQUIRED`: F-040 requests no operating-system permission.
- `DESTRUCTIVE_CONFIRMATION`: changing an explicit view allowlist is sensitive but does not delete or revoke a membership.

## Contract and production boundary

- The production write adapter uses released OpenAPI operation `updateFamilyMember`: `PATCH /v1/families/{familyId}/members/{memberId}`.
- It sends bearer authentication, idempotency and correlation headers plus `expected_version`, `role=CAREGIVER`, a sorted explicit `child_profile_ids` allowlist and optional `step_up_intent_id`.
- It rejects malformed, cross-resource, stale or wider-than-requested responses and maps authentication, recent-auth, authorization, scope, idempotency, stale-version, audit, timeout and unavailable outcomes.
- OpenAPI 1.1 has no authorized collection projection containing the target membership, its current child scope and all active child-profile summaries that may be newly selected.
- The production read gateway therefore fails closed without a network call and no production route is registered. The development route uses deterministic synthetic data only.
- Human visual approval remains pending; PNG candidates are not a visual regression baseline.

## User-facing language review

- Copy says what happened, the next safe action and whether access changed.
- The confirmation distinguishes “Sẽ được chia sẻ”, “Sẽ giữ riêng tư” and “Vẫn được chia sẻ”.
- Error/offline copy says that the current access remains unchanged.
- No internal state/role/scope/API/payload/telemetry/session terminology, technical status code, raw identifier or Owner Decision marker appears on the user surface.
- Automated visible-copy gate: `PASSED`; manual screen-reader language review remains pending.

## Accessibility pre-review

- Checkbox rows expose native checked/disabled semantics and the complete row is a touch target.
- Back/help/CTA targets meet the shared minimum; reading order is header → explanation → target Caregiver → choices/result → assurance → actions.
- Status uses icon plus text and does not rely on color.
- `LARGE_TEXT` at 200% reflows and remains scroll-reachable; no ellipsis is used.
- `REDUCED_MOTION` removes state-transition duration.
- Widget evidence covers full-viewport tablet background, 320–1200 px resizing, protected-state data hiding and disabled offline/read-only choices.
- Pending: human keyboard, switch-control and screen-reader verification.

## Responsive and visual pre-review

- The Trust background paints the full window; only the content rail is constrained.
- Tablet evidence has no fixed phone canvas, pillarboxing or split background.
- Header and content use shared adaptive padding; no device model, fixed portrait coordinate or screen-specific absolute position is used.
- Codex inspected representative `DEFAULT` mobile/tablet, `CONFIRMATION`, `ERROR_BLOCKING` and `LARGE_TEXT` candidates.
- Golden comparison passed after a separate non-update run for all 52 files.

## Trust, child-safety and ethics

- Caregiver/child details are hidden on permission-denied, session-expired and blocking states.
- Offline/read-only snapshots cannot be edited; success is shown only after the committed response passes strict validation.
- Only nickname, official age band and language mode appear; exact birth date, child credentials, photos, voice and free text are excluded.
- Telemetry contains screen/outcome/count/reason classes only, without display names or raw Household/member/child IDs.
- No advertising, paywall, score, ranking, streak, autoplay, infinite feed, quota promise, upsell, urgency, scarcity or fake trust badge exists.
- F-040 is an adult Trust surface; child authentication and `SCREEN_HANDOFF` are not applicable.

## Evidence

- Requirement: `docs/requirements/01_identity_household/screens/F-040.md`
- Manifest: `design/screens/identity-household/F-040/screen-manifest.json`
- BA references: `design/screens/identity-household/F-040/`
- Flutter candidates: `apps/family_mobile/test/goldens/pending/identity_household/F-040__*__v1.png`
- Flutter tests: `apps/family_mobile/test/features/household/caregiver_child_access/`
- Route test: `apps/family_mobile/test/app_test.dart`
- Checklist: `docs/reviews/F-040_SCREEN_REVIEW_CHECKLIST.csv`
- Acceptance: `tests/acceptance/01_identity_household/UC-FAM-002_household_care_circle.feature`

## Outcome

- Flutter development slice and released write-command adapter: implemented and tested.
- Production read/route: blocked by missing versioned child-summary collection projection and remains fail closed.
- Static and Flutter visual evidence: ready for human review.
- Human visual approval: `PENDING`.
