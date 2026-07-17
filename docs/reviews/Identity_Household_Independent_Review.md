# Identity & Household — Independent Senior BA Review

> Current status (2026-07-17): `SUPERSEDED_BY_APPROVED_BASELINE_1_1`. Nội dung từ mục “Historical review snapshot” trở xuống được giữ làm audit trail của lần review trước khi Owner phê duyệt; không còn là kết luận hiện hành.

## 0. Current re-review after Owner approval

**Kết luận hiện hành: CONTRACT/DATA READY — APPLICATION CODE, RUNTIME DB TESTS VÀ HUMAN VISUAL APPROVAL PENDING.**

Baseline `IDENTITY-HOUSEHOLD-1.1` đã đủ chi tiết để bắt đầu triển khai Core API/domain/data cho `UC-FAM-001..003` và dependency `UC-SEC-001`. Không được diễn giải trạng thái này thành code đã hoàn thành hoặc visual baseline đã được duyệt.

| Finding cũ | Trạng thái 2026-07-17 | Bằng chứng đóng / giới hạn còn lại |
|---|---|---|
| IH-B01 | CLOSED | Ba Functional Requirement và Gherkin `UC-FAM-001..003` đã tồn tại; UC-SEC-001 dependency cũng đã phát hành. |
| IH-B02 | CLOSED | Coverage matrix phân biệt `REQUIREMENT_APPROVED`, `CONTRACT_DATA_RELEASED_CODE_PENDING` và `EVIDENCE_INVENTORIED_HUMAN_REVIEW_PENDING`. |
| IH-B03 | CLOSED FOR 1.1 | Actor Catalogue và Identity/Household command-permission matrix là nguồn canonical, deny-by-default. |
| IH-M01 | CLOSED BY ODG-014 | Giữ ba Use Case; recovery, ownership, child archive và device/session là subflow có contract/task riêng, không phát minh UC mới. |
| IH-M02 | CLOSED FOR 1.1 | Error Catalogue phát hành lỗi OTP/replay/race/invite/member/child/device/session/audit; member-limit recovery không tạo upsell. |
| IH-M03 | CLOSED | State-transition contract 1.0 có trigger/from/to/actor/guard/invalid-transition behavior. |
| IH-M04 | CLOSED AT CONTRACT LEVEL | Expected-version, one-terminal invite, authorization-version và transaction guards đã đặc tả; runtime race tests còn phải triển khai. |
| IH-M05 | CLOSED AT CONTRACT LEVEL | Mọi POST trong OpenAPI 1.1 yêu cầu Idempotency-Key và X-Correlation-ID; replay/conflict semantics có error mapping. |
| IH-M06 | CLOSED AT DATA CONTRACT LEVEL | Migration 004 và state contract xác định atomic business write + audit + outbox; runtime DB integration còn phải chạy. |
| IH-M07 | CLOSED FOR 1.1 | Chín event schema Identity/Household, audit allowlist và correlation/idempotency linkage đã phát hành. |
| IH-M08 | PARTIAL — VISUAL GATE | Requirement–manifest–trace–task đã đồng bộ; 21 manifest/315 states/801 PNG. F-053/F-054/F-055 renderer và human visual approval còn pending. |
| IH-N01 | CLOSED | `ADULT_PUBLIC`, `ADULT_AUTHENTICATED`, `INVITED_ADULT`, Household roles và service identities đã canonical. |
| IH-N02 | CLOSED | FAM-003 được duyệt `P0` và là release gate theo ODG-007/015. |
| IH-N03 | CLOSED | OD-004 chốt quota không phụ thuộc plan; user copy không dùng upgrade/commerce recovery. |
| IH-N04 | CLOSED AT CONTRACT LEVEL | Logical model/constraints chỉ cho phép nickname, age band và language mode; cấm child credential và dữ liệu nhạy cảm; runtime tests pending. |

### Residual gates

- Core API, domain, mobile và worker implementation vẫn là `CODE_PENDING` theo task package.
- Môi trường review không có PostgreSQL runtime; migration/RLS/rollback mới `PASS_STATIC`, phải chạy `db:reset`, migration/integration và RLS tests trước merge.
- Active Playbook không cho AI tự đánh dấu human visual approval. 801 PNG là review candidate, không phải approved regression baseline.
- `F-053`, `F-054`, `F-055` chưa có renderer/PNG; `F-008` mới có first-direction render. Các quyết định privacy/alert/offline ngoài phạm vi 1.1 vẫn theo Owner Decision Register.

