# UC-FAM-001 — Vòng đời tài khoản người lớn

> Trạng thái: DRAFT. Tài liệu này không phê duyệt phương thức xác thực, provider, TTL, quota, retention hoặc cách xử lý entitlement. Mọi điểm chưa chốt được giữ ở trạng thái OPEN hoặc GAP.

## 1. Siêu dữ liệu

| Trường | Giá trị |
|---|---|
| Capability ID | CAP-02 — Định danh và xác thực |
| Feature ID | FAM-001 — Vòng đời tài khoản người lớn |
| Use Case ID | UC-FAM-001 |
| Tiêu đề | Đăng ký, đăng nhập, đăng xuất, khôi phục và bảo vệ tài khoản người lớn |
| Miền / khối vận hành | Identity & Household / Family Runtime và Trust |
| Module owner chính | MOD-IAM |
| Module phụ | MOD-AUDIT; MOD-SUPPORT; MOD-ENT chỉ ở ranh giới phụ thuộc |
| Mức ưu tiên | P0 theo Use Case Index nguồn |
| Trạng thái requirement | DRAFT; bị chặn triển khai production bởi Owner Decision và contract gap |
| Trạng thái nguồn | SOURCE_REVIEW |
| Tham chiếu nguồn | Final Production Pack mục 4 và 6; Requirement Programme Plan; TR-001; operations/Use_Case_Index.csv; BR-IAM-001..003; Role Catalogue; Permission Matrix; hai Screen Catalogue; Error Catalogue; API Gap Matrix; OpenAPI 1.0.0; Data Dictionary; Event Catalogue; Test Catalogue; Threat Model |
| Owner Decision / gap | OD-001; OD-002; OD-003; OD-014; OD-041; OD-042; OD-043; ODG-003; ODG-008; ODG-009; ODG-012; ODG-013; ODG-019; ODG-021 — tất cả giữ OPEN/GAP |
| Gherkin | tests/acceptance/identity_household/UC-FAM-001_adult_account_lifecycle.feature |
| Task Codex dự kiến | CODEX-030 — TASK BRIEF REQUIRED; contract task có version phải hoàn tất trước implementation |
| Người biên soạn / người rà soát | AI Business Analyst soạn bản nháp; Product Owner, IAM Owner, Security/Privacy, Legal và QA phải rà soát độc lập |
| Phiên bản / ngày | 0.1.0; 2026-07-14 |

## 2. Mục đích và phạm vi

### 2.1 Mục tiêu

Cho phép một người lớn tạo và sử dụng account riêng, xác thực bằng phương thức được policy cho phép, khôi phục chính account đó khi mất quyền truy cập, thực hiện recent-auth cho hành động nhạy cảm, đăng xuất an toàn, xử lý trạng thái account bị bảo vệ và khởi tạo xóa account mà không cấp credential cho trẻ, không làm lộ sự tồn tại account và không tự thay đổi Household ownership hoặc entitlement.

### 2.2 Trong phạm vi

- Đăng ký account của người lớn.
- Đăng nhập bằng passkey khi policy production đã cho phép.
- Đăng nhập bằng OTP hoặc phương thức fallback được policy production cho phép.
- Đăng xuất phiên hiện tại và yêu cầu đăng xuất tất cả phiên của chính account.
- Khôi phục chính account đã có; không dùng recovery để tạo account thay thế hoặc chuyển ownership.
- Tạo, xác minh và tiêu thụ recent-auth/step-up có ràng buộc actor, session, action và resource.
- Trình bày trạng thái account bị khóa/bảo vệ và chuyển sang recovery/risk workflow có kiểm soát.
- Khởi tạo privacy request loại DELETE và thực hiện side effect IAM chỉ sau kết quả có thẩm quyền từ UC-PRIV-001.
- Backend authorization, chống enumeration, validation, transaction, idempotency, concurrency, privacy, audit, telemetry, accessibility và recovery.

### 2.3 Ngoài phạm vi

- Chọn email, phone, social provider, auth provider hoặc ma trận phương thức production; đây là OD-001.
- Chọn TTL recent-auth; đây là OD-002.
- Chọn giới hạn Household/account, trusted device hoặc concurrent-use; đây là OD-003 và UC-FAM-003.
- Thiết kế risk engine, investigation hoặc appeal; đó là dependency UC-SEC-002 đang SOURCE_GAP.
- Thực hiện DSR, phân xử legal hold, retention hoặc consent analytics; đó là UC-PRIV-001 và OD-041/OD-043.
- Chuyển, giữ, từ bỏ hoặc xóa entitlement/OwnershipRight; đó là UC-ENT-001/002, OD-014, OD-042 và ODG-003.
- Succession khi Household Owner mất account; đó là UC-FAM-002 và OD-005/OD-006.
- Danh sách, đăng ký hoặc thu hồi từng device/auth session ngoài hai lệnh logout; đó là UC-FAM-003.
- Production code, database, RLS, migration, provider configuration hoặc sửa OpenAPI.

### 2.4 Nguyên tắc không được đánh đổi

- Mỗi người lớn có account, authenticator, session và audit identity riêng; không shared adult credential.
- Trẻ là NON_AUTH_PARTICIPANT và ChildProfile không bao giờ là Auth User, security principal, credential owner hoặc recovery subject.
- Mobile/web client không gọi trực tiếp auth provider; mọi provider interaction đi qua ranh giới backend được phê duyệt.
- UI hiding không thay backend authorization; mọi self-scope và service-scope được kiểm tra tại backend. RLS chỉ là defense-in-depth.
- Không dùng Public Card ID, IP, Wi-Fi, GPS hoặc vị trí chính xác làm bằng chứng duy nhất cho account ownership hay recovery.
- Mọi command POST dùng Idempotency-Key và X-Correlation-Id; không có hai account/session do retry.
- Không log OTP, token, passkey challenge, private key, recovery secret hoặc raw recovery evidence.
- Không có runtime AI trong phiên trẻ; AI Agent không approve/publish và không có quyền recovery, unlock hoặc xóa account.
- Module này không thay đổi invariant no-autoplay và SCREEN_HANDOFF của runtime.

## 3. Tác nhân

| Tác nhân | Loại | Mã vai trò / định danh | Trách nhiệm | Quyền bắt buộc | Ghi chú |
|---|---|---|---|---|---|
| Adult Account Holder | Con người | R-OWNER theo Use Case nguồn; ACTOR/PERMISSION GAP cho self-account lifecycle | Đăng ký, xác thực và quản lý chính account của mình | Self-scope account lifecycle | Household role không được cho phép điều khiển account của người lớn khác |
| Người lớn chưa xác thực | Con người | ACTOR GAP: Adult Applicant | Bắt đầu đăng ký, login hoặc recovery | Public initiation có rate/risk controls | Cơ chế chứng minh đủ điều kiện là người lớn chưa được chốt |
| IAM/Auth Gateway | Hệ thống | SERVICE IDENTITY GAP, MOD-IAM | Phát challenge, xác minh assertion, tạo/revoke session, điều phối provider | Least privilege; không dùng shared omnipotent key | Contract và service identity chưa có trong baseline |
| Nhà cung cấp xác thực | Bên ngoài | EXTERNAL PROVIDER, chưa chọn do OD-001 | Thực hiện authenticator ceremony hoặc delivery/verification theo contract | Chỉ dữ liệu tối thiểu theo DPA/config | Client không gọi trực tiếp |
| Privacy Workflow | Hệ thống | SERVICE IDENTITY GAP, MOD-SUPPORT | Nhận DELETE request và gửi kết quả có thẩm quyền về IAM | Chỉ command đã xác minh và audit | Không có callback contract hiện hành |
| R-SUPPORT | Con người | R-SUPPORT | Intake recovery, hướng dẫn và escalate | LIMITED; ticket-scoped | Không tự reset credential, unlock, chuyển ownership hoặc hoàn tất delete |
| R-SECURITY | Con người | R-SECURITY | Điều tra account risk theo least privilege | security_investigation; view_audit | Quyền unlock/action cụ thể chưa canonical |
| R-AGENT | Hệ thống AI | R-AGENT | Không có trách nhiệm trong Use Case | DENY | Không approve, unlock, impersonate, xóa hoặc phát session |
| Trẻ | Người tham gia | NON_AUTH_PARTICIPANT | Không áp dụng | DENY mọi auth action | Không có login, OTP, passkey, session hoặc recovery |

Tác nhân chính là Adult Account Holder/người lớn chưa xác thực theo từng trigger. IAM/Auth Gateway và provider là tác nhân hỗ trợ kỹ thuật; Privacy Workflow, R-SUPPORT và R-SECURITY chỉ tham gia tại boundary được giao. Trẻ và R-AGENT không phải tác nhân thay thế cho người lớn.

## 4. Điểm kích hoạt

- Người lớn chưa có session mở F-003 để tạo account hoặc đăng nhập.
- Người lớn chọn passkey tại F-003/F-004 hoặc chọn phương thức fallback được policy cho phép tại F-005.
- Người lớn chọn sign out tại F-051 hoặc sign out all từ Security Center.
- Người lớn không còn truy cập authenticator và mở F-006.
- Một hành động nhạy cảm yêu cầu recent-auth theo BR-IAM-003 và policy version hiện hành.
- IAM/risk control chuyển account sang trạng thái LOCKED/SUSPENDED hoặc yêu cầu risk recovery.
- Adult Account Holder chọn DELETE tại F-050.

## 5. Điều kiện trước

