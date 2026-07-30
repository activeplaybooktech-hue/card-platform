# Identity & Household Visual Review

## Review candidate — F-001 / 10 applicable states / 4 viewports / v5

- Evidence: 40 PNG tại `design/screens/identity-household/F-001/`.
- Source: `prototypes/identity-household/index.html?screen=F-001&state=<STATE_ID>&captureWidth=<WIDTH>`
- Visual level: production high-fidelity; không phải BA prototype/wireframe.
- Stateful hero review: portal geometry thay đổi theo semantics—tách lớp khi loading, hội tụ khi success, đứt quỹ đạo khi offline, đóng/dim khi blocking hoặc session expired, phủ lớp chỉ xem khi read-only; không chỉ thay copy.
- Motion review: motion chỉ truyền đạt trạng thái, capture được khóa animation để deterministic; `REDUCED_MOTION` dùng bố cục tĩnh và không mất thông tin.
- Adaptive review: token `1.1.0`; viewport shell phủ đủ bốn mép, header dùng
  adaptive rail, status/CTA giữ readable rail và cửa sổ ngắn reflow hai cột
  bằng width + height constraint. Không còn fixed 720 px phone canvas.
- Brand: canonical vertical lockup, không chỉnh sửa asset.
- Trust review: không hiển thị metadata kỹ thuật, fake badge, urgency, upsell hoặc child auth.
- Accessibility review: text không dùng màu làm tín hiệu duy nhất; CTA 54 px; hierarchy và contrast theo Trust Layer.
- User-language review: 40 render vượt runtime gate cho visible/accessibility copy; “phiên/session”, state ID và metadata kỹ thuật không xuất hiện trên UI.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `SESSION_EXPIRED`, `READ_ONLY`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Human visual approval: `PENDING`.

## Review candidate — F-003 / Spatial Identity / 8 applicable states / 4 viewports / v5

- Evidence: 32 PNG tại `design/screens/identity-household/F-003/`.
- Source: `prototypes/identity-household/index.html?screen=F-003&state=<STATE_ID>&variant=spatial&captureWidth=<WIDTH>`.
- Visual level: production high-fidelity Trust Layer; không phải BA prototype/wireframe.
- Direction decision: tiếp tục Spatial Identity; `OD-074` giữ F-001 và nút
  “Tiếp tục”, sau đó dùng Passkey là CTA chính tại F-003 với email OTP dự phòng.
- Content review: đã loại câu vận hành nội bộ về cấu trúc tài khoản/hồ sơ trẻ khỏi màn hình; chỉ giữ nội dung cần cho tác vụ đăng nhập.
- Stateful hero review: thẻ định danh tách/hội tụ/giảm sắc độ hoặc đổi tín hiệu theo semantics của state; không chỉ đổi copy.
- Account-enumeration review: SUCCESS không xác nhận email đã đăng ký hay chưa.
- Brand: canonical horizontal lockup trên nền sáng; asset không bị chỉnh sửa.
- Accessibility review: CTA tối thiểu 54 px, thông báo không dựa riêng vào màu, LARGE_TEXT reflow không cắt nội dung, REDUCED_MOTION giữ nguyên meaning/action.
- User-language review: 32 render vượt runtime gate; thông báo chống dò tìm tài khoản được viết bằng câu người dùng có thể hiểu trực tiếp.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Responsive review: background phủ toàn viewport; content rail không tạo
  phone canvas thứ hai; phone capture không còn tràn ngang.
- Flutter implementation: `apps/family_mobile/lib/features/identity/adult_entry/`;
  golden harness và candidate output đều ở nhánh `goldens/pending`.
- Human visual approval: `PENDING`.

## Review candidate — F-006 / Safe Return Path / 10 applicable states / 4 viewports / v1

- Evidence: 40 PNG tại `design/screens/identity-household/F-006/`.
- Source: `prototypes/identity-household/index.html?screen=F-006&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Visual level: production high-fidelity Trust Layer; không phải BA wireframe.
- Product boundary: không chọn passkey/email/recovery code/support, không nêu TTL và không trình bày chuyển Owner; SUCCESS chỉ hiển thị sau kết quả backend thành công.
- Trust review: một CTA chính; người dùng biết bắt đầu chưa thay đổi tài khoản và có thể quay lại đăng nhập hoặc chọn trợ giúp.
- Account-enumeration review: không hiển thị định danh hoặc thông báo cho biết tài khoản có tồn tại hay không.
- Stateful hero review: loading giảm sắc độ và hiển thị vòng chờ; success mở rộng ánh sáng; recoverable dùng đường amber; blocking đóng cổng; offline/read-only giảm tín hiệu; confirmation hội tụ điểm đến; reduced-motion loại bỏ đường chuyển động trang trí.
- Brand/accessibility: supplied horizontal lockup trên nền sáng; back/help và CTA đạt tối thiểu 44 px; focus-visible; không tràn ngang; LARGE_TEXT không chồng lấn.
- User-language review: 40 render vượt runtime gate; không có thuật ngữ code/vận hành hoặc ID nội bộ.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `READ_ONLY`, `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Human visual approval: `PENDING`.