## Historical review snapshot — before baseline 1.1 approval

### 1. Phạm vi và kết luận tại thời điểm cũ

- Vai trò review: Senior BA Reviewer độc lập.
- Phạm vi change set: `master..HEAD` (`f3d8170`, `a2b8e56`), chỉ các artefact liên quan `MOD-IAM`, `FAM-001..003`, `UC-FAM-001..003` và dependency Security/Privacy trực tiếp.
- Không review code; không sửa requirement; không thay đổi hoặc đóng bất kỳ Owner Decision nào.
- Nguồn đối chiếu chính: Final Production Baseline, `operations/Identity_Household_Entitlement_Architecture.md`, Business Rules, Permission Matrix, Error Catalogue, Owner Decision Register, Screen/State Catalogue, programme maps và traceability mới.
- Giới hạn bằng chứng: môi trường không có Poppler/Python để trích PDF; nội dung semantic của `FINAL_End_to_End_Production_Specification.docx` cùng tên được dùng để đối chiếu. Không thực hiện review layout PDF.

**Kết luận lịch sử: BLOCKED FOR REQUIREMENT APPROVAL.** Programme inventory tại thời điểm đó có giá trị như backlog/coverage draft, nhưng chưa đủ để coi Identity & Household là requirement có thể triển khai hoặc nghiệm thu. Có **3 BLOCKER, 8 MAJOR, 4 MINOR và 2 OBSERVATION**.

## 2. Findings

### BLOCKER

#### IH-B01 — Không có Functional Requirement và Gherkin thực tế cho cả ba Use Case

Ba dòng index trỏ tới `UC-FAM-001_adult_account_lifecycle.md`, `UC-FAM-002_household_care_circle.md`, `UC-FAM-003_device_session_trust.md` và ba file `.feature`, nhưng cả sáu file đều không tồn tại. Vì vậy không có main/alternative/exception flow, pre/postcondition, command contract, authorization, transaction boundary, idempotency, concurrency, audit hay acceptance scenario để review. Việc dùng `SOURCE_REVIEW`/`PLANNED_WITH_OWNER_DECISIONS` không thay thế artefact.

- Bằng chứng: `docs/requirements/00_programme/Use_Case_Index.csv:2-3,26`; `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26`.
- Ảnh hưởng tiêu chí: 1–10, 13–15.
- Điều kiện đóng: tạo và phê duyệt requirement/Gherkin theo task riêng; finding này không yêu cầu nội dung cụ thể và không tự quyết Owner Decision.

#### IH-B02 — Coverage/status tạo false-positive về mức hoàn chỉnh

`COV-001` đánh dấu miền Identity & Household là `COVERED`; các feature `FAM-001..003` cũng có dòng `COVERED`, đồng thời khai báo `EVALUATED_15_STATES`, trong khi cùng dòng thừa nhận requirement chi tiết chưa approved, prototype/PNG chưa có và Screen ID còn thiếu. Ở cấp Use Case trạng thái lại là `INDEXED_PARTIAL_TRACE` hoặc `INDEXED_SOURCE_GAP`. Hai tầng status mâu thuẫn có thể làm governance gate hiểu sai rằng coverage chức năng/state đã hoàn tất.

- Bằng chứng: `docs/requirements/00_programme/Requirement_Coverage_Matrix.csv:2,34-35,56,61-62,85`.
- Ảnh hưởng tiêu chí: 2, 6, 13–15.
- Điều kiện đóng: status phải phân biệt rõ “đã kiểm kê/indexed” với “requirement/test/evidence đã tồn tại và được duyệt”; không tự nâng approval.

#### IH-B03 — Authorization contract chưa đủ cho các command cốt lõi

Trace hiện hành ghi rõ `R-OWNER:[THIẾU QUYỀN VÒNG ĐỜI TÀI KHOẢN]`; invitation/permission contract chưa đầy đủ; invited adult chưa có actor canonical; child-scope permission, owner succession, shared-device gate và self-service device permission chưa chốt. Permission Matrix không có verb cho register/login/recover/step-up/logout/revoke-session/accept-invite/decline-invite/create-family, nên không thể chứng minh backend authorization cho mọi command hoặc ánh xạ screen action sang backend rule.

