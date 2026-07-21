# UC-FAM-002 — Tạo Household, ChildProfile và quản lý vòng chăm sóc

> Tài liệu BA/FRS. Trạng thái `BLOCKED`, không phải phê duyệt sản phẩm hay contract. Mọi tên operation, schema, event hoặc error chưa tồn tại trong baseline đều được ghi rõ là `GAP`; chúng không phải production contract đã được duyệt.

## 1. Siêu dữ liệu

| Trường | Giá trị |
|---|---|
| Capability ID | `CAP-03` — Household & Care Circle |
| Feature ID | `FAM-002` |
| Use Case ID | `UC-FAM-002` |
| Tiêu đề | Tạo Household, ChildProfile tối thiểu và quản lý vòng chăm sóc |
| Miền / khối vận hành | Identity & Household / Family Runtime |
| Module owner chính | `MOD-IAM` |
| Module phụ | `MOD-AUDIT`; dependency boundary tới `MOD-ENT`, `MOD-PACK`, `MOD-SUPPORT` |
| Mức ưu tiên | `P0` theo Use Case Index hiện hành |
| Trạng thái requirement | `BLOCKED` — bản FRS sẵn sàng BA review nhưng chưa sẵn sàng implementation do Owner Decision và contract gap |
| Tham chiếu nguồn | Final Production Pack §§4, 6, 8, 10.2, 14, 15, 16; `docs/requirements/00_programme/Requirement_Programme_Plan.md`; `docs/requirements/00_programme/Use_Case_Index.csv`; `operations/Role_Catalogue.csv`; `operations/Permission_Matrix.csv`; `operations/Business_Rules_Catalogue.csv`; `operations/Screen_State_Catalogue.csv`; `ux/Screen_Spec_Catalogue.csv`; `operations/Error_Catalogue.csv`; `operations/State_Transition_Matrix.csv`; `operations/API_Gap_Matrix.csv`; `contracts/openapi/platform-api-1.0.yaml`; `contracts/Event_Catalogue.csv`; `data/Data_Dictionary.md`; `tests/Test_Catalogue.csv`; `docs/traceability/Initial_Traceability_Matrix.csv` |
| Owner Decision / gap | `OD-002`; `OD-003`; `OD-004`; `OD-005`; `OD-006`; boundary `OD-014`, `OD-042`, `ODG-003`; governance gaps `ODG-014`, `ODG-015`, `ODG-019`, `ODG-020`, `ODG-021`; tất cả giữ `OPEN/GAP` |
| Gherkin | `tests/acceptance/identity_household/UC-FAM-002_household_care_circle.feature` |
| Task Codex dự kiến | `CODEX-030 [TASK BRIEF REQUIRED]`; contract/migration/RLS task riêng chỉ được mở sau gate |
| Người biên soạn / người rà soát | Biên soạn: BA documentation task; rà soát bắt buộc: Senior BA, Product Owner, IAM/Security/Privacy Owner |
| Phiên bản / ngày | `0.1.0`; `2026-07-14` |

## 2. Mục đích và phạm vi

### 2.1 Mục tiêu

Cho phép một người lớn đã xác thực tạo ranh giới Household; mời và quản trị các người lớn khác bằng tài khoản riêng; tạo hồ sơ trẻ phụ thuộc với dữ liệu tối thiểu; và cấp quyền theo từng ChildProfile. Mọi thay đổi quyền phải được Core API authorization ở backend, có recent-auth khi policy yêu cầu, có audit, chống replay/race và không biến trẻ thành Auth User.

### 2.2 Trong phạm vi

- Tạo Household và membership của người tạo.
- Gửi, xem, chấp nhận, từ chối, hết hạn và thu hồi lời mời một lần.
- Xem thành viên; đổi role/scope; thu hồi thành viên; đặc tả candidate self-leave nhưng production gate giữ đóng theo `ODG-014`.
- Xử lý yêu cầu Owner rời Household ở trạng thái bị chặn cho đến khi `OD-005`/`OD-006` được quyết định.
- Tạo, sửa và archive ChildProfile tối thiểu.
- Gán và thu hồi phạm vi ChildProfile cho từng member; không tự chia sẻ tất cả ChildProfile.
- Vô hiệu hóa quyền server-side của member bị thu hồi và phát tín hiệu cho dependency quản lý session/offline authorization.
- Negative authorization, privacy, audit, telemetry, accessibility, idempotency và concurrency.

### 2.3 Ngoài phạm vi

- Đăng ký/đăng nhập/khôi phục tài khoản người lớn (`UC-FAM-001`).
- Thiết bị, session center, shared-device mode và concurrent play lease (`UC-FAM-003`).
- OwnershipRight, HouseholdAccessGrant, subscription/trial và pack ownership (`UC-ENT-001`, `UC-ENT-002`).
- Quy trình account deletion/DSR, legal hold hoặc retention (`UC-PRIV-001`); tài liệu này chỉ ghi dependency khi Owner/member rời hoặc xóa account.
- Support succession khi mất tài khoản; chỉ ghi điểm chặn `OD-006`, không thiết kế workflow thay `UC-SUP-001`.
- Nội dung, play session, AI/media, release hoặc manufacturing.
- Sửa OpenAPI, schema, database, RLS hoặc production code.

### 2.4 Nguyên tắc không được đánh đổi

- Mỗi người lớn dùng một Auth Account riêng; không shared credential.
- Trẻ chỉ là người tham gia phụ thuộc; ChildProfile không phải security principal, không credential và không login.
- UI hiding không thay backend authorization; RLS chỉ là defense-in-depth.
- Public Card ID không chứng minh membership, ownership hoặc authority.
- Không lưu ngày sinh chính xác, ảnh/video/giọng nói, biometric, chẩn đoán, trường học, vị trí chính xác hoặc free-text profile của trẻ trong v1.
- Không dùng dữ liệu ChildProfile/session cho quảng cáo hành vi hoặc bán dữ liệu.
- Luồng này không khởi tạo AI runtime, không approve/publish và không mở đường tắt vào Play Mode. Khi downstream chạy play, no-autoplay và `SCREEN_HANDOFF` vẫn bắt buộc.
- Mọi giới hạn số lượng, TTL, số Owner, succession, archive semantics và ownership/deletion boundary phải do policy có phiên bản và quyết định có thẩm quyền; không hard-code baseline đề xuất.

## 3. Tác nhân

| Tác nhân | Loại | Mã vai trò / định danh | Trách nhiệm | Quyền bắt buộc | Ghi chú |
|---|---|---|---|---|---|
| Adult tạo Household / Household Owner | Con người | adult account; sau tạo là `R-OWNER` / `ACCOUNT_OWNER` | Tạo Household; quản trị thành viên, role, ChildProfile và scope | `manage_child_profiles`; `invite_members`; `change_member_permissions` | Actor chính; recent-auth theo policy backend |
| Household Co-admin | Con người | `R-COADMIN` / `FAMILY_ADMIN` | Mời thành viên, quản lý ChildProfile; đổi quyền trong phạm vi `LIMITED` | `manage_child_profiles`; `invite_members`; `change_member_permissions=LIMITED` | Phạm vi `LIMITED` chưa canonical; không được tự diễn giải thành quyền Owner |
| Caregiver | Con người | `R-CAREGIVER` | Dùng ChildProfile đã được cấp; xem quyền của chính mình; yêu cầu self-leave candidate | `view_child_history=LIMITED`; downstream `start_play` | Không mời, đổi role, revoke hoặc sửa ChildProfile; self-leave bị chặn bởi `ODG-014` |
| Temporary Caregiver | Con người | `R-TEMP` | Vai trò thời hạn ngắn nếu được Product Owner duyệt | `start_play`; download `LIMITED` | P1; quota, TTL và semantics `[OWNER DECISION REQUIRED]` |
| Adult được mời | Con người | Auth Account riêng; chưa có family role | Xem inviter/role/scope/expiry rồi accept hoặc decline | Quyền theo signed invitation, bound tới đúng account | Không thể accept bằng account dùng chung hoặc account khác |
| Trẻ | Người tham gia không xác thực | Không áp dụng | Được người lớn lựa chọn ChildProfile cho trải nghiệm downstream | Không có permission | Tuyệt đối không là Auth User |
| Core API / IAM service | Hệ thống | Service identity riêng `[IDENTITY CONTRACT GAP]` | AuthN/AuthZ, validation, transaction, idempotency, outbox, audit | Least privilege | Không nhận service-role credential từ client |
| Notification delivery | Hệ thống/nhà cung cấp | `[PROVIDER/IDENTITY GAP]` | Chuyển lời mời mà không lộ token trong log | Chỉ payload tối thiểu | Delivery failure không được tạo membership |
| Audit/outbox dispatcher | Hệ thống | `MOD-AUDIT` service identity `[IDENTITY GAP]` | Gửi event tin cậy và lưu audit append-only | Append-only/write-only thích hợp | Domain mutation phải fail closed nếu không ghi được audit/outbox bắt buộc |
| Support/Security | Con người vận hành | `R-SUPPORT`, `R-SECURITY` | Điều tra hoặc xử lý succession qua Use Case khác | Không có quyền trực tiếp thay role/Owner trong UC này | Không được dùng break-glass để âm thầm bypass flow |

## 4. Điểm kích hoạt

- Adult đã đăng nhập chọn tạo Household.
- Owner/Co-admin mở `F-037` hoặc `FA-MEMBER-001` và chọn mời, đổi role, đổi scope hoặc revoke.
- Adult mở signed invite ở `F-009` và chọn accept; decline/revoke/resend semantics là candidate chịu `ODG-020`.
- Member chọn rời Household.
- Owner/Co-admin mở `F-010`/`FA-CHILD-001` để tạo, sửa hoặc archive ChildProfile.
- Hệ thống xác định invite đã tới `expires_at` và cần chuyển sang trạng thái hết hạn một lần.

## 5. Điều kiện trước

