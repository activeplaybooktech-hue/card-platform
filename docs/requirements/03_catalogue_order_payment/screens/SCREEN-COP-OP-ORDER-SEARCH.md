# SCREEN-COP-OP-ORDER-SEARCH — Tra cứu đơn hàng

## 1. SCREEN ID VÀ METADATA

- Screen ID: `SCREEN-COP-OP-ORDER-SEARCH`
- Screen ID authority: `PROVISIONAL_PENDING_ODG_009`
- Feature / Use Case / Module: `COM-001` / `UC-COM-001` / `MOD-CATALOG`
- Plane / Layer: `OPERATOR / TRUST`
- Status: `DRAFT — PENDING_HUMAN_REVIEW`
- Requirement owner / Human visual reviewer: `UNASSIGNED`
- Token / brand: `1.0.0 / PROVISIONAL_RASTER_MASTERS`
- Manifest: `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/screen-manifest.json`
- Owner Decisions: `OD-COP-018`
- Blocker: destructive/final effect fail-closed đến khi canonical role, approval matrix và exact effect được duyệt.

## 2. SCREEN PURPOSE

- Mục tiêu: Tra cứu hồ sơ được giao bằng projection tối thiểu, đã che và không làm lộ hồ sơ ngoài phạm vi.
- Người dùng phải hiểu hồ sơ hiện tại, bước an toàn tiếp theo và điều chưa thay đổi.
- Ngoài phạm vi: production, provider call, OpenAPI/schema/migration/RLS, direct entitlement write, voluntary refund flow và self-approval.

## 3. ACTOR

- Actor: R-SUPPORT hoặc người vận hành được giao đúng mục đích.
- Bắt buộc đăng nhập; access theo mục đích và resource; recent authentication cho hành động nhạy cảm khi được duyệt.
- Agent, ChildProfile và Support tự apply money/rights effect: DENY.

## 4. ENTRY POINT

| Entry | Trigger | Guard | Route |
|---|---|---|---|
| Operator navigation hoặc assigned work item | Mở list/masked reference | Backend authorizes purpose và resource | Production route chưa được định nghĩa |

## 5. EXIT POINT

- Success: chỉ đọc kết quả đã che; không có mutation.
- Back/cancel: quay lại queue không mutation.
- Safe stop: permission denied, unverified source hoặc audit unavailable.
- Dữ liệu bảo toàn: immutable history, verified payment, fulfillment và rights không đổi ngoài allowlisted workflow.

## 6. PRIMARY CTA

- Label: “Tra cứu”.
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
- Permission mapping: PERM-COP-017.
- Resource guard: assigned scope, purpose, expected version, non-enumerating denial.
- Proposer không approve own effect; audit write failure blocks hoặc để effect rõ ràng unapplied.

## 9. DATA READ/WRITE

| Data | Access | Boundary | Privacy |
|---|---|---|---|
| Projection đơn/vấn đề đã che và bản ghi mục đích truy cập | READ; draft/proposal WRITE nếu được phép | Future Core API; không direct PostgREST | Opaque/masked, purpose-bound, no ChildProfile |
| Audit/outbox reference | WRITE cùng sensitive command | Same transaction hoặc fail closed | No secret, raw payload, PAN/CVV hoặc PII thừa |

## 10. BUSINESS RULES

- BR-ORDER-004; BR-COM-OPS-002; BR-COM-OPS-003.
- Cart/Order/Payment/Fulfillment/Ownership/Entitlement vẫn là các fact tách biệt; Commerce không ghi rights trực tiếp.

## 11. ERROR MAPPING

