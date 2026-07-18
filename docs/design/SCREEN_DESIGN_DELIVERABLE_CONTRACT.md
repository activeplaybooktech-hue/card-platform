# Hợp đồng bàn giao thiết kế màn hình

## 1. Phạm vi và cơ chế kích hoạt tự động

Hợp đồng này áp dụng cho mọi màn hình hoặc trạng thái giao diện có ý nghĩa của Family App, Parent Mode, Child Play, website công khai, Commerce và Operator Console.

Khi một Functional Requirement tạo mới hoặc thay đổi hành vi có giao diện, task Requirement phải tự động đọc chuẩn Active Playbook Calm Wonder và thực hiện phần giao diện liên quan trong cùng phạm vi tài liệu. Tối thiểu phải xác định Screen Requirement, State Matrix, bằng chứng thiết kế dự kiến, accessibility, trust, human approval gate và traceability. Không được coi phần giao diện là một task tùy chọn tách rời.

Workflow nền không có giao diện không cần ảnh màn hình, nhưng phải có sơ đồ sequence, state hoặc data flow phù hợp.

Việc áp dụng hợp đồng này không cấp quyền sửa production code, tự quyết định hành vi sản phẩm, tự đóng Owner Decision hoặc tự phê duyệt visual.

## 2. Artefact bắt buộc cho mỗi màn hình

Với mỗi `SCREEN_ID`, bộ bàn giao đầy đủ gồm:

1. Functional Screen Requirement theo `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`.
2. Prototype/component chạy được:
   - Storybook/React component; hoặc
   - Flutter widget/golden-test harness; hoặc
   - static HTML prototype trong giai đoạn BA/Requirement.
3. `screen-manifest.json` hợp lệ theo `.agents/skills/active-playbook-screen-design/screen-manifest.schema.json`.
4. PNG render từ chính prototype/component cho mọi state và viewport áp dụng.
5. Accessibility review.
6. Trust review.
7. Child-safety review.
8. Ethical-conversion review.
9. Requirement nhúng hoặc liên kết đầy đủ visual evidence.
10. Visual regression/golden baseline chỉ sau khi có phê duyệt trực tiếp của human reviewer.
11. User-facing language review bao phủ cả visible text và accessibility text.

Nếu công cụ render chưa tồn tại, không tự cài package. Ghi rõ `PLAYWRIGHT_PENDING_TOOLING` hoặc blocker tương đương trong manifest/backlog; không tạo tên file ảnh giả và không tuyên bố đã có visual evidence.

### 2.1. Hợp đồng ngôn ngữ dành cho người dùng

- Metadata kỹ thuật phải tách khỏi UI. Không hiển thị `section`, `state`, `actor`, `fixture`, `token`, `Screen ID`, `backend`, `frontend`, `API`, `payload`, `telemetry`, `session`, `recovery`, `fallback`, `challenge`, `factor`, `registry`, `policy`, `scope`, `role`, state ID, Owner Decision marker hoặc ID truy vết.
- Quy tắc áp dụng cho CTA, label, placeholder, helper, error, toast, dialog, tooltip, `aria-label`, alt text và screen-reader announcement.
- Copy phải nói bằng ngôn ngữ đời thường và nêu rõ điều xảy ra, hành động tiếp theo và tác động thật. Không đổi thuật ngữ kỹ thuật sang một từ mơ hồ làm mất nghĩa nghiệp vụ.
- Thuật ngữ sản phẩm bắt buộc phải được giải thích ngay trong ngữ cảnh. Nội dung chưa được Owner quyết định phải bị chặn trong tài liệu; không đưa placeholder quyết định lên UI.
- Prototype chưa có renderer riêng phải fail closed và không đủ điều kiện render/review. Màn metadata tổng quát không phải prototype của screen.
- Bằng chứng review phải ghi kết quả quét visible/accessibility copy. Một vi phạm là blocker, kể cả khi bố cục và ảnh đã đạt.

## 3. Thứ tự source of truth

1. Functional Requirement đã được phê duyệt và Business Rules liên quan.
2. Owner Decisions/ADRs hiện hành và Permission Matrix.
3. Design tokens canonical và supplied brand assets với trạng thái nguồn được ghi nhận; raster masters hiện tại là `PROVISIONAL_RASTER_MASTERS`, không được mô tả là asset production đã phê duyệt.
4. Prototype/component chạy được.
5. Screenshot xác định được render từ prototype/component đó.
6. Visual baseline được human reviewer phê duyệt.