| ID | Điều kiện | Điểm thực thi | Kết quả khi không đáp ứng |
|---|---|---|---|
| `PRE-01` | Actor là adult account có session hợp lệ; không có child credential | Auth provider + Core API | `401`; không đọc/ghi Household |
| `PRE-02` | Actor không bị lock/suspend và đáp ứng risk/step-up policy | Core API | `AUTH_ACCOUNT_SUSPENDED` hoặc `AUTH_RECENT_LOGIN_REQUIRED`; recovery qua `UC-FAM-001` |
| `PRE-03` | Mọi command có `Idempotency-Key` và `X-Correlation-Id` hợp lệ | API gateway/Core API | Fail closed; contract gap vì baseline đang để correlation optional |
| `PRE-04` | Với action trên Household hiện hữu, membership của actor là `ACTIVE`, đúng Household và đủ role/scope | Backend policy guard | `FAMILY_ACCESS_DENIED`; không tiết lộ dữ liệu Household khác |
| `PRE-05` | Household/account/member quota được đọc từ policy có phiên bản | Backend policy service | Nếu policy chưa được duyệt hoặc không khả dụng: không hard-code; action chịu quota bị chặn/`DEGRADED` |
| `PRE-06` | Invite có chữ ký/digest hợp lệ, đúng recipient, chưa dùng, chưa revoke, chưa hết hạn | Core API trong transaction | Generic invalid/unavailable response; không membership |
| `PRE-07` | ChildProfile và mọi ID trong scope thuộc cùng Household và active; archive lifecycle chịu `ODG-015` | Core API + RLS defense-in-depth | Validation/access denied; không cross-household reference |
| `PRE-08` | Client gửi expected aggregate version cho update/role/scope/archive | Core API | `409` conflict; trả current version tối thiểu không lộ PII |
| `PRE-09` | Ranh giới Owner count/Owner leave/succession đã được PO duyệt nếu action tác động Owner | Gate `OD-005`, `OD-006`, `ODG-014` | Production action bị chặn `[OWNER DECISION REQUIRED]` |
| `PRE-10` | Ownership/deletion impact được giải quyết nếu leave/account deletion có thể tác động quyền mua | Gate `OD-014`, `OD-042`, `ODG-003` | Không transfer/revoke OwnershipRight trong UC này |

## 6. Điều kiện sau

### 6.1 Đảm bảo khi thành công

- Tạo Household: Household, membership khởi tạo của adult creator, aggregate version, audit và outbox được commit atomically; không có Household “mồ côi”.
- Gửi invite: chỉ lưu token digest/reference, role/scope/expiry/policy version; chưa cấp membership active hoặc access. Exact delivery/resend semantics chịu `ODG-020`.
- Accept: invite được tiêu thụ đúng một lần và membership/scope được commit atomically; retry cùng command trả kết quả cũ.
- Expire làm invite không thể accept theo `BR-IAM-005`. Decline/revoke terminal semantics chỉ áp dụng sau khi `ODG-020` được giải quyết; không xóa audit.
- Role/scope change: authorization mới có hiệu lực từ aggregate version mới; member chỉ thấy ChildProfile được cấp.
- Admin revoke: membership không còn cấp quyền server-side; revocation version/outbox được ghi để session/offline dependency xử lý; ownership ledger không bị sửa. Self-leave chỉ có đảm bảo này sau khi `ODG-014` được phê duyệt.
- ChildProfile create/edit chỉ lưu dữ liệu tối thiểu. Archive/restore bị chặn bởi `ODG-015`; nếu được duyệt thì không hard-delete ngoài policy và downstream phải tuân semantics có thẩm quyền.
- Mỗi mutation có actor identity, target, before/after version, reason khi cần, idempotency/correlation ID và audit append-only.

### 6.2 Đảm bảo tối thiểu khi thất bại

- Không có partial Household/member/ChildProfile/scope hoặc partial Owner transition.
- Không consume invite nếu membership/scope/audit/outbox không commit; không tạo membership nếu invite invalid.
- Không trả token, email đầy đủ, ChildProfile data, member existence hoặc Household metadata của ranh giới khác.
- Same-key/different-payload, stale version và race trả conflict có thể recovery; không “last write wins” im lặng.
- Delivery/provider timeout không được tạo membership. Trạng thái bền vững, retry/resend cụ thể là `[OWNER DECISION REQUIRED] ODG-020`; không tự tạo invite thứ hai.
- Audit/outbox bắt buộc không ghi được thì mutation fail closed và rollback.
- Owner leave/succession, archive semantics hoặc quota chưa chốt không được tự chọn default production.

## 7. Luồng chính

### 7.1 Tạo Household và ChildProfile tối thiểu

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| `MF-H01` | Adult | Mở `F-008` từ account đã xác thực | Hiển thị field theo contract hiện hành và conflict/gap rõ | UI `IDLE` | Đọc account eligibility, policy version |
| `MF-H02` | Adult | Nhập dữ liệu Household và gửi command | Kiểm tra session, recent-auth khi áp dụng, idempotency/correlation, field và quota policy | UI `CREATING` | Không log field PII |
| `MF-H03` | Core API | Khóa/kiểm tra eligibility và tạo aggregate | Tạo Household và membership của creator trong cùng transaction | `NONE -> ACTIVE` (state contract gap) | `family.family`; `family.family_member`; version |
| `MF-H04` | Core API | Ghi audit và outbox | Commit một lần rồi trả `family_id` | UI `SUCCESS` | `createFamily` hiện hữu; event Household-created là GAP |
| `MF-H05` | Owner/Co-admin | Chọn tạo ChildProfile ở `F-010` | Hiển thị privacy note, nickname tùy chọn, age band và language mode | UI `EDIT` | Không yêu cầu ngày sinh chính xác/ảnh/tên thật |
| `MF-H06` | Owner/Co-admin | Gửi profile tối thiểu | Backend kiểm tra role, Household boundary, fields, idempotency | UI `SAVING` | `createChildProfile` hiện hữu một phần |
| `MF-H07` | Core API | Tạo profile/audit/outbox atomically | Trả opaque `child_profile_id`; không credential | `NONE -> ACTIVE` (state gap) | Child profile created semantic event GAP |

### 7.2 Mời và gia nhập Household

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| `MF-I01` | Owner/Co-admin | Mở `F-038`, nhập recipient, role, ChildProfile/pack scope và expiry | Hiển thị scope rõ, không mặc định share mọi ChildProfile | UI `EDIT` | Đọc active members, active ChildProfiles, policy |
| `MF-I02` | Owner/Co-admin | Xác nhận gửi | Backend kiểm tra permission, recent-auth, quota trong transaction và recipient không phải actor dùng shared credential | UI `SENDING` (screen-state gap) | Invite command contract GAP |
| `MF-I03` | Core API | Tạo one-time signed invite/digest | Persist `ISSUED`, expiry, inviter, role/scope, policy version, audit/outbox | `NONE -> ISSUED` (state gap) | Không tạo active membership |
| `MF-I04` | Notification service | Gửi deep link/reference sau commit | Delivery result có retry riêng; không log raw token | UI inviter `SENT` | Delivery telemetry không chứa email/token |
| `MF-I05` | Invited adult | Mở invite bằng account riêng | Backend bind invite tới recipient; UI hiển thị inviter, role, ChildProfile/pack scope và expiry trước quyết định | `ISSUED` | `F-009 VALID` |
| `MF-I06` | Invited adult | Chọn accept | Backend khóa invite, kiểm tra chữ ký, recipient, expiry/revoke/use, quota và expected version | UI `SUBMITTING` | Accept contract GAP |
| `MF-I07` | Core API | Consume invite và tạo/activate membership + scope atomically | Trả Household tối thiểu, role/scope và version | `ISSUED -> ACCEPTED`; membership `NONE/INVITED -> ACTIVE` (state gaps) | Audit + outbox GAP |

### 7.3 Quản trị thành viên và quyền theo trẻ

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| `MF-M01` | Owner/Co-admin | Mở `F-037`/`F-039` | Backend trả member/invite list được phép, không dữ liệu ranh giới khác | UI `READY` | Member query contract GAP |
| `MF-M02` | Owner/Co-admin | Chọn đổi role hoặc scope | UI hiển thị hậu quả và yêu cầu recent-auth theo policy | UI `EDIT` | Không cho thao tác Owner nếu `OD-005` chưa chốt |
| `MF-M03` | Core API | Kiểm tra role matrix, target state, version và quota | Commit role/scope + audit/outbox atomically | `ACTIVE -> ACTIVE` version mới | Role/scope event GAP |
| `MF-M04` | Owner/Co-admin | Chọn revoke member và cung cấp xác nhận/lý do nếu policy yêu cầu | Backend re-check recent-auth và không tin role hiển thị trên client | UI `REVOKING` (state gap) | Member revoke command GAP |
| `MF-M05` | Core API | Commit membership removed + revocation version + audit/outbox | Mọi request server-side tiếp theo bị deny; downstream nhận revocation signal | `ACTIVE -> REMOVED/REVOKED` (state gap) | Không mutate OwnershipRight |
| `MF-M06` | Owner/Co-admin | Mở `F-040`, chọn member và tập ChildProfile cụ thể | UI không auto-select tất cả; archived/cross-household IDs không khả dụng | UI `EDIT` | Đọc active ChildProfiles |
| `MF-M07` | Core API | Validate full replacement/delta theo contract tương lai và expected version | Commit scope version mới; trả effective scope | UI `SAVED` | Scope schema/event GAP |

## 8. Luồng thay thế

### `AF-01 — Adult từ chối lời mời`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-01.1` | Invite hợp lệ, recipient chọn decline | `[OWNER DECISION REQUIRED] ODG-020`. Candidate sau phê duyệt: khóa invite, xác minh recipient, commit terminal state + audit; không membership/access | Khi gap còn mở, production command bị chặn; không tự chọn `DECLINED` semantics |

### `AF-02 — Invite hết hạn`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-02.1` | Server time >= `expires_at` theo TTL policy | Accept fail closed; expiration command idempotently đánh dấu hết hạn hoặc tính trạng thái hiệu lực | Recipient được hướng dẫn xin invite mới; không lộ Household |
| `AF-02.2` | Inviter muốn mời lại | Tạo invite mới với key/token/expiry mới sau permission/quota check | Invite cũ vẫn immutable/auditable |

