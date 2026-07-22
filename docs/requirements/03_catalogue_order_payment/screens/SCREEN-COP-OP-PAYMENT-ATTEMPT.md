# SCREEN-COP-OP-PAYMENT-ATTEMPT — Lần thử thanh toán

## 1. SCREEN ID VÀ METADATA

- Screen ID: `SCREEN-COP-OP-PAYMENT-ATTEMPT`
- Screen ID authority: `PROVISIONAL_PENDING_ODG_009`
- Feature / Use Case / Module: `COM-001` / `UC-COM-001` / `MOD-CATALOG`
- Plane / Layer: `OPERATOR / TRUST`
- Status: `DRAFT — PENDING_HUMAN_REVIEW`
- Requirement owner / Human visual reviewer: `UNASSIGNED`
- Token / brand: `1.0.0 / PROVISIONAL_RASTER_MASTERS`
- Manifest: `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/screen-manifest.json`
- Owner Decisions: `OD-010; OD-COP-018`
- Blocker: destructive/final effect fail-closed đến khi canonical role, approval matrix và exact effect được duyệt.

## 2. SCREEN PURPOSE

- Mục tiêu: Kiểm tra từng attempt và đề nghị reconciliation khi kết quả chưa đáng tin, không khuyến khích charge lại.
- Người dùng phải hiểu hồ sơ hiện tại, bước an toàn tiếp theo và điều chưa thay đổi.
- Ngoài phạm vi: production, provider call, OpenAPI/schema/migration/RLS, direct entitlement write, voluntary refund flow và self-approval.

## 3. ACTOR

- Actor: Người vận hành tài chính/thanh toán được giao; mã canonical còn chờ quyết định.
- Bắt buộc đăng nhập; access theo mục đích và resource; recent authentication cho hành động nhạy cảm khi được duyệt.
- Agent, ChildProfile và Support tự apply money/rights effect: DENY.

## 4. ENTRY POINT

| Entry | Trigger | Guard | Route |
|---|---|---|---|
| Operator navigation hoặc assigned work item | Mở list/masked reference | Backend authorizes purpose và resource | Production route chưa được định nghĩa |

## 5. EXIT POINT

- Success: ghi nhận đề nghị; không tạo attempt hoặc capture mới.
- Back/cancel: quay lại queue không mutation.
- Safe stop: permission denied, unverified source hoặc audit unavailable.
- Dữ liệu bảo toàn: immutable history, verified payment, fulfillment và rights không đổi ngoài allowlisted workflow.

## 6. PRIMARY CTA

- Label: “Đề nghị đối chiếu”.
- Production command chưa được phép trong task này; future POST cần idempotency và correlation.
- UI không optimistic money, fulfillment hoặc rights effect.

### User-facing language gate

- Copy tiếng Việt đời thường; visible/accessibility source scan: `PASSED_SOURCE`.
- Internal ID, state/role code, backend/API/payload/telemetry marker chỉ nằm trong tài liệu kỹ thuật.

## 7. SECONDARY ACTIONS

| Action | Guard | Result |
|---|---|---|
| Làm mới | Authorized resource read | Latest masked projection |
| Quay lại | Luôn có | Không mutation |
| Xem lịch sử | Purpose-bound | Append-only safe projection |

## 8. BACKEND AUTHORIZATION

- Enforcement: future Core API/service boundary; frontend visibility không thay thế authorization.
- Permission mapping: PERM-COP-013; PERM-COP-021.
- Resource guard: assigned scope, purpose, expected version, non-enumerating denial.
- Proposer không approve own effect; audit write failure blocks hoặc để effect rõ ràng unapplied.

## 9. DATA READ/WRITE

| Data | Access | Boundary | Privacy |
|---|---|---|---|
| PaymentIntent/PaymentAttempt/verification projection đã che; không raw card/provider payload | READ; draft/proposal WRITE nếu được phép | Future Core API; không direct PostgREST | Opaque/masked, purpose-bound, no ChildProfile |
| Audit/outbox reference | WRITE cùng sensitive command | Same transaction hoặc fail closed | No secret, raw payload, PAN/CVV hoặc PII thừa |

## 10. BUSINESS RULES

- BR-PAY-001; BR-PAY-002; BR-PAY-003; BR-PAY-006; BR-PAY-008; BR-PAY-009; BR-PAY-010; BR-COM-OPS-003.
- Cart/Order/Payment/Fulfillment/Ownership/Entitlement vẫn là các fact tách biệt; Commerce không ghi rights trực tiếp.

## 11. ERROR MAPPING

- PAYMENT_STATUS_UNKNOWN; PAYMENT_AMOUNT_MISMATCH; PAYMENT_CURRENCY_MISMATCH; PAYMENT_SOURCE_UNVERIFIED; SERVICE_PERMISSION_DENIED.
- Permission denial không tiết lộ resource; conflict cho reload; offline không queue write; audit failure xác nhận không effect.

