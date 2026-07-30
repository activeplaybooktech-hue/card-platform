# Functional Requirement Specification - Identity & Household

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Module | Identity & Household |
| Module kỹ thuật chính | `MOD-IAM` |
| Capability | `CAP-02`; `CAP-03`; `CAP-04` |
| Feature | `FAM-001`; `FAM-002`; `FAM-003` |
| Use Case | `UC-FAM-001`; `UC-FAM-002`; `UC-FAM-003` |
| Phiên bản | `1.1.0` |
| Ngày | `2026-07-23` |
| Trạng thái | `REQUIREMENT_APPROVED` |
| Baseline | `IDENTITY-HOUSEHOLD-1.1` |
| Quyền phê duyệt | Product/Security/UX Owner theo baseline ngày `2026-07-17` |
| Implementation | `TASK-IH-BE-001..005 — IMPLEMENTED_BACKEND_ONLY` |
| Giới hạn | UI, production provider/deployment và human visual approval chưa hoàn tất |

`UC-FAM-001`, `UC-FAM-002` và `UC-FAM-003` là ba Use Case canonical ở trạng thái `REQUIREMENT_APPROVED`. Mỗi ID chỉ có một file nguồn tại thư mục này. Ba backend slice tương ứng đã được triển khai; trạng thái UI và human visual approval vẫn được theo dõi độc lập.

## 2. Mục đích

FRS này xác định hành vi có thể kiểm thử cho vòng đời tài khoản người lớn, Household, ChildProfile phụ thuộc, thiết bị và phiên xác thực. Tài liệu hợp nhất baseline requirement 1.1 với OpenAPI, error/event/state/data contract đã phát hành và backend implementation evidence; nó không tự mở rộng sang UI, provider production, privacy workflow hoặc hành vi ngoài task đã duyệt.

## 3. Nguồn và thứ tự thẩm quyền