| ID | Điều kiện | Điểm thực thi | Kết quả khi không đáp ứng |
|---|---|---|---|
| PRE-01 | Chủ thể đăng ký phải là người lớn; không chấp nhận ChildProfile hay child subject | Backend IAM | Từ chối không tạo account; audit security |
| PRE-02 | Phương thức auth/fallback phải được bật trong policy có version và đã được phê duyệt | Backend IAM/Auth Gateway | Không hiển thị hoặc không thực thi; cung cấp fallback hợp lệ nếu có; OD-001 vẫn OPEN |
| PRE-03 | Passkey ceremony phải có challenge mới, origin/relying-party hợp lệ và authenticator đáp ứng policy | Backend verifier | Từ chối assertion; không tạo session |
| PRE-04 | OTP/fallback challenge phải tồn tại, chưa hết hạn, chưa dùng, đúng purpose và trong attempt/rate policy | Backend verifier | AUTH_INVALID_CREDENTIALS hoặc RATE_LIMITED theo anti-enumeration |
| PRE-05 | Logout/recent-auth/delete initiation cần session hợp lệ của chính account | Backend authorization guard | 401/403; không mutation |
| PRE-06 | Logout all và DELETE được đánh giá bằng action policy versioned; chỉ yêu cầu recent-auth khi action matrix đã được Owner duyệt quy định | Backend recent-auth guard | AUTH_RECENT_LOGIN_REQUIRED khi policy yêu cầu; [OWNER DECISION REQUIRED] OD-002 |
| PRE-07 | Recovery chỉ phục hồi cùng account sau khi đủ evidence theo policy đã phê duyệt | Backend recovery workflow | Không cấp session/credential; đưa về hỗ trợ có kiểm soát |
| PRE-08 | Side effect IAM cuối của deletion chỉ nhận từ Privacy Workflow đã xác minh, có disposition reference cần thiết | Backend service authorization | Fail closed; không revoke/deactivate |
| PRE-09 | Mọi POST logical command có Idempotency-Key hợp lệ và X-Correlation-Id | API edge/Core API | Từ chối trước mutation; mapping contract cần bổ sung |
| PRE-10 | Critical audit/outbox khả dụng tại commit point | Backend transaction | AUDIT_WRITE_FAILED; rollback/fail closed |
| PRE-11 | Không có client-held service role/admin credential | Client build và backend | Chặn build/security gate; SERVICE_PERMISSION_DENIED nếu bị gọi |

## 6. Điều kiện sau

### 6.1 Đảm bảo khi thành công

- Đăng ký tạo đúng một adult account, đúng một identity binding cho phương thức đã xác minh và không tạo ChildProfile/Auth User cho trẻ.
- Login tạo một auth session có actor/account/session identity tách biệt và có bằng chứng auth method/time cần thiết cho policy.
- Logout current chỉ revoke phiên hiện tại; logout all phải đạt invariant all-or-clearly-partial cho mọi auth session thuộc account theo chiến lược revocation được contract duyệt, không giả định trước account epoch hay batch workflow.
- Recovery giữ nguyên account identity, Household relationships và OwnershipRight; credential/session cũ bị xử lý theo recovery policy, không có ownership transfer ngầm.
- Recent-auth evidence chỉ dùng cho actor, session, action và resource đã ràng buộc, chỉ tiêu thụ theo policy và không trở thành quyền tổng quát.
- Account lock/risk recovery không cấp session cho đến khi control có thẩm quyền cho phép.
- DELETE initiation tạo một privacy request loại DELETE; không trực tiếp xóa dữ liệu hay entitlement.
- Khi Privacy Workflow gửi kết quả completion hợp lệ, IAM deactivates authentication và revokes sessions atomically theo disposition đã phê duyệt; DSR/retention/entitlement được xử lý bởi module owner tương ứng.
- Mọi thay đổi có audit append-only, correlation và outbox/event semantic hoặc một contract gap được báo rõ.

### 6.2 Đảm bảo tối thiểu khi thất bại

- Không tạo account, credential binding, usable session, recent-auth evidence hoặc deletion side effect một phần.
- Không làm lộ account/identifier có tồn tại qua message, timing class hoặc response shape được phép quan sát.
- Không revoke session của người khác, không thay Household membership, ownership hoặc entitlement.
- OTP/challenge đã bị consume không được tái sử dụng; challenge chưa commit không trở thành session.
- Provider thành công nhưng local commit thất bại phải được compensate hoặc quarantine; không tồn tại orphan credential có thể đăng nhập.
- Mọi từ chối authorization/risk/concurrency có audit phù hợp nhưng không chứa secret.
- Người dùng nhận recovery rõ: retry có kiểm soát, chọn fallback, chờ provider, dùng support path hoặc quay lại login; không có dead end im lặng.

## 7. Luồng chính

Luồng chính mô tả đăng ký account mới và tạo phiên bằng passkey khi phương thức này được policy cho phép. Việc bật passkey production vẫn phụ thuộc OD-001.

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái quan sát | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| MF-01 | Người lớn chưa xác thực | Mở F-003 và chọn tạo account | Tải policy auth có version qua backend, không gọi provider trực tiếp | NONE → REGISTRATION_INPUT | Đọc auth policy; auth_started |
| MF-02 | Người lớn chưa xác thực | Chọn phương thức passkey và cung cấp dữ liệu tối thiểu theo policy | Hiển thị notice, legal links và điều kiện người lớn; không yêu cầu dữ liệu trẻ | REGISTRATION_INPUT → VALIDATING | Dữ liệu PERSONAL tối thiểu |
| MF-03 | Client | Gửi command bắt đầu đăng ký với idempotency và correlation | Backend chuẩn hóa input, kiểm rate/risk và tạo challenge mới | VALIDATING → PASSKEY_PROMPT | Challenge SECRET tạm thời; auth_method_selected |
| MF-04 | IAM/Auth Gateway | Yêu cầu authenticator ceremony qua adapter backend | Hệ điều hành hiển thị credential sheet; provider detail không lộ vào domain | PASSKEY_PROMPT | Không lưu private key |
| MF-05 | Người lớn chưa xác thực | Hoàn tất passkey ceremony | Client chuyển signed assertion về backend platform | PASSKEY_PROMPT → VERIFYING | Assertion/challenge response |
| MF-06 | IAM/Auth Gateway | Xác minh challenge, origin, relying-party, signature, counter/binding và policy | Nếu hợp lệ, chuẩn bị account và credential binding | VERIFYING → COMMITTING | Không log assertion raw |
| MF-07 | MOD-IAM | Atomic commit account, identity binding, initial auth session, audit/outbox | Trả account/session self-scope; không tạo Household tự động trong UC này | COMMITTING → ACTIVE_SESSION | PersonAccount/Authenticator/AuthSession; EVENT GAP |
| MF-08 | Adult Account Holder | Vào vùng authenticated | Backend tải self profile/permissions; Household onboarding là UC-FAM-002 | ACTIVE_SESSION | GET self là CONTRACT GAP |
| MF-09 | Adult Account Holder | Sau này mở F-003/F-004 để login lại | Backend tạo challenge mới, generic response không lộ account | NONE → PASSKEY_PROMPT | auth_started |
| MF-10 | Adult Account Holder | Hoàn tất assertion passkey | Backend xác minh và kiểm account state/risk | PASSKEY_PROMPT → VERIFYING | auth method/time |
| MF-11 | MOD-IAM | Atomic commit session mới và audit | Trả authenticated session nếu account ACTIVE | VERIFYING → ACTIVE_SESSION | AuthSession; EVENT GAP |
| MF-12 | Adult Account Holder | Chọn sign out current tại F-051 | Backend revoke đúng session và ghi audit | ACTIVE_SESSION → REVOKED | EVENT GAP: session revoked |
| MF-13 | Client | Xóa credential/token local sau acknowledgement | Điều hướng về F-003 và không autoplay nội dung | REVOKED → SIGNED_OUT | settings/auth telemetry đã redaction |

Các nhãn trạng thái ở trên là requirement-level observable states. State Transition Matrix hiện không có IAM state machine; tên enum production là STATE CONTRACT GAP và không được coi đã phê duyệt.

## 8. Luồng thay thế

### AF-01 — Đăng nhập bằng OTP hoặc fallback được policy cho phép

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-01.1 | Passkey không được chọn hoặc không khả dụng; policy cho phép fallback | F-003/F-005 chỉ hiển thị các phương thức đang enabled; không hard-code provider | OTP/fallback input |
| AF-01.2 | Người lớn nhập identifier | Backend tạo challenge generic, áp rate limit và yêu cầu provider delivery qua adapter | OTP_SENT hoặc provider prompt |
| AF-01.3 | Người lớn gửi OTP/assertion fallback | Backend kiểm one-time, expiry, purpose, state/nonce/PKCE khi áp dụng | VERIFYING |
| AF-01.4 | Verification hợp lệ | Atomic session commit và audit như MF-11 | ACTIVE_SESSION |
| AF-01.5 | Phương thức fallback là social | Chỉ adapter/provider đã được OD-001 chốt mới được dùng; không auto-link hai identity nếu chưa recent-auth và xác minh | ACTIVE_SESSION hoặc recovery an toàn |

### AF-02 — Passkey bị hủy, không được hỗ trợ hoặc không tìm thấy credential

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-02.1 | User hủy system sheet | Không coi là auth failure rủi ro, không tạo account/session | Trở lại F-003 với fallback |
| AF-02.2 | Thiết bị không hỗ trợ hoặc không có credential | Hiển thị NOT_SUPPORTED/NO_CREDENTIAL theo F-004 nhưng không lộ account tồn tại | Chọn fallback enabled |
| AF-02.3 | Không có fallback được phê duyệt | Hiển thị recovery/support route; không tự bật phương thức khác | Dừng an toàn |

### AF-03 — Đăng xuất phiên hiện tại

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-03.1 | Có session current | POST logical logout có idempotency/correlation | Chỉ current session REVOKED |
| AF-03.2 | Retry cùng key/payload | Trả kết quả revoke trước; không tạo thêm audit business duplicate | SIGNED_OUT |
| AF-03.3 | Session đã revoked | Trả trạng thái idempotent, client xóa local token | SIGNED_OUT |

### AF-04 — Đăng xuất tất cả phiên

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-04.1 | Adult Account Holder chọn sign out all | Backend đánh giá action matrix OD-002; nếu policy đã duyệt yêu cầu step-up thì tạo challenge action-bound, nếu không thì tiếp tục command | STEP_UP_REQUIRED hoặc REVOCATION_REQUESTED theo policy |
| AF-04.2 | Authorization/recent-auth theo policy hợp lệ | Thực thi mode được contract duyệt: account-level atomic marker hoặc batch workflow có trạng thái rõ; không bỏ sót session im lặng | REVOKED hoặc REVOCATION_IN_PROGRESS theo contract |
| AF-04.3 | Thiết bị khác dùng token cũ | Backend từ chối ở lần online request tiếp theo; offline-license/device semantics thuộc UC-FAM-003/UC-PACK-001 | Không cấp access mới |

