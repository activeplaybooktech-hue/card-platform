---
name: active-playbook-screen-design
description: Tự động tạo và kiểm tra Screen Requirement, prototype/component, render xác định, manifest, accessibility, trust và visual acceptance evidence theo Active Playbook Calm Wonder khi Functional Requirement có giao diện.
---

# Active Playbook Screen Design Skill

## Trigger bắt buộc

Tự động dùng skill này khi task Functional Requirement tạo mới hoặc thay đổi bất kỳ nội dung nào sau đây:

- màn hình Family App, Parent Mode hoặc Child Play;
- màn hình Operator Console;
- website công khai, product page, cart, checkout hoặc Commerce;
- dialog, bottom sheet, permission prompt hoặc trạng thái có ý nghĩa;
- hành vi có tác động tới nội dung, CTA, authorization, dữ liệu, error, telemetry hoặc transition trên màn hình.

Khi triển khai Functional Requirement có giao diện, không chờ một yêu cầu UI/UX riêng: phải thực hiện phần giao diện liên quan trong cùng phạm vi tài liệu theo hợp đồng này. Chỉ làm các screen/use case nằm trong phạm vi đã được phê duyệt; không tự thêm hành vi sản phẩm, Screen ID canonical hoặc Owner Decision.

## Nguồn bắt buộc phải đọc

1. Root `AGENTS.md` và `docs/requirements/AGENTS.md`.
2. Functional Requirement/Use Case đang thực hiện.
3. Business Rules Catalogue.
4. Screen/State Catalogue và Error Catalogue.
5. Role Catalogue và Permission Matrix.
6. Owner Decision Register và ADRs hiện hành.
7. `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`.
8. `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`.
9. `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`.
10. `design/tokens/active-playbook.tokens.json` và brand assets được cung cấp.

Mâu thuẫn giữa `F-*`, `FA-*` và `SCREEN-*` phải giữ trạng thái `PROVISIONAL_PENDING_ODG_009`; việc schema chấp nhận các pattern này không xác lập source nào là canonical.

## Workflow

1. Ánh xạ `Use Case → Business Rule → Screen` và xác nhận actor, module, permission, error, event và Owner Decision.
2. Tạo/cập nhật Screen Requirement từ `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`, đủ 20 nội dung bắt buộc.
3. Chọn plane `PARENT`, `CHILD_PLAY`, `OPERATOR`, `COMMERCE` hoặc `PUBLIC_WEB`; gắn Trust Layer/Wonder Layer đúng phạm vi.
4. Khai báo đủ đúng 15 state; mỗi state là `APPLICABLE` hoặc `NOT APPLICABLE` và có lý do.
5. Hoàn thành `EMOTIONAL AND TRUST DESIGN`, accessibility, trust, child-safety và ethical-conversion requirements.
6. Tạo source chạy được theo giai đoạn:
   - static HTML trong BA/Requirement;
   - Storybook/React cho web;
   - Flutter widget/golden harness cho mobile.
7. Chỉ dùng deterministic fixture và local asset; không dùng production data hoặc dữ liệu phụ thuộc mạng.
8. Render viewport chuẩn nếu tooling đã có. Nếu chưa có Playwright/tooling, không cài package; ghi `PLAYWRIGHT_PENDING_TOOLING` hoặc blocker thực tế.
9. Tạo `screen-manifest.json` và validate bằng `.agents/skills/active-playbook-screen-design/screen-manifest.schema.json`.
10. Nhúng/link mọi render thực sự tồn tại vào Requirement và Screen Gallery; không tạo đường dẫn ảnh giả.
11. Hoàn tất chuỗi traceability:
    `Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task`.
12. Chạy checklist tại `.agents/skills/active-playbook-screen-design/screen-review-checklist.md` và `templates/Screen_Review_Checklist.csv`.
13. Chạy user-facing language gate trên text nhìn thấy và accessibility text; có thuật ngữ nội bộ thì dừng render/review và sửa copy.
14. Gửi visual cho human reviewer. Codex/AI Agent không được tự approve.
15. Chỉ tạo visual regression/golden baseline sau khi có human approval được ghi nhận.

### Responsive/adaptive gate bắt buộc

- Requirement phải mô tả hành vi theo **kích thước cửa sổ khả dụng**, không theo
  tên thiết bị, hệ điều hành hoặc portrait/landscape. Dùng các lớp compact
  `<600`, medium `600–839`, expanded `840–1199`, large `>=1200` logical pixel.
- Tách `viewport shell` khỏi `content rail`: background/gradient/safe-area phủ
  toàn viewport; max-width chỉ giới hạn nội dung cần đọc, form, status hoặc CTA.
  Cấm đặt toàn bộ page surface vào một phone canvas cố định giữa tablet.
- Header, hero và action area phải dùng grid/flex/constraint, padding token và
  reflow; không dùng tọa độ tuyệt đối theo một viewport. Decorative art có thể
  có kích thước hữu hạn nhưng không được quyết định vị trí của nội dung chính.
- Màn hình ngắn/resizable phải cuộn hoặc đổi composition theo width + height
  khả dụng, giữ nguyên DOM/semantic/focus order. Không dùng orientation query
  làm điều kiện hành vi.
- Trước render phải kiểm tra ít nhất các cạnh breakpoint `599/600`, `839/840`,
  một tablet dọc `1024×1366`, một cửa sổ ngắn, LARGE_TEXT và REDUCED_MOTION.
  Screenshot review phải xem cả bốn mép/corner để phát hiện seam, gutter hoặc
  pillarbox ngoài ý muốn.
