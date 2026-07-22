# Biên bản Rà soát Chương trình Yêu cầu

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Mã rà soát | RPR-000 |
| Ngày rà soát | 2026-07-14 |
| Trạng thái | `CONDITIONAL_PROGRAMME_READY_FOR_OWNER_AND_HUMAN_VISUAL_REVIEW` |
| Phạm vi | Mười artefact của Requirement Programme Plan và tích hợp Active Playbook Calm Wonder UI/UX |
| Đường cơ sở | Final Production Pack, các catalogue/contract hiện hành và Active Playbook Calm Wonder Design Pack |
| Quyền phê duyệt | Product Owner đối với hành vi; human visual reviewer đối với visual; AI Agent không có quyền approve hoặc publish |
| Kết luận giới hạn | Không phải phê duyệt requirement chi tiết, implementation hoặc production launch |

## 2. Kết luận trước

Chương trình đã tạo đủ inventory và trace seed để Product Owner rà soát:

- 12/12 miền bắt buộc được biểu diễn;
- 20/20 capability có feature;
- 27/27 feature có Use Case;
- 31 Use Case gồm 23 Use Case nguồn và 8 candidate suy dẫn ở cấp chương trình;
- 25/25 journey có mapping, trong đó 7 journey chỉ đạt `PARTIAL_COMPOSITE`;
- 15/15 module có technical owner label; chưa có accountable owner ID canonical cho 15 module;
- 18/18 role canonical có dòng trong Permission Matrix; còn actor/service identity gap và một conflict về AI Agent;
- 70/70 Owner Decision nguồn được ánh xạ, giữ nguyên `OPEN` và `UNASSIGNED`;
- 31/31 Use Case có dòng initial traceability; 23 dòng `PARTIAL`, 8 dòng `PLANNED_GAP`;
- không phát hiện ID trùng trong các inventory chính, tham chiếu treo hoặc chu trình phụ thuộc Use Case.

Chuẩn UI/UX đã được đưa vào governance programme theo cơ chế tự động: bất kỳ Functional Requirement nào có UI đều phải tạo/cập nhật bộ screen deliverable liên quan, đủ 20 nội dung màn hình, đủ 15 state applicability, `## EMOTIONAL AND TRUST DESIGN`, source chạy được, manifest, render/evidence, accessibility và human visual approval gate. Quy tắc này không cho phép sửa code production và không phải phê duyệt bất kỳ visual nào.

Kết luận có điều kiện vì source/decision/contract/test gap, xung đột Screen ID, thiếu render tooling và thiếu human reviewer canonical vẫn còn. Kết quả này không cho phép chuyển sang viết requirement chi tiết nếu chưa có task và plan approval riêng; cũng không cho phép tự đánh dấu visual là `APPROVED`.

## 3. Artefact đã rà soát

| STT | Artefact | Kết quả |
|---:|---|---|
| 1 | `docs/requirements/00_programme/Requirement_Programme_Plan.md` | Có; tiếng Việt; phạm vi và stop condition rõ |
| 2 | `docs/requirements/00_programme/Capability_Map.csv` | 20 bản ghi; 12 cột; parse hợp lệ |
| 3 | `docs/requirements/00_programme/Feature_Map.csv` | 27 bản ghi; 11 cột; parse hợp lệ |
| 4 | `docs/requirements/00_programme/Use_Case_Index.csv` | 31 bản ghi; đủ 16 trường bắt buộc; parse hợp lệ |
| 5 | `docs/requirements/00_programme/Requirement_Dependency_Map.md` | Có; 31 Use Case được đưa vào dependency/gate |
| 6 | `docs/requirements/00_programme/Requirement_Coverage_Matrix.csv` | 167 bản ghi; bao phủ inventory và aggregate source |
| 7 | `docs/requirements/00_programme/Functional_Requirement_Template.md` | Có đủ các mục bắt buộc trong rule biên soạn |
| 8 | `docs/decisions/Owner_Decision_Gaps.csv` | 70 dòng decision nguồn + 12 dòng ODG; không đóng decision |
| 9 | `docs/traceability/Initial_Traceability_Matrix.csv` | 31 bản ghi; 31/31 Use Case được map |
| 10 | `docs/reviews/Requirement_Programme_Review.md` | Biên bản này |