### `AF-03 — Thu hồi invite chưa dùng`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-03.1` | Owner/Co-admin yêu cầu revoke invite | `[OWNER DECISION REQUIRED] ODG-020`. Candidate sau phê duyệt: conditional terminal transition, audit/outbox và link cũ vô hiệu | Khi gap còn mở, production command bị chặn; resend/new-invite behavior theo policy được duyệt |

### `AF-04 — Thành viên không phải Owner tự rời`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-04.1` | Active Co-admin/Caregiver chọn leave | `[OWNER DECISION REQUIRED] ODG-014`. Khi gap còn mở, backend chặn production command. Candidate sau phê duyệt phải xác thực đúng self membership và dùng revocation transaction đã được duyệt | Không tự chọn notice, side effect, rejoin hoặc recovery; membership giữ nguyên trong lúc gate đóng |

### `AF-05 — Owner muốn rời Household`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-05.1` | Actor hiện là Owner | Không tự hạ role, xóa Household hoặc chọn successor. `[OWNER DECISION REQUIRED] OD-005/OD-006` | Production flow bị chặn, UI giải thích và dẫn tới recovery/support phù hợp sau khi policy được duyệt |
| `AF-05.2` | Leave gắn account deletion/ownership | Không mutate entitlement/ownership; `[OWNER DECISION REQUIRED] OD-014/OD-042/ODG-003` | Handoff sang `UC-PRIV-001`/`UC-ENT-*` sau gate |

### `AF-06 — Sửa ChildProfile`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-06.1` | Owner/Co-admin có quyền, profile active | Validate field tối thiểu + expected version; commit before/after version, audit/outbox | Profile active version mới; session đang chạy không bị âm thầm rewrite |

### `AF-07 — Archive ChildProfile`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-07.1` | Actor chọn archive | Hiển thị impact; `[OWNER DECISION REQUIRED] ODG-015`; chỉ commit archive marker/scope effect sau policy có thẩm quyền | Khi gap còn mở, command bị chặn; không hard-delete history/profile hoặc tự chọn restore/retention semantics |

### `AF-08 — Thu hồi một phần ChildProfile scope`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-08.1` | Caregiver vẫn active nhưng scope giảm | Commit effective scope atomically; backend deny ChildProfile vừa thu hồi | Member giữ các scope khác; no implicit all-child access |

### `AF-09 — Người dùng hủy hoặc mất mạng`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-09.1` | Hủy trước submit | Không command, không mutation; chỉ telemetry tối thiểu nếu consent cho phép | Quay lại màn trước |
| `AF-09.2` | Offline trước submit | Các command quản trị bị vô hiệu hóa với recovery “thử lại khi có mạng”; không cấp quyền local/optimistic | Có thể xem cache tối thiểu nếu đã được phép; cache không là authority |
| `AF-09.3` | Timeout sau submit | Client retry cùng idempotency key/correlation chain | Trả kết quả đã commit hoặc thực hiện một lần; không tạo bản ghi trùng |

### `AF-10 — Accessibility và reduced motion`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-10.1` | Screen reader, keyboard/switch control, large text hoặc reduced motion | Role/scope/expiry/status và destructive confirmation có accessible name/state; focus trở lại điểm gây lỗi | Cùng kết quả nghiệp vụ như luồng chính, không phụ thuộc màu/chuyển động |

## 9. Luồng ngoại lệ

| Bước | Lỗi / mối đe dọa | Hành vi hệ thống | Khôi phục | Mã lỗi | Audit |
|---|---|---|---|---|---|
| `EF-01` | Actor không thuộc Household hoặc forged `family_id` | Deny tại backend trước khi đọc target | Chọn Household hợp lệ/đăng nhập lại | `FAMILY_ACCESS_DENIED` | Denied access, actor, target hash, correlation |
| `EF-02` | Caregiver gọi invite/role/revoke/profile-write API | Deny bất kể UI/claim client | Không retry nếu role không đổi | `FAMILY_ACCESS_DENIED` | Security denial |
| `EF-03` | Invite invalid signature, unknown hoặc recipient mismatch | Generic unavailable; không phân biệt existence | Yêu cầu inviter gửi lại | `[GAP: invite invalid/recipient mismatch]` | Risk signal không raw token |
| `EF-04` | Invite expired/used; hoặc candidate revoked/declined | Không consume, không membership; decline/revoke semantics chỉ sau `ODG-020` | Xin invite mới nếu approved policy cho phép | `FAMILY_INVITE_EXPIRED` hiện gộp expired/used; revoked/declined/replay code là GAP | Outcome + invite opaque ID |
| `EF-05` | Hai accept/revoke/expire cạnh tranh | Serial/conditional update; chỉ một terminal state thắng | Loser đọc trạng thái an toàn hiện tại | `[GAP: invite state conflict]` | Cả attempt và winner |
| `EF-06` | Quota thành viên bị đạt trong invite/accept race | Kiểm tra trong cùng transaction; loser fail | Revoke member cũ hoặc chờ PO policy | `FAMILY_MEMBER_LIMIT` | Policy version/quota outcome |
| `EF-07` | Same idempotency key, payload khác | Không chạy command | Tạo key mới sau khi người dùng xác nhận payload | `[GAP: family idempotency conflict]`; baseline chỉ có generic 409 | Audit conflict, không PII |
| `EF-08` | Expected version stale | Không last-write-wins | Reload diff/current effective role/scope rồi resubmit | `[GAP: household version conflict]` | Attempt/current version |
| `EF-09` | Recent-auth thiếu/hết hạn hoặc risk override | Fail closed | Step-up rồi replay command với challenge mới và same intent | `AUTH_RECENT_LOGIN_REQUIRED` | `auth_time`, AMR category, không secret |
| `EF-10` | Account suspended/locked | Deny | `UC-FAM-001` recovery/support | `AUTH_ACCOUNT_SUSPENDED` | Security event |
| `EF-11` | ChildProfile thiếu age band/language hoặc chứa dữ liệu cấm | Reject toàn bộ payload | Sửa field; không partial save | `CHILD_PROFILE_MINIMUM_DATA` hoặc `[GAP: prohibited child data]` | Validation category, không raw value |
| `EF-12` | Cross-household/archived ChildProfile trong scope | Deny toàn bộ scope mutation | Reload eligible profiles | `FAMILY_ACCESS_DENIED` / `[GAP: archived profile]` | Boundary denial |
| `EF-13` | Owner leave/change role khi policy chưa duyệt | Không commit | Chờ `OD-005/OD-006`; dùng recovery path đã duyệt | `[GAP: owner transition blocked]` | Decision gate ID |
| `EF-14` | Audit/outbox unavailable | Rollback domain transaction | Retry an toàn cùng key; alert operator | `500` `[GAP: audit/outbox unavailable]` | Hạ tầng ngoài transaction ghi alert tối thiểu |
| `EF-15` | Notification provider timeout | Không rollback invite đã commit hoặc tạo membership; retry/resend chịu `ODG-020` | Hiển thị delivery failure; không tự tạo invite/token mới | `[GAP: invite delivery pending]` | Delivery attempt/provider ref redacted |
| `EF-16` | Rate abuse / enumeration | Generic response, rate limit theo policy; không khóa chỉ theo IP/GPS | Retry sau `Retry-After` hoặc recovery | `RATE_LIMITED` | Risk telemetry hạn chế PII |
| `EF-17` | Thiếu correlation context | Reject command hoặc generate chỉ theo policy có audit; non-negotiable yêu cầu correlation | Client gửi UUID hợp lệ | `TRACE_CONTEXT_MISSING` | Alert engineering |
| `EF-18` | Revoke member nhưng downstream session/offline consumer lỗi | Membership vẫn revoked server-side; outbox retry; không khôi phục quyền | Retry event; alert khi vượt SLO; offline semantics theo dependency | `[GAP: revocation propagation]` | Revocation + retry/alert |

## 10. Quy tắc nghiệp vụ

| Mã quy tắc | Cách áp dụng requirement | Điểm thực thi | Tham chiếu kiểm thử |
|---|---|---|---|
| `BR-IAM-001` | Chỉ adult account được xác thực; mọi member là người lớn có account riêng | Auth + Core API | `FAM002-AC-006`, `SEC-001` |
| `BR-IAM-002` | Không API/UI/credential cho ChildProfile; trẻ không security principal | Contract + domain + UI | `FAM002-AC-024`, `SEC-010` |
| `BR-IAM-003` | Hành động nhạy cảm dùng recent-auth; exact action-to-TTL chịu `OD-002` | Backend policy | `SEC-007`, `FAM002-ODGATE-001` |
| `BR-IAM-004` | Mỗi active membership có role rõ và quyền tính từ role + state | Backend policy/RLS | `FAM002-AC-013`, `SEC-003` |
| `BR-IAM-005` | Invite có thời hạn cấu hình, signed/bound và chỉ dùng một lần | Core API | `FAM002-AC-007..010`, `CON-002` |
| `BR-IAM-006` | Revoke membership thu hồi refresh/offline authorization qua revocation mechanism | Core API + downstream event | `FAM002-AC-016`, `REC-005` |
| `BR-IAM-007` | Profile chỉ cần nickname tùy chọn, age band, language mode; không yêu cầu dữ liệu nhạy cảm | API/domain/UI | `FAM002-AC-020..022` |
| `BR-IAM-008` | Không quảng cáo/bán dữ liệu child/session | Data/telemetry policy | `PRIV-002` |
| `BR-ENT-006` | Caregiver chỉ dùng nội dung Owner cho phép trong scope; quyền mua không chuyển cho caregiver | Backend entitlement dependency | `FAM002-AC-026`, `SEC-005` |
| `BR-SEC-001` | Least privilege và service identity riêng | Policy/service guard | `SEC-003`, `SEC-009` |
| `BR-SEC-002` | Không service-role/admin credential ở client | Architecture/security test | `SEC-009` |
| `BR-SEC-003` | Audit append-only; correction là record mới | Audit store | `AUD-001`, `AUD-002` |
| `BR-OBS-001` | Correlation ID xuyên request/outbox/event | Gateway/Core API | `OBS-001` |
| `BR-OBS-002` | Log không chứa token, raw child data hoặc secret | Logging guard | `OBS-002` |
| `OD-004 gate` | Quota caregiver/Temporary Caregiver là policy versioned, không hard-code | Backend policy | `CON-001`, `FAM002-ODGATE-002` |
| `OD-005/006 gate` | Không tự quyết single/two Owner, last Owner leave hoặc succession | Core API feature gate | `FAM002-ODGATE-003`, `FAM002-ODGATE-004` |