## Review candidate — F-004 / Device Passage / 12 applicable states / 4 viewports / v3

- Evidence: 48 PNG tại `design/screens/identity-household/F-004/`.
- Source: `prototypes/identity-household/index.html?screen=F-004&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Flutter implementation evidence: 48 PNG `__v1.png` tại
  `apps/family_mobile/test/goldens/pending/identity_household/`, render trực
  tiếp từ `PasskeyVerificationView`.
- Adaptive implementation review: một nền toàn viewport ở phone/tablet, rail
  không fix theo thiết bị; 320–1200 logical px, wide-short, LARGE_TEXT và
  REDUCED_MOTION không overflow, hành động vẫn tiếp cận được bằng cuộn.
- Visual level: production high-fidelity Trust Layer; không phải BA wireframe.
- Interaction framing: đây là màn hình chuẩn bị trước credential sheet của hệ điều hành, không mô phỏng hoặc vẽ giả system prompt.
- Information hierarchy: một CTA chính “Tiếp tục bằng khóa truy cập”, một lựa chọn “Dùng cách khác”, hai bước giải thích ngắn và đường quay lại/trợ giúp rõ.
- Trust review: không tuyên bố Passkey đã là phương thức production bắt buộc; không hiển thị provider, policy engine, fake security badge hoặc metadata Owner Decision trên UI.
- Brand: canonical mark trên nền sáng; asset không bị chỉnh sửa.
- Stateful hero review: loading dùng quỹ đạo chờ; success hội tụ; recoverable/offline dùng quỹ đạo đứt và amber; blocking/denied đổi hình học coral và giảm saturation; session-expired chuyển neutral; permission/confirmation có cấu trúc riêng; không chỉ đổi copy.
- Accessibility review: CTA 54 px; back/help tối thiểu 44 px; hướng dẫn đánh số và text, không dựa riêng vào màu; LARGE_TEXT reflow không cắt nội dung trên `360×800`; REDUCED_MOTION loại animation nhưng giữ meaning/action.
- User-language review: 48 render vượt runtime gate; “khóa truy cập (Passkey)” được giải thích ở lần xuất hiện đầu, các từ challenge/fallback/session/policy không xuất hiện trên UI.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_REQUIRED`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Human visual approval: `PENDING`.

## Review candidate — F-007 / Transparent Data Map / 11 applicable states / 4 viewports / v1