Không tạo requirement module chi tiết hoặc file Gherkin thực thi.

### 3.1 Artefact UI/UX đồng hành được đưa vào governance

| Artefact / quy tắc | Mục đích | Kết quả rà soát |
|---|---|---|
| `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md` | Trust Layer, Wonder Layer, token, brand, motion, accessibility và pattern bị cấm | Được tham chiếu bắt buộc |
| `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md` | Source hierarchy, state, viewport, render và Definition of Done | Được tham chiếu bắt buộc |
| `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md` | Đặc tả chi tiết từng màn hình | Phải khớp 20 nội dung và 15 state |
| `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv` | Inventory visual, blocker, status và human reviewer | Bắt buộc duy trì; không dùng để tự approve |
| `docs/traceability/Screen_Visual_Traceability.csv` | Trace chi tiết visual nhiều-nhiều | Bắt buộc duy trì với Use Case có UI |
| `.agents/skills/active-playbook-screen-design/` | Quy trình thực thi screen requirement | Đường dẫn canonical; không giữ bản Skill legacy trùng |
| `design/brand/` và `design/tokens/` | Asset/token canonical | Không tạo hành vi nghiệp vụ; không tự biến đổi logo |

Source Pack dùng cấu trúc Skill legacy; programme đã chuẩn hóa thành `.agents/skills/active-playbook-screen-design/` và không giữ bản trùng. Root Production Pack manifest không được ghi đè bởi manifest của Design Pack.

## 4. Phương pháp rà soát

1. Đọc CSV dưới dạng UTF-8 và kiểm tra số cột, dòng trống, ID trùng.
2. Kiểm tra liên kết `Capability -> Feature -> Use Case`.
3. Kiểm tra dependency chỉ trỏ tới Use Case tồn tại và chạy kiểm tra chu trình.
4. Đối chiếu Use Case với planned requirement path, Gherkin path và Codex task.
5. Đối chiếu role canonical với Permission Matrix; tách actor con người, actor bên ngoài, service identity, thiết bị và trẻ không xác thực.
6. Kiểm đủ `J-01` đến `J-25`.
7. Kiểm đủ `OD-001` đến `OD-070`, trạng thái và priority.
8. Kiểm test ID trong Initial Traceability chỉ tham chiếu ID thực sự có trong Test Catalogue.
9. Đối chiếu aggregate count của Business Rule, screen, transition, error, event, API, test và trace cũ.
10. Quét thiên lệch ví dụ nội dung và kiểm tra thay đổi ngoài allowlist.
11. Kiểm tra Functional Requirement Template có đủ 20 nội dung màn hình và nguyên văn heading `## EMOTIONAL AND TRUST DESIGN`.
12. Kiểm tra đủ 15 state và chỉ cho phép `APPLICABLE`/`NOT APPLICABLE` kèm lý do.
13. Kiểm tra source hierarchy, prototype/manifest/render/evidence, accessibility và human visual approval gate.
14. Kiểm tra chuỗi `Use Case -> Business Rule -> Screen -> State -> Prototype/component -> Screenshot PNG -> Acceptance Test -> Codex implementation task -> Human visual approval`.
15. Kiểm tra không có visual approval giả, reviewer giả, screenshot không có source hoặc golden baseline trước human review.

## 5. Sáu audit bắt buộc