## 11. Quyền và phân quyền

| Hành động | Tác nhân / vai trò | Quyết định | Thực thi tại backend | Phạm vi dữ liệu | Recent-auth / kiểm soát |
|---|---|---|---|---|---|
| Tạo Household | Adult account đủ điều kiện | `ALLOW` có điều kiện | Account eligibility + policy guard | Account self/new Household | Nếu đã có membership theo `F-008`; TTL `OD-002` |
| Xem Household/members | Active member | `LIMITED` theo role/self | Membership guard + field projection | Current Household only | Không mặc định; risk override có thể áp dụng |
| Gửi invite | `R-OWNER`; `R-COADMIN` | `ALLOW` theo canonical permission | `invite_members` guard | Current Household; role/scope allowed | `F-037` yêu cầu recent auth cho admin; TTL `OD-002` |
| Revoke/resend invite | `R-OWNER`; `R-COADMIN` | `BLOCKED/CANDIDATE` | Invite lifecycle gate | Current Household | `ODG-020`; exact semantics chưa được duyệt |
| Accept invite | Đúng invited adult account | `ALLOW` theo signed invite | Recipient binding + invite state guard | Invite projection only | Step-up nếu policy/risk yêu cầu |
| Decline invite | Đúng invited adult account | `BLOCKED/CANDIDATE` | Invite lifecycle gate | Invite projection only | `ODG-020`; exact terminal semantics chưa được duyệt |
| Đổi Caregiver/Co-admin role | `R-OWNER`; `R-COADMIN` | Owner `ALLOW`; Co-admin `LIMITED` | `change_member_permissions` guard | Non-Owner target trong Household | Recent-auth; semantics `LIMITED` `[OWNER DECISION REQUIRED]` |
| Thêm/xóa Owner | Mọi actor | `DENY/BLOCKED` đến khi `OD-005/006` chốt | Owner-transition gate | Household owner aggregate | Không có UI bypass |
| Revoke member khác | `R-OWNER`; `R-COADMIN` | Owner `ALLOW`; Co-admin `LIMITED` | Role hierarchy + target guard | Non-Owner membership | Recent-auth theo `OD-002`; audit reason policy gap |
| Self-leave non-Owner | Active adult member | `BLOCKED/CANDIDATE` | self-membership + governance gate | Chính membership | `ODG-014`; recent-auth/side effect/rejoin chưa duyệt |
| Owner self-leave | `R-OWNER` | `BLOCKED` | Last/owner transition guard | Owner membership/Household | `ODG-014`; `OD-005`, `OD-006`, `OD-014`, `OD-042` |
| Tạo/sửa ChildProfile | `R-OWNER`, `R-COADMIN` | `ALLOW` | `manage_child_profiles` guard | Active ChildProfile trong Household | Field policy hiện hành |
| Archive/restore ChildProfile | `R-OWNER`, `R-COADMIN` | `BLOCKED/CANDIDATE` | ChildProfile lifecycle gate | Profile trong Household | `ODG-015`; recent-auth/retention/side effects chưa duyệt |
| Xem ChildProfile/history | Owner/Co-admin; Caregiver | Owner/admin theo role; Caregiver `LIMITED` | Child-scope guard | Chỉ ChildProfile được phép | Không dựa UI selector |
| Gán/thu hồi ChildProfile scope | `R-OWNER`; `R-COADMIN` | Owner `ALLOW`; Co-admin `LIMITED` | role + scope + expected-version guard | Current Household/member/profile | Recent-auth theo `OD-002` |
| Family mutation trực tiếp | `R-SUPPORT`, `R-SECURITY`, `R-AGENT`, child | `DENY` trong UC này | Service/policy deny | Không áp dụng | Support succession là workflow khác; AI không approve |

### 11.1 Recent authentication / step-up

- Core API kiểm tra server-side `auth_time`/AMR và action/resource binding; timestamp hoặc flag do client gửi không có thẩm quyền.
- Invite, role/scope change, revoke, Owner transition và archive là các action cần action-to-TTL table. `[OWNER DECISION REQUIRED] OD-002` chưa phê duyệt TTL cụ thể; các số trong Decision Gap chỉ là đề xuất.
- Risk event, recovery gần đây hoặc session/device bị revoke phải có thể bắt step-up bất kể TTL; chính sách chi tiết thuộc `UC-FAM-001/003`.
- Step-up challenge phải chống replay và gắn actor + action + Household + nonce; failure không consume business idempotency result.

## 12. Màn hình và trạng thái UI

| Screen ID | Trạng thái | Điều kiện vào | Hành động khả dụng | Hành động bị vô hiệu/ẩn | Điểm thoát |
|---|---|---|---|---|---|
| `F-007` | `DEFAULT; DETAIL; CONSENT_REQUIRED` | First authenticated use | Xem/tùy chỉnh consent | Không gộp optional consent | `F-008` hoặc settings |
| `F-008` / `FA-FAM-001` | `IDLE/DEFAULT; CREATING/SAVING; VALIDATING; SUCCESS; DUPLICATE; LIMIT; ERROR; OFFLINE; ACCESS_DENIED` | Adult authenticated | Tạo, cancel, retry | Submit khi offline/invalid/policy unavailable | `F-010`, home, recovery |
| `F-009` | `VALID; SUBMITTING; ACCEPTED; DECLINED; EXPIRED; REVOKED; ALREADY_MEMBER; LIMIT; ERROR` | Signed invite mở bằng đúng account | Xem scope; accept/decline | Accept khi expired/revoked/wrong account | Household/home hoặc request new invite |
| `F-010` / `FA-CHILD-001` | `EDIT/DEFAULT; SAVING; SAVED; ERROR; CONFLICT; OFFLINE; ACCESS_DENIED; ARCHIVED` | Owner/Co-admin, Household active | Tạo/sửa; archive qua confirm | Credential/media/precise DOB fields; write khi offline | Home/member/scope screen |
| `F-037` / `FA-MEMBER-001` | `LOADING; READY; EMPTY; LIMIT_REACHED; INVITE_SENT; EXPIRED; ERROR; OFFLINE; ACCESS_DENIED` | Active authorized member | Owner/Co-admin invite/edit/revoke; member xem self | Admin action cho Caregiver | `F-038`, `F-039`, settings |
| `F-038` | `EDIT; SENDING; SENT; ERROR; CONFLICT; OFFLINE` | Owner/Co-admin + recent-auth policy | Chọn recipient/role/scope/expiry; send | Owner role/TTL/quota default chưa duyệt | `F-037`, invite detail |
| `F-039` | `ACTIVE; PENDING; REVOKING; REVOKED; CONFLICT; ERROR; ACCESS_DENIED` | Authorized Owner/Co-admin | Edit role/scope; revoke | Owner transition chưa duyệt; cross-household target | `F-037`, `F-040` |
| `F-040` | `EDIT; SAVING; SAVED; CONFLICT; EMPTY; ACCESS_DENIED; OFFLINE` | Authorized Owner/Co-admin | Chọn ChildProfile explicit; save | Archived/other-household profile; implicit select-all | `F-039`, `F-037` |
| `FA-SET-001` | `LOADING; READY; ERROR` | Authenticated member | Điều hướng Household/child/privacy | Hành động không có permission | Subscreen hoặc sign out |

UI phải thông báo lỗi bằng text, đưa focus tới summary/field, giữ dữ liệu không nhạy cảm khi retry, và có confirm rõ cho revoke/archive/leave. UI không hiển thị full recipient email/token hoặc profile ngoài scope. Play Mode không được chứa các màn quản trị này.

## 13. Kiểm tra hợp lệ

| Mã | Trường / aggregate | Quy tắc | Điểm thực thi | Lỗi / gap |
|---|---|---|---|---|
| `VAL-01` | `display_name` | OpenAPI hiện yêu cầu string 1..120; `F-008`/`FA-FAM-001` mô tả optional | API/domain/database | `[CONTRACT CONFLICT]` phải chốt required/optional; không tự mặc định |
| `VAL-02` | `region`, Household language | Có trên screen nhưng không có trong OpenAPI | Contract/domain | `[CONTRACT GAP]` allowed values/requiredness |
| `VAL-03` | Household/account eligibility | Không vượt policy số Household/account; exact limit `OD-003` | Backend transaction | `[OWNER DECISION REQUIRED]` / conflict |
| `VAL-04` | Invite recipient | Identifier hợp lệ theo auth method, normalized server-side; không trả account existence | Contract/backend | `[CONTRACT GAP]`; generic invalid |
| `VAL-05` | Invite role | Chỉ role canonical được phép; `R-TEMP` P1 và Owner invite phụ thuộc decision | Backend policy | Access denied/`[OWNER DECISION REQUIRED]` |
| `VAL-06` | Invite expiry | `expires_at` do server tính từ policy version; > issued time; duration chưa chốt | Backend | `BR-IAM-005`; `[OWNER DECISION REQUIRED] ODG-020` |
| `VAL-07` | Invite token | Entropy/signature/digest, recipient/resource binding, one-time, không plaintext at rest/log | Backend | `[CONTRACT/SECURITY GAP]` |
| `VAL-08` | Member quota | Đếm active/pending theo semantics được PO duyệt trong transaction | Backend | `FAMILY_MEMBER_LIMIT`; `OD-004` |
| `VAL-09` | `nickname` | Optional; max 80; không dùng như legal identity; chuẩn Unicode/trim rule là schema gap | API/domain | 422 `[SCHEMA GAP]` |
| `VAL-10` | `age_band` | Required; một trong 7 enum OpenAPI từ `0_5_MONTHS` tới `48_59_MONTHS` | API/domain/database | `CHILD_PROFILE_MINIMUM_DATA` |
| `VAL-11` | `language_mode` | BR yêu cầu; enum `VI`, `BRIDGE_VI_EN`, `EN`; OpenAPI hiện không đánh dấu required | API/domain/database | `[CONTRACT CONFLICT]` + `CHILD_PROFILE_MINIMUM_DATA` |
| `VAL-12` | Child data | Cấm exact DOB, photo/video/voice, biometric, diagnosis, school, precise location, free text | API/schema/domain | Reject toàn payload; `[ERROR CODE GAP]` |
| `VAL-13` | Accessibility/preferences | Chỉ field có schema/consent được duyệt; không dùng JSON chung để chứa dữ liệu trẻ bị cấm | API/domain | `[SCHEMA GAP]` |
| `VAL-14` | `child_profile_id[]` scope | Unique, active, thuộc cùng Household, actor có quyền thấy | Backend + RLS | `FAMILY_ACCESS_DENIED` / 422 |
| `VAL-15` | Member target | Active/pending state phù hợp; không self-elevate; không mutate Owner khi gate mở | Backend | 403/409 `[STATE GAP]` |
| `VAL-16` | `expected_version` | Bắt buộc cho update role/scope/profile/archive/leave | Contract/domain | 409 `[CONTRACT GAP]` |
| `VAL-17` | `Idempotency-Key` | 16..128 theo baseline; scoped actor+command+aggregate; payload canonical hash | Gateway/Core API | 409 `[ERROR CODE GAP]` |
| `VAL-18` | `X-Correlation-Id` | UUID, bắt buộc cho mọi command; baseline OpenAPI hiện optional | Gateway/Core API | `TRACE_CONTEXT_MISSING`; `[CONTRACT GAP]` |