## 12. TELEMETRY

- Cho phép: screen category, safe state/result category, opaque correlation, latency.
- Cấm: raw search có PII, address, ChildProfile, card data, provider secret/raw payload, exact unpublished price.

## 13. RESPONSIVE RULES

- Viewport: `1440×1024` và `1280×800`.
- Max width 1320px; table và control panel không clipping; LARGE_TEXT stack một cột.
- Focus visible, keyboard order hợp lý, target tối thiểu 44px.

## 14. COMPONENT INVENTORY

| Component | Vai trò | Accessibility / dependency |
|---|---|---|
| Operator header | Điều hướng an toàn | Landmark, focus visible |
| Context card | Giải thích masking/purpose | Text, không color-only |
| Operational table | Projection xác định | Table roles, resource-scoped read |
| Control panel | Guard và một primary action | Disabled/read-only rõ ràng |
| State panel | Error/offline/confirmation | Heading, impact và recovery CTA |

- Supplied horizontal raster logo chỉ dùng trên nền sáng; Trust Layer neutral/navy, không mascot/badge claim/urgency.

## 15. STATE MATRIX

| State | Applicability | Lý do | Prototype | Evidence |
|---|---|---|---|---|
| DEFAULT | APPLICABLE | Projection hoặc workspace ổn định. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=DEFAULT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__DEFAULT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__DEFAULT__1280x800__v1.png` |
| LOADING | APPLICABLE | Đang đọc phiên bản và quyền mới nhất. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=LOADING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LOADING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LOADING__1280x800__v1.png` |
| EMPTY | APPLICABLE | Có thể không có hồ sơ phù hợp. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=EMPTY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__EMPTY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__EMPTY__1280x800__v1.png` |
| SUCCESS | APPLICABLE | Cần phản hồi cho draft/proposal an toàn. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=SUCCESS` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SUCCESS__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SUCCESS__1280x800__v1.png` |
| ERROR_RECOVERABLE | APPLICABLE | Version conflict/transient read có thể phục hồi bằng reload. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=ERROR_RECOVERABLE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_RECOVERABLE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_RECOVERABLE__1280x800__v1.png` |
| ERROR_BLOCKING | APPLICABLE | Nguồn không tin cậy, authorization hoặc audit failure phải dừng an toàn. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=ERROR_BLOCKING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_BLOCKING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_BLOCKING__1280x800__v1.png` |
| OFFLINE | APPLICABLE | Read/command cần server truth hiện hành. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=OFFLINE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__OFFLINE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__OFFLINE__1280x800__v1.png` |
| PERMISSION_REQUIRED | NOT APPLICABLE | Không có device permission. | `NOT_APPLICABLE` | `NOT_APPLICABLE` |
| PERMISSION_DENIED | APPLICABLE | Backend purpose/resource guard có thể deny. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=PERMISSION_DENIED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__PERMISSION_DENIED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__PERMISSION_DENIED__1280x800__v1.png` |
| SESSION_EXPIRED | APPLICABLE | Operator authentication có thể hết hiệu lực. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=SESSION_EXPIRED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SESSION_EXPIRED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SESSION_EXPIRED__1280x800__v1.png` |
| READ_ONLY | APPLICABLE | Permission hoặc lifecycle chỉ cho phép xem. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=READ_ONLY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__READ_ONLY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__READ_ONLY__1280x800__v1.png` |
| CONFIRMATION | APPLICABLE | Submit/proposal an toàn cần xác nhận tác động. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=CONFIRMATION` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__CONFIRMATION__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__CONFIRMATION__1280x800__v1.png` |
| DESTRUCTIVE_CONFIRMATION | APPLICABLE | High-impact action cần exact effect và independent authority. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=DESTRUCTIVE_CONFIRMATION` | `BLOCKED_OWNER_DECISION` |
| REDUCED_MOTION | APPLICABLE | Biến thể accessibility bỏ motion không cần thiết. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=REDUCED_MOTION` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__REDUCED_MOTION__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__REDUCED_MOTION__1280x800__v1.png` |
| LARGE_TEXT | APPLICABLE | Nội dung dày phải reflow không clipping. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=LARGE_TEXT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LARGE_TEXT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LARGE_TEXT__1280x800__v1.png` |

## EMOTIONAL AND TRUST DESIGN

- Desired emotional state: bình tĩnh, chính xác và có kiểm soát.
- Primary perceived risk: lộ hồ sơ khác, nhầm proposal là applied effect, hoặc mutation không audit.
- Trust evidence: masked reference, immutable history, explicit unapplied state, verified source và independent confirmation.
- Cognitive load: một context, một bảng ba cột, một control panel, một primary action.
- Autonomy/competence/relatedness: refresh, quay lại hoặc dừng; copy trung tính nêu outcome, next step và unchanged facts.
- Delight: không; Operator dùng Trust Layer tiết chế.
- Ethical conversion: không invented price, pressure, hidden effect hoặc voluntary-refund UI.
- Child safety: operator-only, absent from Child Play, không ChildProfile data.
- Exit feeling: phân biệt rõ read-only, proposed, blocked hoặc safely recorded.

## 17. VISUAL DESIGN EVIDENCE

| State | Viewport | Prototype | PNG | Status |
|---|---|---|---|---|
| DEFAULT | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=DEFAULT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__DEFAULT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__DEFAULT__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| LOADING | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=LOADING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LOADING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LOADING__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| EMPTY | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=EMPTY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__EMPTY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__EMPTY__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| SUCCESS | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=SUCCESS` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SUCCESS__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SUCCESS__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| ERROR_RECOVERABLE | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=ERROR_RECOVERABLE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_RECOVERABLE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_RECOVERABLE__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| ERROR_BLOCKING | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=ERROR_BLOCKING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_BLOCKING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__ERROR_BLOCKING__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| OFFLINE | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=OFFLINE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__OFFLINE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__OFFLINE__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| PERMISSION_DENIED | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=PERMISSION_DENIED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__PERMISSION_DENIED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__PERMISSION_DENIED__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| SESSION_EXPIRED | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=SESSION_EXPIRED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SESSION_EXPIRED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__SESSION_EXPIRED__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| READ_ONLY | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=READ_ONLY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__READ_ONLY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__READ_ONLY__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| CONFIRMATION | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=CONFIRMATION` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__CONFIRMATION__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__CONFIRMATION__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| DESTRUCTIVE_CONFIRMATION | BLOCKED_OWNER_DECISION | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=DESTRUCTIVE_CONFIRMATION` | `BLOCKED_OWNER_DECISION` | BLOCKED |
| REDUCED_MOTION | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=REDUCED_MOTION` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__REDUCED_MOTION__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__REDUCED_MOTION__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| LARGE_TEXT | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=LARGE_TEXT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LARGE_TEXT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-PAYMENT-ATTEMPT/SCREEN-COP-OP-PAYMENT-ATTEMPT__LARGE_TEXT__1280x800__v1.png` | PENDING_HUMAN_REVIEW |

