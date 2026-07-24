# AGENTS.md - Production Platform Rules

## Mission
Implement the approved production baseline for the Dynamic Phygital Knowledge Card Platform. Do not invent product behavior. Contracts, migrations, ADRs and approved task briefs are authoritative.

## Repository layout
- `apps/family_mobile`: Flutter family application.
- `apps/operator_web`: Next.js operator console.
- `apps/public_web`: Next.js public technical shell.
- `services/core_api`: NestJS/Fastify modular monolith.
- `workers/workflow_worker`: Temporal smoke worker.
- `workers/media_worker`, `workers/audio_worker`, `workers/prepress_worker`: provider-free worker shells.
- `temporal`: durable smoke workflow and fake activity.
- `packages/ts/contracts`: generated OpenAPI/JSON Schema types.
- `packages/ts`: shared TypeScript contracts, ports, UI, tokens and telemetry.
- `packages/dart`: shared Dart/Flutter foundation packages.
- `supabase`: migrations, policies, seeds and tests.
- `infrastructure/terraform`: cloud resources.
- `docs/adr`: architecture decisions.
- `tasks`: approved Codex task briefs.

## Non-negotiable constraints
1. No runtime generative AI/media in child sessions.
2. No agent can approve or publish content, release or manufacturing order.
3. No child authentication account. Child profiles are dependent and minimal.
4. No camera-frame persistence by default.
5. No direct provider calls from mobile/web clients.
6. No business-critical direct PostgREST writes; use Core API. RLS remains enabled as defense-in-depth.
7. Do not disable RLS, constraints, signature verification or approval gates to make tests pass.
8. Do not update released masters/assets in place. Create a new version.
9. Public QR/Data Matrix identifiers never grant ownership; private activation is separate.
10. Owned digital core survives subscription expiration.
11. Every POST command uses idempotency and correlation IDs.
12. Every long-running workflow is retryable, idempotent and observable.
13. Every production asset has checksum, provenance, immutable storage path and release mapping.
14. Do not hard-code model/provider IDs in domain logic; use registry and gateway.
15. Do not place secrets in source, database rows, test fixtures or logs.
16. Synthetic data only in seeds and tests.
17. All architecture changes require a new/updated ADR.
18. All contract changes require versioning and compatibility analysis.
19. No autoplay; `SCREEN_HANDOFF` is mandatory after dynamic content.
20. No child score, ranking, diagnosis or “wrong answer” state.

## DEPENDENCY AND COST POLICY

1. Không được cài dependency, SDK hoặc cloud service
   nếu chưa xác định:
   - license;
   - phí runtime;
   - phí export;
   - phí theo seat;
   - phí theo MAU;
   - phí theo request;
   - phí theo storage/egress;
   - giới hạn free tier.

2. Mọi dependency phải ghi:
   - `FREE_OPEN_SOURCE`;
   - `FREE_WITH_LIMITS`;
   - `PAID_OPTIONAL`;
   - `PAID_REQUIRED`;
   - `SPIKE_REQUIRED`.

3. Không được:
   - tạo tài khoản dịch vụ trả phí;
   - bắt đầu trial;
   - nhập thẻ thanh toán;
   - bật auto-upgrade;
   - dùng paid API;
   - vượt free-tier quota;
   nếu chưa có Owner Approval.

4. Rive:
   - runtime MIT;
   - editor/export production có thể cần paid plan;
   - không mua hoặc export production trước Owner Approval.

5. Widgetbook:
   - dùng OSS/local mặc định;
   - không kết nối Widgetbook Cloud trước Owner Approval.

6. Supabase:
   - local development mặc định;
   - không tạo paid project trước Owner Approval.

7. Temporal:
   - local/self-host development mặc định;
   - không tạo Temporal Cloud namespace trả phí trước Owner Approval.

8. Mọi task phải cập nhật:
   - `docs/architecture/DEPENDENCY_REGISTER.md`;
   - `docs/architecture/COST_REGISTER.md`.

<!-- ACTIVE_PLAYBOOK_CALM_WONDER_UI_UX_BEGIN -->

## Active Playbook Calm Wonder UI/UX — Mandatory Rules

### Applicability

Mọi Functional Requirement có màn hình, dialog, bottom sheet, trạng thái giao diện hoặc thao tác của Family App, Child Play, Parent Mode, Operator Console, Commerce hay Public Web mặc nhiên bao gồm công việc đặc tả giao diện liên quan. Không cần một task UI riêng để bổ sung các đầu ra bắt buộc dưới đây; việc triển khai code giao diện vẫn cần được task cho phép rõ ràng.

