# Functional Requirement Specification - Identity & Household

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Module | Identity & Household |
| Module kỹ thuật chính | `MOD-IAM` |
| Capability | `CAP-02`; `CAP-03`; `CAP-04` |
| Feature | `FAM-001`; `FAM-002`; `FAM-003` |
| Use Case | `UC-FAM-001`; `UC-FAM-002`; `UC-FAM-003` |
| Phiên bản | `0.1.0` |
| Ngày | `2026-07-14` |
| Trạng thái | `DRAFT_WITH_OWNER_DECISIONS` |
| Baseline | Final Production Pack và Requirement Programme hiện hành |
| Quyền phê duyệt | Product Owner; tài liệu này không tự tạo phê duyệt |
| Giới hạn | BA/documentation; không sửa contract hoặc code production |

`UC-FAM-001` và `UC-FAM-002` là Use Case nguồn ở trạng thái `SOURCE_REVIEW`. `UC-FAM-003` là candidate `PROGRAMME_DERIVED`, priority `UNASSIGNED`, trạng thái `PLANNED_WITH_OWNER_DECISIONS`; việc mô tả candidate không đồng nghĩa Product Owner đã chấp thuận nó.

## 2. Mục đích

FRS này xác định hành vi có thể kiểm thử cho vòng đời tài khoản người lớn, Household, ChildProfile phụ thuộc, thiết bị và phiên xác thực. Tài liệu tạo đầu vào cho công việc contract có version và implementation task sau này, nhưng không tự tạo endpoint, schema, event hoặc policy production.

## 3. Nguồn và thứ tự thẩm quyền

1. `AGENTS.md` và `docs/requirements/AGENTS.md` quy định ranh giới không được đánh đổi và phạm vi file.
2. Final Production Pack quy định baseline sản phẩm.
3. Owner Decision/ADR chỉ có thẩm quyền khi có trạng thái `APPROVED`; hiện không có ADR Identity/Household và các Owner Decision liên quan vẫn `OPEN`.
4. Role, Permission, Business Rule, Screen, Error và State Transition Catalogue có thẩm quyền theo chiều tương ứng.
5. OpenAPI, schema và Event Catalogue hiện hành chỉ có thẩm quyền đối với phần contract đã tồn tại.
6. Data Dictionary quy định owner miền và invariant nguồn.
7. Matrix trong module này ghi requirement mapping hoặc gap; không thay thế contract production.

Khi hai nguồn mâu thuẫn hoặc hành vi chưa được chốt, FRS dùng `[OWNER DECISION REQUIRED]`. Giá trị làm việc tạm thời, nếu có, phải dùng `[ASSUMPTION]` và không được triển khai như policy production.

## 4. Phạm vi

### 4.1 Trong phạm vi

- Tài khoản xác thực chỉ dành cho người lớn và mỗi người lớn có account riêng.
- Đăng ký, passkey, OTP/fallback, đăng nhập, đăng xuất, recovery và recent-auth.
- Household, invitation, membership, role và phạm vi truy cập theo ChildProfile.
- ChildProfile tối thiểu, không có credential và không phải security principal.
- Trusted device, auth session, Shared Household Device Mode, concurrent-use và cảnh báo thiết bị mới.
- Khởi tạo yêu cầu xóa account và các side effect thuộc IAM; chuyển giao sang privacy/entitlement workflow được ghi dưới dạng dependency.
- Backend authorization, isolation, audit, correlation, idempotency, concurrency, privacy và recovery.

### 4.2 Ngoài phạm vi

- OwnershipRight, HouseholdAccessGrant, subscription, trial và offline-license policy chi tiết.
- Nội dung, Scan, Linker, Play Session, `SCREEN_HANDOFF` và runtime media.
- DSR fulfillment, legal hold adjudication và entitlement disposition ngoài ranh giới IAM.
- Thiết kế risk engine, fraud investigation hoặc break-glass implementation.
- Lựa chọn auth/provider, policy engine, notification provider hoặc hạ tầng production.
- Sửa OpenAPI, schema, database, RLS, ứng dụng, service, worker hoặc infrastructure.

## 5. Nguyên tắc không được đánh đổi