## 14. Đọc và thay đổi dữ liệu

| Entity / aggregate | Module owner | Thao tác | Trường / phân loại | Bất biến | Retention / deletion |
|---|---|---|---|---|---|
| Adult Account / `iam.profile` | `MOD-IAM` | Read identity/eligibility | Adult identity; PII | Mỗi adult account riêng; child không row auth | Theo `UC-FAM-001/PRIV-001` |
| `family.family` | `MOD-IAM` | Create/read/version | `id`, display name, owner reference, version `[schema partial]` | Household boundary; Owner cardinality conflict `OD-005` | Household delete ngoài scope |
| `family.family_member` | `MOD-IAM` | Create/read/state/role update | adult user, role, status, joined time, version | Một effective membership/account/Household; quyền từ role+state | Không hard-delete audit; account delete boundary `OD-042` |
| Invitation `[DATA MODEL GAP]` | `MOD-IAM` | Create/consume/expire; candidate decline/revoke | digest/ref, recipient binding, role/scope, expiry, state, policy version | One-time; candidate terminal state immutable except audit correction | `ODG-020` TTL/resend/delivery/retention |
| `family.child_profile` | `MOD-IAM` | Create/read/update; candidate archive/restore | nickname, age band, language, approved accessibility fields, version, archive marker | No auth; minimal; no prohibited media/data | `ODG-015` archive/restore/history retention |
| Member–Child scope `[DATA MODEL GAP]` | `MOD-IAM` | Replace/append/revoke/version | member, ChildProfile, grant state/version | Same Household; no implicit all-child grant | Retention/audit policy gap |
| Revocation version/reference `[DATA MODEL GAP]` | `MOD-IAM` / dependency | Increment/read | membership/device/offline revocation ref | Removed member cannot pass server authorization | Offline expiry/propagation owned by downstream policy |
| OwnershipRight / AccessGrant | `MOD-ENT` | Read impact only | Opaque IDs/status | UC này không transfer/delete ownership | `OD-014`, `OD-042`, `ODG-003` |
| `audit.domain_event_outbox` | `MOD-AUDIT` | Append | event ID, aggregate/version, correlation | Same transaction as domain change | Append-only; retention policy owner gap |
| Audit record | `MOD-AUDIT` | Append | actor/action/target/before-after/reason/outcome | Không app/agent sửa/xóa | Privacy/legal retention via `UC-PRIV-001` |

### 14.1 Privacy

- Data minimization áp dụng cả request, response, cache, notification, audit và telemetry; không chỉ database row.
- Recipient chỉ thấy inviter, Household label tối thiểu, proposed role/scope và expiry cần cho quyết định; không thấy member/child details ngoài scope trước accept.
- Member list dùng projection theo role; Caregiver không được đọc contact/profile data không cần thiết của member khác.
- Nickname và ChildProfile ID không được đưa vào telemetry/log. Audit chỉ dùng opaque ID và before/after field category, trừ khi legal policy yêu cầu nội dung cụ thể.
- Notification không chứa invite token trong analytics/log, ChildProfile nickname, ownership secret hoặc full member list.
- Archive/account deletion không được diễn giải là hard-delete mọi ledger/audit; `OD-042` và `BR-PRIV-002` thuộc Privacy workflow.

## 15. Ranh giới giao dịch

1. **Tạo Household:** account eligibility/quota check, `family`, initial membership, aggregate version, audit và outbox là một transaction. Commit point là khi tất cả bản ghi trên bền vững. Không gửi notification/provider call trong transaction.
2. **Tạo invite:** permission/recent-auth/quota snapshot, invite digest/state, audit và outbox là một transaction. Delivery chạy sau commit; failure được retry idempotently. Delivery không phải bằng chứng membership.
3. **Accept/expire invite:** row/aggregate lock hoặc compare-and-set trên state+version; validate server time và recipient trong transaction; terminal transition, membership/scope (nếu accept), audit/outbox commit cùng nhau. Decline/revoke/resend dùng cùng nguyên tắc chỉ sau khi `ODG-020` được giải quyết; không consume token nếu membership/audit fail.
4. **Role/scope update:** authorization được tái kiểm tra trong transaction, không dùng snapshot UI; target membership + scope + aggregate version + audit/outbox atomic. Entitlement projection xử lý sau outbox nhưng server authorization dùng state mới ngay.
5. **Member revoke:** membership state, revocation version, role/scope closure, audit/outbox atomic. Online refresh/request bị deny sau commit. Self-leave chỉ dùng transaction này nếu `ODG-014` được phê duyệt; exact offline enforcement/propagation thuộc dependency.
6. **ChildProfile create/edit:** profile version, audit/outbox atomic. Archive/restore chỉ dùng archive marker và scope effects theo policy sau khi `ODG-015` được giải quyết; command production hiện không được bật.
7. **Fail closed:** thiếu policy version, recent-auth context, correlation, audit hoặc outbox thì rollback. RLS không thay thế service guard; kiểm tra authorization phải trước khi trả dữ liệu và lặp lại trước commit cho mutation.

## 16. Tính an toàn khi gọi lặp

| Command / callback | Key | Phạm vi | Cùng key + cùng payload | Cùng key + payload khác | Retention |
|---|---|---|---|---|---|
| Tạo Household (`createFamily`) | `Idempotency-Key` | actor + create-household intent | Trả cùng `family_id`/result | 409; không tạo Household thứ hai | `[OWNER DECISION REQUIRED]` policy retention |
| Tạo ChildProfile (`createChildProfile`) | Header key | actor + Household | Trả cùng profile ID; không fuzzy-dedupe nickname | 409 | Policy gap |
| Gửi invite; resend candidate | Header key | actor + Household + recipient intent | Trả cùng invite/ref/delivery state | 409 | Resend/retention chịu `ODG-020` |
| Accept invite; decline/revoke candidate | Header key + invite opaque ID | actor + invite + action | Trả terminal result đã commit nếu action được policy cho phép | 409; action khác dùng key khác | Decline/revoke/retention chịu `ODG-020` |
| Change role/scope | Header key + `expected_version` | actor + member/Household | Trả effective version | 409 | Policy gap |
| Revoke/leave member | Header key | actor + membership + action | Trả removed/current result | 409 | Policy gap |
| Edit ChildProfile; archive candidate | Header key + `expected_version` | actor + profile + action | Trả version/state trước đó đã commit nếu action được phép | 409 | Archive/restore chịu `ODG-015` |
| Expire invite system command | Natural key `invite_id + expires_at` | invite | No-op/return expired nếu đã terminal | Không áp dụng payload mutation | Theo invite retention |
| Outbox consumer | `event_id` | consumer + event | Acknowledge, không lặp side effect | Reject schema/version mismatch, DLQ/alert | Event policy gap |

Idempotency store phải bind canonical payload hash, actor và authorization context. Idempotent replay không được bỏ qua việc redaction; client đã mất quyền không được dùng replay để đọc response nhạy cảm cũ.

## 17. Xử lý đồng thời

| Tình huống | Phát hiện | Guard | Hành vi kỳ vọng | Test |
|---|---|---|---|---|
| Hai create Household cùng account | Unique/serial eligibility + idempotency | account/policy version | Tối đa số Household policy cho phép; loser conflict, không orphan | `CON-001` |
| Nhiều invite/accept tại quota boundary | Serializable count/lease hoặc aggregate version | Household + quota policy version | Chỉ số winner hợp lệ commit; loser `FAMILY_MEMBER_LIMIT` | `CON-002` |
| Accept vs candidate revoke/expire/decline | Conditional terminal transition | invite state/version + server time + `ODG-020` gate | Một terminal state thắng; candidate race chỉ test sau approved policy | `CON-003` |
| Hai accept/replay token | One-time unique consume + idempotency | invite digest/state | Một membership/result; replay không tạo quyền lần hai | `CON-004` |
| Role change vs revoke/self-leave candidate | Membership expected version | membership version + `ODG-014` gate | Revoke thắng thì role update không hồi sinh; self-leave race chỉ test sau approved policy | `CON-005`; `CON-008` |
| Hai Owner transition | Owner aggregate invariant | Household version + approved `OD-005/006` policy | Không chạy production trước decision; sau decision phải atomic | `FAM002-ODGATE-003` |
| Scope update vs ChildProfile archive candidate | Household/profile versions | both expected versions + `ODG-015` gate | Sau approved policy không scope tới archived profile; loser reload/retry | `CON-006` |
| Hai edit/archive ChildProfile candidate | Optimistic version | profile version + `ODG-015` gate | Sau approved policy một commit; loser 409 với current version | `CON-007` |
| Self-leave vs admin revoke | Idempotent terminal transition | membership version | Một removal/audit outcome; không duplicate downstream revoke | `CON-008` |
| Retry sau timeout/audit failure | Idempotency result + transaction rollback | command key/hash | Kết quả một lần hoặc retry sạch; không partial | `REC-001` |

