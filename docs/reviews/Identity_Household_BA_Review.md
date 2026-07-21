# Biên bản Tự rà soát BA — Identity & Household

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Mã rà soát | `BA-REV-IH-001` |
| Ngày rà soát | `2026-07-14` |
| Module | Identity & Household |
| Use Case | `UC-FAM-001`; `UC-FAM-002`; `UC-FAM-003` |
| Trạng thái | `AUTHORING_REVIEW_COMPLETE_WITH_OWNER_BLOCKERS` |
| Readiness contract/implementation | `BLOCKED` |
| Đường cơ sở | Final Production Pack; Requirement Programme Plan; catalogue, OpenAPI, Data Dictionary, ADR và trace hiện hành |
| Người thực hiện | BA documentation task / Codex; không phải người phê duyệt |
| Quyền phê duyệt | Product Owner và các owner có thẩm quyền; biên bản này không phê duyệt requirement, contract hoặc implementation |

## 2. Kết luận trước

Bộ Functional Requirement cho Identity & Household đã hoàn tất cổng **biên soạn và truy vết có điều kiện** để Product Owner, Architecture, Security, Privacy, Legal và QA review:

- 3/3 Use Case có đủ 34 nội dung bắt buộc, được tổ chức trong 30 mục theo template hiện hành;
- 25/25 mục tiêu `IH-01` đến `IH-25` có một dòng trace riêng tới requirement, rule, screen, state, API, event, data, error và acceptance;
- 8 CSV của module/trace parse đúng, ID khóa chính duy nhất và mọi ma trận có trường coverage phủ đủ 25 mục tiêu;
- 141 scenario Gherkin được khai báo: 36 cho `UC-FAM-001`, 74 cho `UC-FAM-002`, 31 cho `UC-FAM-003`; 141/141 có primary scenario ID duy nhất;
- actor, backend authorization, recent-auth theo policy, privacy, audit, telemetry, transaction, idempotency, concurrency, recovery và NFR đều có tiêu chí kiểm thử;
- không tạo shared adult account, child login, runtime AI trong phiên trẻ, AI approval/publish, autoplay hoặc quyền dựa trên UI hiding;
- không sửa production code, migration, RLS, infrastructure hoặc production contract;
- các Owner Decision nguồn vẫn `OPEN/UNASSIGNED`; `ODG-013..021` vẫn là `GAP/UNASSIGNED/PROPOSED_GOVERNANCE_ACTION`.

Kết luận này **không** cho phép sinh production contract hoặc implementation task ngay. Các luồng có contract/state/event/error/schema thiếu hoặc Owner Decision mở phải tiếp tục fail closed hay giữ ở trạng thái candidate như ghi trong FRS.

## 3. Artefact đã rà soát

| Artefact | Kết quả định lượng | Kết luận |
|---|---:|---|
| `Identity_Household_FRS.md` | 12 mục tổng quan; 25/25 coverage item | PASS cho authoring |
| `UC-FAM-001_adult_account_lifecycle.md` | 30 mục; bao phủ `IH-01..IH-06`, `IH-24..IH-25` | PASS có Owner/contract blocker |
| `UC-FAM-002_household_care_circle.md` | 30 mục; bao phủ `IH-07..IH-17`, boundary `IH-25` | PASS có Owner/contract blocker |
| `UC-FAM-003_device_session_trust.md` | 30 mục; bao phủ `IH-18..IH-24` | PASS có Owner/contract blocker; vẫn programme-derived candidate |
| `Business_Rules.csv` | 32 dòng; 9 cột | PASS |
| `Screen_States.csv` | 24 dòng; 13 cột | PASS |
| `Error_Catalogue.csv` | 36 dòng; 15 cột | PASS |
| `State_Transitions.csv` | 62 dòng; 16 cột | PASS |
| `API_Gap_Matrix.csv` | 30 dòng; 19 cột | PASS; candidate không phải contract production |
| `Event_Matrix.csv` | 29 dòng; 16 cột | PASS; candidate không phải event contract production |
| `Data_Impact_Matrix.csv` | 17 dòng; 15 cột | PASS; schema/retention gaps còn hiển thị |
| `Identity_Household_Traceability.csv` | 25 dòng; 21 cột | PASS; 25/25 coverage |
| Ba file acceptance `.feature` | 141 scenario; 141 primary ID duy nhất | PASS cấu trúc; chưa phải bằng chứng runtime execution |
| `Owner_Decision_Gaps.csv` | thêm `ODG-013..021` | PASS quản trị; tất cả vẫn là gap |