- Bằng chứng: `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26`; `docs/requirements/00_programme/Use_Case_Index.csv:3`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:10-21`; `operations/Permission_Matrix.csv:1-7`.
- Ảnh hưởng tiêu chí: 4, 5, 12, 15.
- Điều kiện đóng: actor/permission vocabulary và backend enforcement point được authority có thẩm quyền phê duyệt; negative authorization scenarios tồn tại cho từng command.

### MAJOR

#### IH-M01 — Use Case decomposition còn thiếu các ranh giới nghiệp vụ độc lập

`UC-FAM-001` gộp đăng ký, đăng nhập, recovery, factor management và ownership recovery; `UC-FAM-002` gộp create household, child lifecycle, invite/accept/revoke, role/scope change và owner succession. Các hành vi này có actor, recent-auth, transaction, recovery và hậu quả bảo mật khác nhau. Child edit/archive và Shared Household Device Mode mới chỉ là screen candidate có ID/priority chưa chốt; J-08/J-10 vẫn `PARTIAL_COMPOSITE`. Ít nhất cần owner triage xem chúng là Use Case riêng hay subflow có contract độc lập; hiện chưa thể chứng minh Use Case coverage đầy đủ.

- Bằng chứng: `docs/requirements/00_programme/Use_Case_Index.csv:2-3,26`; `docs/requirements/00_programme/Requirement_Coverage_Matrix.csv:96-101,110`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:16,21`.
- Ảnh hưởng tiêu chí: 1, 7, 9, 14.

#### IH-M02 — Negative path và recovery chưa đủ để kiểm thử

Error Catalogue chỉ có 3 lỗi Identity và 4 lỗi Family. Chưa có lỗi/khôi phục cho OTP expired/replayed/rate-limited, duplicate account, recovery collision/takeover, invite revoked/already accepted/concurrent accept, last-owner removal, stale membership version, device/session already revoked, revoke-current-session, offline revoke propagation hoặc audit write failure tại command IAM. `FAMILY_MEMBER_LIMIT` đề xuất “nâng gói” dù giới hạn caregiver theo gói là `OD-004 OPEN`, tạo recovery phụ thuộc quyết định chưa chốt.

- Bằng chứng: `operations/Error_Catalogue.csv:2-8`; `operations/Owner_Decision_Register.csv:5`; `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26`.
- Ảnh hưởng tiêu chí: 2, 3, 7, 12, 13, 15.

#### IH-M03 — State inventory được suy diễn trước khi có state machine và transition contract

Visual backlog gán đủ 15 trạng thái cho 22 screen/candidate, nhưng trace nguồn ghi `[THIẾU STATE MACHINE IDENTITY]` và `[THIẾU STATE MACHINE HOUSEHOLD]`; FAM-003 cũng thiếu lifecycle state/event chuyên biệt. Không có trigger/guard/from/to nên không chứng minh được state nào reachable, exit nào hợp lệ, hoặc các trạng thái `READ_ONLY`, `CONFIRMATION`, `DESTRUCTIVE_CONFIRMATION`, `OFFLINE` có semantic nhất quán. Đếm `120/120`, `150/150` chỉ chứng minh đã điền applicability, không chứng minh reachability/exitability.

- Bằng chứng: `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26`; `docs/requirements/00_programme/Requirement_Coverage_Matrix.csv:16-17`; `docs/traceability/Screen_Visual_Traceability.csv`.
- Ảnh hưởng tiêu chí: 6, 7, 13–15.

#### IH-M04 — Race conditions chưa có guard hoặc expected outcome

Chưa có concurrency contract cho: hai lần accept cùng invite one-time; accept đồng thời revoke/expiry; hai admin đổi role/scope hoặc revoke cùng membership; hai lệnh create household/child do retry; xóa/transfer last owner đồng thời; recovery đồng thời với factor/session revoke; revoke device/session đồng thời refresh/offline-license issuance. Đây là các race trực tiếp trên invariants `BR-IAM-004..006` và security boundary.

- Bằng chứng: `operations/Business_Rules_Catalogue.csv:5-7`; `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26` (thiếu state machine/schema/event); `docs/requirements/AGENTS.md` mục Required use-case contents.
- Ảnh hưởng tiêu chí: 7, 9, 13, 15.

#### IH-M05 — Idempotency chưa được đặc tả cho POST commands

Baseline bắt buộc mọi POST command có idempotency/correlation ID, nhưng programme artefacts không nêu key scope, payload fingerprint, replay response hay conflict behavior cho CreateFamily, CreateChildProfile, InviteMember, AcceptInvite, ChangeRole/Scope, RevokeMember, RegisterDevice, RevokeSession và account recovery commands. Không có Gherkin để chứng minh duplicate delivery không tạo household/profile/invite/audit side effect trùng.