- ORDER_NOT_FOUND; SERVICE_PERMISSION_DENIED.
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
| DEFAULT | APPLICABLE | Projection hoặc workspace ổn định. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__DEFAULT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__DEFAULT__1280x800__v1.png` |
| LOADING | APPLICABLE | Đang đọc phiên bản và quyền mới nhất. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=LOADING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LOADING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LOADING__1280x800__v1.png` |
| EMPTY | APPLICABLE | Có thể không có hồ sơ phù hợp. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=EMPTY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__EMPTY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__EMPTY__1280x800__v1.png` |
| SUCCESS | NOT APPLICABLE | Read-only search không có command outcome/confirmation. | `NOT_APPLICABLE` | `NOT_APPLICABLE` |
| ERROR_RECOVERABLE | APPLICABLE | Version conflict/transient read có thể phục hồi bằng reload. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=ERROR_RECOVERABLE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_RECOVERABLE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_RECOVERABLE__1280x800__v1.png` |
| ERROR_BLOCKING | APPLICABLE | Nguồn không tin cậy, authorization hoặc audit failure phải dừng an toàn. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=ERROR_BLOCKING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_BLOCKING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_BLOCKING__1280x800__v1.png` |
| OFFLINE | APPLICABLE | Read/command cần server truth hiện hành. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=OFFLINE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__OFFLINE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__OFFLINE__1280x800__v1.png` |
| PERMISSION_REQUIRED | NOT APPLICABLE | Không có device permission. | `NOT_APPLICABLE` | `NOT_APPLICABLE` |
| PERMISSION_DENIED | APPLICABLE | Backend purpose/resource guard có thể deny. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=PERMISSION_DENIED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__PERMISSION_DENIED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__PERMISSION_DENIED__1280x800__v1.png` |
| SESSION_EXPIRED | APPLICABLE | Operator authentication có thể hết hiệu lực. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=SESSION_EXPIRED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__SESSION_EXPIRED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__SESSION_EXPIRED__1280x800__v1.png` |
| READ_ONLY | APPLICABLE | Permission hoặc lifecycle chỉ cho phép xem. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=READ_ONLY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__READ_ONLY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__READ_ONLY__1280x800__v1.png` |
| CONFIRMATION | NOT APPLICABLE | Read-only search không có command outcome/confirmation. | `NOT_APPLICABLE` | `NOT_APPLICABLE` |
| DESTRUCTIVE_CONFIRMATION | NOT APPLICABLE | Read-only search không có command outcome/confirmation. | `NOT_APPLICABLE` | `NOT_APPLICABLE` |
| REDUCED_MOTION | APPLICABLE | Biến thể accessibility bỏ motion không cần thiết. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=REDUCED_MOTION` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__REDUCED_MOTION__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__REDUCED_MOTION__1280x800__v1.png` |
| LARGE_TEXT | APPLICABLE | Nội dung dày phải reflow không clipping. | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=LARGE_TEXT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LARGE_TEXT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LARGE_TEXT__1280x800__v1.png` |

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
| DEFAULT | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__DEFAULT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__DEFAULT__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| LOADING | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=LOADING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LOADING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LOADING__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| EMPTY | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=EMPTY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__EMPTY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__EMPTY__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| ERROR_RECOVERABLE | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=ERROR_RECOVERABLE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_RECOVERABLE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_RECOVERABLE__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| ERROR_BLOCKING | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=ERROR_BLOCKING` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_BLOCKING__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__ERROR_BLOCKING__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| OFFLINE | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=OFFLINE` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__OFFLINE__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__OFFLINE__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| PERMISSION_DENIED | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=PERMISSION_DENIED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__PERMISSION_DENIED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__PERMISSION_DENIED__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| SESSION_EXPIRED | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=SESSION_EXPIRED` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__SESSION_EXPIRED__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__SESSION_EXPIRED__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| READ_ONLY | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=READ_ONLY` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__READ_ONLY__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__READ_ONLY__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| REDUCED_MOTION | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=REDUCED_MOTION` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__REDUCED_MOTION__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__REDUCED_MOTION__1280x800__v1.png` | PENDING_HUMAN_REVIEW |
| LARGE_TEXT | 1440x1024; 1280x800 | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=LARGE_TEXT` | `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LARGE_TEXT__1440x1024__v1.png`; `design/screens/catalogue-order-payment/SCREEN-COP-OP-ORDER-SEARCH/SCREEN-COP-OP-ORDER-SEARCH__LARGE_TEXT__1280x800__v1.png` | PENDING_HUMAN_REVIEW |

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
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/DEFAULT | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/LOADING | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=LOADING` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/EMPTY | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=EMPTY` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/SUCCESS | NOT_APPLICABLE | NOT_APPLICABLE | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | NOT_APPLICABLE |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/ERROR_RECOVERABLE | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=ERROR_RECOVERABLE` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/ERROR_BLOCKING | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=ERROR_BLOCKING` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/OFFLINE | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=OFFLINE` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/PERMISSION_REQUIRED | NOT_APPLICABLE | NOT_APPLICABLE | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | NOT_APPLICABLE |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/PERMISSION_DENIED | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=PERMISSION_DENIED` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/SESSION_EXPIRED | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=SESSION_EXPIRED` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/READ_ONLY | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=READ_ONLY` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/CONFIRMATION | NOT_APPLICABLE | NOT_APPLICABLE | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | NOT_APPLICABLE |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/DESTRUCTIVE_CONFIRMATION | NOT_APPLICABLE | NOT_APPLICABLE | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | NOT_APPLICABLE |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/REDUCED_MOTION | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=REDUCED_MOTION` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |
| UC-COM-001 | BR-ORDER-004 | SCREEN-COP-OP-ORDER-SEARCH/LARGE_TEXT | `prototypes/catalogue-order-payment/index.html?screen=SCREEN-COP-OP-ORDER-SEARCH&state=LARGE_TEXT` | Hai PNG Operator | `tests/acceptance/catalogue_order_payment/visual_batch_d.feature` | TASK-COP-IMPLEMENTATION-PENDING | PENDING_HUMAN_REVIEW |

Screen-level acceptance nằm trong `tests/acceptance/catalogue_order_payment/visual_batch_d.feature`. Màn chưa DONE đến khi human visual approval và các Owner Decision ảnh hưởng final action được đóng.
