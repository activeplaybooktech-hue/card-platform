# Bản đồ phụ thuộc chương trình yêu cầu

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Loại tài liệu | Bản đồ phụ thuộc phục vụ lập chương trình Functional Requirement |
| Trạng thái | `PROGRAMME_BASELINE_DRAFT` |
| Phạm vi | 31 Use Case trong `Use_Case_Index.csv` |
| Quyền phê duyệt | Product Owner và các chủ sở hữu miền liên quan |
| Giới hạn | Không phải thiết kế triển khai và không thay đổi contract production |

Ký hiệu `A -> B` có nghĩa B cần đầu ra hoặc quyết định từ A. Một quan hệ phụ thuộc không tự làm cho hành vi sản phẩm được phê duyệt.

## 2. Loại phụ thuộc

| Loại | Ý nghĩa |
|---|---|
| `HARD_BEHAVIOURAL` | B không thể mô tả đúng hành vi nếu A chưa có baseline hoặc trạng thái đầu vào |
| `CONTRACT` | B dùng API, schema, event hoặc data contract do A sở hữu |
| `DATA_STATE` | B cần aggregate, version hoặc trạng thái bền vững của A |
| `DECISION_GATE` | Hành vi của B bị chi phối bởi Owner Decision hoặc decision gap đang mở |
| `SECURITY_CONTROL` | B phải qua backend authorization, audit và isolation do control nền tảng áp dụng |
| `TEST_TRACE` | B cần acceptance/evidence từ A để đóng traceability |
| `DOWNSTREAM_CONSUMER` | A tạo artifact mà B phát hành, đóng gói hoặc sử dụng |
| `VISUAL_EVIDENCE` | B có UI và cần Screen Requirement, source chạy được, manifest, render xác định và acceptance evidence |
| `HUMAN_APPROVAL_GATE` | B không được có visual baseline/golden ở trạng thái `APPROVED` nếu chưa có người rà soát trực quan có thẩm quyền |

## 3. Phụ thuộc xuyên suốt không được đánh đổi

Mọi Use Case đều phải áp dụng backend authorization, tenant/household isolation, audit, correlation và nguyên tắc tối thiểu dữ liệu. RLS là lớp phòng thủ bổ sung, không thay thế authorization ở backend.

Các ranh giới sau không phải Owner Decision có thể nới lỏng:

- mỗi người lớn dùng tài khoản riêng;
- trẻ là người tham gia, không phải Auth User;
- public Card ID không cấp ownership;
- AI Agent không approve hoặc publish;
- không tạo nội dung AI trong play session;
- không autoplay;
- `SCREEN_HANDOFF` là trạng thái bắt buộc;
- content platform phải dùng chung cho nhiều chủ đề và loại tri thức.

### 3.1 Phụ thuộc thiết kế xuyên suốt

Mỗi Use Case có giao diện tự động phụ thuộc vào:

1. Functional Requirement, Business Rule, Permission/State/Error Catalogue và Owner Decision áp dụng.
2. `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md` và `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`.
3. Token canonical tại `design/tokens/` và brand asset được cung cấp tại `design/brand/`.
4. Screen Requirement có đủ 20 nội dung bắt buộc và đủ 15 state được đánh dấu `APPLICABLE` hoặc `NOT APPLICABLE` kèm lý do.
5. Prototype/component chạy được dùng fixture xác định; trong BA phase dùng static HTML, chỉ render bằng Playwright nếu công cụ đã tồn tại.
6. `screen-manifest.json`, PNG render từ đúng source, acceptance evidence và traceability.
7. Phê duyệt trực quan bởi con người trước visual baseline/golden; AI Agent không được tự approve.

Screen phải khai báo **Trust Layer** hoặc **Wonder Layer**. Trust Layer bao gồm phụ huynh, account, Household, commerce, ownership, device, privacy và Operator Console; Wonder Layer bao gồm Child Play, Scan, Card Portal, Learning Stage, Object Alive và Journey Constellation. `SCREEN_HANDOFF`, không autoplay, không child-directed commerce và không dark pattern là các ràng buộc không được nới lỏng.

Chuỗi đóng bằng chứng UI là:

`Use Case -> Business Rule -> Screen -> State -> Prototype/component -> Screenshot PNG -> Acceptance Test -> Codex implementation task -> Human visual approval`.

Nếu workflow không có UI, nhánh `Screen -> State -> Screenshot` được thay bằng sequence/state/data-flow hoặc operational diagram có truy vết; không được bỏ toàn bộ nhánh bằng chứng.