## 18. ACCESSIBILITY ACCEPTANCE

- [x] Semantic landmark/table roles, visible focus, minimum 44px targets và plain-language state copy có trong source.
- [x] REDUCED_MOTION và LARGE_TEXT có deterministic variant.
- [ ] Human keyboard, screen-reader, zoom và contrast review còn pending.

## 19. HUMAN VISUAL APPROVAL

- Authority / status / reviewer: `HUMAN_ONLY / PENDING / UNASSIGNED`.
- Review: `docs/reviews/Catalogue_Order_Payment_Visual_Batch_D_Review.md`.
- Baseline: `NOT_CREATED`; Codex không tự approve.

## 20. TRACEABILITY

| Use Case | Rule | Screen/State | Prototype | Screenshot | Acceptance | Task | Status |
|---|---|---|---|---|---|---|---|
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/DEFAULT | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=DEFAULT` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/LOADING | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=LOADING` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/EMPTY | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=EMPTY` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/SUCCESS | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=SUCCESS` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/ERROR_RECOVERABLE | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=ERROR_RECOVERABLE` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/ERROR_BLOCKING | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=ERROR_BLOCKING` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/OFFLINE | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=OFFLINE` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/PERMISSION_REQUIRED | NOT_APPLICABLE | NOT_APPLICABLE | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | NOT_APPLICABLE |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/PERMISSION_DENIED | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=PERMISSION_DENIED` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/SESSION_EXPIRED | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=SESSION_EXPIRED` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/READ_ONLY | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=READ_ONLY` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/CONFIRMATION | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=CONFIRMATION` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/DESTRUCTIVE_CONFIRMATION | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=DESTRUCTIVE_CONFIRMATION` | BLOCKED_OWNER_DECISION | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | BLOCKED_OWNER_DECISION |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/REDUCED_MOTION | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=REDUCED_MOTION` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-PAY-001 | SCREEN-COP-OP-PAYMENT-ATTEMPT/LARGE_TEXT | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-PAYMENT-ATTEMPT&state=LARGE_TEXT` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |

Screen-level acceptance nằm trong `tests/acceptance/catalogue_order_payment/visual_batch_d.feature`. Màn chưa DONE đến khi human visual approval và các Owner Decision ảnh hưởng final action được đóng.
