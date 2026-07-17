# Identity & Household Visual Review

## Review candidate — F-001 / 10 applicable states / 4 viewports / v4

- Evidence: 40 PNG tại `design/screens/identity-household/F-001/`.
- Source: `prototypes/identity-household/index.html?screen=F-001&state=<STATE_ID>&captureWidth=<WIDTH>`
- Visual level: production high-fidelity; không phải BA prototype/wireframe.
- Stateful hero review: portal geometry thay đổi theo semantics—tách lớp khi loading, hội tụ khi success, đứt quỹ đạo khi offline, đóng/dim khi blocking hoặc session expired, phủ lớp chỉ xem khi read-only; không chỉ thay copy.
- Motion review: motion chỉ truyền đạt trạng thái, capture được khóa animation để deterministic; `REDUCED_MOTION` dùng bố cục tĩnh và không mất thông tin.
- Brand: canonical vertical lockup, không chỉnh sửa asset.
- Trust review: không hiển thị metadata kỹ thuật, fake badge, urgency, upsell hoặc child auth.
- Accessibility review: text không dùng màu làm tín hiệu duy nhất; CTA 54 px; hierarchy và contrast theo Trust Layer.
- User-language review: 40 render vượt runtime gate cho visible/accessibility copy; “phiên/session”, state ID và metadata kỹ thuật không xuất hiện trên UI.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `SESSION_EXPIRED`, `READ_ONLY`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Human visual approval: `PENDING`.

## Review candidate — F-003 / Spatial Identity / 8 applicable states / 4 viewports / v4

- Evidence: 32 PNG tại `design/screens/identity-household/F-003/`.
- Source: `prototypes/identity-household/index.html?screen=F-003&state=<STATE_ID>&variant=spatial&captureWidth=<WIDTH>`.
- Visual level: production high-fidelity Trust Layer; không phải BA prototype/wireframe.
- Direction decision: tiếp tục phương án Spatial Identity theo phản hồi của Product Owner; các phương án so sánh không phải evidence và đã được loại khỏi delivery set.
- Content review: đã loại câu vận hành nội bộ về cấu trúc tài khoản/hồ sơ trẻ khỏi màn hình; chỉ giữ nội dung cần cho tác vụ đăng nhập.
- Stateful hero review: thẻ định danh tách/hội tụ/giảm sắc độ hoặc đổi tín hiệu theo semantics của state; không chỉ đổi copy.
- Account-enumeration review: SUCCESS không xác nhận email đã đăng ký hay chưa.
- Brand: canonical horizontal lockup trên nền sáng; asset không bị chỉnh sửa.
- Accessibility review: CTA tối thiểu 54 px, thông báo không dựa riêng vào màu, LARGE_TEXT reflow không cắt nội dung, REDUCED_MOTION giữ nguyên meaning/action.
- User-language review: 32 render vượt runtime gate; thông báo chống dò tìm tài khoản được viết bằng câu người dùng có thể hiểu trực tiếp.
- Coverage: `DEFAULT`, `LOADING`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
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