## 4. Chuỗi phụ thuộc chính

```mermaid
flowchart LR
  DESIGN["Calm Wonder standard<br/>token + brand + contract"] -. VISUAL_EVIDENCE .-> FAM1
  DESIGN -. VISUAL_EVIDENCE .-> CAT
  DESIGN -. VISUAL_EVIDENCE .-> OPS1
  DESIGN -. VISUAL_EVIDENCE .-> PLAY2
  HUMAN["Human visual review"] -. HUMAN_APPROVAL_GATE .-> DESIGN

  SEC["UC-SEC-001<br/>Kiểm soát bảo mật"] --> FAM1["UC-FAM-001<br/>Tài khoản người lớn"]
  FAM1 --> FAM2["UC-FAM-002<br/>Household và care circle"]
  FAM1 --> FAM3["UC-FAM-003<br/>Device và session trust"]
  FAM2 --> ENT["UC-ENT-001/002<br/>Ownership và access"]

  MKT["UC-MKT-001<br/>Product/topic portfolio"] --> CAT["UC-CAT-001<br/>Catalogue"]
  CAT --> COM["UC-COM-001<br/>Order và payment"]
  COM --> ENT

  OPS1["UC-OPS-001<br/>Knowledge và Card Master"] --> OPS2["UC-OPS-002/003<br/>Visual, motion, audio"]
  OPS2 --> MEDIA["UC-MEDIA-001<br/>Interactive media"]
  OPS2 --> PHY["UC-OPS-004<br/>Physical edition"]
  PHY --> TWIN["UC-TWIN-001<br/>Digital-Physical Twin"]
  TWIN --> REL["UC-REL-001<br/>Release"]
  REL --> PACK["UC-PACK-001<br/>Offline pack"]

  ENT --> SCAN["UC-SCAN-001<br/>Scan/chọn thẻ"]
  PACK --> SCAN
  SCAN --> LINK["UC-LINK-001<br/>Linker"]
  LINK --> PLAY1["UC-PLAY-001<br/>Session plan"]
  PLAY1 --> PLAY2["UC-PLAY-002<br/>Episode và handoff"]
  PLAY2 --> PLAY4["UC-PLAY-004<br/>Kết thúc và summary"]
  LINK --> PLAY3["UC-PLAY-003<br/>Fallback"]

  REL --> SAF["UC-SAF-001<br/>Incident và recall"]
  PHY --> SAF
  SUP["UC-SUP-001<br/>Support"] --> SAF
```

Sơ đồ chỉ thể hiện các chuỗi chính. Bảng dưới đây là nguồn chi tiết.

## 5. Bảng phụ thuộc Use Case

