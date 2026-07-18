# Requirement Authoring Rules

## Scope

Các task chạy trong thư mục này là BA/documentation tasks.

Chỉ được sửa:

- docs/requirements/**
- docs/decisions/**
- docs/traceability/**
- docs/reviews/**
- tests/acceptance/**

Khi Functional Requirement có UI, phạm vi BA/documentation tự động được mở rộng cho artefact của chính màn hình đó tại:

- `docs/design/**` — Screen Requirement, static HTML prototype BA, fixture tổng hợp, manifest, render thực tế, gallery và visual backlog;
- `docs/traceability/**` — traceability màn hình/state/bằng chứng;
- `tests/acceptance/**` — acceptance/Gherkin liên quan.

`design/brand/**`, `design/tokens/**`, `.agents/skills/active-playbook-screen-design/**` và `templates/**` mặc định là nguồn chỉ đọc trong task viết requirement. Chỉ được sửa các nguồn này khi task phê duyệt rõ việc tích hợp hoặc bảo trì chuẩn UI/UX. Ngoại lệ BA/UI không cấp quyền sửa production component hoặc mở rộng sang các đường dẫn bị cấm bên dưới.

Không được sửa:

- apps/**
- services/**
- workers/**
- supabase/migrations/**
- infrastructure/**
- production source code

## Mandatory rules

1. Final Pack là nguồn đầu vào hiện hành.
2. Không tự quyết định thay Product Owner.
3. Vấn đề chưa chốt phải ghi `[OWNER DECISION REQUIRED]`.
4. Giả định tạm thời phải ghi `[ASSUMPTION]`.
5. Không hard-code theo ví dụ CHÓ + NHẢY.
6. Hệ thống phải hỗ trợ đa chủ đề và đa loại tri thức.
7. Mỗi người lớn có tài khoản riêng.
8. Trẻ không phải Auth User.
9. Public Card ID không cấp ownership.
10. AI Agent không được approve hoặc publish.
11. Không tạo nội dung AI trong phiên chơi của trẻ.
12. Không autoplay.
13. SCREEN_HANDOFF là trạng thái bắt buộc.
14. Mỗi requirement phải kiểm thử được.
15. Mỗi requirement phải có traceability.
16. Không chỉ viết happy path.
17. Authorization phải được thực thi ở backend.
18. Không được tự thay đổi quyết định đã được đánh dấu APPROVED.

## Active Playbook Calm Wonder UI/UX

Khi một Functional Requirement có màn hình hoặc trạng thái cho người dùng/người vận hành, task requirement **tự động** bao gồm việc đọc và tạo/cập nhật bộ deliverable giao diện liên quan. Không chờ người giao task nhắc lại. Trước khi làm phải đọc:

- `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`;
- `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`;
- `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`;
- `.agents/skills/active-playbook-screen-design/SKILL.md`;
- `design/tokens/active-playbook.tokens.json`;
- `design/brand/README.md`;
- Functional Requirement, Business Rule, Permission/State/Error Catalogue, Owner Decision và traceability áp dụng.

Nghĩa vụ UI/UX này không cho phép sửa `apps/**`, production component, service, contract, migration, RLS hoặc hạ tầng nếu task không cấp quyền riêng. Chỉ tạo/cập nhật artefact requirement, design documentation, prototype/evidence BA và acceptance tại các đường dẫn được root `AGENTS.md`, task và backlog cho phép. Phải qua plan-only gate trước khi tạo hoặc sửa màn hình.

### Lớp trải nghiệm

- **Trust Layer**: phụ huynh, tài khoản, Household, commerce, ownership, device, privacy và Operator Console. Phải sạch, rõ, chính xác, minh bạch, tiết chế màu; không dark pattern, khẩn cấp giả, claim/badge/review giả. Giá, chu kỳ, gia hạn, hủy và dữ liệu chỉ được trình bày theo hành vi đã duyệt.
- **Wonder Layer**: Child Play, Scan, Card Portal, Learning Stage, Object Alive và Journey Constellation. Phải có lựa chọn phù hợp, một hành động chính và điểm dừng tự nhiên; không quảng cáo, paywall trong Play Mode, streak gây áp lực, leaderboard, autoplay, infinite feed hoặc phản hồi gây xấu hổ. `SCREEN_HANDOFF` bắt buộc.

Định hướng cảm xúc là 70% bình tĩnh, 20% rõ ràng, 8% tò mò và 2% kỳ diệu. Không dùng tỷ lệ này thay cho kiểm chứng với người dùng mục tiêu.

### Ngôn ngữ hiển thị cho người dùng

- Tách tuyệt đối metadata kỹ thuật khỏi microcopy. `Screen ID`, state ID, actor/role code, Business Rule/API/Event ID, Owner Decision, fixture, token, backend/frontend, payload, policy, registry, telemetry, session, recovery, fallback, challenge, factor và scope chỉ thuộc Requirement/manifest/traceability, không thuộc UI.
- Quy tắc áp dụng cho cả text nhìn thấy và accessibility text: CTA, label, placeholder, helper, error, toast, dialog, `aria-label`, alt text và screen-reader announcement.
- Copy phải giúp người dùng trả lời ngay ba câu: chuyện gì vừa xảy ra; tôi nên làm gì tiếp theo; dữ liệu/quyền của tôi đã thay đổi hay chưa.
- Ưu tiên cách gọi đời thường: “không có kết nối mạng”, “đăng nhập lại”, “cách khác để tiếp tục”, “những hồ sơ bạn được xem”, “mã xác minh”. Không dùng từ tiếng Anh/nội bộ khi có cách nói tiếng Việt rõ hơn.
- Thuật ngữ sản phẩm bắt buộc phải được giải thích ngay lần đầu. Nếu copy phụ thuộc Owner Decision chưa chốt, giữ blocker trong tài liệu và không đưa marker/ID quyết định lên UI.
- Prototype chưa có renderer riêng phải fail closed; không được hiển thị màn metadata tổng quát rồi dùng nó làm visual review candidate.
- User-facing language review là blocker trước render và human visual review.

### 20 nội dung bắt buộc cho mỗi màn hình

1. Screen ID.
2. Mục đích màn hình.
3. Actor.
4. Điểm vào.
5. Điểm thoát.
6. Primary CTA.
7. Hành động phụ.
8. Authorization tại backend.
9. Dữ liệu đọc/ghi.
10. Business Rule.
11. Ánh xạ lỗi.
12. Telemetry.
13. Quy tắc responsive.
14. Component inventory.
15. State Matrix.
16. `## EMOTIONAL AND TRUST DESIGN`.
17. Visual Design Evidence.
18. Acceptance accessibility.
19. Phê duyệt trực quan bởi con người.
20. Traceability.

### State bắt buộc đánh giá

Mỗi màn hình phải có đủ 15 state sau và đánh dấu chính xác `APPLICABLE` hoặc `NOT APPLICABLE` kèm lý do:

- `DEFAULT`;
- `LOADING`;
- `EMPTY`;
- `SUCCESS`;
- `ERROR_RECOVERABLE`;
- `ERROR_BLOCKING`;
- `OFFLINE`;
- `PERMISSION_REQUIRED`;
- `PERMISSION_DENIED`;
- `SESSION_EXPIRED`;
- `READ_ONLY`;
- `CONFIRMATION`;
- `DESTRUCTIVE_CONFIRMATION`;
- `REDUCED_MOTION`;
- `LARGE_TEXT`.

### Source, render và phê duyệt

Thứ tự source of truth là: Functional Requirement đã duyệt → Business Rule và quyết định đã duyệt → token/brand asset canonical → prototype/component chạy được → screenshot render xác định từ source → human-approved visual baseline.

- BA phase dùng static HTML, token thật và fixture tổng hợp; chỉ dùng Playwright nếu đã có. Không tự cài package.
- Mỗi màn hình cần Functional Screen Requirement, source chạy được, `screen-manifest.json`, PNG của mọi state áp dụng, ảnh nhúng trong requirement, review accessibility/trust/child-safety/ethical-conversion và traceability.
- Ảnh UI tạo sinh độc lập không phải source of truth. Concept được cho phép phải ghi `CONCEPT_ONLY` và không được dùng để nghiệm thu.
- Không tự vẽ lại hoặc biến đổi logo. Nhu cầu SVG, nền trong hoặc bản đảo màu phải ghi `[OWNER DECISION REQUIRED]`.
- Không tự tạo giá, dữ liệu thật, review, trust badge, scarcity hoặc privacy claim.
- AI Agent không được tự ghi visual `APPROVED`, tự tạo người duyệt hoặc tạo visual regression/golden baseline trước human review.
- Chuỗi truy vết bắt buộc: `Use Case -> Business Rule -> Screen -> State -> Prototype/component -> Screenshot PNG -> Acceptance Test -> Codex implementation task -> Human visual approval`.
- Workflow nền không có UI phải có sequence/state/data-flow hoặc operational diagram được truy vết.

## Required use-case contents

Mỗi Use Case phải có:

- metadata;
- actors;
- trigger;
- preconditions;
- postconditions;
- main flow;
- alternative flows;
- exception flows;
- business rules;
- permissions;
- UI states;
- screen requirement, prototype/component, manifest và visual evidence khi có UI;
- `EMOTIONAL AND TRUST DESIGN` khi có UI;
- accessibility, trust, child-safety, ethical-conversion và human visual approval gate khi có UI;
- validations;
- data changes;
- transaction boundary;
- idempotency;
- concurrency;
- API mapping;
- events;
- errors;
- audit;
- telemetry;
- NFR;
- Gherkin acceptance;
- traceability;
- owner decisions;
- Definition of Ready;
- Definition of Done.