Ảnh UI tạo sinh độc lập chỉ được lưu dưới `concepts/` với trạng thái `CONCEPT_ONLY`. Ảnh đó không phải source of truth và không được dùng để nghiệm thu implementation.

## 4. State Matrix bắt buộc

Mỗi màn hình phải khai báo đủ đúng 15 state sau. Mỗi state phải có `APPLICABLE` hoặc `NOT APPLICABLE` và lý do cụ thể; không được bỏ dòng hoặc để lý do trống.

| State ID | Yêu cầu đánh giá |
|---|---|
| DEFAULT | Trạng thái ổn định ban đầu của màn hình. |
| LOADING | Trạng thái chờ dữ liệu hoặc lệnh hoàn tất. |
| EMPTY | Trạng thái không có dữ liệu phù hợp. |
| SUCCESS | Phản hồi sau khi thao tác hoàn tất thành công. |
| ERROR_RECOVERABLE | Lỗi có thể phục hồi tại chỗ. |
| ERROR_BLOCKING | Lỗi chặn tiếp tục và đường thoát an toàn. |
| OFFLINE | Hành vi an toàn khi mất mạng; không suy diễn rằng lệnh ghi hoạt động offline. |
| PERMISSION_REQUIRED | Giải thích đúng lúc trước khi yêu cầu quyền. |
| PERMISSION_DENIED | Hậu quả và cách phục hồi khi quyền bị từ chối. |
| SESSION_EXPIRED | Hành vi khi phiên hết hạn, bảo toàn dữ liệu an toàn nếu áp dụng. |
| READ_ONLY | Trạng thái chỉ đọc do quyền, lifecycle hoặc điều kiện hệ thống. |
| CONFIRMATION | Xác nhận có thông tin về tác động trước khi tiếp tục. |
| DESTRUCTIVE_CONFIRMATION | Xác nhận tăng cường cho hành động phá hủy/khó đảo ngược. |
| REDUCED_MOTION | Biến thể không có chuyển động không cần thiết. |
| LARGE_TEXT | Bố cục khi phóng to chữ, không cắt hoặc che nội dung. |

`DARK_MODE` không thuộc bộ 15 state bắt buộc. Chỉ đặc tả dark mode khi có brand asset nền tối đã được phê duyệt; nếu cần SVG, transparent hoặc inverse logo thì ghi `[OWNER DECISION REQUIRED]`.

## 5. Viewport chuẩn

### Mobile

- `390×844` logical px — điện thoại chính.
- `360×800` logical px — Android nhỏ.
- `430×932` logical px — điện thoại lớn.

### Tablet

- `1024×1366` logical px.

### Web/Operator

- `1440×1024` px.
- `1280×800` px.

Screenshot phải là PNG, với tên:

`<SCREEN_ID>__<STATE_ID>__<VIEWPORT>__v<NUMBER>.png`

## 6. Phương pháp tạo source và render

### Mã hóa văn bản bắt buộc

- Requirement, manifest, prototype, fixture, gallery, review và traceability phải dùng UTF-8 không BOM với LF.
- Công cụ sinh hoặc cập nhật artefact phải đọc và ghi UTF-8 tường minh; không được phụ thuộc code page mặc định của Windows PowerShell.
- Trước khi render, phải parse JSON/CSV và mở source prototype bằng runtime nhận biết UTF-8; tiếng Việt hiển thị sai hoặc có ký tự thay thế `�` là lỗi chặn render và visual approval.
- Trước khi bàn giao, phải quét các artefact đã thay đổi để phát hiện mojibake thường gặp như `áº`, `á»`, `vĂ`, `Ä‘`, `Æ°`, `â€“` và `â†’`. Kết quả khớp phải được kiểm tra theo ngữ cảnh vì một số ký tự đơn lẻ có thể là nội dung hợp lệ.

### Giai đoạn BA/Requirement

- Tạo static HTML prototype dùng token canonical và fixture tổng hợp.
- Không dùng production data hoặc network-dependent data.
- Render bằng Playwright nếu môi trường đã có.
- Nếu chưa có Playwright, giữ prototype ở trạng thái phù hợp và ghi blocker; không tự cài package.
- Chưa được coi render BA là visual baseline production.