| Use Case đích | Phụ thuộc trực tiếp | Loại chính | Lý do | Gate quyết định | Tình trạng |
|---|---|---|---|---|---|
| UC-SEC-001 | Nền tảng | SECURITY_CONTROL | Control gốc cho authentication, authorization, service identity và audit | OD-065..OD-067; ODG-010; ODG-013 | APPROVED BASELINE 1.1 |
| UC-FAM-001 | UC-SEC-001 | SECURITY_CONTROL | Tài khoản và recovery phải được bảo vệ ở backend | OD-001..OD-003 | REQUIREMENT APPROVED |
| UC-FAM-002 | UC-FAM-001; UC-SEC-001 | DATA_STATE; SECURITY_CONTROL | Household cần người lớn đã xác thực và permission scope | OD-004..OD-006 | REQUIREMENT APPROVED |
| UC-FAM-003 | UC-FAM-001; UC-SEC-001 | DATA_STATE; SECURITY_CONTROL | Device/session trust gắn với account và security policy | OD-002; OD-003; ODG-007; ODG-015 | P0 REQUIREMENT APPROVED |
| UC-MKT-001 | Baseline chương trình | DECISION_GATE | Portfolio không thuộc baseline hiện tại | ODG-007 | DEFERRED |
| UC-CAT-001 | UC-MKT-001 | HARD_BEHAVIOURAL; DECISION_GATE | Offering và disclosure phải dựa trên portfolio được chốt | OD-007..OD-009 | OPEN |
| UC-COM-001 | UC-FAM-001; UC-CAT-001; UC-SEC-001 | DATA_STATE; CONTRACT; SECURITY_CONTROL | Order cần buyer, product/price snapshot và callback an toàn | OD-010..OD-013; ODG-011 | OPEN |
| UC-ENT-001 | UC-FAM-002; UC-COM-001; UC-REL-001; UC-SEC-001 | DATA_STATE; CONTRACT; DECISION_GATE | Ownership cần purchaser/household context, fulfillment và released pack | OD-014..OD-016; ODG-003 | OPEN |
| UC-ENT-002 | UC-FAM-002; UC-ENT-001; UC-PACK-001; UC-SEC-001 | DATA_STATE; DECISION_GATE | Access grant không được thay đổi ownership core và phải chi phối offline access | OD-014; OD-016; ODG-003; ODG-007 | DEFERRED |
| UC-OPS-001 | UC-SEC-001 | SECURITY_CONTROL; DECISION_GATE | Human review, evidence và immutable version cần separation of duties | OD-044..OD-046 | OPEN |
| UC-OPS-002 | UC-OPS-001; UC-SEC-001 | DATA_STATE; DOWNSTREAM_CONSUMER; DECISION_GATE | Visual Master chỉ xuất phát từ Card Master đã duyệt | OD-047..OD-049; ODG-010 | OPEN |
| UC-OPS-003 | UC-OPS-001; UC-OPS-002; UC-SEC-001 | DATA_STATE; DOWNSTREAM_CONSUMER; DECISION_GATE | Motion/episode/audio cần approved masters và human review | OD-050..OD-052; ODG-010 | OPEN |
| UC-MEDIA-001 | UC-OPS-003; UC-SEC-001 | DATA_STATE; CONTRACT; TEST_TRACE | Interactive artifact cần MotionSpec đã duyệt và QA tương thích | ODG-007 | P2 DEFERRED |
| UC-OPS-004 | UC-OPS-001; UC-OPS-002; UC-SEC-001 | DATA_STATE; DECISION_GATE | Physical edition cần approved content/visual và controlled work order | OD-053..OD-055 | OPEN |
| UC-TWIN-001 | UC-OPS-003; UC-OPS-004; UC-SEC-001 | DATA_STATE; CONTRACT; DECISION_GATE | Twin parity cần cả digital artifact và physical edition | OD-056..OD-058 | OPEN |
| UC-REL-001 | UC-OPS-001; UC-OPS-002; UC-OPS-003; UC-OPS-004; UC-TWIN-001; UC-SEC-001 | DATA_STATE; HARD_BEHAVIOURAL; DECISION_GATE | Release chỉ được lập từ approved immutable artifacts và parity evidence | OD-059..OD-061 | OPEN |
| UC-PACK-001 | UC-ENT-001; UC-REL-001; UC-SEC-001 | CONTRACT; DATA_STATE; DECISION_GATE | Offline pack cần release signature, entitlement và rollback metadata | OD-017..OD-019 | OPEN |
| UC-SCAN-001 | UC-ENT-001; UC-PACK-001; UC-TWIN-001 | DATA_STATE; CONTRACT | Scan dùng public identity nhưng phải kiểm availability/compatibility riêng với ownership | OD-020..OD-022 | OPEN |
| UC-LINK-001 | UC-SCAN-001; UC-OPS-001; UC-REL-001; UC-SEC-001 | DATA_STATE; CONTRACT; SECURITY_CONTROL | Resolver chỉ dùng released knowledge graph và card identities hợp lệ | OD-023..OD-025 | OPEN |
| UC-PLAY-001 | UC-FAM-002; UC-ENT-001; UC-LINK-001; UC-PACK-001 | DATA_STATE; HARD_BEHAVIOURAL | Session plan cần caregiver scope, entitlement, resolved result và assets | OD-026..OD-028 | OPEN |
| UC-PLAY-002 | UC-PLAY-001; UC-PACK-001 | DATA_STATE; HARD_BEHAVIOURAL | Episode chỉ phát chủ động từ plan và phải tới SCREEN_HANDOFF | OD-029..OD-031; ODG-004 | OPEN |
| UC-PLAY-003 | UC-PACK-001; UC-LINK-001; UC-PLAY-001 | DATA_STATE; HARD_BEHAVIOURAL | Fallback phải dùng nội dung đóng gói trước và không gọi runtime AI | OD-032..OD-034 | OPEN |
| UC-PLAY-004 | UC-PLAY-002; UC-PLAY-003 | DATA_STATE | Completion/summary cần một nhánh session hợp lệ đã kết thúc | OD-035..OD-037 | OPEN |
| UC-SUP-001 | UC-FAM-001; UC-COM-001; UC-ENT-001; UC-SEC-001 | DATA_STATE; SECURITY_CONTROL; DECISION_GATE | Support cần identity, order/ownership context và audited actions | OD-038..OD-040 | OPEN |
| UC-PRIV-001 | UC-FAM-001; UC-SEC-001; UC-SUP-001 | SECURITY_CONTROL; DATA_STATE; DECISION_GATE | DSR cần identity verification, legal workflow và record linkage | OD-041..OD-043 | OPEN |
| UC-SAF-001 | UC-SUP-001; UC-REL-001; UC-TWIN-001; UC-OPS-004; UC-SEC-001 | HARD_BEHAVIOURAL; DATA_STATE; DECISION_GATE | Incident/recall cần trace release, batch, support và containment | OD-062..OD-064 | OPEN |
| UC-OBS-001 | UC-SEC-001 | SECURITY_CONTROL; CONTRACT | Telemetry phải có redaction, access control và correlation | OD-068..OD-070 | OPEN |
| UC-SEC-002 | UC-FAM-003; UC-ENT-001; UC-SUP-001; UC-OBS-001 | DATA_STATE; SECURITY_CONTROL; DECISION_GATE | Risk response cần signals, ownership context, support và human review | ODG-007 | DEFERRED |
| UC-PLAT-001 | UC-SEC-001; UC-OBS-001; UC-REL-001 | SECURITY_CONTROL; CONTRACT; TEST_TRACE | Backup/restore và DR cần control, evidence và release/config baseline | ODG-007 | DEFERRED |
| UC-SCHOOL-001 | UC-CAT-001; UC-FAM-002; UC-ENT-001; UC-PACK-001; UC-SEC-001 | DATA_STATE; DECISION_GATE | Partner licensing tái sử dụng catalogue, tenant, entitlement và offline capability | ODG-005; ODG-007 | P2 DEFERRED |
| UC-RES-001 | UC-PRIV-001; UC-SEC-001; UC-OBS-001 | SECURITY_CONTROL; DATA_STATE; DECISION_GATE | Research cần consent/privacy, controlled access và provenance | ODG-006; ODG-007 | DEFERRED |