- Evidence: 44 PNG tại `design/screens/identity-household/F-007/`.
- Source: `prototypes/identity-household/index.html?screen=F-007&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Visual level: production high-fidelity Trust Layer; không phải BA wireframe hoặc ảnh AI độc lập.
- Direction: data-map hero dùng quỹ đạo, node và đường nối khoa học để cho thấy ba nguyên tắc `Mục đích rõ / Vừa đủ / Xem lại`, trong khi trọng tâm vẫn là người dùng quyết định.
- Product boundary: không hiển thị purpose taxonomy, toggle, default consent hoặc consent receipt khi `OD-043` còn mở; CTA `Xem các lựa chọn` chỉ điều hướng và chưa ghi dữ liệu.
- Trust/child-safety: copy chỉ dùng các invariant đã duyệt từ `BR-IAM-007/008`; không yêu cầu ngày sinh chính xác, ảnh hoặc giọng nói và không dùng hồ sơ trẻ cho quảng cáo hành vi.
- Stateful hero review: loading tách node và giảm sắc độ; success hội tụ/tăng teal nhưng chỉ xác nhận nội dung đã tải; recoverable/offline dùng quỹ đạo đứt amber; blocking/session expired đóng hoặc giảm tín hiệu; read-only dùng nét chấm; confirmation hội tụ; reduced-motion bỏ spark/link; large-text reflow riêng.
- Error/recovery review: mọi nhánh đều nói điều xảy ra, bước tiếp theo và việc chưa ghi lựa chọn; không tự gán Error ID khi contract chưa có.
- Brand/accessibility: supplied horizontal lockup trên nền sáng; back/help tối thiểu 44 px; CTA 50–54 px; focus-visible; `360×800` reflow giữ CTA và footnote; large-text không chồng lấn.
- User-language review: runtime gate `PASSED` trên 11 state; không có thuật ngữ code/vận hành hoặc ID nội bộ.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Fail-closed review: `EMPTY`, `PERMISSION_REQUIRED`, `PERMISSION_DENIED`, `DESTRUCTIVE_CONFIRMATION` không áp dụng và không thể tạo evidence hợp lệ.
- Human visual approval: `PENDING`.

## Review candidate — F-005 / Email Signal / 8 applicable states / 4 viewports / v3

- Evidence: 32 PNG tại `design/screens/identity-household/F-005/`.
- Source: `prototypes/identity-household/index.html?screen=F-005&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Visual level: production high-fidelity Trust Layer; không phải BA wireframe.
- Privacy review: chỉ dùng email `.test` đã che; không có OTP thật, child data, production data hoặc account-enumeration metadata.
- Input review: dùng một trường `autocomplete=one-time-code` để không tự quyết định độ dài OTP; hỗ trợ paste/autofill tốt hơn các ô rời cố định.
- Timer review: `01:48` là fixture xác định để review bố cục; không phê duyệt hoặc hard-code resend/expiry TTL.
- Interaction review: CTA “Xác minh” disabled khi mã trống; hai recovery action là đổi email và gửi lại sau timer.
- Brand/accessibility: canonical mark trên nền sáng; back/help 44 px; label gắn input; placeholder dùng Ink Soft; thông tin không dựa riêng vào màu.
- Stateful hero review: loading mở rộng tín hiệu chờ; success hội tụ và đóng thư; recoverable/offline dùng quỹ đạo đứt amber; blocking đổi sang hình học coral và giảm saturation; reduced-motion dùng bố cục tĩnh; không chỉ đổi copy.
- User-language review: 32 render vượt runtime gate; đã thay “session/rate-limit/state” bằng câu nêu rõ người dùng chưa được đăng nhập và khi nào có thể yêu cầu mã mới.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Human visual approval: `PENDING`.

## Review candidate — F-039 / Access Orbit / 14 applicable states / 4 viewports / v1

- Evidence: 56 PNG tại `design/screens/identity-household/F-039/`.
- Source: `prototypes/identity-household/index.html?screen=F-039&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Visual level: production high-fidelity Trust Layer review candidate; không phải generic metadata/wireframe hoặc ảnh AI độc lập.
- Product boundary: deterministic fixture chỉ bao phủ target không phải Owner; không hiển thị commerce/upgrade hoặc Owner demotion/transfer. Core API thực thi giới hạn và exactly-one-Owner theo OD-004..006.
- Authorization boundary: UI không cấp quyền; backend deny-by-default theo `IH_MEMBER_UPDATE`/`IH_MEMBER_REVOKE`. Command chỉ success sau membership, authorization version, audit và outbox commit.
- Information hierarchy: access-orbit summary → member identity → role/child access hoặc impact card → một CTA chính → safe exit.
- Stateful review: loading ẩn giá trị; stale/offline dùng amber và nói chưa lưu; blocking/denied/expired ẩn hoặc giảm member data; confirmation so sánh trước/sau; revoke dùng impact card riêng.
- Revocation trust review: nêu mất family content/shared child access sau xác nhận, đồng thời nói adult account và owned family data không bị xóa.
- Child safety: chỉ hiển thị count hồ sơ trẻ; không nickname, exact DOB, ảnh, giọng nói, child credential, advertising hoặc commerce.
- Brand/accessibility: supplied mark trên nền sáng; 44 px targets; focus-visible; native radio semantics; LARGE_TEXT reflow bằng cuộn dọc; REDUCED_MOTION loại animation. Token contrast đã đo: navy/white `14.96:1`, ink/white `17.34:1`, soft/white `6.12:1`, teal/white `4.99:1`, amber ink/orange `5.74:1`.
- User-language review: runtime gate `PASSED` trên 14 state; không có state/role/API/Event/Owner Decision ID hoặc thuật ngữ vận hành trên UI.
- Coverage: mọi state trừ `EMPTY`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Human visual approval: `PENDING`.

## Review candidate — F-040 / Child Access Orbit / 13 applicable states / 4 viewports / v1

- Evidence: 52 PNG BA render xác định bằng Playwright tại `design/screens/identity-household/F-040/` và 52 Flutter implementation candidates tại `apps/family_mobile/test/goldens/pending/identity_household/F-040__*__v1.png`.
- Source: BA `prototypes/identity-household/index.html?screen=F-040&state=<STATE_ID>&captureWidth=<WIDTH>`; Flutter `apps/family_mobile/lib/features/household/caregiver_child_access/`; cả hai dùng fixture tổng hợp, không dùng dữ liệu production.
- Visual level: high-fidelity Trust Layer review candidate; hình học quỹ đạo chỉ diễn đạt phạm vi truy cập, không phải điểm số, huy hiệu hoặc bảo chứng quyền từ UI.
- Information hierarchy: người được cấp quyền → giải thích tác động → ba lựa chọn hồ sơ trẻ → trạng thái tin cậy → một CTA lưu → đường quay lại an toàn.
- Authorization boundary: UI không tự cấp quyền. Released membership PATCH adapter kiểm tra version/idempotency/correlation và chỉ báo success sau response commit hợp lệ. Production route vẫn fail closed vì OpenAPI 1.1 thiếu authorized collection projection chứa toàn bộ active child summaries có thể được chọn.
- Privacy/child-safety: fixture chỉ dùng biệt danh tổng hợp, nhóm tuổi và ngôn ngữ; không có ngày sinh chính xác, ảnh, thông tin đăng nhập của trẻ, điểm số, xếp hạng, quảng cáo hoặc commerce.
- State semantics: loading không lộ lựa chọn giả; recoverable giữ lựa chọn chưa gửi; blocking/denied/expired loại bỏ thao tác ghi; offline/read-only không giả vờ đã lưu; confirmation nêu rõ hồ sơ được thêm hoặc gỡ; success nói điều gì chưa đổi.
- Brand/accessibility: canonical mark trên nền sáng; native checkbox có accessible name; target và CTA tối thiểu 44 px; focus-visible; LARGE_TEXT reflow theo cuộn dọc; REDUCED_MOTION dùng bố cục tĩnh. Contrast đã đo: ink/white `17.34:1`, navy/white `14.96:1`, soft/white `6.12:1`, dark-teal/white `4.99:1`, amber/cream `5.30:1`, error/rose `5.69:1`.
- User-language review: 60 tổ hợp state/viewport vượt runtime gate; bề mặt và accessibility name không chứa mã trạng thái, role, API, payload, telemetry, Owner Decision hoặc thuật ngữ vận hành bị cấm.
- Coverage: `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Fail-closed review: `PERMISSION_REQUIRED` và `DESTRUCTIVE_CONFIRMATION` là `NOT APPLICABLE`; renderer không phát hành PNG hoặc review candidate giả cho hai state này.
- Flutter pre-review: full-window background, content rail thích ứng, 320–1200 px reflow, 200% text, reduced motion và protected-state data hiding đã qua widget/golden test; review chi tiết tại `docs/reviews/F-040_SCREEN_REVIEW.md`.
- Human visual approval: `PENDING`.