- Bằng chứng: `AGENTS.md` constraints 11–12; Final Baseline mục 11.1; `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26`.
- Ảnh hưởng tiêu chí: 8, 13, 15.

#### IH-M06 — Transaction boundary và atomicity chưa được xác định

Không có boundary cho các nhóm thay đổi cần nguyên tử: create household + owner membership; accept invite + consume token + create membership; revoke membership + invalidate refresh token + revoke offline authorization; role/scope change + authorization version; device revoke + session/offline-license invalidation; child archive + access/history effects. Thiếu transactional outbox/event mapping làm phát sinh trạng thái “DB đã đổi nhưng revocation/audit/event chưa phát”.

- Bằng chứng: `operations/Business_Rules_Catalogue.csv:6-7`; `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26` ghi thiếu schema/event; Final Baseline mục 11.1 yêu cầu transactional outbox.
- Ảnh hưởng tiêu chí: 7, 9, 10, 15.

#### IH-M07 — Audit contract chỉ tồn tại ở mức cờ catalogue

Error Catalogue có `audit_required=YES`, screen copy nhắc audit, nhưng không có audit event/schema cho identity/household, actor/subject/resource, before/after, reason, correlation/idempotency link, fail-closed boundary hay retention/access rule. Trace matrix xác nhận `[THIẾU EVENT IDENTITY]` và `[THIẾU EVENT HOUSEHOLD]`.

- Bằng chứng: `operations/Error_Catalogue.csv:2-8`; `docs/traceability/Initial_Traceability_Matrix.csv:2-3`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:13-20`.
- Ảnh hưởng tiêu chí: 10, 13–15.

#### IH-M08 — Traceability chưa đạt chuỗi bắt buộc

Chuỗi hiện dừng ở programme index/backlog: requirement, prototype, screenshot, manifest instance, acceptance Gherkin, implementation task brief và human visual approval đều chưa tồn tại hoặc `[PENDING]`. `UC-FAM-002` index chỉ nêu `OD-004..006`, nhưng child create/archive screens lại phụ thuộc `OD-036`, `OD-041`, `OD-043`; FAM-003 là programme-derived và chưa owner triage. Do đó mapping UC → BR → Screen → State → Evidence → Test → Task chưa toàn vẹn.

- Bằng chứng: `docs/requirements/00_programme/Use_Case_Index.csv:3,26`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:15-21`; `docs/traceability/Initial_Traceability_Matrix.csv:2-3,26`; `docs/traceability/Screen_Visual_Traceability.csv`.
- Ảnh hưởng tiêu chí: 12–15.

### MINOR

#### IH-N01 — Actor vocabulary không nhất quán

Baseline dùng `ACCOUNT_OWNER`/`FAMILY_ADMIN`/`CAREGIVER`, programme dùng `R-OWNER`/`R-COADMIN`/`R-CAREGIVER`, còn backlog dùng “Người lớn”, “Người lớn được mời” và “Người lớn đã xác thực” với marker thiếu canonical actor. Điều này làm Given/authorization assertion không ổn định.

- Bằng chứng: `operations/Use_Case_Index.csv:2-3`; `docs/requirements/00_programme/Use_Case_Index.csv:2-3`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:2-21`.
- Ảnh hưởng tiêu chí: 4, 13, 14.

#### IH-N02 — Priority của FAM-003 và các screen phụ thuộc chưa xác định

FAM-003 là capability bảo mật cốt lõi nhưng priority `UNASSIGNED`; nhiều screen revoke/shared-device cũng `UNASSIGNED`. Điều này không mâu thuẫn trực tiếp baseline nhưng ngăn lập release/acceptance gate nhất quán.

- Bằng chứng: `docs/requirements/00_programme/Feature_Map.csv:24`; `docs/requirements/00_programme/Use_Case_Index.csv:26`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:16-21`.
- Ảnh hưởng tiêu chí: 1, 14, 15.

#### IH-N03 — Recovery copy có nguy cơ vượt quyết định sản phẩm

`FAMILY_MEMBER_LIMIT` hướng người dùng “nâng gói”, trong khi `OD-004` về giới hạn caregiver theo gói vẫn OPEN và không có approved commerce behavior cho màn hình Household. Đây chưa phải bằng chứng Codex đã đóng Owner Decision, nhưng copy không nên được coi là approved recovery.

- Bằng chứng: `operations/Error_Catalogue.csv:6`; `operations/Owner_Decision_Register.csv:5`.
- Ảnh hưởng tiêu chí: 3, 12, 15.

