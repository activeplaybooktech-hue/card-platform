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
13. Gửi visual cho human reviewer. Codex/AI Agent không được tự approve.
14. Chỉ tạo visual regression/golden baseline sau khi có human approval được ghi nhận.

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