## First-direction review candidate — F-008 / Shared Home Blueprint / DEFAULT / 390×844 / v1

- Evidence: `design/screens/identity-household/F-008/F-008__DEFAULT__390x844__v1.png`.
- Source: `prototypes/identity-household/index.html?screen=F-008&state=DEFAULT&captureWidth=390`.
- Visual level: production high-fidelity Trust Layer candidate; không phải generic wireframe hoặc ảnh AI độc lập.
- Direction: shared-home blueprint dùng một home frame trung tâm và hai member node để diễn đạt “nơi chung” mà không biến bề mặt phụ huynh thành giao diện trẻ em.
- Information hierarchy: mục đích → tên hiển thị tùy chọn → khu vực/ngôn ngữ → tác động thật → một CTA tạo.
- Product boundary: tạo đúng một Owner ban đầu; không hiển thị quota kỹ thuật, multi-owner, transfer UI, commerce hoặc upgrade path.
- Trust/child-safety: copy nói người tạo quản lý không gian trước tiên và chưa có hồ sơ trẻ/lời mời nào được tạo; không dùng role code hoặc claim authorization từ UI.
- Brand: canonical mark trên nền sáng; asset không bị crop, recolor, rotate hoặc thêm shadow.
- Accessibility: back/help và action đạt tối thiểu 44px; primary 54px; label liên kết input; placeholder không thay label; geometry trang trí được ẩn khỏi assistive technology.
- User-language review: runtime gate `PASSED`; visual renderer gate `TRUE`; không có thuật ngữ code/vận hành hoặc ID nội bộ.
- Coverage hiện tại: `DEFAULT / 390×844`; chín state áp dụng và ba viewport còn lại `NOT_STARTED` cho tới khi hướng được human review.
- Human visual approval: `PENDING`.

## Review candidate — F-041 / Device Orbit / 14 state / 4 viewport / v1