1. `AGENTS.md` và `docs/requirements/AGENTS.md` quy định ranh giới không được đánh đổi và phạm vi file.
2. Final Production Pack quy định baseline sản phẩm.
3. `ADR-001` và Owner Decision có trạng thái `APPROVED` điều khiển authorization, auth method, TTL, quota và Household governance của baseline 1.1.
4. Role, Permission, Business Rule, Screen, Error và State Transition Catalogue có thẩm quyền theo chiều tương ứng.
5. `contracts/openapi/platform-api-1.1.yaml`, event schemas, Error Catalogue và state-transition contract là wire/runtime contract hiện hành.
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
| Người lớn | Con người đã hoặc sẽ xác thực | `ADULT_PUBLIC`; `ADULT_AUTHENTICATED` | Chỉ self-scope identity/session; tuyệt đối không dùng account của người khác |
| Household Owner | Con người | `R-OWNER` | Quản trị Household, ChildProfile, member và device trong backend policy |
| Household Co-admin | Con người | `R-COADMIN` | Quyền `LIMITED` cần đặc tả action/resource/condition; không mặc nhiên có quyền Owner |
| Caregiver | Con người | `R-CAREGIVER` | Chỉ đọc/sử dụng tài nguyên được cấp; không quản trị Household mặc định |
| Người lớn được mời | Con người | `INVITED_ADULT` | Phải dùng account riêng và recipient-bound proof trước accept/decline |
| Support | Con người | `R-SUPPORT` | Intake/recovery có giới hạn; không tự grant ownership hoặc tự duyệt override |
| Security/Privacy Officer | Con người | `R-SECURITY` | Điều tra/risk/DSR theo least privilege và audit |
| Core API Identity | Hệ thống | `CORE_API_IDENTITY` | Canonical business boundary; provider nằm sau adapter/registry và không có domain permission |
| Nhà cung cấp xác thực | Bên ngoài | `[EXTERNAL PROVIDER]` | Không phải internal role; production adapter/configuration là deployment boundary riêng |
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
| `IH-01` | Người lớn đăng ký account | `UC-FAM-001` | Passkey primary/email OTP fallback đã duyệt; provider cụ thể là deployment boundary |
| `IH-02` | Đăng nhập bằng passkey | `UC-FAM-001` | Provider-neutral challenge seam đã phát hành và triển khai |
| `IH-03` | Email OTP fallback | `UC-FAM-001` | Purpose/TTL/replay/rate guard đã phát hành và triển khai |
| `IH-04` | Đăng xuất | `UC-FAM-001` | Current revoke và revoke-all đã phát hành và triển khai |
| `IH-05` | Khôi phục account | `UC-FAM-001` | Không tự chuyển ownership |
| `IH-06` | Recent-auth/step-up | `UC-FAM-001` | TTL/action matrix `OD-002` đã duyệt và thực thi server-side |
| `IH-07` | Tạo Household | `UC-FAM-002` | Quota/account policy đã duyệt và triển khai |
| `IH-08` | Mời member | `UC-FAM-002` | Create/read invitation đã triển khai; delivery/resend provider còn ngoài slice |
| `IH-09` | Accept/decline invite | `UC-FAM-002` | Recipient binding và terminal lifecycle đã triển khai |
| `IH-10` | Invite hết hạn/thu hồi | `UC-FAM-002` | Domain revoke/race có evidence; public revoke route và delivery/resend cần contract/task riêng |
| `IH-11` | Thay đổi role | `UC-FAM-002` | Recent-auth và Owner constraint |
| `IH-12` | Thu hồi member | `UC-FAM-002` | Revocation phải có hiệu lực và audit |
| `IH-13` | Member tự rời | `UC-FAM-002` | `[OWNER DECISION REQUIRED] ODG-014` cho trạng thái/side effect |
| `IH-14` | Owner muốn rời | `UC-FAM-002` | `OD-005`; `OD-006`; `OD-014`; `OD-042`; `ODG-014` |
| `IH-15` | Tạo ChildProfile | `UC-FAM-002` | Chỉ dữ liệu tối thiểu |
| `IH-16` | Sửa/archive ChildProfile | `UC-FAM-002` | Update/archive đã triển khai; restore/retention là boundary riêng |
| `IH-17` | Scope member theo ChildProfile | `UC-FAM-002` | Least privilege, không auto-share mọi child |
| `IH-18` | Đăng ký device | `UC-FAM-003` | Minimal `UNTRUSTED` registration đã triển khai; trust elevation là provider seam riêng |
| `IH-19` | Xem/thu hồi device | `UC-FAM-003` | Self-scope/recent-auth/version guard đã triển khai |
| `IH-20` | Xem/thu hồi auth session | `UC-FAM-003` | Self-scope revoke và stale-session denial đã triển khai; không nhầm với Play Session |
| `IH-21` | Shared Household Device Mode | `UC-FAM-003` | `OD-076 / ODG-016 RESOLVED`; Owner bật/tắt, adult active dùng account riêng, recent-auth 5 phút, tự khóa 300 giây, không queue offline |
| `IH-22` | Concurrent-use policy | `UC-FAM-003` | Ngưỡng/lease semantics còn `OD-003`; `ODG-017` |
| `IH-23` | New-device notification | `UC-FAM-003` | Channel/timing/retry/dead-letter/escalation còn `ODG-018` |
| `IH-24` | Account lock/risk recovery | `UC-FAM-001`; boundary `UC-FAM-003` | Risk response chi tiết thuộc `UC-SEC-002` |
| `IH-25` | Xóa account và xử lý dữ liệu liên quan | `UC-FAM-001`; dependency `UC-PRIV-001` | `OD-041..043`; `ODG-013..015`; không tự xóa entitlement |

## 9. Tóm tắt contract 1.1 và boundary còn lại

| Chiều | Baseline 1.1 đã phát hành/triển khai | Boundary chưa thuộc backend completion |
|---|---|---|
| OpenAPI | `platform-api-1.1.yaml`: identity/auth, Household/invite/member/ChildProfile và device/session operations | Public invite revoke, production provider callbacks, shared-device, concurrent lease, notification delivery và privacy execution cần task/version riêng |
| Schema/data | Identity/Household/device/session tables, constraints, forced RLS và generated contract types | Retention/deletion disposition và provider-owned secret material |
| State | `contracts/state-transitions/identity-household-1.0.csv` là released state contract của baseline requirement 1.1 | Self-leave, restore, shared-device, concurrent lease, notification delivery và privacy execution giữ deferred |
| Event | Identity, factor, recovery, Household, invite, membership, ChildProfile, device và session schemas | Outbox publisher/consumer deployment và future workflow events |
| Error | Versioned Identity/Family/Security errors đã có trong `operations/Error_Catalogue.csv` | Future provider availability/offline/shared-device/concurrency/privacy errors cần contract riêng |
| Test | Canonical Gherkin, unit, contract, integration, RLS, race và privacy-negative evidence | UI implementation/visual acceptance và production operational validation |

Compatibility 1.1 đã giải quyết hai conflict cũ:

- `display_name` trên legacy `POST /v1/families` được nới thành optional;
- client mới dùng nested ChildProfile operation bắt buộc cả `age_band` và `language_mode`; legacy operation giữ compatibility có kiểm soát.

## 10. Owner Decision và gap quản trị

| Nhóm | ID | Trạng thái | Cách xử lý trong FRS |
|---|---|---|---|
| Auth/recent-auth/quota | `OD-001..003` | `APPROVED` | Passkey/email OTP, TTL và quota áp dụng server-side theo policy version |
| Household governance | `OD-004..006` | `APPROVED` | Bốn Caregiver, đúng một Owner, tối đa một Co-admin và controlled transfer boundary |
| Ownership boundary | `OD-014`; `ODG-003` | `OPEN/GAP` | Không đồng nhất Household membership với OwnershipRight |
| Privacy/deletion | `OD-041..043` | `OPEN / UNASSIGNED` | Không chọn retention, entitlement disposition hoặc consent granularity |
| Security foundation | `OD-065..067`; `ODG-010` | `APPROVED` | Code-native policy registry, Core-API-only business access và dual-control break-glass |
| Candidate triage | `ODG-007` | `APPROVED_FOR_P0` | `UC-FAM-003` là P0 release gate |
| Screen authority | `ODG-009` | `APPROVED` | `F-*` là canonical Family App Screen ID namespace |
| IAM/account lifecycle | `ODG-013` | `APPROVED_FOR_1.1` | Canonical actors/service identities và implemented logout/revocation boundary |
| Household/ChildProfile lifecycle | `ODG-014`; `ODG-015` | `APPROVED_FOR_1.1_BOUNDARY` | Implemented invite/member/archive; self-leave/restore/retention không nằm trong completion claim |
| Invitation delivery | `ODG-020` | `OPEN / OUT_OF_SLICE` | Không tự tạo resend/channel/provider behavior |
| Device/session policy | `ODG-016`; `ODG-017`; `ODG-018` | `PARTIAL_RESOLVED` | Shared mode đã chốt theo OD-076; lease và notification ngoài lát cắt vẫn theo decision gate riêng |
| Contract authority | `ODG-019` | `RESOLVED_FOR_RELEASED_1.1` | Released OpenAPI/error/event/state/data artifacts là normative |
| Actor/permission vocabulary | `ODG-021` | `RESOLVED_FOR_IH-SEC-1.0.0` | `LIMITED` chỉ có hiệu lực tại target guard explicit; unknown mapping deny-by-default |

## 11. Artefact của module

| Artefact | Mục đích |
|---|---|
| `Business_Rules.csv` | Ánh xạ rule nguồn và cách thực thi requirement |
| `Screen_States.csv` | Màn hình/trạng thái nguồn, conflict và UI gap |
| `Error_Catalogue.csv` | Error nguồn, gap và recovery bắt buộc |
| `State_Transitions.csv` | Requirement transition inventory; released rows tham chiếu state contract, future rows giữ deferred |
| `API_Gap_Matrix.csv` | Compatibility/readiness matrix so với OpenAPI 1.1; chỉ future boundaries còn gap |
| `Event_Matrix.csv` | Released event mapping và future workflow boundary |
| `Data_Impact_Matrix.csv` | Released logical/runtime data mapping và retention boundary |
| Ba Use Case canonical ở thư mục gốc | Nguồn requirement duy nhất cho `UC-FAM-001..003` |
| Ba file `.feature` canonical | Acceptance tại `tests/acceptance/01_identity_household/` |
| `tasks/identity_household/TRACEABILITY_UPDATE.md` | Trace backend implementation evidence |

## 12. Cổng hoàn tất authoring

- [x] 25/25 coverage item có requirement, Gherkin và trace.
- [x] Ba Use Case có đủ nội dung bắt buộc của template.
- [x] Mọi command/action có backend permission hoặc gap rõ.
- [x] Mọi error có recovery hoặc fail-closed behavior.
- [x] Idempotency, concurrency và transaction boundary có negative acceptance.
- [x] Không có child authentication hoặc dữ liệu trẻ ngoài baseline tối thiểu.
- [x] Released endpoint/event/state/data được ghi đúng authority; future boundary giữ blocker thật.
- [x] Owner Decision approved và open được phân biệt; `UC-FAM-003` là P0 approved.
- [x] Traceability và các đường dẫn programme được đồng bộ.
- [x] Backend implementation evidence được ánh xạ; UI/human approval không bị nâng trạng thái.

Requirement approval đến từ baseline/Owner Decision đã ghi nhận; Codex không tự tạo approval mới và không tự phê duyệt visual.