Không dùng nickname/email gần giống để suy đoán duplicate ChildProfile/person. Không dùng last-write-wins cho role, scope hoặc archive.

## 18. Ánh xạ API

| Operation ID | Method / path | Request / response | Auth / permission | Idempotency / correlation | Khoảng trống contract |
|---|---|---|---|---|---|
| `createFamily` | `POST /v1/families` | Hiện: request `display_name` required max 120; response `family_id` | Global bearer; thiếu explicit adult/eligibility scope | Idempotency required; correlation hiện optional | `EXISTING/PARTIAL`: screen nói display name optional; thiếu region/language, role result, policy/version, error schema, auth scope |
| `createChildProfile` | `POST /v1/child-profiles` | Hiện: `family_id`, `age_band` required; optional nickname/language; response ID | Global bearer; thiếu explicit manage profile guard | Idempotency required; correlation optional | `EXISTING/PARTIAL`: language should be required by BR; thiếu version, accessibility schema, prohibited-field contract/error |
| `[GAP] Get/update Household` | API Gap Matrix gợi ý `GET/PATCH /v1/families/{id}` | Chưa có schema | Household member/admin guard | PATCH command phải idempotent/correlated | Chưa có operation ID/path được production contract phê duyệt; compatibility analysis bắt buộc |
| `[GAP] Create invite` | API Gap Matrix gợi ý `POST /v1/families/{id}/invites` | Recipient, role, explicit scopes, policy-derived expiry; schema chưa có | `invite_members` + recent-auth | Required | Chưa có invite schema, recipient binding, one-time token, quota/error model |
| `[GAP] Accept invite` | API Gap Matrix gợi ý `POST /v1/family-invites/{token}/accept` | Token transport/response chưa duyệt | Exact recipient adult | Required | Token-in-path/log risk cần Security review; decline/revoke/expire operations cũng thiếu |
| `[GAP] List members/invites` | API Gap Matrix gợi ý `GET /v1/families/{id}/members` | Projection schema chưa có | Active membership, field-level projection | Correlation required; GET không idem | Thiếu pagination/redaction/status/invite projection |
| `[GAP] Change/revoke member` | API Gap Matrix gợi ý `PATCH/DELETE /v1/families/{id}/members/{memberId}` | role/scope/version/reason schema chưa có | `change_member_permissions`; role hierarchy | Mutation required | DELETE/self-leave/Owner semantics chịu `ODG-014`; chưa có contract |
| `[GAP] Read/update ChildProfile` | API Gap Matrix gợi ý `GET/PATCH /v1/child-profiles/{id}` | schema/version chưa có | manage/read scoped child | PATCH required | Archive/restore/state/retention chịu `ODG-015`; response projection còn thiếu |
| `[GAP] ChildProfile member scope` | Chưa có path/operation trong baseline | Chưa có schema | Owner/Co-admin `LIMITED`; backend child guard | Mutation required | Không tự đặt endpoint; cần versioned contract task |
| `[GAP] Leave Household` | Chưa có path/operation | Chưa có schema | Self membership; Owner gate | Required | `OD-005/006/014/042`; no production enablement |

Mọi contract change phải có versioning, compatibility analysis, generated client/schema update, positive/negative contract tests và migration/RLS impact review. FRS này không phê duyệt các path gợi ý của API Gap Matrix.

## 19. Sự kiện

`contracts/Event_Catalogue.csv` hiện không có sự kiện Identity/Household. Bảng dưới mô tả **semantic event cần có**; tên trong ngoặc là nhãn làm việc `GAP`, không phải event type production đã duyệt.

| Semantic event `[GAP]` | Bên phát | Bên nhận | Điểm kích hoạt | Payload tối thiểu | Thứ tự / idem | Delivery |
|---|---|---|---|---|---|---|
| Household created (`HouseholdCreated`) | `MOD-IAM` | `MOD-AUDIT`, projection | Commit Household | event/aggregate/version, actor opaque ID, policy version, correlation | Per Household / `event_id` | Same-tx outbox -> queue |
| Invitation issued (`HouseholdInvitationIssued`) | `MOD-IAM` | notification, audit | Commit invite | invite opaque ID, template/locale/ref, expiry; no raw token/email in general event | Per invite | Outbox; notification retry |
| Invitation terminal (`Accepted/Expired`; candidate `Declined/Revoked`) | `MOD-IAM` | audit/projection | Terminal commit; candidate states chịu `ODG-020` | invite ID, state, membership ID if accepted, aggregate version | Per invite | Outbox |
| Membership role changed (`HouseholdMembershipRoleChanged`) | `MOD-IAM` | `MOD-ENT`, `MOD-PACK`, audit | Role commit | membership, from/to role codes, effective version; no contact PII | Per membership | Outbox/retry |
| Membership revoked/left (`HouseholdMembershipRevoked/Left`) | `MOD-IAM` | session/device/offline/entitlement consumers | Revoke commit | membership, revocation version, reason category, effective time | Per membership | Outbox; alert on propagation SLO |
| ChildProfile created/updated; candidate archived | `MOD-IAM` | authorized projections/session router, audit | Profile commit; archive only after `ODG-015` | opaque profile, Household, version/state; no nickname/raw child data | Per profile | Outbox |
| Child access scope changed (`ChildProfileAccessChanged`) | `MOD-IAM` | session/entitlement access projection | Scope commit | membership, added/removed opaque profile IDs, version | Per membership/Household | Outbox |

Schema envelope, event type names, payload JSON Schema, retention, consumer list và propagation SLO đều là contract gap. Consumer phải idempotent theo `event_id` và reject/alert schema mismatch; event không được cấp ownership.

## 20. Lỗi và khôi phục

| Mã lỗi | Điểm kích hoạt | HTTP / workflow | Thông điệp ý định | Retry | Khôi phục | Audit / cảnh báo |
|---|---|---|---|---|---|---|
| `FAMILY_INVITE_EXPIRED` | Invite quá hạn; catalogue hiện còn gộp “đã dùng” | 410 | Lời mời không còn hiệu lực; yêu cầu lời mời mới | No | Inviter tạo invite mới | Yes |
| `FAMILY_MEMBER_LIMIT` | Policy quota tại commit | 409 | Đã đạt giới hạn theo policy | Sau thay đổi membership/policy | Revoke member cũ hoặc xem plan | Yes, policy version |
| `CHILD_PROFILE_MINIMUM_DATA` | Missing/invalid age/language | 422 | Chọn nhóm tuổi/ngôn ngữ hợp lệ | Sau sửa | Focus field, giữ non-sensitive input | Yes category only |
| `FAMILY_ACCESS_DENIED` | Role/scope/cross-Household denied | 403 | Không có quyền | No, trừ khi quyền đổi | Chọn scope hợp lệ/contact Owner | Security audit |
| `AUTH_RECENT_LOGIN_REQUIRED` | Step-up required | 403 | Xác thực lại | Yes | Step-up rồi replay intent | Yes |
| `AUTH_ACCOUNT_SUSPENDED` | Account locked/suspended | 403 | Account đang được bảo vệ | No | Recovery/support | Security alert |
| `RATE_LIMITED` | Abuse threshold | 429 | Thử lại sau | Yes per header | Wait/recovery | Risk telemetry |
| `TRACE_CONTEXT_MISSING` | Correlation absent/invalid | 500 trong catalogue; gateway mapping cần review | Không hoàn tất yêu cầu | Yes | Client gửi correlation hợp lệ | Engineering alert |
| `[GAP] INVITE_REVOKED/DECLINED/REPLAYED` | Terminal invite không phải expired | 409/410 `[CONTRACT GAP; ODG-020]` | Generic no longer available | No | New invite theo approved policy | Yes |
| `[GAP] INVITE_RECIPIENT_MISMATCH/INVALID` | Wrong account/signature/token | 403/404 generic `[SECURITY REVIEW]` | Không thể dùng lời mời | No | Đăng nhập đúng account/request new | Risk audit, anti-enumeration |
| `[GAP] HOUSEHOLD_VERSION_CONFLICT` | Stale expected version | 409 | Dữ liệu đã thay đổi | Yes after reload | Reload/diff/resubmit | Yes |
| `[GAP] IDEMPOTENCY_CONFLICT` | Same key/different payload | 409 | Yêu cầu với khóa này đã khác | No with same key | Confirm, issue new key | Yes |
| `[GAP] OWNER_TRANSITION_BLOCKED` | Owner leave/elevation without decision | 409/422 `[CONTRACT GAP]` | Chưa thể hoàn tất an toàn | No | Approved recovery/succession path | Decision gate audit |
| `[GAP] CHILD_PROFILE_ARCHIVED` | Archived profile targeted | 409/410 `[CONTRACT GAP]` | Hồ sơ không còn hoạt động | After selecting active profile | Reload scope/profile list | Yes |
| `[GAP] AUDIT_OUTBOX_UNAVAILABLE` | Same-tx audit/outbox fail | 500 | Yêu cầu chưa được lưu; có thể thử lại | Yes same key | Retry/alert | Critical alert |
| `[GAP] INVITE_DELIVERY_PENDING` | Provider timeout after invite commit | 202/workflow state `[CONTRACT GAP; ODG-020]` | Delivery chưa thành công | Theo approved policy | Hiển thị failure; không tự resend/tạo token mới khi gap còn mở | Delivery alert |

Không đưa raw token, email tồn tại, ChildProfile nickname hoặc Household metadata vào message lỗi. Mọi lỗi có recovery cụ thể hoặc giải thích không retry.