- Evidence: 56 PNG tại `design/screens/identity-household/F-041/`.
- Source: `prototypes/identity-household/index.html?screen=F-041&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Visual level: high-fidelity Trust Layer review candidate; không phải generic metadata screen, wireframe hoặc ảnh AI độc lập.
- Direction: thiết bị hiện tại là điểm neo; điện thoại, máy tính và máy tính bảng dùng geometry khác nhau; orbit chỉ diễn đạt quan hệ, không phải điểm rủi ro hoặc security badge.
- Information hierarchy: giải thích dữ liệu gần đúng → device list → state notice → một CTA chính → safe secondary action.
- Product boundary: không hiển thị recent-auth TTL, device quota, release priority, policy engine, IP, GPS chính xác, raw integrity token hoặc raw risk khi Owner Decisions còn mở.
- Permission boundary: prototype ghi `[ASSUMPTION] R-OWNER;R-COADMIN` trong Requirement; UI không hiển thị role code và backend vẫn phải deny-by-default theo ODG-013.
- State semantics: EMPTY giữ thiết bị hiện tại; SUCCESS chỉ sau committed response; OFFLINE/ERROR nói rõ chưa đổi tên hoặc đăng xuất; PERMISSION_DENIED và SESSION_EXPIRED ẩn device data; CONFIRMATION chỉ mở kiểm tra; DESTRUCTIVE_CONFIRMATION nêu thiết bị hiện tại vẫn hoạt động.
- Stateful hero review: loading dùng orbit chờ; empty/success giảm thiết bị phụ; offline/recoverable dùng đường đứt amber; denial/expired giảm tín hiệu; confirmation đưa máy tính cần kiểm tra lên trước; destructive tách thiết bị hiện tại khỏi target; reduced-motion bỏ animation.
- Brand/accessibility: canonical mark trên nền sáng; back/help tối thiểu 44 px; primary 50 px; geometry decorative `aria-hidden`; focus-visible; LARGE_TEXT reflow device row và action.
- User-language review: runtime gate `PASSED` cho visible/accessibility copy trên 14 state; “lần đăng nhập”, “khu vực gần đúng” và “đăng nhập lại” thay cho thuật ngữ nội bộ.
- Automated accessibility evidence: `prototypes/identity-household/validate-f041.cjs` xác nhận 14/14 DOM có đúng một `main`, một `h1`, tên truy cập cho control, alt logo, không trùng ID và vượt user-facing language gate.
- Automated contrast evidence: các cặp chữ chính đạt tối thiểu `4.99:1`; contrast/reflow composite vẫn chờ human reviewer xác nhận trên PNG.
- Coverage: `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `DESTRUCTIVE_CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Fail-closed review: `PERMISSION_REQUIRED` không áp dụng vì F-041 không xin quyền hệ điều hành; state này không có prototype hoặc PNG.
- Human visual approval: `PENDING`.

- Review status: `DRAFT`
- Human visual approval: `PENDING`
- Human reviewer: `UNASSIGNED`
- Render status: `21 screens / 249 applicable states / 996 PNG / READY_FOR_REVIEW`.
- Remaining work: human visual/accessibility/trust review; generic metadata page
  không được tính là prototype.
- Blocker: human reviewer và các production/deployment gate được ghi riêng theo
  từng screen; không còn thiếu dedicated renderer trong module.

## Scope

21 Identity & Household manifest canonical, 315 state rows: 249 applicable và
66 not applicable. Toàn bộ 249 state đã render thành 996 PNG trên 21 màn.
Tất cả vẫn là review candidate, chưa phải approved baseline. Generic metadata
không được dùng để lấp coverage.

## Automated/document review

- [x] Static prototype uses local deterministic fixture data.
- [x] Canonical token values are used.
- [x] Canonical vertical logo is referenced only on F-001 and on a light surface.
- [x] No AI-generated UI image is used.
- [x] No production data, fake review, badge, scarcity or urgency.
- [x] Screen IDs dùng namespace canonical `F-*`; crosswalk `FA-*` chỉ là legacy alias. F-053/F-054/F-055 đã có manifest.
- [x] Human status remains PENDING.
- [x] 996 PNG được render từ dedicated source cho 249 state trên 21 màn; manifest liệt kê đúng số file thực tế.
- [x] Requirement, manifest, gallery và traceability dùng canonical Screen ID; F-054/F-055 đã có dedicated Flutter renderer.
- [ ] Contrast measured from rendered output.
- [x] LARGE_TEXT/REDUCED_MOTION có render riêng cho mọi màn đã khai báo applicable và đã render, trừ coverage còn thiếu được manifest ghi rõ.
- [x] User-facing language gate áp dụng cho 222 rendered state; visible text và accessibility text không chứa thuật ngữ code/vận hành bị cấm.
- [x] Screen chưa có renderer riêng fail closed; generic metadata/wireframe không còn là review candidate.
- [ ] Human reviewer assigned.
- [ ] Human visual approval recorded.

## Trust review

The prototype uses Trust Layer composition: neutral canvas/surface, navy primary action, restrained teal accent, one primary CTA, clear authorization/recovery language and no gamification.

## Child-safety review

No child credential, exact DOB, photo, voice, advertising, paywall, score or ranking is represented. ChildProfile fixture uses nickname, age band and language only.

## Ethical-conversion review

No upsell or commerce CTA exists. OD-004 fixes the Caregiver limit independently of plans, so member-limit recovery does not promise an upgrade.

## Accessibility review

Source-level checks cover semantic landmarks, labelled controls, live region, 44px targets, large-text và reduced-motion classes. Render-based reflow inspection đã hoàn tất cho F-001/F-003/F-004/F-005/F-006. Đo contrast tự động và focus interaction vẫn cần thực hiện trước baseline.

## Human review record

- Reviewer: `UNASSIGNED`
- Reviewed at: —
- Evidence: —
- Approved baseline: —

<!-- SECURITY_SETTINGS_F042_F051_BEGIN -->
## Review candidate — F-042 / F-043 / F-044 / F-051 — 54 state / 4 viewport / v1

- Evidence: 216 PNG từ dedicated deterministic prototype; F-042 52, F-043 60, F-044 52, F-051 52.
- Source: `prototypes/identity-household/index.html?screen=<SCREEN_ID>&state=<STATE_ID>&captureWidth=<WIDTH>`.
- Render: Chrome Headless qua CDP, explicit viewport clip, kích thước PNG được assert.
- User-language gate: `PASSED` cho 54 state; quét visible/accessibility copy và fail closed khi có thuật ngữ nội bộ.
- Trust: một CTA chính, hậu quả và điều không đổi được nói rõ; không urgency, badge, claim hoặc upsell tự tạo.
- Accessibility source checks: focus-visible, semantic controls, 44 px targets, LARGE_TEXT và REDUCED_MOTION có render riêng.
- Child safety: không child credential, dữ liệu hồ sơ trẻ, commerce, score, ranking, autoplay hoặc nội dung tự phát.
- Open governance affecting these four screens: OD-016 for F-042, a dedicated
  family-alert taxonomy/channel decision plus contract for F-044, and
  OD-043/070 for F-051. OD-068/069 concern observability backend/sampling and
  do not authorize F-044 delivery behavior. OD-001..003, OD-065,
  ODG-007/009/013 and UC-SEC-001 dependency are resolved for baseline 1.1.
- Human visual approval: `PENDING`; reviewer `UNASSIGNED`; chưa tạo visual baseline.
<!-- SECURITY_SETTINGS_F042_F051_END -->

## Flutter implementation candidate — F-051 / TASK-IH-MOB-001

- Status: `PENDING_HUMAN_REVIEW`; không phải approved baseline.
- Source:
  `apps/family_mobile/lib/features/identity/app_settings/presentation/app_settings_screen.dart`.
- Controller:
  `apps/family_mobile/lib/features/identity/app_settings/application/app_settings_controller.dart`.
- Render harness:
  `apps/family_mobile/test/features/identity/app_settings/app_settings_golden_test.dart`.
- Evidence: 52 file `__v1.png` tại
  `apps/family_mobile/test/goldens/pending/identity_household/`, gồm 13 state áp
  dụng × `360×800`, `390×844`, `430×932`, `1024×1366`.
- Automated checks: full-window background, 839/840 responsive boundary,
  320–1200 px, short height, 200% text, reduced motion, permission isolation và
  user-language gate đều pass.
- Visual sampling: DEFAULT `390×844` và `1024×1366` không có fixed phone canvas
  hoặc side gutters; tablet dùng hai cột, mobile reflow một cột và cuộn tự
  nhiên.
- Human keyboard/switch/screen-reader review và visual comparison với 52 BA
  reference PNG vẫn `PENDING`; không tự thay BA reference hoặc approve
  baseline.

## Flutter implementation candidate — F-001 / TASK-IH-MOB-001 + TASK-MOBILE-UI-012

- Status: `PENDING_HUMAN_REVIEW`.
- Source: `apps/family_mobile/lib/features/identity/bootstrap/presentation/identity_bootstrap_screen.dart`.
- State owner: `apps/family_mobile/lib/features/identity/bootstrap/application/identity_bootstrap_controller.dart`.
- Render harness: `apps/family_mobile/test/features/identity/bootstrap/identity_bootstrap_golden_test.dart`.
- Evidence hiện hành: 40 file `__v4.png` tại `apps/family_mobile/test/goldens/pending/identity_household/`, gồm 10 state áp dụng × `360×800`, `390×844`, `430×932`, `1024×1366`; các batch `__v1.png`..`__v3.png` chỉ được giữ làm evidence đã supersede.
- Prototype v4 cũ được giữ tại
  `design/screens/_superseded/identity-household/F-001/v4/`; thư mục candidate
  hiện hành chỉ chứa 40 prototype v5 để manifest/filesystem khớp tuyệt đối.
- Design-system evidence: dùng `ApAdaptiveLayout`, `ApWindowWidthClass`,
  `ApTrustLaunchShell`, `ApTrustLaunchHeader`, `ApTrustLaunchCopy`,
  `ApTrustStatusCard`, `ApTrustLaunchActions`, `ApTrustLaunchFootnote`,
  `ApStateView<T>`, `ApLogo` và token `1.1.0`; portal stateful vẫn là component
  nghiệp vụ F-001.
- Motion evidence: state copy/status dùng `ApStateTransition`; portal dùng
  `ApMotionTransform`; cả hai lấy `ApMotionTokens.component` (`280 ms`) và
  ease-out, không loop/autoplay. Khi `MediaQuery.disableAnimations` bật, duration
  về `0 ms`; widget test xác nhận offline/error vẫn giữ nguyên nội dung và hành
  động.
- Local runner evidence: `OD-072`/`ADR-013` cho phép cùng source F-001 chạy qua
  Web development runner; build và live HTTP/Chrome smoke đã pass. Không tạo
  screenshot/baseline mới từ runner này. Windows runner source được kiểm tra,
  nhưng native build vẫn fail-closed vì chưa có Visual Studio C++ toolchain.
- Adaptive evidence: `OD-073`/`ADR-014`; widget test xác nhận full-canvas
  `1024×768`, trailing header alignment, header large-text reflow, breakpoint
  `599/600`, `839/840`, `1199/1200`, short-height side-by-side và tablet dọc
  stacked flow, không overflow.
- Accessibility evidence: widget test kiểm tra large-text 2.0, action còn truy cập được trong scroll, semantic copy, từ vựng bị cấm và touch target tối thiểu 48 px ở text scale 1.0/1.3/2.0.
- Trust evidence: một hành động chính, tối đa hai hành động phụ; offline/error nói rõ chưa có thay đổi; không urgency, upsell, badge hoặc child auth.
- Render integrity: golden review nạp binary Be Vietnam Pro Variable đã ghim từ `ap_design_system`, fail closed nếu thiếu Material Icons path và không tải font runtime.
- Visual inspection performed by Codex is advisory only: prototype v5 và
  Flutter v4 ở `1024×1366` đều phủ background toàn viewport, header theo
  adaptive rail và content/status/action giữ đúng hierarchy. Prototype
  `1024×768` xác nhận reflow hai cột. Batch vẫn chờ human review.
- Typography evidence: prototype v5 và Flutter v4 đều nạp đúng binary Be
  Vietnam Pro Variable cục bộ; không tải runtime. Human reviewer vẫn phải đánh
  giá typography và responsive composition trước baseline.
- Reviewer: `UNASSIGNED`.
- Approved baseline: chưa tạo.

## Flutter implementation candidate — F-055 / TASK-IH-MOB-003

- Status: `PENDING_HUMAN_REVIEW`.
- Contract: `OD-076` resolves `ODG-016`; OpenAPI/data/event/error/permission/
  state contract 1.2 and Core API routes are released.
- Source: `apps/family_mobile/lib/features/identity/shared_device_mode/`.
- Production boundary: strict runtime-configured Core API gateway, purpose-bound
  `SHARED_DEVICE_DISABLE` recent-auth intent and context-guarded route.
- Evidence: 56 `__v1.png` files in both
  `apps/family_mobile/test/goldens/pending/identity_household/` and
  `design/screens/identity-household/F-055/`, covering 14 applicable states ×
  `360×800`, `390×844`, `430×932`, `1024×1366`.
- Responsive evidence: widget checks cover 320–1024 px, breakpoint edges,
  tablet, one full-window background, natural scroll and 200% text.
- Trust/security evidence: confirmation is side-effect-free; retry preserves
  command identity; offline commands are not queued; exiting Parent Mode locks
  locally even if the server cannot be reached; copy exposes no internal IDs.
- Remaining deployment gates: attestation/trusted-device elevation, durable
  timeout reconciliation, atomic device-revoke linkage and signed bounded
  offline authorization.
- Human visual approval: `PENDING`; reviewer `UNASSIGNED`; approved baseline
  chưa tạo.

## Flutter implementation candidate — F-044 / TASK-IH-MOB-003

- Status: `PENDING_HUMAN_REVIEW`.
- Source: `apps/family_mobile/lib/features/identity/security_alert/`.
- Production boundary: unavailable gateway and no production route because
  family-alert projection, acknowledge permission/command, canonical
  error/event and taxonomy/channel are not released.
- Evidence: 52 file `__v1.png` tại
  `apps/family_mobile/test/goldens/pending/identity_household/`, gồm 13 state áp
  dụng × `360×800`, `390×844`, `430×932`, `1024×1366`.
- Responsive evidence: widget checks cover 320–1200 px, breakpoint edges,
  short height, tablet, full background, natural scroll and 200% text.
- Trust/security evidence: confirmation states exactly that marking seen does
  not change device access; denied/expired/blocking states hide protected data;
  telemetry excludes identifiers and precise activity details.
- Motion/typography evidence: transition uses shared motion tokens and stops
  under reduced motion; `titleLarge` now resolves the registered Be Vietnam Pro
  binary through `ap_design_system`.
- BA PNGs in `design/screens/identity-household/F-044/` remain design
  references and are not replaced by these implementation candidates.
- Reviewer: `UNASSIGNED`.
- Approved baseline: chưa tạo.

## Flutter implementation candidate — F-010 / TASK-IH-MOB-002

- Status: `PENDING_HUMAN_REVIEW`.
- Source: `apps/family_mobile/lib/features/household/child_profile_creation/`.
- Contract: released OpenAPI 1.1 nested ChildProfile create operation with
  strict HTTP `201`, idempotency and correlation validation.
- Evidence: 44 file `__v2.png` tại
  `apps/family_mobile/test/goldens/pending/identity_household/`, gồm 11 state áp
  dụng × `360×800`, `390×844`, `430×932`, `1024×1366`.
- Responsive evidence: full-window background and centered 560 px tablet rail;
  widget checks cover 320–1200 px, keyboard inset and 200% text without a fixed
  phone canvas.
- Trust/child-safety evidence: optional nickname plus required age band and
  language only; denied/expired states hide the draft; success only follows a
  validated commit; no child authentication or excess child field exists.
- Copy/motion evidence: user-language gate passes; result states explain data
  effect; reduced motion uses zero-duration transitions while retaining all
  content.
- Dedicated review: `docs/reviews/F-010_SCREEN_REVIEW.md`.
- Production route: `[OWNER DECISION REQUIRED]`; no production navigation was
  invented.
- Reviewer: `UNASSIGNED`.
- Approved baseline: chưa tạo.

## Flutter implementation candidate — F-009 / TASK-IH-MOB-002

- Status: `PENDING_HUMAN_REVIEW`.
- Source: `apps/family_mobile/lib/features/household/invite_response/`.
- Contract/security evidence: released preview/accept/decline operations;
  invite proof is header-only; command retries reuse the exact
  idempotency/correlation pair; strict response allowlists fail closed.
- Evidence: 48 file `__v1.png` tại
  `apps/family_mobile/test/goldens/pending/identity_household/`, gồm 12 state áp
  dụng × `360×800`, `390×844`, `430×932`, `1024×1366`.
- Responsive evidence: widget checks cover 320–1200 px, breakpoint edges,
  full-window tablet background, natural scroll and 200% text.
- Trust/copy evidence: terminal invitations are read-only; protected states
  hide invite data; proof and identifiers do not appear in visible or semantic
  copy. Production copy is neutral because the released projection has no
  inviter/Household display name.
- Production entry: proof-safe canonical composition remains pending; the
  development route does not place proof in the URL.
- Reviewer: `UNASSIGNED`.
- Approved baseline: chưa tạo.

## Flutter implementation candidate — F-039 / TASK-IH-MOB-002

- Status: `PENDING_HUMAN_REVIEW`.
- Source: `apps/family_mobile/lib/features/household/family_member_detail/`.
- Contract/authorization evidence: released member read/update/revoke
  operations; resource and authorization version guards; Owner/non-owner and
  Co-admin/Caregiver UI limits fail closed while Core API remains authoritative.
- Evidence: 56 file `__v1.png` tại
  `apps/family_mobile/test/goldens/pending/identity_household/`, gồm 14 state áp
  dụng × `360×800`, `390×844`, `430×932`, `1024×1366`.
- Responsive evidence: widget checks cover 320–1200 px, breakpoint edges,
  full-window tablet background, scroll reachability, 200% text and reduced
  motion. Compact role rows retain a 48 px touch target.
- Trust/copy evidence: role change and revoke have separate confirmations;
  stale/audit/offline states say the old access is unchanged; protected states
  hide member data. Production copy is neutral because the released projection
  has no adult display name.
- Production entry: canonical route remains pending; F-037 → F-039 → F-040 and
  F-053 resume are development compositions only.
- Reviewer: `UNASSIGNED`.
- Approved baseline: chưa tạo.