### AF-05 — Khôi phục chính account

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-05.1 | Người lớn mở F-006 | Nhận recovery identifier; luôn trả response generic | RECOVERY_PENDING |
| AF-05.2 | Có recovery method được policy cho phép | Tạo challenge one-time qua backend/provider adapter | STEP_UP/VERIFYING |
| AF-05.3 | Evidence đủ và account state cho phép | Gắn authenticator mới/khôi phục method theo policy, rotate/revoke session cũ và giữ nguyên account ID | RECOVERED |
| AF-05.4 | Evidence chưa đủ hoặc risk cao | Không cấp session; tạo/định tuyến recovery ticket theo API Gap Matrix | SUPPORT_REVIEW |
| AF-05.5 | R-SUPPORT xử lý intake | Không được tự approve chính override, không chuyển Household/OwnershipRight | Chờ UC-SUP-001/UC-SEC-002 |

### AF-06 — Recent authentication / step-up

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-06.1 | Backend nhận sensitive command | Đối chiếu action-to-policy server-side; UI timestamp không có thẩm quyền | Tiếp tục hoặc AUTH_RECENT_LOGIN_REQUIRED |
| AF-06.2 | Cần step-up | Tạo intent/challenge gắn actor, session, action, resource, nonce và policy version | STEP_UP_PENDING |
| AF-06.3 | Authenticator hợp lệ | Lưu bằng chứng tối thiểu và tiêu thụ intent theo policy | STEP_UP_VERIFIED |
| AF-06.4 | Sensitive command dùng đúng evidence | Backend tiêu thụ/đối chiếu evidence; không thể dùng cho resource/action khác | Quay lại command |

### AF-07 — Account lock và risk recovery

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-07.1 | Account ở LOCKED/SUSPENDED | Login fail closed với AUTH_ACCOUNT_SUSPENDED và message không tiết lộ risk detail | F-006 hoặc support |
| AF-07.2 | User chọn secure/recover | Tạo recovery/risk case theo policy; không unlock chỉ bằng IP, GPS, Public Card ID hoặc một signal | REVIEW |
| AF-07.3 | Control có thẩm quyền trả quyết định | IAM chỉ chuyển state theo signed/authorized command và audit | ACTIVE hoặc tiếp tục LOCKED |
| AF-07.4 | Chưa có policy/actor canonical | Giữ blocked; không để Support hoặc AI tự unlock | Dependency UC-SEC-002 |

### AF-08 — Khởi tạo xóa account và IAM completion

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-08.1 | Adult Account Holder chọn DELETE tại F-050 | Backend xác minh self-scope và chỉ yêu cầu recent-auth khi action matrix được phê duyệt theo OD-002 quy định | VERIFY_IDENTITY hoặc tiếp tục theo policy |
| AF-08.2 | Bằng chứng định danh/recent-auth đáp ứng policy đã phê duyệt | Gọi createPrivacyRequest với request_type DELETE, idempotency và correlation | Privacy request NEW/REQUESTED |
| AF-08.3 | Request được tạo | Không trực tiếp xóa account, Household, ChildProfile, session history, order, audit hoặc entitlement | Chuyển UC-PRIV-001 |
| AF-08.4 | Account là Household Owner hoặc có OwnershipRight | Privacy plan phải nhận kết quả từ UC-FAM-002/UC-ENT-001/002; OD-014/OD-042 còn OPEN | Completion bị chặn cho đến khi có disposition hợp lệ |
| AF-08.5 | Privacy Workflow hoàn tất legal/entitlement plan và gửi authorized IAM command | IAM atomically revoke all auth sessions và deactivate login; không tự xóa ledger/dữ liệu module khác | DEACTIVATED |
| AF-08.6 | Kết quả PARTIAL/LEGAL_HOLD/REJECTED | IAM áp dụng đúng authorized outcome; exact state/retention là OWNER DECISION REQUIRED | F-050 hiển thị giải thích từ privacy workflow |

### AF-09 — Mạng yếu, offline hoặc provider degraded

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-09.1 | Không có mạng trước login/recovery/step-up | Không giả lập login offline và không dùng cached ChildProfile làm principal | OFFLINE với retry |
| AF-09.2 | Provider timeout/5xx | Không tạo partial account/session; retry có backoff/circuit-breaker theo policy hoặc fallback đã được duyệt | DEGRADED |
| AF-09.3 | Người dùng sign out current khi offline | [ASSUMPTION] xóa local credential ngay, đánh dấu remote revocation pending và retry khi có mạng; UI nói rõ trạng thái | SIGNED_OUT_LOCAL/PENDING_REVOKE |
| AF-09.4 | Connectivity trở lại | Command reuse cùng idempotency/correlation context theo retention policy | REVOKED hoặc trạng thái hiện hành |

### AF-10 — Accessibility và người dùng hủy

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-10.1 | Screen reader, large text, reduced motion hoặc keyboard/switch access bật | F-003..F-006 giữ thứ tự focus, label, error association và không phụ thuộc màu/chuyển động | Tiếp tục cùng flow |
| AF-10.2 | User hủy OTP/passkey/recovery | Không mutation, giữ identifier tối thiểu theo privacy policy và cho quay lại | F-003/F-006 |
| AF-10.3 | System credential sheet không accessible/khả dụng | Fallback approved vẫn truy cập được mà không mất flow | AF-01 |

## 9. Luồng ngoại lệ

| Bước | Lỗi / mối đe dọa | Hành vi hệ thống | Khôi phục | Mã lỗi | Audit |
|---|---|---|---|---|---|
| EF-01 | Credential/OTP/assertion không hợp lệ | Generic fail; không lộ identifier tồn tại | Retry trong rate policy hoặc recovery | AUTH_INVALID_CREDENTIALS | Auth failure reason class, không secret |
| EF-02 | Account LOCKED/SUSPENDED | Không phát session | F-006/support/risk review | AUTH_ACCOUNT_SUSPENDED | Bắt buộc |
| EF-03 | Quá nhiều attempt/send/recovery | Từ chối, trả Retry-After theo policy | Chờ hoặc support | RATE_LIMITED | Bắt buộc |
| EF-04 | Challenge hết hạn, đã dùng hoặc replay | Fail closed; không phát session/evidence | Tạo challenge mới | AUTH_INVALID_CREDENTIALS; cần error chi tiết nội bộ | Bắt buộc |
| EF-05 | Provider timeout/unavailable | Không commit account/session; circuit-break/fallback approved | Retry hoặc fallback | ERROR GAP: auth provider unavailable | Alert theo threshold |
| EF-06 | Origin/RP/state/nonce/signature/callback không hợp lệ | Reject và không gọi downstream mutation | Tạo flow mới; security investigation | ERROR GAP: auth protocol verification | Security alert |
| EF-07 | Actor thao tác account/session của người khác | Backend deny, response không lộ resource | Dùng self account hoặc support ticket | ERROR GAP: account self-scope denied | Denied-access audit |
| EF-08 | Critical audit/outbox không ghi được | Rollback hoặc revoke token vừa cấp; fail closed | Retry sau khi audit hồi phục | AUDIT_WRITE_FAILED | Platform alert ngoài transaction |
| EF-09 | Cùng idempotency key, payload khác | Không mutation, trả conflict | Client tạo key mới sau khi user xác nhận payload | ERROR GAP: IAM idempotency conflict | Bắt buộc |
| EF-10 | Version/state conflict giữa lock, recovery, logout hoặc delete | Winner commit; loser nhận current state/version không secret | Refresh và thực hiện action hợp lệ | ERROR GAP: IAM state conflict | Bắt buộc |
| EF-11 | Recovery evidence không đủ/risk cao | Không reset, không tạo account mới, không transfer ownership | SUPPORT_REVIEW | ERROR GAP: recovery insufficient | Bắt buộc, evidence redacted |
| EF-12 | Deletion thiếu legal/entitlement/Household disposition | Không deactivate hay xóa | Chờ UC-PRIV/UC-ENT/UC-FAM-002 | PRIVACY_REQUEST_SCOPE_INVALID hoặc contract gap | Bắt buộc |
| EF-13 | Identity cho privacy request chưa đủ | Pause request | Thực hiện verification | PRIVACY_IDENTITY_VERIFICATION_REQUIRED | Bắt buộc |
| EF-14 | Thiếu correlation context | Reject trước mutation | Client gửi X-Correlation-Id hợp lệ | TRACE_CONTEXT_MISSING | Platform alert |
| EF-15 | ChildProfile/child subject yêu cầu credential | Deny tuyệt đối | Người lớn dùng account riêng | ERROR GAP: child authentication forbidden | Security/product audit |
| EF-16 | Provider đã enroll nhưng local commit thất bại | Credential bị invalidate/quarantine qua compensation; không usable orphan | Retry reconciliation có idempotency | ERROR GAP: auth partial commit | Critical alert |
| EF-17 | Client gọi trực tiếp provider hoặc gửi service credential | Deny/build gate; credential phải rotate nếu lộ | Dùng platform boundary | SERVICE_PERMISSION_DENIED | Security incident theo mức độ |

## 10. Quy tắc nghiệp vụ

