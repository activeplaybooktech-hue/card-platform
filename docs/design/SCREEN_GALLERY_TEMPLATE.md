# Thư viện màn hình Active Playbook

Thư viện này được tạo từ Screen Manifest hợp lệ. Nó là chỉ mục bằng chứng, không thay thế Functional Requirement, prototype/component hoặc quyết định phê duyệt của human reviewer.

## Metadata

- Gallery version:
- Token version:
- Generated at:
- Generated from manifests:
- Human review coordinator: `UNASSIGNED`

## Trust Layer

| Screen ID | Screen name | Module | Use Case | State | Applicability | Viewport | Requirement | Prototype source | PNG render | Manifest | Visual status | Human reviewer |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | | | `NOT_STARTED` | `UNASSIGNED` |

## Wonder Layer

| Screen ID | Screen name | Module | Use Case | State | Applicability | Viewport | Requirement | Prototype source | PNG render | Manifest | Visual status | Human reviewer |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | | | `NOT_STARTED` | `UNASSIGNED` |

## CONCEPT_ONLY

Ảnh ý tưởng độc lập, nếu được phép tạo ở task khác, chỉ xuất hiện trong phần này. Chúng không phải source of truth, screenshot implementation hoặc bằng chứng nghiệm thu.

| Concept ID | Related screen | Source | Limitation | Status |
|---|---|---|---|---|
| | | | Không dùng để nghiệm thu implementation | `CONCEPT_ONLY` |

## Quy tắc cập nhật

- Mỗi screen phải có đủ đúng 15 state trong Requirement và manifest, kể cả state `NOT APPLICABLE`.
- Gallery chỉ nhúng/link PNG thực sự render từ runnable source; không tạo link hoặc tên file giả.
- State áp dụng nhưng chưa render phải ghi `BLOCKED_TOOLING`, `NOT_STARTED` hoặc `PENDING`, cùng blocker tương ứng.
- Không trộn Parent Trust Layer và Child Wonder Layer trong cùng bảng mà không gắn nhãn.
- Dùng đúng token và logo asset được cung cấp; không vẽ lại hoặc đổi màu logo.
- Trạng thái `APPROVED` phải có human reviewer, thời điểm review và record phê duyệt trong manifest.
- Codex/AI Agent không được tự điền phê duyệt visual.
- Mỗi dòng phải truy vết theo chuỗi:
  `Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task`.
- Gallery phải được tái tạo khi manifest, source hoặc render thay đổi; screenshot cũ không được dùng để che thay đổi chưa review.