- Nếu prototype và implementation cùng sao chép một lỗi responsive, sửa
  runnable prototype/Requirement trước, tạo candidate version mới và giữ batch
  cũ để truy vết. Không gọi ảnh cũ là source hợp lệ chỉ vì implementation khớp.

### UTF-8 gate bắt buộc

- Đọc và ghi mọi Requirement, JSON manifest, CSV traceability, HTML/CSS/JS prototype và review evidence bằng UTF-8 tường minh; file mới dùng UTF-8 không BOM và LF.
- Trên Windows PowerShell, không dùng encoding mặc định để đọc rồi ghi lại nội dung tiếng Việt. Nếu dùng cmdlet nội dung/CSV, phải chọn cơ chế UTF-8 xác định và kiểm tra byte đầu ra.
- Trước render và trước bàn giao, parse file bằng runtime UTF-8 strict, kiểm tra một mẫu tiếng Việt có dấu và quét các chuỗi mojibake đã định nghĩa trong script kiểm tra (bao gồm replacement character `U+FFFD`). Có mojibake hoặc replacement character thì dừng render/approval và sửa source trước.

### User-facing language gate bắt buộc

- Phân biệt rõ technical metadata với microcopy. Chỉ quét trên bề mặt người dùng: text node, CTA, label, placeholder, helper, error, toast, dialog, tooltip, `aria-label`, alt text và screen-reader announcement.
- Chặn các thuật ngữ code/vận hành: `section`, `state`, `actor`, `fixture`, `token`, `Screen ID`, `backend`, `frontend`, `API`, `payload`, `telemetry`, `session`, `recovery`, `fallback`, `challenge`, `factor`, `registry`, `policy`, `scope`, `role`, state ID, Owner Decision marker và ID truy vết.
- Không chặn các từ nằm trong Requirement, manifest, traceability, DOM class/data attribute hoặc code identifier nếu chúng không được người dùng hoặc assistive technology đọc.
- Copy đạt khi người dùng hiểu ngay điều gì xảy ra, việc cần làm và điều gì chưa thay đổi. Ưu tiên “không có kết nối mạng”, “đăng nhập lại”, “cách khác để tiếp tục”, “quyền của bạn”, “những hồ sơ bạn được xem”, “mã xác minh”.
- Thuật ngữ sản phẩm bắt buộc như Passkey chỉ được giữ khi Requirement cho phép và có lời giải thích tiếng Việt trong lần xuất hiện đầu.
- Không đưa `[OWNER DECISION REQUIRED]`, `PROVISIONAL_PENDING_*`, `OD-*`, `ODG-*`, `BR-*`, `API-*`, `EVT-*`, role code hoặc fixture marker lên UI. Giữ chúng trong artefact nội bộ và block screen nếu thiếu quyết định.
- Prototype chưa có renderer riêng phải fail closed; không dùng generic metadata/wireframe làm review candidate.

## Artefact tối thiểu cho một screen hoàn chỉnh

- Functional Screen Requirement.
- Prototype/component chạy được.
- `screen-manifest.json` hợp lệ.
- PNG render từ source cho mọi state/viewport áp dụng.
- Accessibility review.
- Trust review.
- Child-safety review.
- Ethical-conversion review.
- Visual evidence trong Requirement/Gallery.
- Human visual approval record.
- Traceability hoàn chỉnh.

Trong task chỉ tích hợp chuẩn/template hoặc lập backlog, không tạo prototype/screenshot ngoài phạm vi đã duyệt. Ghi `NOT_STARTED`, `BLOCKED_TOOLING` hoặc `PENDING_HUMAN_REVIEW` trung thực.

## Stop conditions

Dừng phần bị ảnh hưởng và ghi `[OWNER DECISION REQUIRED]` khi:

- giá, chu kỳ, gia hạn, hủy, ownership hoặc entitlement chưa được phê duyệt;
- camera/microphone hoặc xử lý dữ liệu chưa được quyết định kỹ thuật;
- copy tạo claim chưa được xác minh;
- cần SVG, transparent hoặc inverse logo nhưng chưa có asset được phê duyệt;
- cần quyết định commerce hướng tới trẻ;
- thiết kế xung đột security, privacy, accessibility hoặc business rule;
- Screen Catalogue/ID authority ảnh hưởng tới output và `ODG-009` chưa được giải quyết.

## Prohibited

- Dùng ảnh UI tạo sinh độc lập làm source of truth hoặc acceptance evidence.
- Vẽ lại, đổi màu, cắt, xoay, bóp méo hoặc thêm hiệu ứng cho logo.
- Tạo fake content, production data, review, testimonial, urgency, scarcity, trust badge, security badge hoặc privacy claim.
- Bỏ state, reason, error, offline, permission hoặc accessibility state.
- Tuyên bố screenshot đã render khi source/file không tồn tại.
- Dùng frontend visibility thay cho backend authorization.
- Tự thay đổi Business Rule, Owner Decision hoặc trạng thái phê duyệt.
- Tự đánh dấu visual/baseline `APPROVED` hoặc tự điền human reviewer.
- Cài package, gọi Internet hoặc AI image/video provider nếu task không cho phép.
- Sửa production code, migration hoặc RLS trong BA/documentation task.
- Đưa thuật ngữ code/vận hành, state/role ID, fixture, token hoặc Owner Decision marker lên UI/accessibility text.