| Mã quy tắc | Cách áp dụng requirement | Điểm thực thi | Tham chiếu kiểm thử |
|---|---|---|---|
| BR-IAM-001 | Chỉ người lớn tạo Auth User; eligibility mechanism là OWNER DECISION REQUIRED | Backend IAM | GH-001; GH-002 |
| BR-IAM-002 | Không API/UI/domain path nào tạo credential cho ChildProfile | Backend, contract và client | GH-002 |
| BR-IAM-003 | Backend thực thi recent-auth cho các action nằm trong action matrix có thẩm quyền; requirement này không tự thêm logout/recovery/delete-account vào source rule trước quyết định OD-002 | Backend guard | GH-016; GH-017; GH-022; GH-023; GH-026 |
| BR-PRIV-001 | DELETE request xác minh chính Adult Account Holder hoặc đại diện hợp pháp trong UC-PRIV-001 | Core API/Privacy workflow | GH-026; GH-030 |
| BR-PRIV-002 | Deletion phân biệt dữ liệu xóa được, legal hold và audit pseudonymized; không xử lý trực tiếp trong UC này | Privacy workflow | GH-028; GH-029 |
| BR-SEC-001 | Mỗi service/provider adapter có identity và least privilege riêng | Backend/IAM | GH-014; GH-030 |
| BR-SEC-002 | Không service-role/admin credential trong mobile/web | Build/security gate | GH-014 |
| BR-SEC-003 | Audit append-only; correction tạo record mới | MOD-AUDIT | GH-031 |
| BR-SEC-004 | Break-glass nếu có phải có thời hạn, lý do, alert và post-review; design còn OD-067 | Security dependency | GH-025 |
| BR-SEC-005 | Auth/provider secrets ở secret manager; không source/database row/log plaintext | Platform | GH-033 |
| BR-OBS-001 | Correlation ID xuyên request/provider call/audit/event | API edge/backend | GH-032 |
| BR-OBS-002 | Log không có token, OTP, recovery secret, raw identifier hay child data | Telemetry pipeline | GH-033 |
| Final Pack mục 4 | Passkey ưu tiên, OTP/social fallback, nhưng ma trận production vẫn do OD-001 | Policy registry, không hard-code domain | GH-007; GH-009; GH-010 |
| Platform Rule POST | Mọi POST command có idempotency và correlation | API edge/Core API | GH-004; GH-005; GH-027; GH-032 |
| Recovery invariant | Recovery giữ cùng account; không tự chuyển Household/OwnershipRight | MOD-IAM, UC-FAM-002/UC-ENT dependency | GH-019; GH-020 |
| Deletion boundary | DELETE initiation không tự xóa entitlement; completion cần OD-042 disposition | MOD-IAM/Privacy workflow | GH-028; GH-029 |

## 11. Quyền và phân quyền

Permission Matrix hiện không có permission canonical cho account lifecycle. Các quyết định dưới đây là requirement self-scope; contract task phải tạo vocabulary có version trước implementation.

| Hành động | Tác nhân / vai trò | Quyết định | Thực thi tại backend | Phạm vi dữ liệu | Recent-auth / kiểm soát |
|---|---|---|---|---|---|
| Bắt đầu đăng ký/login/recovery | Người lớn chưa xác thực | LIMITED | Public IAM guard + rate/risk/anti-enumeration | Chỉ challenge đang xử lý | Không; challenge proof bắt buộc |
| Tạo adult account | Adult Applicant | ALLOW nếu BR-IAM-001 và policy đạt | IAM command guard | Account mới duy nhất | Authenticator proof |
| Tạo credential cho trẻ | Mọi actor/service/AI | DENY | IAM subject-type guard | ChildProfile | Không override |
| Đọc self profile | Adult Account Holder | ALLOW | Self-subject guard | Chính account | Session hợp lệ |
| Login | Adult Account Holder | ALLOW nếu account ACTIVE | IAM state/risk guard | Chính account | Authenticator proof |
| Logout current | Adult Account Holder | ALLOW | Session-subject guard | Current session | Session hợp lệ |
| Logout all | Adult Account Holder | ALLOW | Account-subject guard | Mọi session của chính account | [OWNER DECISION REQUIRED] Recent-auth chỉ khi action matrix OD-002 đã duyệt yêu cầu |
| Recent-auth | Adult Account Holder | ALLOW | Action/resource/session-bound guard | Chính sensitive command | Auth method theo policy |
| Recovery | Adult Account Holder chưa truy cập được | LIMITED | Recovery policy/workflow | Chính account | Evidence/risk policy |
| Recovery intake | R-SUPPORT | LIMITED | Ticket assignment/purpose guard | Case được giao, masked | Không tự approve/reset |
| Lock/investigate | R-SECURITY/service có thẩm quyền | LIMITED | Security policy guard | Case/account được giao | Audit; actor/action gap |
| Unlock/override | R-SUPPORT; R-AGENT | DENY | IAM/Security guard | Mọi account | Break-glass không kế thừa |
| Khởi tạo DELETE | Adult Account Holder | ALLOW có điều kiện | Self-subject + privacy scope guard | Chính account | Recent-auth chỉ khi action matrix đã phê duyệt theo OD-002 yêu cầu |
| IAM deletion completion | Privacy Workflow service identity | LIMITED | Signed service command + outcome/disposition guard | Account đã được duyệt | Correlation, idempotency, audit |
| Xóa account người khác | Household Owner/Co-admin/Caregiver/Support/AI | DENY | Self-subject/service guard | Adult account khác | Không UI override |

### 11.1 Yêu cầu recent-auth

- Backend, không phải UI, xác định sensitive action và kiểm auth_time/method/policy version.
- Logout all, quản lý authenticator, recovery transition có rủi ro và DELETE initiation phải dùng action-bound recent-auth khi source/policy yêu cầu; exact action matrix và TTL vẫn là OD-002 OPEN.
- Intent/evidence phải gắn actor, session, action và resource; sai binding, expired hoặc replay luôn bị từ chối.
- Risk signal, account vừa recovery hoặc account state được bảo vệ có thể buộc step-up bất kể timestamp theo policy có thẩm quyền; policy chi tiết thuộc UC-SEC-002 và không được tự suy diễn ở đây.
- Recent-auth không cho phép actor điều khiển account khác, không thay permission và không thay approval/dual-control của workflow downstream.

## 12. Màn hình và trạng thái UI

Hai Screen Catalogue chưa có version/precedence theo ODG-009. Bảng này giữ cả hai nguồn và đánh dấu state bổ sung là SCREEN GAP, không tuyên bố enum production.

| Screen ID | Trạng thái bắt buộc | Điều kiện vào | Hành động khả dụng | Bị vô hiệu hóa/ẩn | Điểm thoát |
|---|---|---|---|---|---|
| F-001 | LOADING; READY; MAINTENANCE; FORCE_UPDATE; OFFLINE; CONFIG_ERROR | App launch | Retry/update/offline-safe route | Auth submit khi config integrity fail | F-003 hoặc home |
| F-003 / FA-AUTH-001 | IDLE; SUBMITTING; PASSKEY_PROMPT; OTP_SENT; ERROR; LOCKED; RATE_LIMITED; DEGRADED | Không có valid session | Register/login/recovery/legal links | Provider không enabled; child account | F-004/F-005/F-006/home |
| F-004 | PROMPT; SUCCESS; CANCELLED; NO_CREDENTIAL; NOT_SUPPORTED; ERROR | Passkey enabled | Authenticate/fallback/cancel | Credential details không thuộc account | Home hoặc F-003 |
| F-005 | SENT; VERIFYING; EXPIRED; INVALID_OTP; RATE_LIMITED; DEGRADED | OTP enabled | Verify/resend theo policy/fallback | Resend vượt policy | Home hoặc F-003 |
| F-006 | ELIGIBLE; STEP_UP; SUPPORT_REVIEW; RECOVERY_INSUFFICIENT; LOCKED; DEGRADED; SUCCESS | Forgot access/locked | Recovery method/support/cancel | Ownership transfer tự động | Home hoặc F-003 |
| F-007 | DEFAULT; DETAIL; CONSENT_REQUIRED | First authenticated use khi áp dụng | Xem/đồng ý/tùy chỉnh theo policy | Gộp optional consent; child ads | Authenticated route |
| F-041 | READY; UNKNOWN_DEVICE; REAUTH_REQUIRED; EMPTY; LOADING; ERROR | Security Center | Sign out current/all; list/revoke chi tiết chuyển UC-FAM-003 | Account khác | F-003/F-042 |
| F-043 | READY; ENROLLING; LAST_FACTOR; ERROR; RECOVERY | Authenticated security settings | Add/remove/rotate factor theo policy | Xóa recovery path cuối khi policy cấm | F-041/F-006 |
| F-044 | UNREAD; RESOLVED; EXPIRED_ACTION | Security alert | Confirm/secure account | Secret trong notification | F-006/F-041 |
| F-050 | READY; REAUTH_REQUIRED; REQUEST_PENDING; ERROR; PARTIAL | Privacy Center | Khởi tạo DELETE/xem request | Direct purge/entitlement mutation | Privacy request detail |
| F-051 / FA-SET-001 | LOADING; READY; SAVING; ERROR; OFFLINE | Authenticated settings | Sign out/current route | Billing/security trong Play Mode | F-003/subscreen |
| SCREEN GAP xuyên suốt | PERMISSION_DENIED; CONFLICT; DEGRADED; RECOVERY; ACCESSIBILITY_LARGE_TEXT | Backend result/accessibility setting | Retry/recover/back | Retry vô hạn hoặc insecure fallback | Safe prior screen |

Auth/settings là Parent Mode. Không đưa security, deletion hoặc credential controls vào Play Mode; trẻ không thể điều hướng tới các action này như một principal.

## 13. Kiểm tra hợp lệ