Các đường dẫn chương trình của `UC-FAM-001..003` được đồng bộ tới thư mục `use-cases` và `tests/acceptance/identity_household`; không đổi priority, source status hoặc approval state.

## 4. Kiểm đủ 34 nội dung bắt buộc cho từng Use Case

Ba Use Case dùng cùng cấu trúc section. Một section có thể chứa nhiều nội dung bắt buộc nhưng không bỏ nội dung nào.

| # | Nội dung bắt buộc | Vị trí trong cả ba Use Case | Kết quả |
|---:|---|---|---|
| 1 | Metadata | §1 Siêu dữ liệu | PASS |
| 2 | Mục tiêu | §2 Mục đích và phạm vi | PASS |
| 3 | Actor chính/phụ | §3 Tác nhân | PASS |
| 4 | Trigger | §4 Điểm kích hoạt | PASS |
| 5 | Preconditions | §5 Điều kiện trước | PASS |
| 6 | Success postconditions | §6 Điều kiện sau | PASS |
| 7 | Minimum guarantees on failure | §6 Điều kiện sau, bảng bảo đảm tối thiểu khi lỗi | PASS |
| 8 | In scope/out of scope | §2 Mục đích và phạm vi | PASS |
| 9 | Main flow từng bước | §7 Luồng chính | PASS |
| 10 | Alternative flows | §8 Luồng thay thế | PASS |
| 11 | Exception flows | §9 Luồng ngoại lệ | PASS |
| 12 | Business Rules | §10 Quy tắc nghiệp vụ | PASS |
| 13 | Field validations | §13 Kiểm tra hợp lệ | PASS |
| 14 | Authorization | §11 Quyền và phân quyền | PASS có `ODG-021` blocker |
| 15 | Recent-auth requirements | §11; policy/action/resource binding | PASS có `OD-002` blocker; không hard-code TTL |
| 16 | Privacy | §2, §14, §20/21 và privacy acceptance | PASS có `OD-041..043` blocker |
| 17 | Audit | §21 Kiểm toán và nguồn gốc | PASS |
| 18 | UI screens và states | §12 Màn hình và trạng thái UI | PASS có screen authority gap |
| 19 | Data read/write | §14 Đọc và thay đổi dữ liệu | PASS có schema/retention gap |
| 20 | Transaction boundary | §15 Ranh giới giao dịch | PASS |
| 21 | Idempotency | §16 Tính an toàn khi gọi lặp | PASS |
| 22 | Concurrency | §17 Xử lý đồng thời | PASS |
| 23 | API mapping | §18 Ánh xạ API | PASS có contract blocker |
| 24 | Event mapping | §19 Sự kiện | PASS có event-contract blocker |
| 25 | Error-code mapping | §20 Lỗi và khôi phục | PASS có error-code gaps |
| 26 | Telemetry | §22 Dữ liệu vận hành | PASS |
| 27 | NFR | §23 Yêu cầu phi chức năng | PASS có SLO Owner gaps |
| 28 | Gherkin scenarios | §24 và file `.feature` tương ứng | PASS cấu trúc |
| 29 | Negative-security scenarios | §24 và các tag `negative-security`/`SEC` | PASS |
| 30 | Dependencies | §27 Phụ thuộc | PASS; module khác chỉ được tham chiếu, không mở rộng |
| 31 | Owner Decisions | §26 Quyết định và giả định | PASS; chỉ ghi `OPEN/GAP` |
| 32 | Traceability | §25 và trace CSV | PASS |
| 33 | Definition of Ready | §28 | PASS cho checklist; implementation vẫn blocked |
| 34 | Definition of Done | §29 | PASS cho checklist; implementation items chưa được đánh dấu hoàn thành |

## 5. Rà soát coverage theo trục chất lượng