### React/Next.js/Storybook

- Có story xác định cho từng state áp dụng.
- Dùng fixture xác định và không phụ thuộc mạng.
- Render và screenshot bằng Playwright.

### Flutter

- Có widget/golden test cho từng state áp dụng.
- Render đúng logical viewport chuẩn bằng fixture và local asset.
- Chỉ ghi nhận golden baseline sau human approval.

## 7. Visual Design Evidence

Mỗi Requirement có màn hình phải có phần `Visual Design Evidence` cho tất cả state áp dụng, không chỉ một màn hình đẹp. Khi chưa có artefact, dùng trạng thái `NOT_STARTED`, `BLOCKED_TOOLING` hoặc `PENDING_HUMAN_REVIEW`; không tạo link giả.

Mẫu bằng chứng:

```md
### <SCREEN_ID> / <STATE_ID> / <VIEWPORT>

- Requirement: `<path>`
- Prototype source: `<path hoặc NOT_STARTED>`
- Render file: `<path hoặc BLOCKED_TOOLING>`
- Render method: `<method>`
- Token version: `<version>`
- Logo asset: `<path hoặc NOT APPLICABLE>`
- Manifest: `<path>`
- Visual status: `DRAFT | REVIEW | BLOCKED_TOOLING | PENDING_HUMAN_REVIEW | APPROVED`
- Human reviewer: `<tên hoặc UNASSIGNED>`
```

## 8. EMOTIONAL AND TRUST DESIGN

Mỗi Screen Requirement phải trả lời đầy đủ:

- Desired emotional state.
- Primary perceived risk.
- Trust evidence.
- Cognitive-load budget.
- Autonomy.
- Competence.
- Relatedness.
- Delight moment.
- Ethical conversion.
- Child safety.
- Exit feeling.

Trust Layer dành cho phụ huynh, tài khoản, Household, Commerce, ownership, thiết bị, privacy và Operator Console. Wonder Layer dành cho Child Play, Scan, Card Portal, Learning Stage, Object Alive và Journey Constellation. Không trộn hai lớp mà không gắn nhãn rõ ràng.

## 9. Traceability bắt buộc

Mỗi state phải truy vết được theo chuỗi:

`Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task`

Một mắt xích chưa tồn tại phải ghi trạng thái/blocker rõ ràng, không dùng đường dẫn hoặc bằng chứng giả. Traceability phải được cập nhật đồng thời trong Requirement, manifest và ma trận traceability của chương trình.

## 10. Human visual approval gate

- AI Agent/Codex không được tự phê duyệt visual hoặc visual baseline.
- `APPROVED` chỉ hợp lệ khi có human reviewer được chỉ định, thời điểm review và bằng chứng review.
- Tạo screenshot không đồng nghĩa với phê duyệt.
- Visual regression/golden baseline chỉ được thiết lập sau human approval.
- Reviewer không được suy diễn hoặc tạo giả từ tên task.

## 11. Definition of Done cho màn hình

Màn hình chưa `DONE` nếu thiếu bất kỳ điều kiện áp dụng nào sau đây:

- Functional states và transitions khớp Requirement/Business Rules đã phê duyệt.
- Tất cả 15 state được đánh dấu cùng lý do; mọi state áp dụng đã có artefact yêu cầu.
- Render khớp source chạy được và dùng deterministic fixtures.
- Một primary action rõ ràng; không có dark pattern hoặc urgency giả.
- Không có commerce hướng tới trẻ, autoplay, infinite feed hoặc áp lực thành tích.
- Privacy, permission, giá, chu kỳ, gia hạn và hủy được giải thích đúng lúc nếu áp dụng.
- Accessibility, reduced motion và large text được xác minh.
- Error/offline/permission recovery được mô tả và kiểm thử.
- Logo và token được dùng đúng, không tạo lại hoặc đổi màu.
- Không có nội dung, review, claim hoặc trust badge bịa đặt.
- Traceability hoàn chỉnh.
- Human reviewer phê duyệt visual và baseline; Codex không tự approve.
- Visible text và accessibility text vượt user-facing language gate; không có thuật ngữ code/vận hành hoặc ID nội bộ.