- Mỗi người lớn dùng account và audit identity riêng; không shared adult credential.
- Trẻ không đăng nhập, không có auth account, credential, session hoặc ownership principal.
- UI hiding không thay thế backend authorization; RLS chỉ là defense-in-depth.
- Không dùng IP, Wi-Fi, GPS hoặc vị trí chính xác làm khóa Household cứng.
- Không lưu token, OTP, recovery secret, raw child data hoặc dữ liệu vị trí chính xác trong log.
- Mọi command `POST` phải có idempotency key và correlation ID; các command cập nhật/thu hồi phải có replay protection tương đương và correlation ID.
- Audit của command nhạy cảm phải append-only và fail closed khi không ghi được bằng chứng bắt buộc.
- Không AI runtime trong phiên trẻ; AI Agent không approve/publish. Hai ranh giới này vẫn áp dụng dù module không triển khai nội dung.
- Không autoplay và `SCREEN_HANDOFF` vẫn là invariant xuyên nền tảng; module này không thay đổi chúng.

## 6. Tác nhân và ranh giới quyền

| Tác nhân | Loại | Mã/nhãn | Ranh giới |
|---|---|---|---|
| Người lớn | Con người đã hoặc sẽ xác thực | `[ACTOR GAP] Adult` | Cần vocabulary canonical trước contract; tuyệt đối không dùng account của người khác |
| Household Owner | Con người | `R-OWNER` | Quản trị Household, ChildProfile, member và device trong backend policy |
| Household Co-admin | Con người | `R-COADMIN` | Quyền `LIMITED` cần đặc tả action/resource/condition; không mặc nhiên có quyền Owner |
| Caregiver | Con người | `R-CAREGIVER` | Chỉ đọc/sử dụng tài nguyên được cấp; không quản trị Household mặc định |
| Người lớn được mời | Con người | `[ACTOR GAP] Invited Adult` | Phải đăng nhập account riêng trước accept/decline |
| Support | Con người | `R-SUPPORT` | Intake/recovery có giới hạn; không tự grant ownership hoặc tự duyệt override |
| Security/Privacy Officer | Con người | `R-SECURITY` | Điều tra/risk/DSR theo least privilege và audit |
| Nhà cung cấp xác thực | Bên ngoài | `[EXTERNAL PROVIDER]` | Không phải internal role; callback/trust contract còn thiếu |
| Trẻ | Người tham gia không xác thực | `NON_AUTH_PARTICIPANT` | Không có credential, role hoặc quyền backend độc lập |

## 7. Danh mục Use Case

| Use Case | File chi tiết | Mục tiêu |
|---|---|---|
| `UC-FAM-001` | `use-cases/UC-FAM-001_adult_account_lifecycle.md` | Duy trì vòng đời account người lớn an toàn và có thể recovery |
| `UC-FAM-002` | `use-cases/UC-FAM-002_household_care_circle.md` | Quản trị Household và care circle mà không biến trẻ thành Auth User |
| `UC-FAM-003` | `use-cases/UC-FAM-003_device_session_trust.md` | Quản trị device/session trust và concurrent-use theo policy server-side |

## 8. Ma trận bao phủ 25 mục tiêu