| Trục review | Bằng chứng đã kiểm | Kết quả | Ghi chú còn mở |
|---|---|---|---|
| Actor/permission | Tách Adult Account Holder, Household role, invited adult, Support/Security service/human scope, ChildProfile `NON_AUTH`; backend guard ở từng command | PASS có điều kiện | Canonical actor và `LIMITED` semantics chờ `ODG-021` |
| Happy flow | Registration/login/recovery; Household/invite/member/child scope; device/session/shared/concurrency/notification | PASS | Chỉ được enable khi contract/policy tương ứng đã duyệt |
| Alternative flow | Fallback auth, decline/revoke/expiry, role/scope, offline/degraded, shared-mode exit, deletion outcome | PASS | Không biến alternative thành production default |
| Exception/recovery | Mọi error source/gap có system action, retry/recovery và audit flag | PASS | Error gap cần contract task |
| Validation/privacy | Identity binding, token/challenge one-time, child minimum-data/prohibited-data, device proof, redaction | PASS | Field requiredness conflict còn mở |
| Transaction | Account/factor/session, Household/member/invite/scope, device/lease, audit/outbox commit points | PASS | External provider compensation/reconciliation được tách rõ |
| Idempotency | Mọi POST command; same-key/same-payload, conflict payload, terminal replay | PASS | OpenAPI thiếu nhiều operation/schema |
| Concurrency | Unique account, invite terminal winner, role/revoke, archive/scope, revoke/session/lease races | PASS | Ordering/quota/lease policy chờ Owner |
| Audit | Success, denial, policy version, actor/action/resource, before/after version, correlation; fail closed khi critical audit lỗi | PASS | Retention/legal hold chờ Owner/Legal |
| Telemetry | Metrics/traces/logs không chứa secret, exact location hoặc child data ngoài mục đích | PASS | SLO định lượng chưa được phê duyệt |
| NFR | Security, privacy, reliability, accessibility WCAG 2.2 AA/48dp, observability, performance gap | PASS có điều kiện | Performance/SLO chưa được tự đặt |
| Owner mapping | OD/ODG ở metadata, rule, state/API/data/error/event/trace và DoR/DoD | PASS | Không gap nào được đóng |

## 6. Findings đã xử lý trong vòng self-review

Các chỉnh sửa sau là sửa tính nhất quán tài liệu, không phải quyết định sản phẩm:

| Finding | Mức | Cách xử lý | Bằng chứng |
|---|---|---|---|
| Recent-auth bị diễn đạt như bắt buộc cho action chưa có action matrix được duyệt | P1 | Chuyển thành guard có điều kiện theo policy/OD-002; Gherkin dùng policy fixture | `UC-FAM-001` §5/§8/§11/§13; `UC-FAM-003` §10/§11; feature tương ứng |
| Logout-all mâu thuẫn atomic và observable batch | P1 | Giữ cả hai là contract fixture candidate; invariant là all-or-clearly-partial, không bỏ sót im lặng | `IH-ST-042..044`; `GH-016..017` |
| `SERVICE_PERMISSION_DENIED` bị dùng cho human/child/device proof | P1 | Giữ mã này chỉ cho service identity; thêm error gaps cho principal, scope/operator và attestation | `GAP-IH-ERR-020..023`; `UC-FAM-003` §5/§13/§20 |
| State lifecycle thiếu logout-all, shared exit, lease renew, notification delivery, ChildProfile restore và deletion outcomes | P1 | Bổ sung candidate transitions và trace; tất cả vẫn `NOT_APPROVED`/Owner-blocked | `IH-ST-042..062`; `IH-EVT-029` |
| Acceptance có expected outcome tùy chọn hoặc không duy nhất | P2 | Thêm fixture/cột expected error và Scenario Outline có outcome xác định | `GH-016`; `GH-023`; `FAM003-DEG-01..02` |
| Scenario ID `OD-001..005` trùng namespace Owner Decision | P2 | Đổi thành `FAM002-ODGATE-001..005`; thêm ID riêng cho hai contract-conflict scenario | Feature `UC-FAM-002`; trace `IH-14`, `IH-25` |
| Candidate restore ChildProfile có state/event nhưng thiếu acceptance riêng | P2 | Bổ sung scenario fail-closed `FAM002-ODGATE-006` và trace vào `IH-16`; không enable restore khi `ODG-015` còn GAP | Feature `UC-FAM-002`; trace `IH-16` |
| Accessibility của device/session chưa có baseline đo được | P2 | Bổ sung WCAG 2.2 AA và touch target 48dp | `UC-FAM-003` §23 và acceptance accessibility |

## 7. Blocker còn lại — không được tự đóng