## 21. Kiểm toán và nguồn gốc

Mỗi command và denial phải ghi append-only:

- actor adult account/service identity, actor role/effective permissions và authentication method category; không credential/token;
- action, Household/member/invite/ChildProfile opaque target, aggregate/version trước-sau, policy version;
- proposed/effective role và scope ID opaque; reason category cho revoke/leave/archive khi policy yêu cầu;
- recent-auth outcome (`auth_time`/AMR category), risk override outcome, không lưu challenge secret;
- idempotency key fingerprint/payload hash, correlation/causation ID, client/app/device reference được pseudonymize;
- outcome (`ALLOWED`, `DENIED`, `CONFLICT`, `ROLLED_BACK`, `COMMITTED`) và error category;
- event/outbox ID và delivery/retry state cho mutation đã commit.

Không log raw invite token, full email/phone, nickname, age-band gắn danh tính, ChildProfile payload hoặc entitlement secret. Correction tạo audit record bổ sung, không sửa/xóa record cũ. Admin/support/agent không được tự chỉnh audit. Nếu append bắt buộc thất bại, mutation rollback.

## 22. Dữ liệu vận hành (telemetry)

| Signal | Loại | Chiều dữ liệu | Hạn chế PII | Mục đích SLO / alert | Sampling |
|---|---|---|---|---|---|
| `household_created` / `family_created` | Business event/metric | result, latency bucket, policy version | Không display name/account ID raw | Funnel + error rate | 100% count; traces theo policy |
| `family_members_view` | Product metric | role category, result | Không member list/contact | UI health/access denial trend | Sampled; no child dimension |
| `caregiver_invited` / invite delivery | Business/workflow | state, retry count, provider category | Không email/token/scope details | Delivery SLO/alert | 100% workflow state |
| `invite_accepted`; candidate `invite_declined` | Business event | terminal state, latency bucket | Invite/account IDs pseudonymized hoặc loại bỏ | Conversion/replay anomaly; decline chịu `ODG-020` | 100% aggregate count |
| `caregiver_revoked` | Security/business | actor-role category, propagation status | Không reason free text/contact | Revocation SLO/alert | 100% |
| `child_profile_created` / `fields_selected` | Product metric | fields-present booleans, result | Không nickname, profile ID, age/language linked to person | Validation/privacy regression | Aggregated; k-anonymity policy gap |
| `family_role_scope_change_result` `[GAP]` | Metric/trace | result, conflict type, version | Không child/member IDs raw | Conflict/denial monitoring | 100% failure; success sampled |
| `iam.household.command.duration` | Metric | command, status, latency bucket | Low-cardinality only | API SLO | 100% aggregate |
| `iam.household.authz_denied` | Security metric | action, actor role, boundary mismatch boolean | Pseudonymous security store only | Cross-boundary alert | 100% |
| Distributed trace | Trace | correlation, operation, downstream retry | Redact request/response/token/child data | Root-cause/latency | Policy-based; errors retained |

Telemetry không tạo child score/ranking/diagnosis, quảng cáo profile hoặc cross-household tracking. Exact analytics consent/granularity là Privacy dependency; vận hành/security signals phải có lawful-purpose/retention policy.

## 23. Yêu cầu phi chức năng

| NFR ID | Thuộc tính | Mục tiêu | Cách xác minh | Ưu tiên | Owner / quyết định |
|---|---|---|---|---|---|
| `NFR-AVAIL-001` | Availability | Family API 99.9% monthly | SLO dashboard, synthetic create/read in non-prod | P0 | Platform/IAM |
| `NFR-FAM-SEC-001` | Security isolation | 100% cross-Household negative cases deny ở backend; 0 response leak | `TEST-FAM-001`, API/RLS negative tests | P0 | Security/IAM |
| `NFR-FAM-SEC-002` | Revocation | Online authorization/refresh deny ngay sau membership commit; outbox retry/alert; offline behavior theo approved policy | Integration fault-injection + downstream contract | P0 | IAM/Security; dependency gap |
| `NFR-FAM-PRIV-001` | Data minimization | 0 prohibited child fields accepted/persisted/logged/telemetried | Schema fuzzing, DB/log scan, privacy test | P0 | Privacy/IAM |
| `NFR-FAM-INTEGRITY-001` | Atomicity/idempotency | 0 duplicate Household/member/profile từ replay/race; no partial aggregate | Concurrency/fault-injection tests | P0 | IAM |
| `NFR-FAM-AUD-001` | Audit | 100% privileged mutations/denials have correlation + append-only audit; mutation rollback if mandatory audit/outbox fails | Audit reconciliation/fault injection | P0 | Audit/Security |
| `NFR-FAM-ACC-001` | Accessibility | WCAG 2.2 AA; mobile touch target baseline 48dp; screen reader/keyboard/reduced motion parity | Automated + manual assistive-tech review | P0 | UX/QA |
| `NFR-FAM-REC-001` | Recovery | Timeout/retry/replay returns one durable result; user receives actionable recovery for every catalogued error | Chaos/network tests + Gherkin | P0 | IAM/QA |
| `NFR-FAM-PERF-001` | Performance | `[OWNER DECISION REQUIRED]` Không có latency target command Household trong NFR catalogue | PO/SRE set SLI/P95 then load test | UNASSIGNED | Product/Platform |
| `NFR-FAM-OBS-001` | Observability | 100% command/event has correlation; 0 raw invite token/child PII in logs | Trace completeness + secret/PII scanner | P0 | Platform/Security |

## 24. Tiêu chí chấp nhận bằng Gherkin

File thực thi: `tests/acceptance/identity_household/UC-FAM-002_household_care_circle.feature`.

| Nhóm | Scenario IDs | Mục đích |
|---|---|---|
| Happy path / approved invariant | `FAM002-AC-001..003`, `FAM002-AC-005..006`, `FAM002-AC-013`, `FAM002-AC-016`, `FAM002-AC-019..022`, `FAM002-AC-024..027` | Create Household/profile; issue/accept invite; role/scope; admin revoke |
| Candidate lifecycle gates | `FAM002-AC-004`, `FAM002-AC-008`, `FAM002-AC-012`, `FAM002-AC-015`, `FAM002-AC-017..018`, `FAM002-AC-023` | Decline/revoke/resend invite (`ODG-020`), self/Owner leave (`ODG-014`), archive (`ODG-015`) |
| Invite lifecycle | `FAM002-AC-007..012` | Expired/revoked/replayed/wrong recipient/unknown token |
| Validation/privacy | `FAM002-AC-021..024`, `PRIV-001..002` | Minimum fields; reject prohibited data; no child auth/advertising |
| Authorization/isolation | `SEC-001..010` | Cross-Household, role denial, scoped-child access, no service/AI/child bypass |
| Idempotency/concurrency | `IDEM-001..004`, `CON-001..008` | Same/different payload replay; quota/accept/role/scope/profile races |
| Contract conflicts | `FAM002-GAP-001..002` | Không tự chốt `display_name` hoặc `language_mode` requiredness khi nguồn mâu thuẫn |
| Owner decision gates | `FAM002-ODGATE-001..006` | TTL/quota/single-vs-two Owner/succession/archive/restore/deletion remain blocked/open; IDs không trùng Owner Decision |
| Failure/recovery | `REC-001..004` | Offline, timeout, audit/outbox failure, provider delivery failure |
| Audit/telemetry | `AUD-001..002`, `OBS-001..002` | Complete append-only evidence; no raw PII/secret |
| Accessibility | `A11Y-001..002` | Screen-reader/keyboard/large-text/reduced-motion recovery |
| Safety boundary | `SAFE-001` | Không runtime AI, không autoplay hoặc bỏ qua `SCREEN_HANDOFF` qua Household flow |

Các scenario gắn tag `@owner-decision` kiểm tra **gate vẫn đóng**, không kiểm tra một default sản phẩm. Các semantic code/event GAP chỉ được hiện thực hóa sau contract task có versioning.

## 25. Truy vết

| Chiều | ID / tham chiếu | Bao phủ | Ghi chú |
|---|---|---|---|
| Capability | `CAP-03` | Covered | Household & Care Circle |
| Feature | `FAM-002` | Covered | Canonical programme feature |
| Use Case | `UC-FAM-002` | Covered/blocked | `SOURCE_REVIEW`; detail bị decision/contract gap chặn |
| Journey | `J-05`; `J-06`; `J-07`; boundary `J-19` | Covered | Tạo Household/profile; mời; accept/revoke; security trail |
| Business rule | `BR-IAM-001..008`; `BR-ENT-006`; `BR-SEC-001..003`; `BR-OBS-001..002` | Covered | Không mở rộng module entitlement |
| Role / permission | `R-OWNER`; `R-COADMIN`; `R-CAREGIVER`; `R-TEMP`; permissions `manage_child_profiles`, `invite_members`, `change_member_permissions`, scoped read | Partial | Co-admin `LIMITED` và R-TEMP semantics gap |
| Screen | `F-007..010`; `F-037..040`; `FA-FAM-001`; `FA-CHILD-001`; `FA-MEMBER-001`; `FA-SET-001` | Covered/partial | Edit/archive ChildProfile screen/state còn gap |
| State | `[MISSING HOUSEHOLD/INVITE/MEMBERSHIP/CHILD/SCOPE STATE MACHINES]` | Gap visible | Semantic transitions ở §7–9/17, chưa là canonical enum |
| API | `createFamily`; `createChildProfile`; API Gap Matrix UC-FAM-002 | Partial | Mọi invite/member/update/archive/scope/leave operation thiếu |
| Schema | OpenAPI inline family/child; `[MISSING HOUSEHOLD/CARE CIRCLE SCHEMAS]` | Partial | Field conflict/gap §13/18 |
| Event | `[MISSING IDENTITY/HOUSEHOLD EVENTS]` | Gap visible | `Event_Catalogue.csv` không có row phù hợp |
| Dữ liệu | `iam.profile`; `family.family`; `family.family_member`; `family.child_profile`; invitation/scope gaps | Partial | Data Dictionary chỉ canonical family/child |
| Error | `FAMILY_INVITE_EXPIRED`; `FAMILY_MEMBER_LIMIT`; `CHILD_PROFILE_MINIMUM_DATA`; `FAMILY_ACCESS_DENIED`; auth/security codes | Partial | State/idempotency/replay/archive errors thiếu |
| Test | `TEST-FAM-001`; Gherkin IDs §24 | Covered/expanded | `TEST-FAM-002` trong trace cũ không có trong Test Catalogue, không dùng |
| Decision / ADR | `OD-002..006`; `OD-014`; `OD-042`; `ODG-003`; `ODG-014`; `ODG-015`; `ODG-020`; `[NO CURRENT IDENTITY/HOUSEHOLD ADR FOUND]` | Blocked/gap | Không decision/gap nào được đóng bởi tài liệu này |
| Requirement trace | `TR-002` | Covered/updated locally by this FRS | Programme path cũ khác thư mục `use-cases`; root trace artifact xử lý riêng |