| Mã | Trường / aggregate | Quy tắc | Điểm thực thi | Lỗi |
|---|---|---|---|---|
| VAL-01 | subject_type | Chỉ adult account subject; CHILD_PROFILE/child bị từ chối | IAM domain | ERROR GAP: child authentication forbidden |
| VAL-02 | adult eligibility | Phải thỏa cơ chế được Product Owner/Legal phê duyệt; không thu exact DOB của trẻ | IAM/Legal policy | OWNER DECISION REQUIRED |
| VAL-03 | auth_method | Thuộc policy version enabled; provider/model ID không hard-code trong domain/client | IAM policy registry | ERROR GAP: method unavailable |
| VAL-04 | account identifier | Chuẩn hóa theo method, purpose-limited và không làm đổi response anti-enumeration; format/length là schema gap | API/IAM/provider adapter | AUTH_INVALID_CREDENTIALS |
| VAL-05 | passkey challenge | Ngẫu nhiên, one-time, purpose/origin/RP/session bound và chưa expired; exact policy ở contract/security config | Backend verifier | AUTH_INVALID_CREDENTIALS |
| VAL-06 | passkey assertion | Signature, credential binding, user verification/counter theo approved policy | Backend verifier | AUTH_INVALID_CREDENTIALS |
| VAL-07 | OTP challenge/code | Challenge đúng purpose; code one-time, chưa used/expired; attempt/resend theo policy, không log plaintext | Backend/provider adapter | AUTH_INVALID_CREDENTIALS; RATE_LIMITED |
| VAL-08 | social/fallback callback | state, nonce, redirect allowlist, PKCE/signature theo method contract | Backend adapter | ERROR GAP: protocol verification |
| VAL-09 | recent-auth intent | Gắn actor_id, session_id, action, resource_id, nonce, policy_version; TTL lấy từ OD-002 policy | Backend | AUTH_RECENT_LOGIN_REQUIRED |
| VAL-10 | recovery evidence | Chỉ evidence type được Legal/Security duyệt; không dùng Public Card ID/network/location đơn lẻ | Recovery workflow | ERROR GAP: recovery insufficient |
| VAL-11 | account/session target | Subject trong token phải bằng target hoặc service command có scope rõ | Backend authorization | ERROR GAP: self-scope denied |
| VAL-12 | account state/version | Command chỉ hợp lệ ở state và expected version hiện hành | IAM aggregate | ERROR GAP: state conflict |
| VAL-13 | DELETE request | request_type phải là DELETE theo OpenAPI; requester self-scope; recent-auth chỉ bắt buộc khi action matrix đã phê duyệt theo OD-002 yêu cầu | Core API/Privacy | PRIVACY_REQUEST_SCOPE_INVALID hoặc AUTH_RECENT_LOGIN_REQUIRED theo policy |
| VAL-14 | deletion completion | Có verified privacy outcome và disposition references bắt buộc; exact fields phụ thuộc OD-041/042 | IAM service guard | ERROR GAP: deletion disposition incomplete |
| VAL-15 | Idempotency-Key | Bắt buộc cho mọi POST; baseline header dài 16..128 ký tự; scope actor/operation/aggregate | API edge | ERROR GAP: IAM idempotency conflict |
| VAL-16 | X-Correlation-Id | Bắt buộc, UUID, xuyên provider/audit/event; OpenAPI hiện để optional là contract gap | API edge | TRACE_CONTEXT_MISSING |
| VAL-17 | telemetry/log payload | Không OTP/token/challenge/private key/raw recovery evidence/raw identifier/child data | Logging pipeline | Security gate |

## 14. Đọc và thay đổi dữ liệu

Data Dictionary chưa có PersonAccount, Authenticator, AuthSession hoặc RecentAuthIntent; mọi row tương ứng là DATA CONTRACT GAP.

| Entity / aggregate | Module owner | Thao tác | Trường / phân loại | Bất biến | Retention / deletion |
|---|---|---|---|---|---|
| PersonAccount — DATA GAP | MOD-IAM | create/read/state transition | account_id; status; verified identity refs; PERSONAL | Một người lớn/account identity; không ChildProfile principal | OD-041; UC-PRIV-001 |
| IdentityBinding/Authenticator — DATA GAP | MOD-IAM | create/rotate/revoke | method; provider registry ref; credential public metadata; PERSONAL/CONFIDENTIAL | Private key không rời authenticator; không plaintext secret | OD-041 và security policy |
| AuthChallenge — DATA GAP | MOD-IAM | create/consume/expire | nonce; purpose; expiry; attempt state; SECRET | One-time; không usable sau consume/expiry | Ngắn hạn theo policy; exact duration chưa chốt |
| AuthSession — DATA GAP | MOD-IAM | create/read/revoke | session_id; account_id; auth_time; method class; revocation version; PERSONAL/SECRET | Self-bound; revoked/expired không phục hồi | OD-041; UC-FAM-003 boundary |
| RecentAuthIntent — DATA GAP | MOD-IAM | create/verify/consume | actor/session/action/resource/policy version; CONFIDENTIAL | Không transferable/replayable | OD-002/041 |
| RecoveryCase/EvidenceRef — DATA GAP | MOD-IAM/MOD-SUPPORT | create/read/status | masked evidence refs; risk state; PERSONAL/CONFIDENTIAL | Không chứa raw secret trong generic payload; same account only | OD-041; Legal approval |
| family.family / HouseholdMembership | MOD-IAM | read only trong deletion/recovery guard | owner/member refs; PERSONAL | Recovery không đổi membership; deletion completion cần governance result | UC-FAM-002; OD-005/006 |
| PrivacyRequest | MOD-SUPPORT | create/read outcome | request_type DELETE; request_id; status; PERSONAL | Initiation không phải deletion completion | UC-PRIV-001; OD-041..043 |
| commerce.entitlement / OwnershipRight | MOD-ENT | read disposition only | owner/access refs; PERSONAL/financial linkage | UC-FAM-001 không grant/revoke/transfer/xóa | OD-014/042; ODG-003 |
| audit.domain_event_outbox | MOD-AUDIT | append | actor/service, action, target, result, version, correlation; CONFIDENTIAL | Cùng transaction; append-only | BR-SEC-003; OD-041 |

Không entity nào trong UC này được chứa exact child DOB, child media/voice, biometric, diagnosis, school, precise location, free-text child profile hoặc advertising profile.

### 14.1 Yêu cầu quyền riêng tư

- Chỉ thu adult identity/contact reference tối thiểu cần cho method/purpose đã được phê duyệt; provider disclosure phải được notice và DPA/legal review.
- Private key luôn ở authenticator; OTP, token, challenge và recovery secret không được lưu plaintext hoặc tái sử dụng cho analytics.
- Public auth/recovery response phải chống enumeration; support/security view phải mask field và ghi purpose.
- Device/network/integrity signal chỉ là risk signal, không là bằng chứng ownership duy nhất; không thu precise location trong UC này.
- ChildProfile và child-related data không được đưa vào auth, recovery, step-up hoặc provider payload.
- DELETE initiation không đồng nghĩa consent withdrawal cho mọi purpose, purge hoặc entitlement relinquishment; các xử lý đó phụ thuộc UC-PRIV-001 và OD-041..043.
- Retention phải purpose-limited, có end condition và legal-hold owner; exact duration chưa được phê duyệt. Khi chưa có Legal approval, production không được lưu vô thời hạn.

## 15. Ranh giới giao dịch

### 15.1 Đăng ký và login

- Provider ceremony/delivery là external side effect, không nằm trong database transaction của MOD-IAM.
- Commit point gồm account hoặc session state, unique identity binding khi tạo mới, consumed challenge, audit record và outbox semantic trong một transaction logic.
- Provider success không đủ để cấp platform session. Nếu local validation/audit/commit thất bại, không trả usable session.
- Nếu external enrollment đã hoàn tất nhưng local commit thất bại, compensation phải invalidate/quarantine credential hoặc reconciliation phải giữ credential unusable; retry dùng cùng idempotency key.
- Authorization, account-state/risk guard và audit precondition fail closed.

### 15.2 Logout và revocation

- Logout current atomically đánh dấu current session revoked, cập nhật revocation/version khi cần, append audit/outbox và trả acknowledgement.
- Logout all dùng mode được contract duyệt: account-level atomic epoch/marker hoặc batch workflow có trạng thái rõ. Bất kể mode, refresh không được thắng revocation đã có hiệu lực và response không được che giấu session bị bỏ sót hoặc partial state.
- Local token deletion là client side effect sau acknowledgement; offline behavior AF-09.3 là ASSUMPTION cần review.

### 15.3 Recovery

- Recovery challenge consumption, credential transition, session revocation/rotation, account version và audit phải nhất quán tại commit point.
- Support/provider call nằm ngoài transaction và không tự tạo quyền.
- Partial failure không được đổi account_id, Household membership hoặc ownership ledger.

### 15.4 Recent-auth

- Intent/challenge creation là một idempotent command.
- Verification chỉ tạo evidence cho đúng binding; sensitive command phải kiểm evidence trong transaction/authorization boundary của chính command.
- Nếu sensitive command rollback, khả năng reuse evidence tuân policy; exact single-use semantics là OWNER DECISION REQUIRED nhưng replay xuyên action/resource luôn bị cấm.

### 15.5 Xóa account

- createPrivacyRequest là transaction của MOD-SUPPORT theo OpenAPI hiện có; UC-FAM-001 không gộp DSR execution vào IAM transaction.
- [ASSUMPTION] Trong khi request pending, account chưa bị deactivated hoặc purged; exact freeze/cancel behavior cần Product Owner/Privacy quyết định.
- IAM completion chỉ commit sau authorized privacy outcome và entitlement/Household disposition. Commit gồm account deactivation, auth session revocation, audit/outbox; xóa/giữ dữ liệu module khác là workflow riêng.
- Legal hold, retention, entitlement transfer và owner succession không được compensate bằng sửa trực tiếp từ MOD-IAM.

## 16. Tính an toàn khi gọi lặp

| Command / callback logic | Key | Phạm vi | Cùng key + cùng payload | Cùng key + payload khác | Retention |
|---|---|---|---|---|---|
| Start adult registration | Idempotency-Key | normalized subject/method + actor context | Trả cùng challenge/result còn hợp lệ; không tạo account thứ hai | Conflict, không mutation | Policy chưa chốt; phải vượt retry window |
| Complete passkey registration/login | Idempotency-Key + challenge ID | challenge/account | Trả kết quả trước; tối đa một account/session cho command | Conflict | Security/idempotency policy |
| Send OTP/fallback challenge | Idempotency-Key | identifier digest + purpose | Trả cùng public challenge metadata; không gửi thêm ngoài resend policy | Conflict | Không ngắn hơn delivery/retry window |
| Verify OTP/fallback | Idempotency-Key + challenge ID | challenge/account | Trả kết quả trước; không tạo session lặp | Conflict | Security/idempotency policy |
| Logout current | Idempotency-Key | session | Trả REVOKED hiện hành | Conflict | Không ngắn hơn token/retry window |
| Logout all | Idempotency-Key | account + approved revocation mode/version | Trả cùng receipt hoặc batch status | Conflict | Không ngắn hơn max relevant session/retry window |
| Start/complete recovery | Idempotency-Key + recovery case/challenge | account/case | Trả case/result trước; không rotate hai lần | Conflict | OD-041/security policy |
| Create/consume step-up intent | Idempotency-Key + intent ID | session/action/resource | Trả intent/result trước; không tạo reusable evidence lặp | Conflict | OD-002/041 |
| Initiate DELETE | OpenAPI Idempotency-Key | account + request_type | Trả cùng privacy request | 409 theo OpenAPI hoặc canonical privacy conflict | UC-PRIV-001/OD-041 |
| IAM deletion completion callback | event/command ID + Idempotency-Key | account + privacy outcome version | Trả trạng thái completion trước; không revoke/audit business effect hai lần | Conflict/incident | Audit/legal retention |

