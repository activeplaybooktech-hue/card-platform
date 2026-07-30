# F-038 Screen Review — Mời một người lớn

- Review scope: BA static prototype và deterministic PNG evidence.
- Screen: `F-038` — `PROVISIONAL_PENDING_ODG_009`.
- Plane/layer: `PARENT / TRUST`.
- Source: `prototypes/identity-household/index.html?screen=F-038&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Dedicated renderer: `member-invite.js`; `member-invite.css`.
- Render method: `STATIC_HTML_CHROME_HEADLESS` qua `render-f038.cjs`.
- Coverage: 11 applicable states × 4 viewports = 44 PNG v1.
- Viewports: `390×844`, `360×800`, `430×932`, `1024×1366`.
- Token/brand: `1.0.0`; canonical `design/brand/active-playbook-mark.png` trên bề mặt sáng.
- Fixture: masked `example.test`, nickname tổng hợp và expiry tổng hợp; không network hoặc production data.
- Review status: `PENDING_HUMAN_REVIEW`.
- Human reviewer: `UNASSIGNED`.

## Screen and state disposition

Applicable and rendered:

- `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`;
- `PERMISSION_DENIED`, `SESSION_EXPIRED`, `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`.

Not applicable with explicit reason:

- `EMPTY`: form tạo invitation không có collection rỗng độc lập.
- `PERMISSION_REQUIRED`: không yêu cầu quyền thiết bị/hệ điều hành.
- `READ_ONLY`: actor thiếu invite permission đi tới denied; chưa có form chỉ đọc canonical.
- `DESTRUCTIVE_CONFIRMATION`: gửi invitation không phải hành động phá hủy.

## Blockers and decision boundaries

- `OD-004`: không quota number, scarcity, upgrade CTA hoặc commerce recovery.
- `OD-005`: không cung cấp Account Owner option hoặc multi-owner behavior.
- `ODG-009`: F-038 vẫn là provisional Screen ID.
- `ODG-013`: actor/permission mapping conditional; backend authorization deny-by-default.
- `ODG-014`: Use Case decomposition chưa canonical; prototype không tạo Use Case ID mới.
- API/event/expiry policy production và human visual approval vẫn pending.
- PNG là BA evidence, không phải Flutter golden hoặc production baseline.

## User-facing language review

- Visible copy dùng “cách họ tham gia”, “những gì họ được xem”, “không có kết nối mạng” và “đăng nhập lại”.
- Invitation form và confirmation nói rõ recipient, child/content access và expiry trước gửi.
- Success nói rõ người nhận chưa có quyền trước khi đồng ý.
- Error/offline/denied/session-expired nói rõ invitation/quyền chưa thay đổi.
- Không có user-facing state/role/scope, backend/API/telemetry/session terminology, internal ID hoặc Owner Decision marker.
- `aria-label`, alt text và live messages đi qua cùng runtime gate.
- Result: `PASSED` trên 11 DOM state; manual screen-reader review vẫn pending.

## Accessibility pre-review

- Focus-visible 3px tồn tại trên Back, help, input/select, change và actions.
- Interactive target tối thiểu `44×44`; primary CTA `50px`.
- Static typography audit: không có text declaration dưới `14px`; body/value/action dùng từ `16px`, đúng token `bodyMin`/`labelMin`.
- Mobile form reflow một cột; action bar sticky ở cuối viewport, còn thứ tự DOM và thao tác cuộn giữ đủ recipient/access/expiry.
- Reading/focus order: header → progress → stage → heading → form/summary → assurance → actions.
- Status dùng text và icon, không chỉ màu.
- `LARGE_TEXT / 360×800` được sửa sau visual QA: decorative stage bị loại, summary reflow và CTA/secondary action đều nằm trong viewport.
- `REDUCED_MOTION`/capture mode loại animation không cần thiết.
- Pending: human keyboard/switch/screen-reader và implementation semantics review.

## Trust review

- Confirmation tách khỏi command để giảm gửi nhầm.
- Masked recipient, selected child/content access và expiry được review trước submit.
- Invitation secret/link không xuất hiện.
- Success không đồng nhất invitation với membership/access.
- Blocking/denied/session-expired fail closed và không lộ Household data.
- Không fake trust/security/privacy badge hoặc claim chưa xác minh.

## Child-safety review

- Parent-only screen; ChildProfile không phải Auth User hoặc recipient.
- Fixture chỉ có nickname tổng hợp; không exact DOB, photo, voice, free text hoặc credential.
- Không quảng cáo, paywall, autoplay, infinite feed, score, ranking, streak hoặc shame response.
- `SCREEN_HANDOFF` không áp dụng vì đây không phải Play Mode.

## Ethical-conversion review

- Không price, plan, upsell, urgency, scarcity hoặc countdown pressure.
- `FAMILY_MEMBER_LIMIT` không hứa upgrade khi `OD-004` mở.
- Expiry trong ảnh là deterministic fixture, không phải product TTL claim.

## Automated evidence record

- 44/44 PNG được render từ cùng runnable source; tên và kích thước khớp contract.
- Mỗi state được kiểm tra `data-visual-review-ready="true"` và `data-user-language-gate="passed"` trước render.
- Node syntax check đạt cho dedicated renderer và render harness.
- Strict UTF-8, JSON/CSV parse, mojibake scan và schema validation được ghi trong task verification output.
- Representative visual inspection đã bao phủ compact mobile, primary mobile, tablet, loading, success, blocking, offline, confirmation và large text.

## Visual review candidates

### Default / 390×844

![F-038 default](../../design/screens/identity-household/F-038/F-038__DEFAULT__390x844__v1.png)

### Confirmation / 390×844

![F-038 confirmation](../../design/screens/identity-household/F-038/F-038__CONFIRMATION__390x844__v1.png)

### Success / 390×844

![F-038 success](../../design/screens/identity-household/F-038/F-038__SUCCESS__390x844__v1.png)

### Offline / 360×800

![F-038 offline](../../design/screens/identity-household/F-038/F-038__OFFLINE__360x800__v1.png)

### Large text / 360×800

![F-038 large text](../../design/screens/identity-household/F-038/F-038__LARGE_TEXT__360x800__v1.png)

### Default tablet / 1024×1366

![F-038 tablet](../../design/screens/identity-household/F-038/F-038__DEFAULT__1024x1366__v1.png)

## Human inspection plan

Human reviewer should verify:

1. hierarchy and perceived safety of permission/scope selection;
2. whether “Người chăm sóc” and access descriptions are understandable without overpromising canonical permissions;
3. compact `360×800` scrolling/CTA reachability and tablet density;
4. `CONFIRMATION`, `SUCCESS`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_DENIED`, `LARGE_TEXT`;
5. brand mark integrity, contrast, keyboard/screen reader behavior and Vietnamese copy.

Human approval record remains empty until a named reviewer supplies real evidence.

## Outcome

- Static design/evidence: `READY_FOR_HUMAN_REVIEW`.
- Human visual approval: `PENDING`.
- Flutter implementation: `IMPLEMENTED_AUTOMATED_REVIEW_READY`; source ở `apps/family_mobile/lib/features/household/family_invitation/`.
- Flutter automated evidence: adapter/controller/widget tests kiểm tra exact Core API command, idempotent retry, redacted telemetry, 11 applicable states, 320–1200 logical pixels, tablet full-window background và text scale 200%; 44 candidate PNG nằm trong `apps/family_mobile/test/goldens/pending/identity_household/`.
- Flutter golden baseline: chưa tạo/phê duyệt; vẫn chờ human visual approval.
- Production route: fail closed; development-only route dùng deterministic synthetic fixture. F-037 entry/projection và delivery provider/channel vẫn là decision boundary.