## 6. Sóng biên soạn requirement

| Sóng | Phạm vi | Điều kiện đầu vào | Điều kiện ra |
|---|---|---|---|
| W0 | Mười artefact chương trình | Kế hoạch đã được duyệt | Inventory, gap và trace seed được self-review |
| W1 | Security/privacy vocabulary và control xuyên suốt | W0 | Actor-role-permission crosswalk và decision gate rõ |
| W2 | Identity, household, device/session | W1 | Account, household, caregiver và device boundaries kiểm thử được |
| W3 | Catalogue, commerce, ownership/entitlement | W1; W2 phần identity | Payment/ownership conflict và compensation paths được xử lý hoặc block rõ |
| W4 | Knowledge, Card Master, Operator/Media Factory | W1 | Reviewer/agent boundary, provenance và immutable artifact chain rõ |
| W5 | Physical Factory và Twin | W4 | Edition, batch, proof, parity và compatibility được trace |
| W6 | Release, offline pack, incident/recall | W3; W4; W5 | Release/rollback/recall và offline last-known-good được trace |
| W7 | Scan, Linker, Play, support và platform recovery | W2; W3; W6 | End-to-end và negative/offline/recovery coverage đóng |
| W8 | Acceptance và traceability tích hợp | W1..W7 | Không còn orphan im lặng; gap còn mở có owner/gate |

W2 và W4 có thể chạy song song sau W1. Không được coi việc song song là quyền bỏ qua hard dependency.

Trong mọi sóng W2..W7, một Use Case có UI chỉ được coi là đủ bằng chứng trực quan khi:

- đã xác định Screen ID và plane;
- có đủ 15 state applicability;
- Screen Requirement có đủ 20 nội dung;
- source, manifest, render, acceptance và Codex task có đường dẫn truy vết;
- mọi render đến từ source chạy được;
- human reviewer đã được chỉ định và approval được ghi bởi chính con người đó.

Nếu Playwright/render tooling chưa có, task không được tự cài package. Prototype và requirement có thể tiếp tục ở trạng thái draft, nhưng visual evidence phải ghi `BLOCKED_TOOLING` và không được coi là `DONE` hoặc `APPROVED`.

## 7. Ánh xạ Codex task