| Mã | Kiểm tra | Phương pháp | Kết quả | Số lượng / ID | Mức độ | Hành động bắt buộc |
|---|---|---|---|---|---|---|
| REV-01 | Capability chưa có feature | Cross-join Capability Map với Feature Map | PASS | 0/20 orphan | Không | Duy trì kiểm tra khi thêm/sửa capability |
| REV-02 | Feature chưa có Use Case | Cross-join Feature Map với Use Case Index | PASS | 0/27 orphan | Không | Không coi 8 candidate là approved; giữ source-gap status |
| REV-03 | Actor chưa có permission | Role/Permission crosswalk và actor markers trong Use Case Index | CONDITIONAL | 18/18 role có permission row; 27 nhãn actor/identity cần phân loại; R-AGENT conflict | Cao | Chuẩn hóa actor/service identity; xử lý ODG-010 trước requirement Factory/Security |
| REV-04 | Module chưa có owner | Đối chiếu 15 Module Contract với programme map | CONDITIONAL | 0/15 thiếu technical owner; 15/15 thiếu accountable owner ID canonical | Trung bình | Gán accountable owner/reviewer trước authoring theo module |
| REV-05 | Journey chưa được bao phủ | Kiểm `J-01`..`J-25` trong Coverage Matrix | PASS có điều kiện | 0 uncovered; 7 `PARTIAL_COMPOSITE`: J-08, J-10, J-15..J-19 | Cao | Product Owner xác nhận split/merge Use Case và policy liên quan |
| REV-06 | Owner Decision chưa ánh xạ | Kiểm 70 ID nguồn trong Decision Gap và trace | PASS có điều kiện | 0 unmapped; 70/70 vẫn `OPEN`, priority `UNASSIGNED` | P0 theo gate nguồn nhưng priority decision chưa được gán | Product Owner gán priority và accountable owner; không dùng programme để tự đóng |

### 5.0A Audit tích hợp UI/UX bắt buộc

| Mã | Kiểm tra | Kết quả | Bằng chứng / giới hạn |
|---|---|---|---|
| UI-REV-01 | Functional Requirement có UI tự động kích hoạt screen deliverable | PASS | Programme Plan, Functional Requirement Template và `docs/requirements/AGENTS.md` cùng quy định; vẫn phải qua plan-only gate |
| UI-REV-02 | Source hierarchy không cho ảnh độc lập làm source of truth | PASS | Requirement/BR/decision → token/asset → source chạy được → render → human baseline |
| UI-REV-03 | Đủ 20 nội dung màn hình | PASS | Template có bảng đối chiếu 1–20; thiếu mục không được coi là hoàn tất |
| UI-REV-04 | Đủ 15 state applicability | PASS | Template liệt kê đủ 15 state và yêu cầu `APPLICABLE`/`NOT APPLICABLE` kèm lý do |
| UI-REV-05 | Trust Layer và Wonder Layer | PASS | Scope, pattern bị cấm và `SCREEN_HANDOFF` được ghi rõ; không biến tỷ lệ cảm xúc thành claim khoa học |
| UI-REV-06 | Prototype, manifest, render và evidence | CONDITIONAL | Quy tắc đầy đủ; môi trường chưa có Playwright/render harness nên PNG evidence phải ghi `BLOCKED_TOOLING`, không tự cài package |
| UI-REV-07 | Accessibility/trust/child-safety/ethical conversion | PASS ở cấp template | Việc pass cho từng màn hình chỉ được ghi khi có acceptance evidence thực tế |
| UI-REV-08 | Human visual approval | BLOCKED theo từng màn hình | Chưa có human reviewer canonical; AI Agent không được tự điền, approve hoặc tạo baseline/golden |
| UI-REV-09 | Screen ID và manifest compatibility | BLOCKED | Hai catalogue `F-*`/`FA-*` và schema pattern chưa có precedence; xem `ODG-009` |
| UI-REV-10 | Logo/token | CONDITIONAL | Chỉ có raster nền sáng; SVG/nền trong/inverse cần `[OWNER DECISION REQUIRED]`; không tự biến đổi logo |
| UI-REV-11 | Inventory wave Identity & Household | PASS có điều kiện ở cấp lập kế hoạch | 22 screen/candidate và 330 dòng state trace; ba placeholder `ID-REQUIRED`; không prototype/PNG/manifest instance/visual approval; module khác là `NOT_ASSESSED_CURRENT_WAVE` |

Không có dòng `PASS` nào ở bảng này là phê duyệt một màn hình cụ thể. Đây chỉ là kết quả kiểm tra governance/template.

### 5.1 Capability chưa có feature

Không có. Cả `CAP-01` đến `CAP-20` đều có ít nhất một Feature ID trong Capability Map.

Lưu ý: việc có feature không chứng minh source đã đầy đủ. `CAP-19` và `CAP-20` vẫn là source gap; các feature tương ứng không được coi là Product Owner-approved.