| ID | Mục tiêu | Use Case | Ranh giới |
|---|---|---|---|
| `IH-01` | Người lớn đăng ký account | `UC-FAM-001` | Auth method/provider còn `OD-001` |
| `IH-02` | Đăng nhập bằng passkey | `UC-FAM-001` | Capability bắt buộc; production readiness/provider còn mở |
| `IH-03` | OTP hoặc fallback | `UC-FAM-001` | Channel/provider matrix còn `OD-001` |
| `IH-04` | Đăng xuất | `UC-FAM-001` | `ODG-013`; atomic marker hay observable batch chưa được chốt |
| `IH-05` | Khôi phục account | `UC-FAM-001` | Không tự chuyển ownership |
| `IH-06` | Recent-auth/step-up | `UC-FAM-001` | TTL/action matrix còn `OD-002` |
| `IH-07` | Tạo Household | `UC-FAM-002` | Quota/account còn `OD-003` |
| `IH-08` | Mời member | `UC-FAM-002` | Quota/role còn `OD-004..005` |
| `IH-09` | Accept/decline invite | `UC-FAM-002` | Recipient dùng account riêng; decline lifecycle còn `ODG-020` |
| `IH-10` | Invite hết hạn/thu hồi | `UC-FAM-002` | TTL/revoke/resend/delivery còn `ODG-020` |
| `IH-11` | Thay đổi role | `UC-FAM-002` | Recent-auth và Owner constraint |
| `IH-12` | Thu hồi member | `UC-FAM-002` | Revocation phải có hiệu lực và audit |
| `IH-13` | Member tự rời | `UC-FAM-002` | `[OWNER DECISION REQUIRED] ODG-014` cho trạng thái/side effect |
| `IH-14` | Owner muốn rời | `UC-FAM-002` | `OD-005`; `OD-006`; `OD-014`; `OD-042`; `ODG-014` |
| `IH-15` | Tạo ChildProfile | `UC-FAM-002` | Chỉ dữ liệu tối thiểu |
| `IH-16` | Sửa/archive/restore ChildProfile | `UC-FAM-002` | `[OWNER DECISION REQUIRED] ODG-015` cho archive/restore/retention/downstream reference |
| `IH-17` | Scope member theo ChildProfile | `UC-FAM-002` | Least privilege, không auto-share mọi child |
| `IH-18` | Đăng ký device | `UC-FAM-003` | Quota/policy còn `OD-003` |
| `IH-19` | Xem/thu hồi device | `UC-FAM-003` | Recent-auth; online revoke có hiệu lực tức thời |
| `IH-20` | Xem/thu hồi auth session | `UC-FAM-003` | Không nhầm với Play Session |
| `IH-21` | Shared Household Device Mode | `UC-FAM-003` | `[OWNER DECISION REQUIRED] ODG-016`; adult gate bắt buộc, action/timeout còn mở |
| `IH-22` | Concurrent-use policy | `UC-FAM-003` | Ngưỡng/lease semantics còn `OD-003`; `ODG-017` |
| `IH-23` | New-device notification | `UC-FAM-003` | Channel/timing/retry/dead-letter/escalation còn `ODG-018` |
| `IH-24` | Account lock/risk recovery | `UC-FAM-001`; boundary `UC-FAM-003` | Risk response chi tiết thuộc `UC-SEC-002` |
| `IH-25` | Xóa account và xử lý dữ liệu liên quan | `UC-FAM-001`; dependency `UC-PRIV-001` | `OD-041..043`; `ODG-013..015`; không tự xóa entitlement |

## 9. Tóm tắt contract hiện hành và gap

| Chiều | Hiện có | Khoảng trống bắt buộc |
|---|---|---|
| OpenAPI | `createFamily`; `createChildProfile`; bearer JWT; idempotency/correlation parameters | Account/profile, auth orchestration, logout, step-up, recovery, delete request, invitation, membership, ChildProfile update/archive/scope, device/session, shared-device, concurrent lease và notification |
| Schema | Không có schema account/Household/invite/member/device/auth-session chuyên biệt | Cần contract task có version và compatibility analysis |
| State | Không có IAM/Household/Device/Auth Session state machine trong source matrix | Mọi state candidate trong module phải giữ `STATE_GAP_NOT_APPROVED` |
| Event | Event Catalogue không có Identity/Household/Device event | Mọi event candidate phải giữ `EVENT_GAP_NOT_APPROVED` |
| Error | Có 3 Identity, 4 Family, một số Privacy/Security error | Thiếu passkey/OTP/recovery/invite-revoke/last-owner/role/device/session/concurrency/delete errors |
| Test | Chỉ `TEST-FAM-001` hợp lệ | `TEST-FAM-002` trong trace cũ không tồn tại; Gherkin mới không tự tạo Test Catalogue ID production |

Hai conflict contract đã xác nhận:

- `createFamily` bắt buộc `display_name` trong OpenAPI, trong khi Screen Catalogue mô tả tên Household tùy chọn.
- `createChildProfile` không bắt buộc `language_mode`, trong khi `BR-IAM-007` và error source yêu cầu dữ liệu tối thiểu gồm age band và language mode.

