# Codex Master Prompt — Functional Requirement và bằng chứng thiết kế UI

Bạn đang làm việc với hệ thống Active Playbook.

Đây là BA/UI documentation task trừ khi task cho phép implementation một cách rõ ràng.

Mọi Functional Requirement có màn hình, dialog, bottom sheet hoặc trạng thái giao diện mặc nhiên phải bao gồm đặc tả và bằng chứng thiết kế liên quan. Không chờ một task UI riêng để bổ sung Screen Requirement, state coverage, visual evidence, accessibility và traceability; tuy nhiên không được viết code production nếu task không cho phép.

## Tài liệu bắt buộc phải đọc

1. `AGENTS.md`.
2. UI/UX rules đã hợp nhất trong root `AGENTS.md`.
3. `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`.
4. `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`.
5. `.agents/skills/active-playbook-screen-design/SKILL.md`.
6. Functional Requirement, Business Rules, State Matrix, Error Catalogue, Permission Matrix, Owner Decision Register và traceability liên quan.

## Đầu ra bắt buộc cho mỗi màn hình hướng tới người dùng/operator

- Functional Screen Requirement chi tiết.
- Phần `EMOTIONAL AND TRUST DESIGN`.
- State Matrix hoàn chỉnh, trong đó mỗi state được đánh dấu `APPLICABLE` hoặc `NOT APPLICABLE` kèm lý do: `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_REQUIRED`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `DESTRUCTIVE_CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`.
- Prototype/component chạy được với fixture xác định.
- PNG xác định được render từ chính prototype/component cho mọi state và viewport áp dụng.
- `screen-manifest.json` hợp lệ.
- Ảnh được nhúng trong Requirement với Screen ID và State ID.
- Accessibility, trust, child-safety và ethical-conversion review.
- Screen gallery và traceability được cập nhật.
- Traceability: Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task.
- Human visual approval gate; AI Agent không được tự approve visual hoặc regression baseline.

## Hướng thiết kế

Áp dụng Active Playbook Calm Wonder:

- Trust Layer cho phụ huynh và operator.
- Wonder Layer cho Child Play.
- 70% bình tĩnh, 20% rõ ràng, 8% tò mò, 2% kỳ diệu.
- Một hành động chính.
- Không dark pattern.
- Không thương mại hướng tới trẻ.
- Không autoplay hoặc infinite feed.
- Dùng đúng các file logo đã được cung cấp.
- Dùng canonical tokens.
- Không tự tạo text mang tính claim, giá, review, security/trust badge hoặc product data.

## Quy tắc hình ảnh

Ảnh màn hình cuối cùng phải được render từ runnable screen source.

Không tạo một “ảnh UI đẹp” độc lập rồi triển khai khác với ảnh đó. Visual concept do AI tạo phải được gắn `CONCEPT_ONLY`, để ngoài acceptance documentation và không được dùng làm source of truth.

## Plan-only gate cho công việc màn hình

Trước khi tạo hoặc thay đổi implementation/evidence của màn hình, phải trình bày:

1. Màn hình và state sẽ tạo/thay đổi.
2. Owner Decision hoặc dữ liệu còn thiếu.
3. Source files và output files.
4. Phương pháp render.
5. Viewport.
6. Accessibility checks.
7. Visual review plan.

Dừng chờ phê duyệt nếu task yêu cầu plan gate. Việc phê duyệt kế hoạch không đồng nghĩa visual đã được phê duyệt.