### 5.2 Feature chưa có Use Case

Không có. Cả 27 feature đều ánh xạ tới ít nhất một Use Case programme.

- 19 feature được tham chiếu trong Use Case Index nguồn;
- `SCHOOL-001` và `RIVE-001` chỉ xuất hiện trong trace/backlog nguồn;
- 6 feature còn lại được suy dẫn ở cấp chương trình và đều ghi source gap/Owner Decision gap.

### 5.3 Actor chưa có permission hoặc identity canonical

18 role canonical đều có Permission Matrix row. Tuy nhiên các nhãn sau chưa có mapping hoàn chỉnh:

| Nhóm | Nhãn | Xử lý |
|---|---|---|
| Actor con người chưa canonical | Khách; người lớn được mời; người nhận quà; cán bộ quyền riêng tư; nhà cung cấp; QA sản xuất; người thẩm định bản sao số–vật lý; người phê duyệt độc lập; chỉ huy sự cố; quản trị viên trường học/đối tác; người chăm sóc tham gia | Cần canonical Role ID hoặc giải trình external/participant và permission scope |
| Provider bên ngoài | Nhà cung cấp xác thực; nhà cung cấp thanh toán; nhà cung cấp fulfillment | Cần trust boundary, callback permission và audit contract; không mặc nhiên trở thành internal role |
| Service identity | Dịch vụ quyền thụ hưởng; dịch vụ phát hành; Linker; session; Media Runtime; Media Worker; support; risk; recovery; tập định danh dịch vụ; các dịch vụ phát sinh dữ liệu | Cần service identity, action allowlist, least privilege và audit mapping |
| Thiết bị | Camera thiết bị | Không phải role con người; cần device permission/privacy boundary |
| Trẻ | Người tham gia không xác thực | `NOT_APPLICABLE` đối với Auth Role; tuyệt đối không tạo Auth User |
| Role có conflict | `R-AGENT` | Permission Matrix đang cho `LIMITED` ở một số cột approval, xung đột quy tắc cấm AI Agent approve; xem ODG-010 |

Hai primary actor chưa canonical là chỉ huy sự cố và quản trị viên trường học/đối tác.

### 5.4 Module chưa có owner

Không module nào thiếu technical owner label trong Final Specification/programme map:

`MOD-IAM`, `MOD-CATALOG`, `MOD-ENT`, `MOD-KNOW`, `MOD-CARD`, `MOD-LINKER`, `MOD-SESSION`, `MOD-PACK`, `MOD-FACTORY`, `MOD-MEDIA`, `MOD-PHYSICAL`, `MOD-TWIN`, `MOD-RELEASE`, `MOD-SUPPORT`, `MOD-AUDIT`.

Khoảng trống còn lại là 15/15 module chưa có accountable owner ID và reviewer canonical cho programme requirement. Technical module ID không được dùng thay cho trách nhiệm phê duyệt của con người.

### 5.5 Journey chưa được bao phủ

Không có journey hoàn toàn chưa được map. Bảy journey chỉ đạt `PARTIAL_COMPOSITE`:

- `J-08`, `J-10`: phụ thuộc candidate `UC-FAM-003`;
- `J-15`, `J-16`: gift/transfer đang nằm trong ownership lifecycle tổng hợp và chịu OD-014/015;
- `J-17`: replacement là nhánh support/physical tổng hợp;
- `J-18`: dispute/anti-abuse phụ thuộc candidate `UC-SEC-002`;
- `J-19`: account recovery và ownership recovery đang phân tán qua IAM, Support và Security.

Product Owner phải quyết định có tách thành Use Case độc lập hay giữ như flow trong Use Case cha. Programme không tự quyết định.

### 5.6 Owner Decision chưa ánh xạ

Không có decision nguồn bị bỏ sót:

- `OD-001`..`OD-070`: 70/70 có mapping;
- tất cả giữ `OPEN`;
- tất cả giữ priority `UNASSIGNED` vì register nguồn không có trường priority;
- accountable owner nguồn vẫn là mô tả chung;
- 12 ODG chỉ là gap ID của chương trình, không phải Owner Decision mới.