Codex MUST read and follow:

- `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`;
- `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`;
- `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`;
- `.agents/skills/active-playbook-screen-design/SKILL.md`;
- `design/tokens/active-playbook.tokens.json`;
- `design/brand/README.md`;
- Functional Requirement, Business Rules, Permission Matrix, Screen/State Catalogue, Error Catalogue, Owner Decision Register và traceability có liên quan.

### Design standard

Chuẩn chính thức là **Active Playbook Calm Wonder — “Tin cậy trước, kỳ diệu sau”** với tỷ trọng 70% bình tĩnh, 20% rõ ràng, 8% tò mò và 2% kỳ diệu.

- **Trust Layer** dành cho phụ huynh, tài khoản, Household, thanh toán, quyền sở hữu, thiết bị, privacy và Operator Console. Giao diện phải sạch, rõ, chính xác, minh bạch, ít màu; không mascot thừa, dark pattern hoặc khẩn cấp giả.
- **Wonder Layer** dành cho Child Play, Scan, Card Portal, Learning Stage, Object Alive và Journey Constellation. Trẻ có quyền lựa chọn; chỉ một hành động chính; không quảng cáo, paywall trong Play Mode, streak gây áp lực, leaderboard, autoplay, infinite feed hoặc phản hồi gây xấu hổ. `SCREEN_HANDOFF` và điểm dừng tự nhiên là bắt buộc.

### User-facing language gate

- Mọi text node, CTA, label, placeholder, helper text, error, toast, dialog, `aria-label`, alt text và screen-reader announcement phải dùng ngôn ngữ mà người dùng mục tiêu hiểu ngay; không được sao chép thuật ngữ từ code, schema, ticket hoặc tài liệu vận hành lên UI.
- Không hiển thị các nhãn nội bộ như `section`, `state`, `actor`, `fixture`, `token`, `Screen ID`, `backend`, `frontend`, `API`, `payload`, `telemetry`, `session`, `recovery`, `fallback`, `challenge`, `factor`, `registry`, `policy`, `scope`, `role`, mã trạng thái kỹ thuật, Owner Decision marker hoặc ID truy vết.
- Thuật ngữ sản phẩm/nền tảng bắt buộc như Passkey chỉ được dùng khi Requirement cho phép và phải có lời giải thích tiếng Việt ngắn, đặt ngay trong ngữ cảnh sử dụng.
- Thuật ngữ kỹ thuật được giữ trong Requirement, manifest, traceability, DOM class/data attribute và code; chúng không được xuất hiện trên bề mặt người dùng hoặc accessibility name.
- Trước khi render, phải chạy user-facing copy review. Một vi phạm là lỗi chặn screenshot và human visual review; prototype chưa có renderer riêng phải fail closed, không được dùng màn metadata/wireframe chung làm UI review candidate.

### Required screen outputs

Mỗi màn hình/trạng thái hướng tới người dùng hoặc operator phải có:

1. Functional Screen Requirement gồm Screen ID, mục đích, actor, entry/exit, CTA, secondary actions, backend authorization, dữ liệu đọc/ghi, Business Rules, error mapping, telemetry, responsive rules và component inventory.
2. State Matrix đánh dấu từng state là `APPLICABLE` hoặc `NOT APPLICABLE` kèm lý do: `DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_REQUIRED`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `DESTRUCTIVE_CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`.
3. Phần `EMOTIONAL AND TRUST DESIGN` theo template chuẩn.
4. Prototype/component chạy được, dùng fixture xác định và không dùng dữ liệu production.
5. PNG xác định được render từ chính prototype/component cho mọi state/viewport áp dụng.
6. `screen-manifest.json` hợp lệ, ảnh nhúng trong Requirement, accessibility review, trust review, child-safety review và ethical-conversion review.
7. Traceability đầy đủ: Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task.
8. Human visual approval trước khi tạo hoặc thay thế visual regression baseline.
9. User-facing language review xác nhận người dùng hiểu điều đã xảy ra, việc cần làm tiếp theo và điều gì chưa bị thay đổi; không có thuật ngữ code/vận hành lọt vào UI.

Screen không có UI không cần screenshot nhưng phải có sequence, state, data-flow hoặc operational diagram phù hợp.