| Nhóm | ID | Trạng thái giữ nguyên | Điều bị chặn |
|---|---|---|---|
| Auth method/provider | `OD-001` | `OPEN / UNASSIGNED` | Production registration/login/fallback/provider contract |
| Recent-auth | `OD-002` | `OPEN / UNASSIGNED` | Action-to-TTL/AMR matrix |
| Household/device/concurrency quota | `OD-003` | `OPEN / UNASSIGNED` | Quota, lease, timeout/heartbeat và exception |
| Household governance | `OD-004..006` | `OPEN / UNASSIGNED` | Invite/member quota, Owner cardinality, succession |
| Ownership principal | `OD-014`; `ODG-003` | `OPEN/GAP` | Account/Household/OwnershipRight disposition |
| Privacy/deletion | `OD-041..043` | `OPEN / UNASSIGNED` | Retention, legal hold, consent, entitlement/child-data disposition |
| Security foundation | `OD-065..067` | `OPEN / UNASSIGNED` | Policy engine, break-glass và risk controls |
| Candidate authority | `ODG-007..009`; `ODG-012` | `GAP` | UC-FAM-003 triage, source/screen/module-contract authority |
| IAM/Household lifecycle | `ODG-013..015`; `ODG-020` | `GAP / UNASSIGNED` | Logout/delete, leave/Owner leave, ChildProfile archive/restore, invite lifecycle |
| Device/session | `ODG-016..018` | `GAP / UNASSIGNED` | Shared mode, concurrent lease, new-device notification |
| Contract and actor vocabulary | `ODG-019`; `ODG-021` | `GAP / UNASSIGNED` | Versioned API/state/event/error/schema và canonical permission semantics |
| OpenAPI conflict | Không có decision ID riêng ngoài `ODG-019` | `BASELINE_CONFLICT` | `display_name` requiredness và `language_mode` requiredness |

## 8. Bằng chứng kiểm tra tự động

| Kiểm tra | Kết quả |
|---|---|
| CSV parser | PASS: 8/8 CSV module/trace có độ rộng dòng nhất quán; không ID khóa chính trùng |
| Spreadsheet import | PASS: 8/8 CSV được import và inspect bằng workbook tooling |
| Matrix coverage | PASS: API, screen, state, event, data và error matrix đều phủ `IH-01..IH-25`; Business Rule được kiểm qua trace join |
| Trace referential integrity | PASS: 25/25 dòng; mọi matrix ID và requirement/feature path được tham chiếu đều tồn tại |
| Gherkin skeleton | PASS: 141/141 scenario có tag ID duy nhất, Given/When/Then; mọi Scenario Outline có Examples |
| Acceptance trace | PASS: mọi scenario ID được trace đều tồn tại trong feature file được liên kết |
| Owner gap status | PASS: `ODG-013..021` đều `GAP/UNASSIGNED/PROPOSED_GOVERNANCE_ACTION`; không có status cell phê duyệt mới |
| Runtime acceptance | Chưa chạy: đây là BA/documentation Gherkin và repository chưa cung cấp runner/step definitions cho module này |
| Production test suite | Không chạy: không có production code/contract/migration thay đổi |

## 9. Kiểm soát phạm vi thay đổi

Thay đổi chỉ nằm trong các vùng được phép:

- `docs/requirements/**`;
- `docs/decisions/**`;
- `docs/traceability/**`;
- `docs/reviews/**`;
- `tests/acceptance/**`.

Không có thay đổi tại `apps`, `services`, `workers`, `workflows`, `packages`, `supabase`, `infrastructure` hoặc production contract. Không có migration/RLS/infrastructure/production implementation nào được tạo.

## 10. Kết luận và handoff

| Cổng | Kết luận |
|---|---|
| BA authoring completeness | `PASS_WITH_OWNER_BLOCKERS` |
| Traceability completeness | `PASS` cho 25/25 mục tiêu |
| Security/privacy review readiness | `READY_FOR_REVIEW`, không phải approval |
| Product Owner review readiness | `READY_FOR_REVIEW`, toàn bộ decision/gap vẫn mở |
| Contract generation readiness | `BLOCKED` bởi `ODG-019`, OpenAPI conflicts và Owner Decisions |
| Implementation task readiness | `BLOCKED` cho đến khi DoR từng Use Case được thỏa |

Handoff tiếp theo phải là review có thẩm quyền và contract-first task riêng sau khi các blocker liên quan được quyết định. Không được dùng biên bản này để suy ra giá trị TTL/quota, provider, Owner model, retention, shared-device policy, lease semantics hoặc permission `LIMITED`.