Hai conflict này phải đi qua contract/versioning task; FRS không sửa OpenAPI hiện hành.

## 10. Owner Decision và gap quản trị

| Nhóm | ID | Trạng thái | Cách xử lý trong FRS |
|---|---|---|---|
| Auth/recent-auth/quota | `OD-001..003` | `OPEN / UNASSIGNED` | Không chọn provider, TTL hoặc số lượng production |
| Household governance | `OD-004..006` | `OPEN / UNASSIGNED` | Không chọn quota, số Owner hoặc succession policy |
| Ownership boundary | `OD-014`; `ODG-003` | `OPEN/GAP` | Không đồng nhất Household membership với OwnershipRight |
| Privacy/deletion | `OD-041..043` | `OPEN / UNASSIGNED` | Không chọn retention, entitlement disposition hoặc consent granularity |
| Security foundation | `OD-065..067` | `OPEN / UNASSIGNED` | Chỉ ghi dependency; không chọn policy engine/break-glass design |
| Candidate triage | `ODG-007` | `GAP` | `UC-FAM-003` không được nâng priority/status |
| Source authority | `ODG-008`; `ODG-009`; `ODG-012` | `GAP` | Giữ conflict/gap hiển thị; không tự tạo authority |
| IAM/account lifecycle | `ODG-013` | `GAP / UNASSIGNED` | Logout-all và deletion cancel/partial/completion chỉ là candidate state |
| Household/ChildProfile lifecycle | `ODG-014`; `ODG-015`; `ODG-020` | `GAP / UNASSIGNED` | Leave, invite và archive/restore fail closed tại decision gate |
| Device/session policy | `ODG-016`; `ODG-017`; `ODG-018` | `GAP / UNASSIGNED` | Shared mode, lease và notification không có default production |
| Contract authority | `ODG-019` | `GAP / UNASSIGNED` | API/state/event/error/schema candidate không phải production contract |
| Actor/permission vocabulary | `ODG-021` | `GAP / UNASSIGNED` | `LIMITED` không được hiểu là `ALLOW`; backend deny-by-default |

## 11. Artefact của module

| Artefact | Mục đích |
|---|---|
| `Business_Rules.csv` | Ánh xạ rule nguồn và cách thực thi requirement |
| `Screen_States.csv` | Màn hình/trạng thái nguồn, conflict và UI gap |
| `Error_Catalogue.csv` | Error nguồn, gap và recovery bắt buộc |
| `State_Transitions.csv` | Candidate state transition chưa phải production contract |
| `API_Gap_Matrix.csv` | Baseline operation và contract gap có version |
| `Event_Matrix.csv` | Event source/gap, payload tối thiểu và privacy |
| `Data_Impact_Matrix.csv` | Đọc/ghi, owner, classification, invariant và retention gap |
| `Identity_Household_Traceability.csv` | Trace 25 mục tiêu tới requirement và acceptance |
| Ba file `.feature` | Acceptance có thể kiểm thử; không tự tạo Test Catalogue ID |
| `Identity_Household_BA_Review.md` | Self-review, không thay thế review BA độc lập |

## 12. Cổng hoàn tất authoring

- [x] 25/25 coverage item có requirement, Gherkin và trace.
- [x] Ba Use Case có đủ nội dung bắt buộc của template.
- [x] Mọi command/action có backend permission hoặc gap rõ.
- [x] Mọi error có recovery hoặc fail-closed behavior.
- [x] Idempotency, concurrency và transaction boundary có negative acceptance.
- [x] Không có child authentication hoặc dữ liệu trẻ ngoài baseline tối thiểu.
- [x] Không endpoint/event/state candidate nào được trình bày như contract đã phê duyệt.
- [x] Owner Decision giữ `OPEN/UNASSIGNED`; `UC-FAM-003` giữ trạng thái candidate.
- [x] Traceability và các đường dẫn programme được đồng bộ.
- [x] BA self-review hoàn tất và các blocker vẫn hiển thị.

Các checkbox chỉ được đánh dấu theo bằng chứng sau khi toàn bộ artefact được kiểm tra; tài liệu không được chuyển `APPROVED` bởi Codex.