Ba ODG có tham chiếu ngược tới OD nguồn (`OD-010`, `OD-014`, `OD-031`). Đây là liên kết conflict/boundary, không phải bản sao hoặc thay đổi trạng thái decision.

## 6. Kiểm tra toàn vẹn bổ sung

| Kiểm tra | Kết quả |
|---|---|
| ID capability trùng | 0 |
| ID feature trùng | 0 |
| ID Use Case trùng | 0 |
| ID trace trùng | 0 |
| Capability tham chiếu feature/Use Case không tồn tại | 0 |
| Feature tham chiếu capability/Use Case không tồn tại | 0 |
| Use Case tham chiếu capability/feature không tồn tại | 0 |
| Dependency trỏ tới Use Case không tồn tại | 0 |
| Module ID ngoài danh mục 15 module | 0 |
| Use Case thiếu trường bắt buộc | 0 |
| Use Case thiếu initial trace row | 0 |
| Initial trace row thừa Use Case | 0 |
| Test ID không tồn tại trong Initial Traceability | 0 |
| Chu trình dependency Use Case | 0 |
| Miền A-L thiếu | 0 |
| Journey J-01..J-25 thiếu mapping | 0 |
| Owner Decision OD-001..OD-070 thiếu mapping | 0 |
| Dòng chứa hard-code theo ví dụ tham chiếu | 0 |
| File requirement chi tiết được tạo | 0 |
| File Gherkin thực thi được tạo | 0 |

## 7. Kết quả coverage nguồn

| Nguồn | Kỳ vọng / quan sát | Kết quả | Khoảng trống |
|---|---|---|---|
| Business Rules Catalogue | 114 / 114 | Inventory covered | 17 domain; chưa có rule domain riêng cho market, device trust, risk, school, research |
| Screen Spec Catalogue | 87 / 87 | CONFLICT | Catalogue legacy có 45 row; chưa có version/precedence, xem ODG-009 |
| State Transition Matrix | 96 / 96 transition, 8 state machine | PARTIAL | Thiếu state machine cho IAM/household/order/payment/offline pack/Twin/security/observability |
| Error Catalogue | 62 / 62 | Inventory covered | Candidate mới còn thiếu error domain |
| Event Catalogue | 10 / 10 | PARTIAL | Thiếu event cho IAM, household, commerce/payment/mandatory remedy, offline lifecycle, session completion, privacy, security, observability |
| API Gap Matrix | 23 / 23 Use Case nguồn | PARTIAL | 20 `PARTIAL`, 3 `MISSING`, 18 blocker vertical slice |
| Test Catalogue | 16 / 16 | PARTIAL | Coverage chưa khép kín với trace cũ |
| Requirements Traceability cũ | 21 / 21 | CONFLICT | 15 test reference không tồn tại; 10 test hiện có chưa được trace |
| Owner Decision Register | 70 / 70 | OPEN_MAPPED | Không có priority; owner chung chung |
| ADR | 0 hiện hành | MISSING | Không có nguồn giải quyết conflict kiến trúc |
| Reference Coverage Set | 0 | MISSING | Chưa có artefact chứng minh coverage đa chủ đề |
| Codex task brief | 4 / 15 | PARTIAL | 11 task chưa có brief |

### 7.1 Test/trace gap xác nhận

Test reference trong trace cũ nhưng không có trong Test Catalogue:

`TEST-FAM-002`, `TEST-CAT-001`, `TEST-COM-001`, `TEST-SCAN-001`, `TEST-PLAY-003`, `TEST-PLAY-004`, `TEST-SUP-001`, `TEST-OPS-001`, `TEST-OPS-002`, `TEST-OPS-003`, `TEST-OPS-004`, `TEST-SEC-001`, `TEST-OBS-001`, `TEST-SCHOOL-001`, `TEST-RIVE-001`.

Test hiện có nhưng không được trace cũ tham chiếu:

`TEST-PAY-001`, `TEST-LINK-002`, `TEST-LINK-003`, `TEST-FACT-001`, `TEST-FACT-002`, `TEST-REL-001`, `TEST-REL-002`, `TEST-TWIN-001`, `TEST-PHYS-001`, `TEST-PRIV-001`.

