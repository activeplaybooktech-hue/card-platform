# F-054 Screen Review — Xem, sửa hoặc lưu trữ hồ sơ trẻ

- Scope: released Core API adapter, controller, responsive Flutter implementation, automated accessibility/copy checks and deterministic PNG candidates.
- Screen: `F-054` — `CANONICAL_APPROVED`; `PARENT / TRUST`.
- Source: `apps/family_mobile/lib/features/household/child_profile_management/`.
- Render: Flutter golden, deterministic synthetic profile only.
- Coverage: 52 PNG = 13 applicable states × 4 viewports (`360×800`, `390×844`, `430×932`, `1024×1366`).
- Additional reflow: 320–1200 logical px, 200% text, reduced motion and keyboard inset.
- Status: `PENDING_HUMAN_REVIEW`; reviewer `UNASSIGNED`.

## Decision and product boundary

`OD-036` and `OD-041` remain open. They block restore and final retention behavior, not the released `IH_CHILD_READ`, `IH_CHILD_UPDATE` or `IH_CHILD_ARCHIVE` commands. F-054 therefore:

- implements read, allowlisted update and versioned archive;
- says archive is not permanent deletion;
- explains that the profile stops being used, Caregiver read is blocked and system audit/history remains;
- provides no restore, permanent-delete or retention-duration action/claim;
- renders an archived projection as read-only.

The canonical production entry/return route remains undecided, so only `/dev/child-profile-management` is registered outside production.

## Contract and failure safety

- GET uses correlation only; PATCH/archive use correlation, idempotency and expected version.
- A success state requires HTTP 200, strict UUID/resource equality, an allowlisted enum set and the expected lifecycle.
- Malformed/cross-resource response fails closed.
- Unknown-outcome retry reuses the same command metadata; duplicate submission is locked.
- `STALE_RESOURCE_VERSION` reloads current projection instead of replaying the old mutation.
- `AUTH_RECENT_LOGIN_REQUIRED` routes to recent authentication purpose `CHILD_ARCHIVE`.
- Offline mutation is not queued; authorization and audit failures never show success.

## User-facing language

- DEFAULT distinguishes update from archive.
- Update and archive each have a separate confirmation state.
- Destructive confirmation describes what changes and what remains.
- Success/error/offline/denied/expired/read-only copy states the next safe action.
- Visible and accessibility copy excludes code, schema, API, role/scope, Owner Decision ID and raw error terminology.
- Automated copy gate passes; human Vietnamese/screen-reader review remains pending.

## Accessibility and responsive pre-review

- Reading order: header → illustration/heading → form or summary → assurance → actions.
- Shared controls provide labels, helpers, inline errors and minimum touch targets.
- Status never depends on color alone; live regions announce loading/result/error changes.
- 200% text stacks language choices and keeps actions scroll-reachable.
- Reduced motion removes transition duration without removing content.
- Full-window background and constrained rail avoid the split tablet background/fixed-phone-canvas defect.
- Pending: human keyboard, screen-reader, switch-control, contrast and physical-device review.

## Trust, child safety and ethics

- Shared minimal-field form prevents create/manage drift toward exact DOB, photo, voice, credential, biometric or free text.
- Telemetry contains action/outcome/reason classes only, not household/profile IDs or child fields.
- Permission-denied screens do not disclose the projection.
- No child auth, advertising, paywall, score, ranking, urgency, scarcity, upsell or fake trust claim exists.
- No irreversible action is presented as reversible; no restore promise is made.

## Representative evidence inspected

- `DEFAULT` mobile/tablet: responsive rail, shared form and distinct archive action.
- `DESTRUCTIVE_CONFIRMATION`: archive impact, cancel path and destructive CTA.
- `SUCCESS`: archived outcome and no restore/delete promise.
- `READ_ONLY`: archived projection with no mutation controls.
- `LARGE_TEXT`: 200% content/CTA reachable through scroll.

## Verification status

- Adapter/controller/widget F-054 suite: `44 passed`; golden candidates are skipped unless the explicit review define is present.
- Golden update and non-update comparison: `52/52 passed`.
- Development-route/navigation suite: `15 passed`, including one F-054 update and production omission of the development entry.
- Full Family App regression: `481 passed`, `596 skipped` golden candidates, `0 failed`.
- Flutter analyze: passed with no issues.
- Monorepo lint and typecheck: passed.
- Contract/schema suite: `5/5 passed`; F-054 manifest/filesystem exact-match and app/design SHA-256 parity are `52/52`.
- UTF-8 strict decode and mojibake scan: `35` changed/relevant text files passed.
- Repository-wide `validate-evidence-sync.cjs` remains red for pre-existing F-003/F-008/F-053 manifest/filesystem totals; its F-054-specific set is exact and no unrelated evidence was rewritten to hide that debt.
- Human visual approval remains `PENDING`; no candidate is an approved baseline.

## Outcome

Implementation and evidence are ready for human review. Production navigation, restore/retention and visual approval remain intentionally blocked by their separate authorities.