### Source of truth and evidence

Thứ tự source of truth:

1. Functional Requirement đã được duyệt;
2. Business Rules;
3. design tokens và brand assets;
4. prototype/component chạy được;
5. screenshot render từ source;
6. human-approved visual baseline.

Ảnh UI tạo sinh độc lập không phải source of truth. Ảnh AI chỉ được giữ với trạng thái `CONCEPT_ONLY` và không được dùng để nghiệm thu implementation.

### Brand, trust and approval gates

- Chỉ dùng logo được cung cấp trong `design/brand/`; không vẽ lại, typeset lại, đổi màu, bóp méo, xoay, cắt, thêm shadow hoặc tạo biến thể nền tối.
- Nếu cần SVG, transparent hoặc inverse logo, ghi `[OWNER DECISION REQUIRED]`.
- Không tự tạo giá, review, trust badge, privacy/security claim, scarcity, urgency hoặc product data.
- Không được ẩn state bắt buộc, bỏ qua lỗi/offline/permission, hoặc publish screenshot không khớp runnable source.
- AI Agent không được tự đánh dấu visual là `APPROVED`, tự approve baseline hoặc thay thế human reviewer.
- Mọi quyết định sản phẩm còn thiếu phải ghi `[OWNER DECISION REQUIRED]`; mọi giả định tạm thời phải ghi `[ASSUMPTION]`.
- Trước khi tạo hoặc thay đổi screen implementation/evidence, phải trình bày screen/state, blocker, source/output, render method, viewport, accessibility checks và visual review plan; chờ phê duyệt khi task yêu cầu plan gate.

<!-- ACTIVE_PLAYBOOK_CALM_WONDER_UI_UX_END -->

## Workflow
1. Read the assigned task and referenced requirements.
2. Produce an implementation plan and file list.
3. Confirm contract/state/database dependencies from repository artifacts.
4. Implement the smallest vertical slice.
5. Add unit, contract, integration and negative tests.
6. Run formatter, linter, type checker, tests and security scans.
7. Update documentation, ADR and traceability.
8. Open a PR with migration/rollback notes and screenshots for UI changes.

## Text encoding — mandatory

- Every repository text file must be read and written as UTF-8. New text files use UTF-8 without BOM and LF line endings unless an authoritative external contract requires another encoding.
- Never rely on the Windows PowerShell default encoding for `Get-Content`, `Set-Content`, `Out-File`, `Import-Csv` or `Export-Csv` when Vietnamese text can be read or rewritten. Specify UTF-8 explicitly or use an API/runtime that preserves UTF-8 deterministically.
- A process that reads UTF-8 as Windows-1252/Windows-1258 and writes the decoded text back is prohibited. Typical corruption markers include `Ã`, `Â`, `Ä`, `Ă`, `Æ`, `áº`, `á»`, `â€`, `â€“`, and the replacement character `�` when they occur as mojibake rather than intentional content.
- Before completing any task that creates or rewrites Vietnamese text, decode the resulting files as strict UTF-8 and scan changed text for mojibake/replacement characters. Open representative JSON, CSV, Markdown, HTML and source strings with a UTF-8-aware runtime to verify Vietnamese diacritics.
- `.editorconfig` is the repository-wide editor baseline. Tool-generated files must comply with it.

## Required commands after repository bootstrap
Bootstrap and validation commands are cross-platform Node/pnpm entry points:
- `pnpm bootstrap`
- `pnpm run doctor`
- `pnpm lint`
- `pnpm typecheck`
- `pnpm test`
- `pnpm test:contract`
- `pnpm test:integration`
- `pnpm test:e2e`
- `pnpm db:reset`
- `pnpm db:test:rls`
- `flutter analyze`
- `flutter test`
- `terraform fmt -check`
- `terraform validate`

Missing system SDKs are reported by `pnpm run doctor`; scripts never install them automatically. Local configuration must remain non-production and synthetic.

## Definition of Done
- Acceptance criteria pass.
- Required tests exist and pass.
- No high/critical security finding.
- Migration has rollback or forward-fix strategy.
- RLS tests cover any exposed family data.
- OpenAPI/JSON Schema validation passes.
- Trace/correlation and audit events are implemented.
- Failure, retry, timeout and fallback paths are tested.
- No unapproved behavior or scope expansion.
- Documentation and requirement traceability are updated.