Initial Traceability Matrix chỉ dùng test ID có thật; không tự tạo test mới ở giai đoạn này.

## 8. Conflict và khoảng trống ưu tiên

1. Ownership baseline và `OD-014` chưa thống nhất về principal giữ ownership.
2. Permission của `R-AGENT` xung đột lệnh cấm AI Agent approve.
3. OpenAPI có payment path gắn provider cụ thể trong khi `OD-010` còn mở.
4. `OD-031` chỉ được chốt accessibility behaviour trong ranh giới không autoplay và bắt buộc `SCREEN_HANDOFF`.
5. Hai screen catalogue chưa có precedence.
6. Không có Feature Catalogue, Module Contracts độc lập, ADR hoặc Reference Coverage Set.
7. Tám candidate Use Case chưa được Product Owner chấp nhận, sửa, hoãn hoặc loại.
8. Actor/service identity và permission vocabulary chưa canonical.
9. CAP-19, CAP-20, risk/anti-abuse và platform recovery thiếu source behaviour/accountable owner đầy đủ.
10. Contract, state, event và test coverage chưa đủ để gọi requirement hoặc implementation là production-ready.
11. Task vertical slice hiện tại chưa thể hiện đủ dependency commerce và không chứng minh platform đa chủ đề.
12. 70 Owner Decision đều mở; không được biến recommended default thành production rule.
13. Screen ID chưa canonical giữa hai catalogue và manifest schema; không tự cấp ID mới để bỏ qua `ODG-009`.
14. Playwright/render harness chưa có; không tự cài package, không tuyên bố đã có deterministic PNG evidence.
15. Human visual reviewer chưa canonical; AI Agent không được tự approve, tạo reviewer giả hoặc lập baseline/golden.
16. Brand asset hiện chỉ có raster nền sáng; nhu cầu SVG, transparent hoặc inverse phải ghi `[OWNER DECISION REQUIRED]`.

## 9. Kiểm tra ngôn ngữ và tính độc lập chủ đề

- Tiêu đề, hướng dẫn, mô tả nghiệp vụ, gap và biên bản quản lý yêu cầu dùng tiếng Việt.
- Giữ nguyên ID, đường dẫn, enum trạng thái và thuật ngữ kỹ thuật cần thiết để máy đọc và truy vết.
- Không dùng ví dụ tham chiếu làm tên capability, feature, Use Case, rule hoặc acceptance path.
- Mô hình requirement yêu cầu capability dùng chung cho nhiều chủ đề và loại tri thức.
- Golden fixture hiện hành chỉ là test data; không được dùng để định nghĩa platform behaviour.

## 10. Phán quyết

**Có điều kiện — Programme và governance UI/UX đủ để Product Owner/human visual reviewer rà soát, chưa phải phê duyệt requirement chi tiết hoặc bất kỳ visual nào.**

Điều kiện tiếp theo:

1. Product Owner rà soát 8 candidate Use Case và 12 ODG.
2. Gán priority/accountable owner cho decision và accountable owner/reviewer cho module.
3. Xử lý các conflict ảnh hưởng boundary không được đánh đổi.
4. Chấp nhận authoring wave và dependency gate bằng task riêng.
5. Không bắt đầu requirement module chi tiết chỉ dựa vào biên bản này.
6. Với task requirement có UI đã được duyệt, tự động tạo/cập nhật screen requirement, prototype/manifest/render/evidence/acceptance/traceability liên quan; không cần nhắc lại nhưng vẫn phải qua plan-only gate.
7. Chỉ human visual reviewer có thẩm quyền mới được ghi visual `APPROVED`; thiếu render tooling hoặc reviewer giữ trạng thái `BLOCKED`/`REVIEW`.

## 11. Xác nhận dừng

Requirement Programme Plan và bước tích hợp chuẩn UI/UX kết thúc tại đây. Không tạo code production, migration, RLS, API implementation, contract production, requirement module chi tiết, Gherkin acceptance hoặc triển khai hàng loạt màn hình trong task hiện tại. Không visual nào được tự phê duyệt, merge hoặc push từ biên bản này.