#### IH-N04 — Child data minimization chưa có field-level enforcement evidence

Backlog đúng hướng khi chỉ nêu age band/language và không yêu cầu ảnh/giọng nói, nhưng requirement/schema/API chưa tồn tại để chứng minh allowlist field, optional nickname, rejection of exact DOB/photo/voice/free text, telemetry redaction và retention/archive behavior.

- Bằng chứng: `operations/Business_Rules_Catalogue.csv:8-9`; `data/Data_Dictionary.md:12-13,28`; `docs/traceability/Initial_Traceability_Matrix.csv:3`; `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv:15-16`.
- Ảnh hưởng tiêu chí: 11, 13–15.

### OBSERVATION

#### IH-O01 — Không phát hiện Owner Decision bị Codex tự đóng

`OD-001..006` vẫn `OPEN`; các candidate mới dùng `[OWNER DECISION REQUIRED]`, `SOURCE_GAP`, `BLOCKED` hoặc `PLANNED_WITH_OWNER_DECISIONS`. Không có bằng chứng status bị chuyển thành APPROVED hoặc quyết định production bị hard-code. Rủi ro còn lại là các state/copy suy diễn bị người đọc hiểu nhầm là approved (xem IH-B02, IH-N03).

#### IH-O02 — Không phát hiện yêu cầu thu thập thêm dữ liệu trẻ ở programme backlog

Các artefact hiện nhắc rõ child profile tối thiểu, không child credential, không exact DOB/photo/voice và không quảng cáo hành vi. Tuy nhiên chỉ có ý định tài liệu; enforcement chưa chứng minh (IH-N04).

## 3. Đánh giá theo 15 câu hỏi

| # | Câu hỏi | Kết quả | Finding chính |
|---:|---|---|---|
| 1 | Có Use Case bị thiếu không? | **CÓ / cần owner triage** | IH-B01, IH-M01 |
| 2 | Có chỉ mô tả happy path không? | **CÓ** ở mức artefact hiện có | IH-B01, IH-M02 |
| 3 | Có lỗi nào không có recovery không? | **CÓ / catalogue chưa đủ và một recovery phụ thuộc OD OPEN** | IH-M02, IH-N03 |
| 4 | Có command nào không có authorization không? | **CÓ** | IH-B03 |
| 5 | Có screen action nào không có backend rule không? | **CÓ** | IH-B03, IH-M08 |
| 6 | Có state không thể đến hoặc không thể thoát không? | **KHÔNG THỂ CHỨNG MINH; thiếu transition contract** | IH-M03 |
| 7 | Có race condition không? | **CÓ, chưa được xử lý** | IH-M04 |
| 8 | Có thiếu idempotency không? | **CÓ** | IH-M05 |
| 9 | Có thiếu transaction boundary không? | **CÓ** | IH-M06 |
| 10 | Có thiếu audit không? | **CÓ ở mức contract/event** | IH-M07 |
| 11 | Có dữ liệu trẻ bị thu thập thừa không? | **Chưa thấy yêu cầu thu thập thừa; thiếu enforcement evidence** | IH-N04, IH-O02 |
| 12 | Có Owner Decision nào bị Codex tự quyết định không? | **Chưa phát hiện quyết định bị đóng; có copy/state dễ bị hiểu nhầm** | IH-O01, IH-N03 |
| 13 | Gherkin có kiểm thử được không? | **KHÔNG; file chưa tồn tại** | IH-B01 |
| 14 | Traceability có đầy đủ không? | **KHÔNG** | IH-B02, IH-M08 |
| 15 | Module có mâu thuẫn với Final Baseline không? | **Có mâu thuẫn về mức tuyên bố hoàn chỉnh; chưa thấy mâu thuẫn product invariant đã được chốt** | IH-B02; các gap IH-B03, IH-M05–M07 là thiếu so với baseline |

## 4. Gate recommendation

- Không dùng `COVERED`, `EVALUATED_15_STATES` hoặc số dòng state làm bằng chứng Requirement Ready/Done cho Identity & Household.
- Không giao implementation business behavior cho `CODEX-030` trước khi có requirement/Gherkin, authorization vocabulary, state/transaction/idempotency/audit contract và resolution hoặc explicit blocking của các Owner Decision liên quan.
- Giữ nguyên mọi Owner Decision ở trạng thái hiện tại; reviewer này không đề xuất default sản phẩm và không sửa requirement.