| Task | Vùng requirement liên quan | Brief hiện có | Ghi chú chương trình |
|---|---|---|---|
| CODEX-000 | Nền tảng repository | Có | Không tạo functional behaviour |
| CODEX-010 | API/schema/event contracts | Có | Contract gap phải được version hóa ở task riêng được duyệt |
| CODEX-020 | Database, RLS, security foundation | Có | Không sửa migration/RLS trong chương trình requirement |
| CODEX-030 | Identity/household/device | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-040 | Knowledge/Card Master/Linker | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-050 | Factory workflow | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-060 | Release/offline pack | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-070 | Family runtime | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-075 | Operator console | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-080 | Commerce/entitlement | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-090 | Physical edition/Twin | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-100 | Security/SRE/IaC | Chưa có | `TASK BRIEF REQUIRED` |
| CODEX-110 | Vertical slice tham chiếu hiện tại | Có | Cần loại bỏ thiên lệch ví dụ và bổ sung dependency commerce trước khi dùng làm coverage proof |
| CODEX-120 | Provider adapters | Chưa có | `TASK BRIEF REQUIRED`; không khóa provider khi Owner Decision đang mở |
| CODEX-130 | Production hardening | Chưa có | `TASK BRIEF REQUIRED` |

Ánh xạ task chỉ là kế hoạch chuyển giao sau này, không cho phép triển khai trong giai đoạn này.

## 8. Decision gate theo cụm

| Gate | Use Case chính | Decision |
|---|---|---|
| Identity/household | UC-FAM-001..003 | OD-001..OD-006; ODG-007 |
| Catalogue/commerce | UC-MKT-001; UC-CAT-001; UC-COM-001 | OD-007..OD-013; ODG-007; ODG-011 |
| Ownership/offline | UC-ENT-001..002; UC-PACK-001 | OD-014..OD-019; ODG-003; ODG-007 |
| Scan/Linker/Play | UC-SCAN-001; UC-LINK-001; UC-PLAY-001..004 | OD-020..OD-037; ODG-004 |
| Support/privacy | UC-SUP-001; UC-PRIV-001 | OD-038..OD-043 |
| Operator/Media Factory | UC-OPS-001..003; UC-MEDIA-001 | OD-044..OD-052; ODG-007; ODG-010 |
| Physical/Twin | UC-OPS-004; UC-TWIN-001 | OD-053..OD-058 |
| Release/incident | UC-REL-001; UC-SAF-001 | OD-059..OD-064 |
| Security/observability/platform | UC-SEC-001..002; UC-OBS-001; UC-PLAT-001 | OD-065..OD-070; ODG-007 |
| School/research | UC-SCHOOL-001; UC-RES-001 | ODG-005..ODG-007 |

## 9. Rủi ro phụ thuộc đã biết

- 70 Owner Decision nguồn đều đang `OPEN`; register không có priority và dùng owner chung chung.
- Baseline API của 23 Use Case hiện hành gồm 20 `PARTIAL`, 3 `MISSING` và 18 blocker cho vertical slice.
- Không có ADR hiện hành để phân xử conflict kiến trúc.
- Feature Catalogue và Module Contracts độc lập không tồn tại; Feature Map là artefact suy dẫn ở trạng thái draft.
- Hai screen catalogue có số dòng khác nhau và chưa có precedence/version rõ.
- Actor/service identity chưa canonical có thể làm sai permission và separation of duties.
- Traceability cũ tham chiếu test không tồn tại và bỏ sót test hiện có.
- Task vertical slice hiện tại chưa khai báo dependency commerce và không đủ để chứng minh platform đa chủ đề.
- CAP-19, CAP-20, risk response và platform recovery chưa có accountable owner chuyên biệt.
- Bất kỳ chu trình phụ thuộc mới nào phát hiện khi viết chi tiết phải được ghi gap; không được tự phá vòng bằng giả định.
- Pattern Screen ID trong manifest và hai Screen Catalogue `F-*`/`FA-*` chưa có precedence; không tự cấp ID canonical để đóng xung đột.
- Logo hiện chỉ có raster nền sáng. Nhu cầu SVG, nền trong hoặc bản đảo màu phải ghi `[OWNER DECISION REQUIRED]`; không tự vẽ lại hoặc biến đổi logo.
- Chưa có Playwright/render harness trong repository; đây là blocker của PNG evidence, không phải quyền cài package.
- Chưa có human visual reviewer canonical; AI Agent không được điền tên giả, tự phê duyệt hoặc tạo visual baseline/golden.