## 26. Quyết định của Product Owner và giả định

### 26.1 Quyết định của Product Owner

| Decision / gap | Câu hỏi | Tác động | Cổng | Trạng thái |
|---|---|---|---|---|
| `OD-002` | TTL recent-auth cho invite, role/scope, revoke, leave, archive là bao lâu? | Security/UX/test boundary | Trước contract/implementation | `OPEN` — `[OWNER DECISION REQUIRED]` |
| `OD-003` | Một account được tạo/tham gia bao nhiêu Household? | Create eligibility/concurrency | Trước implementation | `OPEN` — `[OWNER DECISION REQUIRED]` |
| `OD-004` | Quota Caregiver/Co-admin/R-TEMP theo plan; pending invite có tính quota; downgrade xử lý ra sao? | Invite/accept/concurrency/error | Trước implementation | `OPEN` — `[OWNER DECISION REQUIRED]` |
| `OD-005` | Một hay hai Owner; Co-admin `LIMITED` cụ thể; self-leave/last Owner ra sao? | Role/leave/invariant | Trước Owner transition | `OPEN` — `[OWNER DECISION REQUIRED]` |
| `OD-006` | Succession khi Owner mất account; evidence/reviewer/cooling-off thế nào? | Recovery/ownership/security | Trước support succession | `OPEN` — `[OWNER DECISION REQUIRED]` |
| `OD-014` / `ODG-003` | OwnershipRight thuộc account hay Household? | Owner leave, Household lifecycle, grants | Trước entitlement integration | `OPEN/GAP` — `[OWNER DECISION REQUIRED]` |
| `OD-042` | Account deletion so với entitlement transfer/retention? | Leave/delete boundary | Trước deletion implementation | `OPEN` — `[OWNER DECISION REQUIRED]` |
| `ODG-020` | Exact invite TTL, decline/revoke/resend, delivery channel/race và terminal retention là gì? | Invite state/security | Trước invite lifecycle contract | `GAP` — `[OWNER DECISION REQUIRED]` |
| `ODG-014` | Ai được self-leave; Owner leave, side effects, notice/rejoin và succession guard là gì? | Leave/ownership/security | Trước leave contract | `GAP` — `[OWNER DECISION REQUIRED]` |
| `ODG-015` | ChildProfile edit/archive/restore, active session, history, retention và scope cleanup là gì? | State/data/privacy | Trước archive contract | `GAP` — `[OWNER DECISION REQUIRED]` |
| `ODG-019` | Authority/version cho Household/invite/member/ChildProfile API, schema, state, event và error là gì? | Toàn bộ contract mapping | Trước contract generation | `GAP` — `[OWNER DECISION REQUIRED]` |
| `ODG-021` | Co-admin `LIMITED`, Invited Adult, Support/Security actor và action-resource-condition canonical là gì? | Role hierarchy và negative authorization | Trước permission policy | `GAP` — `[OWNER DECISION REQUIRED]` |

Không dòng nào ở trên là `APPROVED`. Các đề xuất trong `Owner_Decision_Gaps.csv` chỉ là `PROPOSED_FOR_OWNER_REVIEW` và không được dùng làm default production.

### 26.2 Giả định

| Giả định | Lý do | Owner xác minh | Hạn hiệu lực / cổng |
|---|---|---|---|
| `[ASSUMPTION]` FRS dùng thuật ngữ “Household” tương đương aggregate `family.family`; không đổi tên schema production | Hai catalogue dùng Family/Household song song | Architecture/IAM | Trước contract naming review |
| `[ASSUMPTION]` Các command quản trị cần online vì authority ở backend; cache chỉ read-only và không cấp quyền | Non-negotiable backend authorization | Product/Security | Trước offline UX contract |
| `[ASSUMPTION]` Semantic state/event labels trong FRS chỉ phục vụ test/trace, không phải enum/event name production | State/Event Catalogue đang thiếu | Architecture/Contract Owner | Hết hiệu lực khi contract versioned được duyệt |
| `[ASSUMPTION]` Nếu `ODG-014` phê duyệt self-leave, implementation có thể dùng cùng security revocation primitive như admin revoke nhưng audit action khác | Candidate giảm partial failure, không phê duyệt self-leave | IAM/Security/Product | Hết hiệu lực khi ODG-014 được xử lý |

## 27. Phụ thuộc

| Loại | Phụ thuộc | Trạng thái | Ảnh hưởng khi không sẵn sàng |
|---|---|---|---|
| Requirement | `UC-FAM-001` | FRS/module song song | Không có adult auth/recent-auth/account recovery |
| Requirement | `UC-FAM-003` | Programme candidate; owner decisions | Không khép session/device/offline revocation |
| Requirement | `UC-SEC-001` | Source review | Backend authz/RLS/audit guard chưa canonical |
| Requirement | `UC-ENT-001`, `UC-ENT-002` | Chưa biên soạn trong task này | Không xác định AccessGrant/ownership impact của role/leave |
| Requirement | `UC-PRIV-001`, `UC-SUP-001` | Chưa biên soạn trong task này | Không khép deletion/legal hold/succession |
| Contract | OpenAPI family/child | Partial | Chỉ create Household/profile dùng được; mọi quản trị còn GAP |
| Contract | Household schemas/events/errors/state machines | Missing/partial | Không thể generate client/contract tests đầy đủ |
| Data | Invitation và member–ChildProfile scope model | Missing | Không thể implement invite/scope đúng |
| Decision | `OD-002..006`, `OD-014`, `OD-042`, `ODG-003` | Open/GAP | Block production enablement của các flow liên quan |
| Governance gap | `ODG-014`, `ODG-015`, `ODG-020` | GAP | Block self/Owner leave, ChildProfile archive/restore và invite decline/revoke/resend semantics |
| Governance | Identity/Auth/Household/Privacy ADR | Không tìm thấy ADR hiện hành trong repo | Architecture changes cần ADR task riêng; FRS không tự tạo design decision |
| Test | `TEST-FAM-001` | Existing | Chỉ cover family isolation; scenario chi tiết bổ sung trong feature này |

## 28. Định nghĩa Sẵn sàng

- [x] Capability `CAP-03`, Feature `FAM-002`, Use Case `UC-FAM-002`, journeys và module owner tồn tại trong programme maps.
- [x] Actor, permission nguồn và mọi ambiguity `LIMITED` đã được hiển thị.
- [x] Business rule, screen, error, API, event, data và test source đã đối soát.
- [x] Owner Decisions/decision gaps được liệt kê và giữ `OPEN/GAP`.
- [x] Acceptance path và reviewer roles đã phân công.
- [x] Không thêm child auth, shared adult account, AI runtime, autoplay hoặc chủ đề cụ thể.
- [ ] Product Owner chốt `OD-002..006`, boundary `OD-014/042` và governance gaps `ODG-014/015/020` cần cho implementation.
- [ ] Contract Owner phê duyệt versioned schemas/operations/errors/events/states và compatibility analysis.
- [ ] Security/Privacy phê duyệt recipient binding, recent-auth, token handling, scope projection, revocation và retention.
- [ ] Data/RLS review xác nhận invitation/scope model và negative isolation tests.

**Kết luận DoR:** sẵn sàng cho Senior BA/Owner review; **chưa sẵn sàng cho production implementation**.

## 29. Định nghĩa Hoàn thành

- [x] Main, alternative và exception flows bao phủ toàn bộ phạm vi UC-FAM-002.
- [x] Backend authorization, role/scope, cross-Household isolation và child non-auth đã được đặc tả.
- [x] Validation, transaction, idempotency, concurrency, rollback/recovery và fail-closed audit đã được nêu.
- [x] API/event/error/state/data gaps được ghi rõ, không giả mạo production contract.
- [x] Audit, telemetry, privacy, NFR và accessibility có tiêu chí kiểm thử.
- [x] Gherkin positive/negative/security/concurrency/recovery evidence tồn tại ở path được giao.
- [x] Traceability tới source IDs và `TEST-FAM-001` không orphan ngầm; test ID nguồn không tồn tại không được dùng.
- [x] Owner Decisions vẫn `OPEN/GAP`; không dòng nào bị đánh dấu `APPROVED`.
- [ ] Senior BA hoàn tất independent review.
- [ ] Product Owner ký các decision cần thiết.
- [ ] Architecture/Security/Privacy phê duyệt contract và ADR/task thay đổi kiến trúc nếu cần.
- [ ] Contract, integration, RLS, E2E và security tests chạy pass sau implementation task tương lai.

**Kết luận DoD:** FRS draft đạt coverage để review; Use Case vẫn `BLOCKED`, chưa hoàn tất gate production.

## 30. Lịch sử thay đổi

| Phiên bản | Ngày | Thay đổi | Người biên soạn / người phê duyệt | Quyết định / ADR |
|---|---|---|---|---|
| `0.1.0` | `2026-07-14` | Tạo FRS chi tiết cho create Household, invite/member lifecycle, ChildProfile và per-child scope; ghi rõ contract/decision gaps | BA documentation task / chưa phê duyệt | `OD-002..006`, `OD-014`, `OD-042`, `ODG-003`, `ODG-014`, `ODG-015`, `ODG-020` giữ `OPEN/GAP`; không có ADR mới |
