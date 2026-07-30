# F-037 Screen Review — Thành viên và lời mời

- Review scope: BA static reference, runnable Flutter implementation, automated behavior/accessibility tests và deterministic PNG candidates.
- Screen: `F-037` — `CANONICAL_APPROVED`.
- Plane/layer: `PARENT / TRUST`.
- BA source: `prototypes/identity-household/index.html?screen=F-037&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Flutter source: `apps/family_mobile/lib/features/household/family_member_directory/presentation/family_member_directory_screen.dart`.
- Render methods: BA `STATIC_HTML_CHROME_HEADLESS`; implementation `FLUTTER_GOLDEN`.
- Coverage: 48 BA PNG v1 + 48 Flutter pending candidates (12 applicable states × 4 viewports).
- Viewports: `390×844`, `360×800`, `430×932`, `1024×1366`.
- Token/brand: BA `1.0.0`, Flutter `1.1.0`; canonical `design/brand/active-playbook-mark.png` on a light surface.
- Fixture: deterministic synthetic adults and masked `example.test` invitation; no network or production data.
- Review status: `PENDING_HUMAN_REVIEW`.
- Human reviewer: `UNASSIGNED`.

## Screen and state disposition

Applicable and rendered:

- `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`;
- `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`;
- `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`;
- `REDUCED_MOTION`, `LARGE_TEXT`.

Not applicable with explicit reason:

- `PERMISSION_REQUIRED`: no operating-system permission is requested.
- `CONFIRMATION`: F037 performs read/navigation only; confirmation belongs to F038/F039.
- `DESTRUCTIVE_CONFIRMATION`: no revoke/demote/owner-transfer command exists on F037.

## Blockers and decision boundaries

- `OD-004`: no quota, seat count, scarcity or upgrade path appears.
- `OD-005`, `OD-006`: no multi-owner or owner-transfer behavior is inferred.
- `ODG-009`: F037 is the canonical approved identifier.
- `ODG-013`: owner/co-admin/self-read mapping remains conditional; backend authorization is deny-by-default.
- OpenAPI 1.1 releases only `GET /v1/families/{familyId}/members`. It does not expose user-facing display names or a Household-admin pending-invitation list operation.
- The production adapter validates the released member response, marks it `membersOnly`, and the controller fails closed. No production route is registered until the combined projection is versioned and released.
- Human visual approval remains pending; rendered PNG files are not a visual baseline.

## User-facing language review

- Visible copy explains what happened, the next safe action and whether access changed.
- Permission labels use “Chủ gia đình”, “Đồng quản lý”, “Người chăm sóc”.
- Error copy uses “không có kết nối mạng”, “đăng nhập lại”, “quyền của bạn”.
- No user-facing `state`, `role`, `scope`, backend/API/telemetry/session terminology, internal ID or Owner Decision marker.
- `aria-label`, alt text and live messages follow the same gate.
- Result: `PASSED` for deterministic prototype DOM and Flutter visible-copy widget gate; manual screen-reader review remains pending.

## Accessibility pre-review

- Focus-visible style exists on back, help, row action and CTA.
- Interactive targets are at least `44×44`; primary CTA is `52px` high.
- Reading/focus order follows header → hero → heading → list/result → assurance → actions.
- Status is expressed by text and icon, not color alone.
- `LARGE_TEXT` removes ellipsis, changes row layout and keeps controls reachable through vertical scrolling.
- `REDUCED_MOTION` and capture mode remove non-essential animation.
- Static color-token review targets `4.5:1` normal text and `3:1` large text.
- Flutter widget tests cover semantics-bearing copy, 320–1200 px reflow, 200% text, full-viewport tablet background and protected-state data hiding.
- Pending: human keyboard/switch/screen-reader verification.

## Trust review

- Active adults and pending invitations are visually and semantically separated.
- Pending recipient is masked; raw invitation token never appears.
- Success explicitly says the recipient has no access before accepting.
- Last-known data always has an update time and no write affordance.
- Denied/blocking/session-expired screens hide household rows.
- No fake trust/security/privacy badge or unverified claim.

## Child-safety review

- Parent-only screen; child profiles are not Auth Users.
- Prototype contains no raw child data, child photo, voice, exact birth date or credential.
- No advertising, paywall, autoplay, infinite feed, score, ranking, streak or shame response.
- `SCREEN_HANDOFF` is not applicable because F037 is not Play Mode.

## Ethical-conversion review

- No price, plan, upsell, urgency, scarcity or countdown pressure.
- `FAMILY_MEMBER_LIMIT` recovery does not promise an upgrade while `OD-004` is open.
- The exact invite expiry in the fixture is synthetic visual data, not a product TTL promise.

## Visual inspection plan and record

Codex pre-review inspected the Flutter `DEFAULT` mobile/tablet, `LARGE_TEXT` 360×800 and `ERROR_BLOCKING` 390×844 candidates and verified all 48 PNG dimensions/file existence. Human reviewer should inspect:

1. `DEFAULT`, `SUCCESS`, `OFFLINE`, `PERMISSION_DENIED`, `READ_ONLY`, `LARGE_TEXT` at `390×844`.
2. `DEFAULT`, `ERROR_BLOCKING`, `LARGE_TEXT` at `1024×1366`.
3. Compact `360×800` for clipping, CTA reachability and row wrapping.
4. Brand mark integrity and color restraint across all 48 PNGs.

Human approval record remains empty until a named reviewer supplies real evidence.

## Evidence

- Requirement: `docs/requirements/01_identity_household/screens/F-037.md`
- Manifest: `design/screens/identity-household/F-037/screen-manifest.json`
- Render directory: `design/screens/identity-household/F-037/`
- Flutter candidates: `apps/family_mobile/test/goldens/pending/identity_household/F-037__*__v1.png`
- Flutter tests: `apps/family_mobile/test/features/household/family_member_directory/`
- Checklist: `docs/reviews/F-037_SCREEN_REVIEW_CHECKLIST.csv`
- Acceptance: `tests/acceptance/01_identity_household/UC-FAM-002_household_care_circle.feature`

## Outcome

- Static design/evidence and Flutter implementation candidates: `READY_FOR_HUMAN_REVIEW`.
- Human visual approval: `PENDING`.
- Flutter dev slice: implemented and tested.
- Production route: blocked by the missing combined Core API projection and remains fail closed.