- Evidence: 52 PNG render xác định bằng Playwright tại `design/screens/identity-household/F-040/`.
- Source: `prototypes/identity-household/index.html?screen=F-040&state=<STATE_ID>&captureWidth=<WIDTH>` với fixture tổng hợp, không dùng dữ liệu production hoặc network.
- Visual level: high-fidelity Trust Layer review candidate; hình học quỹ đạo chỉ diễn đạt phạm vi truy cập, không phải điểm số, huy hiệu hoặc bảo chứng quyền từ UI.
- Information hierarchy: người được cấp quyền → giải thích tác động → ba lựa chọn hồ sơ trẻ → trạng thái tin cậy → một CTA lưu → đường quay lại an toàn.
- Authorization boundary: UI không tự cấp quyền. Server phải deny-by-default, kiểm tra quyền quản trị Household và ghi thay đổi cùng audit/outbox trước khi trả success; `ODG-009`, `ODG-013` và khoảng trống `INVALID_SCOPE` vẫn là blocker.
- Privacy/child-safety: fixture chỉ dùng biệt danh tổng hợp, nhóm tuổi và ngôn ngữ; không có ngày sinh chính xác, ảnh, thông tin đăng nhập của trẻ, điểm số, xếp hạng, quảng cáo hoặc commerce.
- State semantics: loading không lộ lựa chọn giả; recoverable giữ lựa chọn chưa gửi; blocking/denied/expired loại bỏ thao tác ghi; offline/read-only không giả vờ đã lưu; confirmation nêu rõ hồ sơ được thêm hoặc gỡ; success nói điều gì chưa đổi.
- Brand/accessibility: canonical mark trên nền sáng; native checkbox có accessible name; target và CTA tối thiểu 44 px; focus-visible; LARGE_TEXT reflow theo cuộn dọc; REDUCED_MOTION dùng bố cục tĩnh. Contrast đã đo: ink/white `17.34:1`, navy/white `14.96:1`, soft/white `6.12:1`, dark-teal/white `4.99:1`, amber/cream `5.30:1`, error/rose `5.69:1`.
- User-language review: 60 tổ hợp state/viewport vượt runtime gate; bề mặt và accessibility name không chứa mã trạng thái, role, API, payload, telemetry, Owner Decision hoặc thuật ngữ vận hành bị cấm.
- Coverage: `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`; mỗi state có `360×800`, `390×844`, `430×932`, `1024×1366`.
- Fail-closed review: `PERMISSION_REQUIRED` và `DESTRUCTIVE_CONFIRMATION` là `NOT APPLICABLE`; renderer không phát hành PNG hoặc review candidate giả cho hai state này.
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
- Render status: `F-001 40 PNG + F-003 32 PNG + F-004 48 PNG + F-005 32 PNG + F-006 40 PNG + F-007 44 PNG + F-008 1 PNG + F-039 56 PNG = 293 PNG / READY_FOR_REVIEW`
- Remaining work: F-008 còn chín state áp dụng và ba viewport ngoài candidate; `13 screen NOT_STARTED`; generic metadata page không được tính là prototype.
- Blocker: Owner Decisions liên quan auth/Screen ID, dedicated renderer cho các màn còn lại và human visual review.

## Scope

21 Identity & Household manifest canonical, 315 state rows: 249 applicable và 66 not applicable. Có 201 state đã render thành 801 PNG trên 18 màn; F-008 mới có first-direction candidate, còn F-053/F-054/F-055 có manifest nhưng chưa có renderer/PNG. Generic metadata không được dùng để lấp coverage.

## Automated/document review

- [x] Static prototype uses local deterministic fixture data.
- [x] Canonical token values are used.
- [x] Canonical vertical logo is referenced only on F-001 and on a light surface.
- [x] No AI-generated UI image is used.
- [x] No production data, fake review, badge, scarcity or urgency.
- [x] Screen IDs dùng namespace canonical `F-*`; crosswalk `FA-*` chỉ là legacy alias. F-053/F-054/F-055 đã có manifest.
- [x] Human status remains PENDING.
- [x] 801 PNG được render từ prototype cho 201 state trên 18 màn; manifest liệt kê đúng số file thực tế.
- [x] Requirement, manifest, gallery và traceability dùng canonical Screen ID; gallery inventory nêu rõ ba màn 0 PNG.
- [ ] Contrast measured from rendered output.
- [x] LARGE_TEXT/REDUCED_MOTION có render riêng cho mọi màn đã khai báo applicable và đã render, trừ coverage còn thiếu được manifest ghi rõ.
- [x] User-facing language gate áp dụng cho 201 rendered state; visible text và accessibility text không chứa thuật ngữ code/vận hành bị cấm.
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
- Open governance affecting these four screens: OD-016 for F-042, OD-068/069 for F-044 and OD-043/070 for F-051. OD-001..003, OD-065, ODG-007/009/013 and UC-SEC-001 dependency are resolved for baseline 1.1.
- Human visual approval: `PENDING`; reviewer `UNASSIGNED`; chưa tạo visual baseline.
<!-- SECURITY_SETTINGS_F042_F051_END -->