Idempotency retention duration và canonical IAM conflict code chưa được phê duyệt. Không tái sử dụng ORDER_IDEMPOTENCY_CONFLICT cho IAM nếu chưa có contract decision.

## 17. Xử lý đồng thời

| Tình huống | Phát hiện | Guard | Hành vi kỳ vọng | Test |
|---|---|---|---|---|
| Hai đăng ký cùng identity đồng thời | Unique identity binding + aggregate version | normalized identity digest | Tối đa một account; loser nhận generic/conflict không lộ account | GH-006 |
| Hai completion cùng passkey/OTP challenge | One-time consume CAS/version | challenge ID/status | Một winner; loser không tạo session | GH-008; GH-011 |
| Login/refresh đồng thời với account lock | Account/revocation version | account status at commit | Lock đã commit thắng; không có usable session sau lock | GH-024 |
| Logout all đồng thời refresh/login | Ordering evidence của mode được contract duyệt | Request bắt đầu sau effective point không được dùng state cũ | Session đã nằm trong effective revocation bị từ chối; partial/batch state phải quan sát được | GH-016 |
| Hai recovery completion | Recovery case version + challenge consume | expected version | Một credential transition; loser refresh current state | GH-021 |
| Recovery đồng thời factor change | Account aggregate version | single serialized account transition | Không mất recovery path hoặc tạo orphan factor; loser retry | GH-021 |
| Hai step-up consume hoặc dùng sai action | Intent status + binding | intent ID/action/resource/session | Chỉ binding đúng được chấp nhận; replay bị từ chối | GH-022; GH-023 |
| DELETE initiation retry/song song | OpenAPI idempotency + privacy request uniqueness | account/request type/open state | Một privacy request logic | GH-027 |
| DELETE completion đồng thời recovery/login | Account state/version + workflow outcome version | authorized transition matrix | Không vừa deactivated vừa phát session; exact precedence cần contract/state review | GH-029 |
| Provider success và local timeout | Idempotency/reconciliation record | command/challenge ID | Retry trả một kết quả hoặc compensation; không duplicate/orphan | GH-013 |

## 18. Ánh xạ API

OpenAPI platform-api-1.0.yaml không có endpoint auth/account/session/recovery. Các path được API Gap Matrix nêu chỉ là candidate gap, không phải contract đã duyệt.

| Operation ID | Method / path | Request schema | Response schema | Auth / permission | Idempotency | Correlation | Khoảng trống contract |
|---|---|---|---|---|---|---|---|
| Không có | Không có path baseline — adult registration/passkey/OTP/fallback | MISSING | MISSING | Public initiation + backend risk guard | Required cho mọi POST logic | Required | BLOCKER; cần auth gateway contract và provider callback contract có version |
| Không có | GET /v1/me — candidate từ API Gap Matrix, không có trong OpenAPI | MISSING | MISSING account/permissions | Bearer JWT; self-scope | N/A | Required | BLOCKER; account schema/permission thiếu |
| Không có | POST /v1/auth/step-up-intents — candidate từ API Gap Matrix | MISSING | MISSING | Self session/action guard | Required | Required | BLOCKER; path/operation/schema/error chưa approved |
| Không có | Không có path baseline — logout current | MISSING | MISSING | Session self-scope | Required | Required | BLOCKER |
| Không có | POST /v1/auth/logout-all-devices — candidate từ API Gap Matrix | MISSING | MISSING | Account self-scope; recent-auth chỉ khi action matrix đã phê duyệt yêu cầu | Required | Required | BLOCKER; tên path còn lẫn device/session semantics |
| Không có | POST /v1/account-recovery/tickets — candidate từ API Gap Matrix | MISSING | MISSING | Public recovery guard; Support LIMITED | Required | Required | BLOCKER; evidence, actor, state và error chưa approved |
| createPrivacyRequest | POST /v1/privacy/requests | Inline object, request_type enum có DELETE | Inline request_id/status | Bearer JWT; self/authority verification cần làm rõ | Idempotency-Key required | OpenAPI hiện optional; requirement bắt buộc | PARTIAL; đây là DSR initiation, không phải account deactivation; response/error schemas chưa chuẩn hóa |
| Không có | Không có IAM completion callback/command | MISSING | MISSING | Privacy Workflow service identity | Required | Required | BLOCKER; cần outcome/disposition/version contract |

Mọi contract mới phải được versioning và compatibility analysis. Client không được dùng việc OpenAPI thiếu path để gọi trực tiếp provider.

## 19. Sự kiện

Event Catalogue hiện hành không có Identity/Auth event. Bảng dưới chỉ xác định ngữ nghĩa bắt buộc cho contract task; cột sự kiện không phải tên event production đã được duyệt.

| Ngữ nghĩa / sự kiện | Bên phát | Bên nhận dự kiến | Điểm kích hoạt | Payload tối thiểu | Thứ tự | Idempotency | Chuyển giao |
|---|---|---|---|---|---|---|---|
| EVENT GAP — adult account registration completed | MOD-IAM | MOD-AUDIT; notification/risk nếu được phê duyệt | Commit account | event_id, account_id, method class, policy version, occurred_at, correlation_id; không identifier raw | Per account | event_id | Transactional outbox |
| EVENT GAP — auth session created/revoked | MOD-IAM | MOD-AUDIT; session/risk consumers | Commit session/revocation | event_id, account_id, session_id, revocation generation, reason code, correlation_id | Per account/session | event_id | Outbox/queue |
| EVENT GAP — authenticator changed | MOD-IAM | MOD-AUDIT; security notification | Commit enroll/rotate/revoke | account_id, factor class, change type, policy version; không credential | Per account | event_id | Outbox |
| EVENT GAP — recovery started/completed/failed | MOD-IAM/MOD-SUPPORT | MOD-AUDIT; security | Case/credential transition commit | case_id, account ref digest/ID when authorized, outcome class, reason code, correlation | Per recovery case | event_id/case version | Outbox/workflow retry |
| EVENT GAP — recent-auth verified/consumed | MOD-IAM | Sensitive command owner; MOD-AUDIT | Intent verification/consumption | intent_id, actor/session/action/resource digest, auth_time, policy version | Per intent | event_id/intent ID | Synchronous evidence + audit/outbox |
| EVENT GAP — account locked/unlocked | Authorized risk control/MOD-IAM | MOD-AUDIT; notification | Account state commit | account_id, prior/new state, reason class, decision ref, correlation | Per account | event_id/account version | Outbox |
| EVENT GAP — deletion requested | MOD-SUPPORT | Privacy Workflow/MOD-AUDIT | createPrivacyRequest commit | request_id, account_id, request_type, status, correlation | Per request | event_id/request ID | Outbox/workflow |
| EVENT GAP — IAM account deactivated | MOD-IAM | MOD-AUDIT; dependent consumers approved by privacy plan | Authorized completion commit | account_id, privacy outcome ref, entitlement/Household disposition refs, state version, correlation | Per account | event_id/command ID | Transactional outbox |

Schema envelope, consumer allowlist, event names và notification behavior đều là contract/Owner Decision gap. Không payload nào chứa OTP, token, passkey assertion, private key, raw recovery evidence hoặc child data.

## 20. Lỗi và khôi phục

| Mã lỗi | Điểm kích hoạt | HTTP / workflow | Thông điệp / ý định | Thử lại | Khôi phục | Audit / cảnh báo |
|---|---|---|---|---|---|---|
| AUTH_INVALID_CREDENTIALS | Login/OTP/passkey verification fail | 401 | Thông tin đăng nhập chưa đúng; generic | Có, trong rate policy | Tạo challenge mới/recovery | Audit; không account enumeration |
| AUTH_RECENT_LOGIN_REQUIRED | Sensitive action thiếu recent-auth | 403 | Vui lòng xác thực lại | Có | F-004/F-005 step-up | Audit |
| AUTH_ACCOUNT_SUSPENDED | LOCKED/SUSPENDED | 403 | Account đang được bảo vệ | Không login trực tiếp | F-006/support | Audit + security ticket |
| RATE_LIMITED | Attempt threshold | 429 | Thử lại sau; không tiết lộ threshold nhạy cảm | Có theo Retry-After | Chờ/support | Security telemetry |
| AUDIT_WRITE_FAILED | Critical audit/outbox fail | 503 | Tạm thời chưa thể hoàn tất | Có | Retry sau recovery | Critical alert |
| TRACE_CONTEXT_MISSING | POST thiếu correlation | 500 theo catalogue hiện hành | Không mutation; client bổ sung correlation | Có | Gửi request hợp lệ | Engineering alert |
| PRIVACY_IDENTITY_VERIFICATION_REQUIRED | DELETE requester chưa verified | 403 | Xác minh danh tính | Có | Step-up/privacy verification | Audit |
| PRIVACY_REQUEST_SCOPE_INVALID | DELETE scope/disposition không hợp lệ | 422 | Làm rõ phạm vi; không deactivate | Không cho cùng payload | UC-PRIV/UC-ENT plan | Audit |
| SERVICE_PERMISSION_DENIED | Service identity hoặc service credential bị lộ/nhúng tại client vượt scope | 403 | Không lộ internal detail | Không | Dùng đúng service boundary | Security alert khi bất thường |
| ERROR GAP — passkey unavailable/cancelled | F-004 | Chưa canonical; cancel không phải security error | Chọn fallback mà không mất flow | Có | AF-02 | Telemetry redacted |
| ERROR GAP — auth provider unavailable | Provider timeout/5xx/quota | Chưa canonical | Dịch vụ tạm gián đoạn | Có | Retry/backoff/fallback approved | Alert theo threshold |
| ERROR GAP — IAM idempotency conflict | Same key, different payload | Dự kiến conflict; chưa canonical | Yêu cầu đã thay đổi | Không | Xác nhận rồi dùng key mới | Audit |
| ERROR GAP — IAM state/concurrency conflict | Stale version/invalid transition | Dự kiến conflict; chưa canonical | Trạng thái đã thay đổi | Có sau refresh | Lấy current state | Audit |
| ERROR GAP — account self-scope denied | Cross-account target | Dự kiến 403; chưa canonical | Không có quyền | Không | Dùng self account/support | Denied-access audit |
| ERROR GAP — recovery insufficient | Evidence/risk chưa đủ | Chưa canonical | Cần review bổ sung | Không tự động | Support/security review | Audit redacted |
| ERROR GAP — child authentication forbidden | Child subject | Dự kiến deny; chưa canonical | Trẻ không có tài khoản đăng nhập | Không | Người lớn dùng account riêng | Security/product audit |
| ERROR GAP — deletion disposition incomplete | Privacy completion thiếu dependency | Chưa canonical | Yêu cầu đang chờ xử lý | Có sau dependency | UC-FAM-002/UC-ENT/UC-PRIV | Audit |
| ERROR GAP — auth partial commit | External success/local failure | Internal workflow | Không báo success cho user | Có idempotent | Compensation/reconciliation | Critical alert |

Mọi ERROR GAP phải được thêm vào Error Catalogue/OpenAPI qua task contract được duyệt; tài liệu này không cấp mã production.

## 21. Kiểm toán và nguồn gốc

Mỗi command hoặc quyết định nhạy cảm phải tạo audit append-only với:

- actor_id khi đã xác thực, hoặc public-attempt subject digest không đảo ngược khi chưa xác thực;
- service identity/provider adapter registry reference và environment;
- action, target account/session/recovery case/privacy request, result và reason-code class;
- trạng thái/version trước và sau, challenge/intent/case ID dạng opaque;
- auth_time, method class và policy version khi recent-auth áp dụng;
- idempotency key digest, correlation ID, request/event/decision reference;
- support/security ticket, purpose và reviewer/approval reference khi có;
- timestamp và provenance của command/callback.

Audit tuyệt đối không chứa raw email/phone nếu không cần, OTP, bearer/refresh token, passkey assertion/challenge, private key, recovery code, raw evidence, precise location hoặc child data. Correction tạo audit record bổ sung; app/agent thông thường không sửa/xóa audit. Retention/pseudonymization của audit khi xóa account phụ thuộc OD-041 và UC-PRIV-001. Nếu critical audit không ghi được, account/session/recovery/deactivation command phải fail closed.

## 22. Dữ liệu vận hành

| Signal | Loại | Chiều dữ liệu | Hạn chế PII | Mục đích SLO / alert | Sampling |
|---|---|---|---|---|---|
| auth_started; auth_method_selected | Business event | method class, app version, policy version, outcome | Không identifier/account/token | Funnel và availability | OD-043; security-essential tách optional analytics |
| passkey_success/failure | Metric/event | result reason class, platform capability | Không credential/challenge/account | Passkey reliability và fallback | Policy; không raw event payload |
| otp_sent/verified | Metric/event | provider registry ref, purpose, result, latency bucket | Không destination/OTP | Delivery/verification SLO, abuse alert | Security sampling |
| auth_failed_reason | Metric | generic reason class, risk/rate bucket | Không account existence | Failure/rate alert | Aggregated |
| recovery_started/completed | Trace/business event | case state, method class, duration bucket | Evidence redacted; account pseudonymous | Recovery success/queue health | Restricted |
| recent_auth_required/verified | Trace/metric | action class, policy version, result | Resource ID hashed/opaque | Guard coverage | 100% traces cho critical command hoặc approved policy |
| logout_current/logout_all | Metric/business event | result, session count bucket, revocation latency | Không token/device precise data | Revocation health | Security policy |
| privacy_request_created | Business event | request_type, status, duration | Account ID restricted; không child payload | DSR handoff | Restricted |
| audit_write_failure; auth_partial_commit | Alert | service, region, error class, correlation | Không secret | Critical incident | 100% |

Telemetry phải có correlation nhưng không tạo child score, diagnosis, advertising profile hoặc precise location. Granularity consent vẫn là OD-043 OPEN; technical/security signals không được âm thầm tái sử dụng cho marketing.

## 23. Yêu cầu phi chức năng

| NFR ID | Thuộc tính | Mục tiêu | Cách xác minh | Ưu tiên | Owner / quyết định |
|---|---|---|---|---|---|
| NFR-IH-SEC-01 | Authorization | 100% account/session command thực thi self/service scope ở backend; UI không phải guard | Negative integration và cross-account tests | P0 | Security/IAM |
| NFR-IH-SEC-02 | Secret safety | Không secret/token/OTP/private key/raw recovery evidence trong source, DB row thông thường, fixture, log hoặc telemetry | Secret scan, log capture, penetration test | P0 | Security |
| NFR-IH-SEC-03 | Anti-enumeration | Public login/recovery response không tiết lộ account tồn tại qua message/shape; timing test trong tolerance được Security duyệt | Contract/security tests | P0 | Security; tolerance cần policy |
| NFR-IH-IDEM-01 | Idempotency | Mọi POST retry cùng key/payload tạo tối đa một business effect; payload khác không mutation | Contract/concurrency tests | P0 | IAM/Architecture |
| NFR-IH-OBS-01 | Correlation/audit | 100% critical command có correlation và append-only audit; audit fail thì fail closed | Trace assertion/chaos test | P0 | MOD-AUDIT |
| NFR-IH-REL-01 | Consistency | Không usable partial account/session sau provider timeout hoặc local rollback | Fault injection/reconciliation tests | P0 | IAM |
| NFR-IH-CONC-01 | Concurrency | Cùng identity/challenge/recovery case có một winner hợp lệ | Race tests | P0 | IAM/Data |
| NFR-IH-PRIV-01 | Data minimization | Không thu child auth data, precise location hoặc prohibited child fields; provider nhận tối thiểu | Schema/privacy review | P0 | Privacy/Legal |
| NFR-IH-A11Y-01 | Accessibility | F-003..F-006 đạt WCAG 2.2 AA, touch target tham chiếu 48dp, screen-reader/large-text/reduced-motion và fallback không mất flow | Automated + manual accessibility audit | P0 | UX/QA |
| NFR-IH-AVAIL-01 | Degraded behavior | Provider outage không kích hoạt insecure fallback, không tạo partial state và luôn có retry/support route | Provider fault test | P0 | IAM/SRE; provider OD-001 |
| NFR-IH-PERF-01 | Performance | SLI cho challenge, verification, session issuance, logout và recovery phải có p95/p99 target trước implementation | Load test | P0 | OWNER DECISION REQUIRED; chưa có số baseline |
| NFR-IH-REC-01 | Recovery | Recovery thành công giữ account ID/ownership/Household link và revoke/rotate credential theo policy | E2E + ledger diff | P0 | IAM/Security; OD-001/042 |
| NFR-IH-PORT-01 | Portability | Domain logic không chứa provider ID; thay adapter qua versioned registry/config | Static/architecture test | P0 | Architecture; OD-001 |
| NFR-IH-RET-01 | Retention | Không indefinite retention khi chưa được Legal duyệt; production config fail closed | Config/legal gate | P0 | OD-041 OPEN |

## 24. Tiêu chí chấp nhận bằng Gherkin

File Gherkin chứa các nhóm scenario sau:

| Scenario ID | Mục đích |
|---|---|
| GH-001..GH-006 | Adult registration, child-auth denial, anti-enumeration, idempotency và concurrent unique account |
| GH-007..GH-014 | Passkey, challenge replay/cancel, OTP/fallback, rate limit, provider degraded và không direct provider call |
| GH-015..GH-018 | Logout current/all, recent-auth và cross-account denial |
| GH-019..GH-021 | Recovery cùng account, insufficient evidence và concurrency |
| GH-022..GH-025 | Action-bound recent-auth, replay/expiry, account lock và unauthorized unlock |
| GH-026..GH-030 | DELETE initiation, idempotency, no immediate mutation, authorized IAM completion và isolation |
| GH-031..GH-036 | Audit fail-closed, correlation, telemetry privacy, accessibility, offline recovery và state race |

Mọi scenario dùng policy fixture có version. Giá trị method/TTL/quota trong fixture chỉ là dữ liệu test, không phê duyệt production. Các scenario gắn blocked-owner-decision chỉ có thể chạy ở production conformance sau khi Owner Decision tương ứng được chốt.

## 25. Truy vết

| Chiều truy vết | ID / tham chiếu | Trạng thái bao phủ | Ghi chú |
|---|---|---|---|
| Capability | CAP-02 | Covered in draft | Auth method decision còn mở |
| Feature | FAM-001 | Covered in draft | SOURCE_REVIEW |
| Journey | J-09; J-10; J-19 | Covered | Theo TR-001 |
| Business rule | BR-IAM-001..003; BR-PRIV-001..002; BR-SEC-001..005; BR-OBS-001..002 | Covered | Không tạo business rule approved mới |
| Role / permission | R-OWNER; R-SUPPORT; R-SECURITY; R-AGENT; Adult Applicant | Partial/gap | Thiếu canonical self-account permission/service identities |
| Màn hình / trạng thái | F-001; F-003..F-007; F-041; F-043; F-044; F-050; F-051; FA-AUTH-001; FA-SET-001 | Covered with ODG-009 | IAM state machine thiếu |
| API / schema | OpenAPI 1.0.0; API Gap Matrix UC-FAM-001; createPrivacyRequest | Partial/blocker | Account/auth/session/recovery/IAM completion schemas thiếu |
| Event | Event Catalogue | Gap | Không có Identity/Auth event |
| Dữ liệu | PersonAccount/Authenticator/AuthSession/RecentAuthIntent/RecoveryCase; PrivacyRequest; entitlement read boundary | Partial/gap | Data Dictionary chỉ có family.family cho MOD-IAM |
| Error | AUTH_INVALID_CREDENTIALS; AUTH_RECENT_LOGIN_REQUIRED; AUTH_ACCOUNT_SUSPENDED; RATE_LIMITED; AUDIT_WRITE_FAILED; TRACE_CONTEXT_MISSING; Privacy errors | Partial | IAM-specific errors thiếu |
| Test | TEST-FAM-001; GH-001..GH-036 | Covered in acceptance draft | TEST-FAM-001 chỉ chứng minh family isolation; Gherkin bổ sung không tự tạo Test Catalogue ID |
| Quyết định | OD-001..003; OD-014; OD-041..043; ODG-003; ODG-008/009/012 | Open/gap | Không decision nào được đóng |
| ADR | Không có ADR Identity/Auth hiện hành | Gap | ODG-008; không tự tạo ADR |

## 26. Quyết định của Product Owner và giả định

### 26.1 Quyết định của Product Owner

| Decision ID / gap | Câu hỏi | Tác động | Cổng yêu cầu | Trạng thái |
|---|---|---|---|---|
| OD-001 | Phương thức auth production v1 và provider nào được dùng? | Registration/login/recovery/fallback, provider contract, DPA | Trước contract/implementation | [OWNER DECISION REQUIRED] OPEN / UNASSIGNED |
| OD-002 | TTL recent-auth theo từng sensitive action là bao lâu? | Logout all, recovery, DELETE, factor change | Trước policy/contract tests | [OWNER DECISION REQUIRED] OPEN / UNASSIGNED |
| OD-003 | Giới hạn Household/account/device/concurrent-use là bao nhiêu? | Registration/account context và UC-FAM-003 | Trước production policy | [OWNER DECISION REQUIRED] OPEN / UNASSIGNED |
| OD-014 + ODG-003 | Ownership principal là purchaser account hay Household? | Recovery/deletion không được làm mất ownership | Trước entitlement/deletion completion | [OWNER DECISION REQUIRED] OPEN / GAP |
| OD-041 | Legal SLA và retention cuối cùng? | Account/challenge/session/recovery/audit/deletion data | Trước production/legal gate | [OWNER DECISION REQUIRED] OPEN / UNASSIGNED |
| OD-042 | Account deletion so với entitlement transfer/retention? | IAM completion guard và user communication | Trước delete completion contract | [OWNER DECISION REQUIRED] OPEN / UNASSIGNED |
| OD-043 | Analytics consent granularity? | Auth/recovery telemetry purpose và sampling | Trước analytics production | [OWNER DECISION REQUIRED] OPEN / UNASSIGNED |
| ODG-008 | ADR/source precedence cho architecture conflict? | Auth gateway/provider boundary và decisions | Trước architecture baseline | GAP |
| ODG-009 | Screen Catalogue nào authoritative? | Screen/state IDs và acceptance | Trước UI implementation | GAP |
| ODG-012 | Module Contracts độc lập còn thiếu | API/data/event authority | Trước contract generation | GAP |
| ODG-013 | Account/session xử lý thế nào trong logout-all và DELETE request pending, cancellation, partial, completion hoặc legal hold? | AF-04/AF-08/transaction/state | Trước lifecycle contract | GAP — [OWNER DECISION REQUIRED] |
| ODG-019 | Authority/version cho operation, schema, state, event và error IAM là gì? | Toàn bộ API/event/state/error mapping | Trước contract generation | GAP — [OWNER DECISION REQUIRED] |
| ODG-021 | Adult Account Holder canonical và bằng chứng eligibility/adulthood tối thiểu là gì? | BR-IAM-001/registration/privacy/permission | Trước authorization contract | GAP — [OWNER DECISION REQUIRED] |

Không hàng nào ở trên là APPROVED. Các đề xuất trong Owner_Decision_Gaps.csv chỉ có trạng thái PROPOSED_FOR_OWNER_REVIEW và không được dùng làm policy production.

### 26.2 Giả định

| Giả định | Lý do | Owner xác minh | Hạn hiệu lực / cổng |
|---|---|---|---|
| [ASSUMPTION] R-OWNER trong Use Case nguồn đại diện Adult Account Holder, nhưng self-account permission áp dụng cho mọi adult account bất kể Household role | Role Catalogue không có role Adult Account Holder chung | Product Owner/IAM | Trước permission contract |
| [ASSUMPTION] Logout current khi offline xóa local credential ngay và retry remote revocation; UI hiển thị pending | Template yêu cầu offline/recovery nhưng nguồn chưa quy định | Security/IAM/UX | Trước mobile implementation |
| [ASSUMPTION] DELETE request pending không tự deactive/purge account cho đến khi Privacy Workflow có outcome hợp lệ | Bảo toàn dữ liệu/quyền khi OD-041/042 mở | Product Owner/Privacy/Legal | Trước state contract |

## 27. Phụ thuộc

| Loại | Phụ thuộc | Trạng thái | Ảnh hưởng khi không sẵn sàng |
|---|---|---|---|
| Security requirement | UC-SEC-001 | SOURCE_REVIEW; OD-065..067 OPEN | Không chốt policy engine/service identity/break-glass |
| Risk workflow | UC-SEC-002 | SOURCE_GAP | Lock/risk review/unlock chỉ có thể giữ fail-closed |
| Household | UC-FAM-002; OD-005/006 | DRAFT/OPEN | Không hoàn tất delete của last/only Owner hoặc succession |
| Device/session trust | UC-FAM-003; ODG-007 | Candidate chưa triage | Device list, session list, notification và offline revoke ngoài phạm vi |
| Support | UC-SUP-001 | SOURCE_REVIEW | Recovery ticket/human review contract thiếu |
| Privacy | UC-PRIV-001; OD-041..043 | SOURCE_REVIEW/OPEN | Chỉ khởi tạo DELETE; không thể chốt fulfillment/retention |
| Entitlement | UC-ENT-001/002; OD-014/042; ODG-003 | OPEN/GAP | Không thể chốt ownership disposition khi delete |
| Contract | OpenAPI 1.0.0 và API Gap Matrix | PARTIAL/BLOCKER | Auth/account/session/recovery/IAM completion không implement được |
| Data | Data Dictionary/Module Contracts | GAP | Account/auth aggregates và retention chưa canonical |
| Event | Event Catalogue | GAP | Không có Identity/Auth event schema/delivery |
| State | State Transition Matrix | GAP | Không có Account/AuthSession/Recovery/RecentAuth state machine |
| Error | Error Catalogue | PARTIAL | Nhiều negative path chưa có code canonical |
| Provider | Auth/provider registry và DPA | OD-001 OPEN | Không bật production method/provider |
| Legal | Legal/Privacy classification | OPEN | Không production-delete hoặc indefinite retention |
| Test | TEST-FAM-001 + acceptance Gherkin | PARTIAL | Cần contract/integration/security/accessibility test implementation |

## 28. Định nghĩa Sẵn sàng

- [x] CAP-02, FAM-001 và UC-FAM-001 tồn tại trong programme maps.
- [x] Module owner MOD-IAM và actor nguồn R-OWNER được xác định.
- [x] Nguồn, business rules, screen, error, API gap, test và trace đã ánh xạ.
- [x] Positive, alternative, exception, security, idempotency, concurrency, degraded, privacy và accessibility flow đã được mô tả.
- [x] File acceptance và người rà soát dự kiến đã được nêu.
- [x] Không có child authentication, provider hard-code hoặc direct provider call.
- [ ] Product Owner chốt OD-001..003 và câu hỏi adult eligibility.
- [ ] Privacy/Legal chốt OD-041..043; Product Owner giải quyết OD-014/OD-042 boundary.
- [ ] Canonical actor/permission/service identities đã được duyệt.
- [ ] Account/auth/session/recovery state, data, error, API và event contracts đã được version hóa.
- [ ] ADR cần thiết đã được ACCEPTED theo governance.

Use Case chưa Ready for production implementation khi các checkbox còn mở.

## 29. Định nghĩa Hoàn thành

### 29.1 Hoàn thành BA draft

- [x] Có đủ 30 mục template và mọi nội dung bắt buộc của task.
- [x] Main, alternative, exception, failure guarantee và recovery có thể kiểm thử.
- [x] Backend authorization/self-scope và negative isolation được mô tả.
- [x] Validation, transaction, idempotency, concurrency, data, audit và telemetry được mô tả.
- [x] API/schema/event/state/error gap không được trình bày như contract approved.
- [x] Gherkin bao phủ registration, passkey, OTP/fallback, logout, recovery, recent-auth, lock và deletion boundary.
- [x] Owner Decision vẫn OPEN/GAP và assumptions được gắn nhãn.

### 29.2 Hoàn thành requirement để giao implementation

- [ ] Owner Decision và câu hỏi mới có quyết định có thẩm quyền.
- [ ] Product Owner/IAM/Security/Privacy/Legal/QA review hoàn tất; tài liệu chuyển trạng thái theo governance.
- [ ] Contract có version, compatibility analysis, error/state/event/data schema và rollback/forward-fix note.
- [ ] Unit, contract, integration, E2E, security, concurrency, accessibility và fault-injection tests tồn tại và pass.
- [ ] Không high/critical security finding; provider/DPA/legal gates pass.
- [ ] Audit/telemetry redaction, correlation và failure/retry paths được chứng minh.
- [ ] Không AI nào tự approve/publish requirement, account action hoặc production release.

## 30. Lịch sử thay đổi

| Phiên bản | Ngày | Thay đổi | Người biên soạn / người phê duyệt | Quyết định / ADR |
|---|---|---|---|---|
| 0.1.0 | 2026-07-14 | Tạo BA draft đầy đủ cho adult account lifecycle và acceptance mapping | AI Business Analyst / chưa có người phê duyệt | OD-001..003, OD-041..043 vẫn OPEN; không có ADR |
