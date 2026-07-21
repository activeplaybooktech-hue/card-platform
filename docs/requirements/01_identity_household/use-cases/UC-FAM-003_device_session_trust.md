# UC-FAM-003 — Đăng ký, kiểm tra và thu hồi thiết bị hoặc phiên

> Trạng thái quản trị: PROGRAMME_DERIVED / PLANNED_WITH_OWNER_DECISIONS. Requirement này là DRAFT-BLOCKED, không phải phê duyệt Product Owner. Toàn bộ phạm vi candidate chịu [OWNER DECISION REQUIRED] ODG-007. Các giá trị số, ngưỡng, TTL, provider, kênh thông báo và tên contract chưa được chốt tuyệt đối không được suy diễn từ tài liệu này thành production baseline.

## 1. Siêu dữ liệu

| Trường | Giá trị |
|---|---|
| Capability ID | CAP-04 — Độ tin cậy của thiết bị và phiên |
| Feature ID | FAM-003 — Vòng đời độ tin cậy của thiết bị và phiên |
| Use Case ID | UC-FAM-003 |
| Tiêu đề | Đăng ký, kiểm tra và thu hồi thiết bị hoặc phiên |
| Miền / khối vận hành | Identity & Household; vận hành gia đình và nền tảng |
| Module owner chính | MOD-IAM |
| Module phụ | MOD-AUDIT; dependency tới MOD-PACK/MOD-ENT cho thu hồi quyền ngoại tuyến |
| Nguồn gốc | PROGRAMME_DERIVED |
| Mức ưu tiên | UNASSIGNED |
| Trạng thái chương trình | PLANNED_WITH_OWNER_DECISIONS |
| Trạng thái requirement | DRAFT-BLOCKED |
| Tham chiếu nguồn | Final Production Specification CAP-04; docs/requirements/00_programme/Capability_Map.csv; Feature_Map.csv; Use_Case_Index.csv; Requirement_Dependency_Map.md; operations/Identity_Household_Entitlement_Architecture.md; operations/Role_Catalogue.csv; operations/Permission_Matrix.csv; operations/Business_Rules_Catalogue.csv; ux/Screen_Spec_Catalogue.csv; operations/Screen_State_Catalogue.csv; operations/Error_Catalogue.csv; operations/State_Transition_Matrix.csv; contracts/openapi/platform-api-1.0.yaml; data/Data_Dictionary.md; contracts/Event_Catalogue.csv; tests/Test_Catalogue.csv; tests/Requirements_Traceability.csv; security/Threat_Model.md; security/Data_Classification_and_Retention.md |
| Owner Decision / gap | OD-002; OD-003; OD-041; OD-043 giữ OPEN; ODG-007; ODG-016; ODG-017; ODG-018; ODG-019; ODG-021 giữ GAP — [OWNER DECISION REQUIRED] |
| Journey | J-08; J-09; J-10 |
| Trace programme | TR-025; COV-055; COV-084; COV-098; COV-099; COV-100 |
| Gherkin | tests/acceptance/identity_household/UC-FAM-003_device_session_trust.feature |
| Task Codex dự kiến | CODEX-030; CODEX-100 [TASK BRIEF REQUIRED] |
| Người biên soạn / người rà soát | Business Analyst / Product Owner, IAM Domain Owner, Security/Privacy Owner và QA độc lập |
| Phiên bản / ngày | 0.1-draft-blocked; 2026-07-14 |

## 2. Mục đích và phạm vi

### 2.1 Mục tiêu

Cho phép một người lớn đã xác thực nhận biết và quản lý các thiết bị, auth session và quyền sử dụng đồng thời thuộc phạm vi của chính mình; cho phép Household quản lý quan hệ của thiết bị dùng chung mà không tạo shared adult account; thu hồi truy cập trực tuyến có hiệu lực ngay sau commit; và phát hiện thiết bị mới bằng thông báo không làm lộ bí mật hay dữ liệu trẻ.

### 2.2 Trong phạm vi

- Đăng ký một thiết bị sau khi người lớn đăng nhập thành công.
- Ghi nhận trust signal và kết quả attestation dưới dạng tín hiệu, không coi client assertion là nguồn quyền.
- Xem danh sách và chi tiết thiết bị của chính adult account; đánh dấu thiết bị hiện tại.
- Xem danh sách auth session của chính adult account; phân biệt auth session với play session.
- Đổi tên hiển thị cục bộ/an toàn cho thiết bị nếu contract tương lai cho phép.
- Thu hồi một thiết bị, một auth session, hoặc toàn bộ auth session theo quyền và recent-auth.
- Shared Household Device Mode dưới ranh giới: không dùng chung credential; không biến ChildProfile thành Auth User; mọi hành động nhạy cảm phải thoát shared mode và qua adult gate.
- Cấp, gia hạn, từ chối và giải phóng concurrent-use lease theo policy versioned phía server.
- Tạo và chuyển giao thông báo thiết bị mới; xử lý provider thông báo bị suy giảm.
- Phản ứng của module IAM khi account/session bị lock hoặc risk service yêu cầu step-up/revoke; không định nghĩa detection, scoring hay case workflow của UC-SEC-002.
- Tác động thu hồi tới quyền truy cập trực tuyến và ranh giới quyền ngoại tuyến.
- Audit, telemetry, privacy, accessibility, retry, idempotency và concurrency.

### 2.3 Ngoài phạm vi

- Đăng ký, đăng nhập, account recovery, passkey/OTP factor lifecycle thuộc UC-FAM-001.
- Thành viên Household, role và ChildProfile lifecycle thuộc UC-FAM-002.
- Thuật toán risk scoring, ngưỡng khóa, điều tra và appeal thuộc UC-SEC-002.
- Ownership, entitlement và offline-license policy thuộc UC-ENT-001/UC-ENT-002/UC-PACK-001.
- Play-session state machine; từ “session” trong requirement này mặc định là auth session, trừ khi ghi rõ play session hoặc concurrent-use lease.
- Chọn attestation provider, notification provider, auth provider, model/policy engine hoặc hard-code provider ID.
- Dùng IP, GPS hoặc precise location làm khóa cứng; thu thập precise location; lưu raw token, credential, private key hoặc notification secret.
- Tạo credential cho trẻ, shared credential cho người lớn, runtime generative AI trong phiên trẻ, hoặc để AI approve/publish.

### 2.4 Nguyên tắc không được đánh đổi

- Mỗi người lớn có adult account và credential riêng; Shared Household Device Mode không tạo shared adult account.
- ChildProfile là hồ sơ phụ thuộc, không phải security principal và không có login.
- UI hiding không thay thế backend authorization. Core API thực thi quyền; RLS chỉ là defense-in-depth.
- Client không gọi trực tiếp provider, database table hoặc PostgREST cho command nghiệp vụ.
- Sau commit thu hồi, mọi protected online request liên quan phải bị từ chối; không có “best effort success” im lặng.
- Thiết bị ngoại tuyến không thể bị xóa từ xa một cách tức thời; module không được tuyên bố thu hồi vật lý đã hoàn tất trước khi có bằng chứng đồng bộ hoặc authorization cục bộ hết hiệu lực.
- Không dùng IP/GPS làm bằng chứng duy nhất; không lưu precise location. Metadata vị trí thô nếu có phải được Privacy duyệt và không dùng như hard lock.
- Không autoplay; SCREEN_HANDOFF vẫn bắt buộc khi shared device được dùng trong play flow.
- Không có runtime generative AI trong phiên trẻ; AI không có quyền phê duyệt, xuất bản, thay policy hoặc mở khóa account.

## 3. Tác nhân

| Tác nhân | Loại | Mã vai trò / định danh | Trách nhiệm | Quyền bắt buộc | Ghi chú |
|---|---|---|---|---|---|
| Người lớn sở hữu adult account | Con người, chính | R-OWNER hoặc adult member đã xác thực | Đăng ký/xem/thu hồi thiết bị và auth session của chính account; xác nhận cảnh báo | manage_devices đối với phạm vi được phép; quyền self-session cần contract hóa | Household role không cho phép đọc credential/session riêng của adult khác |
| Household Co-admin | Con người, hỗ trợ | R-COADMIN | Quản lý quan hệ shared household device theo phạm vi Household | manage_devices = ALLOW trong Permission Matrix | [OWNER DECISION REQUIRED] ODG-007 phải xác nhận hành động cụ thể; không được đọc auth session riêng của thành viên khác |
| Caregiver | Con người, hỗ trợ | R-CAREGIVER | Dùng shared device dưới adult gate và phạm vi đã cấp | manage_devices = DENY; chỉ dùng runtime được cấp | Không tự đăng ký thiết bị cho account khác |
| Trẻ | Người tham gia không xác thực | Không có role/security principal | Có thể tham gia hoạt động dưới giám sát người lớn | Không áp dụng | Không login, không session, không credential |
| Security Officer | Con người, hỗ trợ | R-SECURITY | Điều tra có căn cứ, yêu cầu step-up/revoke theo workflow | manage_devices = LIMITED; security_investigation = ALLOW | Không tự đặt risk threshold; hành động có tác động cao cần policy/approval đã duyệt |
| Customer Support | Con người, hỗ trợ | R-SUPPORT | Hướng dẫn self-service, xem dữ liệu đã mask và escalate | manage_devices = LIMITED | Không xem secret, không giả mạo người dùng, không mở khóa/thu hồi ngoài ticket và policy |
| Core API / IAM service | Hệ thống | Service identity còn thiếu canonical ID | Xác thực, phân quyền, state guard, transaction, idempotency | Service-to-service policy | Fail closed khi thiếu actor, scope, correlation hoặc audit bắt buộc |
| Audit/outbox dispatcher | Hệ thống | MOD-AUDIT service identity còn thiếu | Ghi audit append-only và phát event đáng tin cậy | Outbox writer/dispatcher | Không thay đổi domain state |
| Attestation provider | Nhà cung cấp ngoài | Registry/gateway, chưa chọn | Trả tín hiệu integrity đã xác minh | Không có domain permission | Không được client gọi như nguồn cấp quyền trực tiếp |
| Notification provider | Nhà cung cấp ngoài | Registry/gateway, chưa chọn | Chuyển thông báo đã tối thiểu hóa | Không có domain permission | Delivery failure không được xóa audit/outbox |

## 4. Điểm kích hoạt

- Một adult account đăng nhập thành công trên thiết bị chưa có device binding hợp lệ.
- Người lớn mở F-041 “Thiết bị & phiên”, F-042 “Chi tiết thiết bị” hoặc F-044 “Cảnh báo bảo mật”.
- Người lớn chọn revoke/sign out một, nhiều hoặc toàn bộ auth session.
- Một shared household device cần vào/ra Shared Household Device Mode hoặc cần adult gate.
- Một protected-use request cần concurrent-use lease mới/gia hạn/giải phóng.
- IAM nhận account-lock, risk-step-up hoặc revoke directive đã được ủy quyền từ security boundary.

## 5. Điều kiện trước

| ID | Điều kiện | Điểm thực thi | Kết quả khi không đáp ứng |
|---|---|---|---|
| PRE-01 | Actor là adult account đã xác thực; ChildProfile không bao giờ là actor | Core API auth middleware | 401 hoặc [ERROR GAP] TBD_AUTH_PRINCIPAL_NOT_ELIGIBLE; không tạo device/session |
| PRE-02 | Auth session chưa bị revoke, hết hiệu lực hoặc khóa | Core API/IAM | AUTH_INVALID_CREDENTIALS hoặc AUTH_ACCOUNT_SUSPENDED; chuyển sang UC-FAM-001 recovery |
| PRE-03 | Command có Idempotency-Key và X-Correlation-Id hợp lệ | API edge/Core API | [CONTRACT/ERROR GAP] từ chối trước mutation |
| PRE-04 | Backend xác định actor, account scope, household context và policy version | IAM policy guard | Fail closed; không dựa vào role do client gửi |
| PRE-05 | Hành động nhạy cảm có recent-auth phù hợp policy phía server | IAM policy guard | AUTH_RECENT_LOGIN_REQUIRED; tạo challenge gắn action/resource |
| PRE-06 | Thiết bị trình bằng chứng key binding/challenge hợp lệ; attestation nếu policy yêu cầu | IAM/attestation gateway | Không tự nâng TRUSTED; vào degraded/limited hoặc bị từ chối theo policy đã duyệt |
| PRE-07 | Account không ở trạng thái lock/suspend áp dụng cho hành động | IAM/risk directive store | AUTH_ACCOUNT_SUSPENDED; cung cấp recovery an toàn |
| PRE-08 | Với shared mode, có adult gate và Household membership còn hiệu lực | IAM + Household authorization | FAMILY_ACCESS_DENIED hoặc [ERROR GAP]; không lộ ChildProfile |
| PRE-09 | Với lease, policy version hiện hành và quota/capacity được đọc nhất quán | IAM/policy registry | Không cấp lease nếu không xác định được policy |
| PRE-10 | Audit writer/outbox sẵn sàng cho command bắt buộc audit | Transaction boundary | AUDIT_WRITE_FAILED; rollback command |

## 6. Điều kiện sau

### 6.1 Đảm bảo khi thành công

- Device registration được lưu đúng adult account, có stable opaque ID, public-key/key-binding reference, trust state, policy version, created/last-seen metadata tối thiểu và aggregate version; không lưu private key hay token thô.
- Auth session chỉ thuộc một adult account và một device binding nếu có; không có ChildProfile principal.
- View trả đúng phạm vi account/household đã được backend lọc và che metadata nhạy cảm.
- Revoke commit atomically state/version, revocation marker, audit và outbox; mọi protected online call sau commit bị từ chối.
- Shared mode chỉ giữ context Household/ChildProfile được cấp, không giữ credential dùng chung; sensitive action luôn thoát child-facing context qua adult gate và chỉ yêu cầu recent-auth khi action matrix OD-002 đã được duyệt quy định.
- Concurrent-use lease chỉ được cấp khi guard của policy versioned thành công; không vượt capacity trong race.
- Device registration mới tạo notification intent/outbox cùng commit; delivery có retry riêng và không chứa secret/child PII.
- Tất cả kết quả có correlation ID; audit append-only ghi actor, action, target, before/after version, reason và policy version.

### 6.2 Đảm bảo tối thiểu khi thất bại

- Không có device/session/lease được tạo hoặc đổi trạng thái một phần; không có “trusted” state khi attestation/challenge chưa được xác minh.
- Idempotent retry không tạo device, revocation, lease, alert hoặc audit trùng nghĩa nghiệp vụ.
- Không lộ sự tồn tại, metadata, session timeline hay Household/ChildProfile của account khác.
- Nếu notification provider lỗi, registration đã commit vẫn có outbox pending/dead-letter quan sát được và in-app security alert khi hệ thống phục hồi; không báo “đã gửi” khi chưa có delivery evidence.
- Nếu thiết bị đang offline, server chặn mọi cấp mới và ghi revocation; client phải áp dụng khi nhận evidence hoặc authorization hết hạn. Exact maximum offline window là [OWNER DECISION REQUIRED].
- Lỗi audit bắt buộc làm command fail closed và rollback; telemetry failure không được làm mất domain/audit evidence nhưng phải có operational alert.
- Recovery luôn nêu hành động an toàn: step-up, retry có kiểm soát, sign in lại, chọn thiết bị cũ để revoke, hoặc mở support ticket; không dùng thông điệp trừng phạt.

## 7. Luồng chính

### 7.1 MF-A — Đăng ký thiết bị và thông báo thiết bị mới

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| MF-A01 | Người lớn | Hoàn tất login của UC-FAM-001 trên thiết bị chưa binding | Core API xác nhận adult account và auth session hợp lệ | Chưa đăng ký → đang đánh giá | Đọc account/session/policy |
| MF-A02 | Thiết bị/IAM | Thực hiện server challenge và gửi public key reference, metadata tối thiểu, integrity signal | Backend xác minh challenge; không tin device ID do client tự khai | Đang đánh giá | Không nhận private key/raw token |
| MF-A03 | IAM | Kiểm tra account lock, policy, duplicate binding và device capacity | Cho phép, giới hạn hoặc chặn theo policy versioned | Đang đánh giá → TRUSTED hoặc LIMITED | OD-003 quyết định limit; attestation policy còn mở |
| MF-A04 | IAM | Commit device binding, liên kết auth session, audit và notification outbox | Trả opaque device ID, trust state, aggregate version và correlation ID | TRUSTED/LIMITED | [DATA/STATE/EVENT GAP] |
| MF-A05 | Notification dispatcher | Đọc outbox và gửi security notification qua kênh đã cấu hình | Ghi delivery attempt/evidence; retry khi tạm lỗi | Pending → delivered hoặc retry/dead-letter | [EVENT GAP] device-new notification |
| MF-A06 | Người lớn | Mở F-044 và xác nhận “đây là tôi” hoặc chọn “không phải tôi” | “Không phải tôi” dẫn tới recent-auth/account securing; không tin signed link một mình | UNREAD → RESOLVED hoặc recovery | Audit security alert action |

### 7.2 MF-B — Xem thiết bị và auth session

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| MF-B01 | Người lớn | Mở F-041 | Backend xác thực self-account scope | LOADING → READY/UNKNOWN_DEVICE | Query device/session projections |
| MF-B02 | IAM | Trả danh sách tối thiểu: tên, trust state, current marker, last-active coarse time, app version nếu được phép, session state | Không trả token, key, raw IP, precise GPS hoặc dữ liệu account khác | Không đổi domain state | Audit/query telemetry tối thiểu |
| MF-B03 | Người lớn | Mở F-042 cho một device thuộc scope | Backend kiểm tra ownership/scope lại, không dựa vào danh sách UI | TRUSTED/LIMITED/REVOKED | Đọc offline authorization summary đã mask |
| MF-B04 | Người lớn | Chọn auth session cụ thể | Backend trả session metadata tối thiểu và action được phép | [STATE GAP] valid/revoked semantics | Không lẫn play-session history |

### 7.3 MF-C — Thu hồi thiết bị hoặc auth session

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| MF-C01 | Người lớn | Chọn revoke một device/session hoặc sign out all | UI nêu tác động trực tuyến/ngoại tuyến và yêu cầu xác nhận | READY → confirmation | Không mutation |
| MF-C02 | IAM | Kiểm tra self-scope/role, current version, account state và recent-auth theo OD-002 | Nếu thiếu recent-auth trả AUTH_RECENT_LOGIN_REQUIRED | Không đổi | Challenge gắn action/resource |
| MF-C03 | Người lớn | Hoàn tất step-up qua UC-FAM-001 nếu cần rồi gửi lại cùng command intent mới hoặc idempotent retry thích hợp | Backend kiểm tra challenge nonce, auth_time và session status | Confirmation → revoking | Audit step-up result, không log credential |
| MF-C04 | IAM | Atomically đặt revocation marker, tăng version, chấm dứt session/refresh capability liên quan, tạo audit và outbox | Commit point; trả revocation effective_at và correlation ID | Active/TRUSTED/LIMITED → REVOKED | [STATE/EVENT/SCHEMA GAP] |
| MF-C05 | API edge/IAM | Từ chối mọi protected online request sau commit, kể cả token còn được client giữ | Trả unauthorized/revoked semantic không lộ thêm dữ liệu | REVOKED | Security telemetry |
| MF-C06 | MOD-ENT/MOD-PACK dependency | Không cấp/gia hạn offline authorization mới; phân phối revocation evidence khi device kết nối | Hiển thị ranh giới offline trung thực | Offline authorization → revoked/expired theo contract phụ thuộc | Exact window chưa chốt |

### 7.4 MF-D — Shared Household Device Mode và concurrent-use lease

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| MF-D01 | Người lớn | Chọn vào Shared Household Device Mode cho Household được phép | Backend xác minh adult account, membership, device trust và adult gate | Personal mode → shared-mode pending | Không tạo shared credential |
| MF-D02 | IAM | Tạo context có scope tối thiểu tới Household/ChildProfile được cấp và policy version | Trả shared-mode context có thời hạn theo policy chưa chốt | Pending → active | [SCHEMA/STATE GAP] |
| MF-D03 | Caregiver/người lớn | Bắt đầu use case được phép | Backend yêu cầu/acquire concurrent-use lease atomically | No lease → active lease hoặc policy conflict | [CONTRACT GAP] lease |
| MF-D04 | Runtime | Chỉ dùng nội dung đã phát hành; duy trì no-autoplay và SCREEN_HANDOFF | Không cho shared mode mở settings, device/session management, ownership hoặc privacy data | Shared active | Không runtime AI |
| MF-D05 | Người lớn | Kết thúc/switch account/hành động nhạy cảm | Giải phóng lease; xóa shared context; yêu cầu adult gate và recent-auth khi cần | Active → closed/personal-auth gate | Audit lease/shared-mode transition |

## 8. Luồng thay thế

### AF-01 — Thiết bị đã được đăng ký

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-01.1 | Cùng verified key binding và cùng adult account đã tồn tại | Không tạo device mới; cập nhật last-seen/version theo rule đã contract hóa và trả binding hiện có | MF-A04; không tăng quota, không phát alert “new device” trùng |
| AF-01.2 | Cùng client-provided ID nhưng key/account khác | Không merge; coi là xung đột/đe dọa, fail closed và audit | Recovery/security boundary |

### AF-02 — Attestation suy giảm hoặc provider không sẵn sàng

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-02.1 | Provider timeout/không hỗ trợ nhưng challenge/key binding hợp lệ | Không tự gán TRUSTED; vào LIMITED/pending hoặc từ chối theo policy versioned; hiển thị recovery trung tính | MF-A03 |
| AF-02.2 | Attestation trả tín hiệu bất lợi | Ghi tín hiệu tối thiểu, yêu cầu step-up hoặc chuyển risk boundary; không tự định nghĩa khóa vĩnh viễn | UC-SEC-002 dependency |
| AF-02.3 | Provider phục hồi | Retry verification idempotently; chỉ đổi trust state qua command/audit được ủy quyền | MF-A04 |

### AF-03 — Offline và dữ liệu cache

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-03.1 | F-041 mở khi offline | Chỉ hiển thị snapshot đã mã hóa và đánh dấu stale; không tuyên bố trạng thái revocation hiện thời | Người dùng retry khi online |
| AF-03.2 | Revoke được yêu cầu khi offline | Không giả success; queue intent không chứa secret nếu policy cho phép và yêu cầu xác nhận/recent-auth lại khi online | MF-C02 sau reconnect |
| AF-03.3 | Device bị revoke đang offline | Không cấp/gia hạn authorization; enforcement xảy ra khi nhận evidence hoặc signed authorization hết hạn | Dependency UC-PACK/UC-ENT |

### AF-04 — Thu hồi phiên hiện tại

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-04.1 | Actor revoke current auth session/device | Commit revocation rồi xóa local secrets và điều hướng sign-in; phản hồi cuối chỉ chứa receipt tối thiểu | UC-FAM-001 login |
| AF-04.2 | Actor chọn sign out all | Backend đánh giá action matrix OD-002; nếu policy yêu cầu thì step-up, sau đó dùng atomic marker hoặc batch workflow đúng contract đã duyệt | Không có partial silent success |

### AF-05 — Người dùng hủy hoặc accessibility

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-05.1 | Người dùng hủy trước commit | Không mutation, không audit action success; có thể audit cancel ở mức không nhạy cảm | F-041/F-042 |
| AF-05.2 | Screen reader, bàn phím, large text hoặc reduced motion | Current marker, trust/risk và revoke không phụ thuộc màu/motion; confirmation có focus đúng; timeout không cắt ngang assistive flow | Cùng kết quả nghiệp vụ |

### AF-06 — Notification suy giảm

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| AF-06.1 | Một kênh không khả dụng | Retry/backoff qua outbox; dùng in-app alert hoặc kênh đã được Owner duyệt nếu có | Không rollback registration |
| AF-06.2 | Action link hết hạn | F-044 hiển thị EXPIRED_ACTION, yêu cầu đăng nhập/recent-auth thủ công | Recovery an toàn |
| AF-06.3 | Người dùng tắt optional notification | Security-critical alert behavior là [OWNER DECISION REQUIRED]; không âm thầm dùng marketing consent thay security notice | Privacy/Owner gate |

## 9. Luồng ngoại lệ

| ID | Lỗi / mối đe dọa | Hành vi hệ thống | Khôi phục | Mã lỗi | Audit |
|---|---|---|---|---|---|
| EF-01 | ChildProfile hoặc unauthenticated child cố đăng ký/login | Fail closed; không tạo principal/device/session | Người lớn đăng nhập riêng | [ERROR GAP] TBD_AUTH_PRINCIPAL_NOT_ELIGIBLE hoặc anti-enumeration auth code được contract duyệt | Denied actor class, không ghi child identifier |
| EF-02 | Actor đọc/revoke device/session của adult account khác | Trả thông điệp không tiết lộ tồn tại; không mutation | Quay lại danh sách self-scope | [ERROR GAP] TBD_DEVICE_NOT_IN_SCOPE | Denied cross-account attempt |
| EF-03 | Session đã revoke gọi protected API | Từ chối tại edge/IAM, không dựa vào UI cache | Sign in/recovery | [ERROR GAP] auth-session-revoked | Security denial |
| EF-04 | Account đang locked/suspended | Chặn đăng ký/refresh/management theo directive; không tự mở khóa | UC-FAM-001 recovery/support | AUTH_ACCOUNT_SUSPENDED | Account lock observed |
| EF-05 | Recent-auth thiếu/hết hiệu lực/replay | Từ chối, tạo challenge mới; nonce cũ không dùng lại | Step-up | AUTH_RECENT_LOGIN_REQUIRED | Step-up required/replay denied |
| EF-06 | Cùng idempotency key, payload khác | Không chạy command; trả conflict | Tạo key mới sau khi người dùng xác nhận intent | [ERROR GAP] idempotency conflict ngoài Commerce | Conflict with hashes, không log payload bí mật |
| EF-07 | Vượt device capacity | Không cấp trust mới; không tự revoke thiết bị cũ | Cho xem/revoke thiết bị cũ hoặc support review | [ERROR GAP] device limit | Limit policy/version |
| EF-08 | Hai đăng ký tranh slot cuối | Serialize/CAS; chỉ winner commit, loser nhận current state | Refresh list/revoke/retry | [ERROR GAP] device quota conflict | Winner/loser correlation |
| EF-09 | Hai request acquire lease tranh capacity | Unique/atomic lease guard; không oversubscribe | Đóng phiên cũ, chờ hoặc retry theo policy | [ERROR GAP] concurrent-use conflict | Lease conflict |
| EF-10 | Aggregate version stale khi revoke/rename | Không ghi đè; trả current version đã mask | Refresh và xác nhận lại | [ERROR GAP] device/session version conflict | Concurrency conflict |
| EF-11 | Attestation/challenge giả mạo hoặc replay | Không TRUSTED; rate-limit/escalate theo security policy | Step-up hoặc recovery | [ERROR GAP] TBD_DEVICE_ATTESTATION_INVALID; RATE_LIMITED chỉ khi rate policy kích hoạt | Evidence digest, không raw proof |
| EF-12 | Notification provider timeout | Giữ outbox pending; retry; alert vận hành khi vượt policy | In-app alert/manual check | [ERROR GAP] notification delivery | Delivery attempts |
| EF-13 | Audit write thất bại | Rollback command; fail closed | Retry sau khi audit phục hồi | AUDIT_WRITE_FAILED | Operational alert ngoài failed transaction |
| EF-14 | Correlation context thiếu | Từ chối trước mutation | Client gửi correlation ID hợp lệ | TRACE_CONTEXT_MISSING hoặc contract validation | Không domain audit success |
| EF-15 | Support/Security human operator vượt LIMITED scope | Fail closed; không impersonate hoặc đọc secret | Escalate đúng workflow/dual control | [ERROR GAP] TBD_OPERATOR_SCOPE_DENIED | Privileged denial |
| EF-16 | Shared-mode adult gate hết hiệu lực | Khóa sensitive route, xóa shared context nếu policy yêu cầu | Người lớn xác thực lại | AUTH_RECENT_LOGIN_REQUIRED hoặc [ERROR GAP] | Gate expiry |
| EF-17 | Household membership/ChildProfile scope bị revoke giữa shared use | Backend từ chối lần kiểm tra tiếp theo; giải phóng lease; không lộ dữ liệu | Chọn context còn hợp lệ | FAMILY_ACCESS_DENIED | Scope invalidated |
| EF-18 | IP/mạng thay đổi hoặc GPS không có | Không hard lock chỉ vì tín hiệu này; có thể yêu cầu step-up theo risk policy | Người lớn xác minh | Không dùng error location-specific | Risk signal tối thiểu |

## 10. Quy tắc nghiệp vụ

| Mã quy tắc | Cách áp dụng requirement | Điểm thực thi | Tham chiếu kiểm thử |
|---|---|---|---|
| BR-IAM-001 | Chỉ adult account có auth session/device binding | Core API/IAM | FAM003-SEC-01 |
| BR-IAM-002 | Không API/UI tạo credential cho ChildProfile | Contract/IAM/client | FAM003-SEC-01 |
| BR-IAM-003 | Backend thực thi recent-auth cho action nằm trong action matrix có thẩm quyền; source rule không tự động mở rộng sang device/session/shared mode | Backend | FAM003-SEC-05 |
| BR-IAM-006 | Membership revoke phải vô hiệu refresh/offline authorization liên quan; UC này thực thi auth/device side và bàn giao offline side | IAM + MOD-ENT/MOD-PACK | FAM003-OFF-01 |
| BR-IAM-008 | Không dùng child/session data cho quảng cáo | Telemetry/privacy guard | FAM003-PRIV-02 |
| BR-SEC-001..006 | Programme trace chỉ ra dependency; chi tiết phải được xác nhận trong UC-SEC-001, không suy diễn thêm | Backend/security boundary | FAM003-SEC-02; FAM003-SEC-08 |
| FAM003-RULE-01 [SOURCE-DERIVED] | Theo AGENTS.md và UC-SEC-001 dependency, device trust không đồng nghĩa authorization; mỗi request vẫn kiểm tra adult account, membership, permission, resource scope và session status | Core API | FAM003-SEC-02 |
| FAM003-RULE-02 [SOURCE-DERIVED] | Theo acceptance của F-042, device revoke online có hiệu lực với mọi protected call sau commit | Edge/IAM | FAM003-03 |
| FAM003-RULE-03 [SOURCE-DERIVED] | Theo separate-adult-account/child-no-auth baseline, shared mode không chia sẻ adult credential, không tạo child login và không cho sensitive management trong child-facing context | IAM/client | FAM003-06; FAM003-SEC-03 |
| FAM003-RULE-04 [SOURCE-DERIVED] | Theo Identity_Household_Entitlement_Architecture.md, concurrent-use limit là policy versioned server-side, không hard-code client; số lượng/định nghĩa do OD-003 | IAM policy/lease guard | FAM003-CON-02 |
| FAM003-RULE-05 [SOURCE-DERIVED] | Theo Identity_Household_Entitlement_Architecture.md, attestation là risk signal; provider failure không tự nâng TRUSTED hoặc tự tạo permanent lock ngoài policy đã duyệt | IAM/gateway | FAM003-DEG-01 |
| FAM003-RULE-06 [OWNER DECISION REQUIRED] | Register/trust change/revoke one/revoke all/shared gate/security alert chỉ yêu cầu recent-auth khi action matrix OD-002 được Owner duyệt quy định; exact TTL/AMR/action mapping vẫn OPEN | Backend policy guard | FAM003-05; FAM003-SEC-05 |
| FAM003-RULE-06 [SOURCE-DERIVED] | Theo F-044 và privacy baseline, notification thiết bị mới không chứa secret, token, ChildProfile data, raw IP hay precise location | Notification gateway | FAM003-PRIV-01 |
| FAM003-RULE-07 [SOURCE-DERIVED] | Theo Identity_Household_Entitlement_Architecture.md và O-029, IP/GPS không là hard lock hoặc bằng chứng duy nhất | IAM/risk boundary | FAM003-SEC-07 |
| FAM003-RULE-08 [SOURCE-DERIVED] | Theo AGENTS.md, runtime trên shared device vẫn no-autoplay, bắt buộc SCREEN_HANDOFF và không runtime AI | Runtime boundary | FAM003-06 |

## 11. Quyền, phân quyền và recent authentication

| Hành động | Tác nhân / vai trò | Quyết định | Thực thi tại backend | Phạm vi dữ liệu | Recent-auth / kiểm soát |
|---|---|---|---|---|---|
| Đăng ký device cho self | Adult account hợp lệ | ALLOW theo policy | IAM account/session guard | Self account | [OWNER DECISION REQUIRED] OD-002 xác định khi nào step-up |
| Xem device/auth session của self | Adult account | ALLOW | IAM projection guard | Self account only | Có thể yêu cầu step-up khi risk signal; TTL chưa chốt |
| Revoke một device/session của self | Adult account | ALLOW | IAM resource ownership + version guard | Self account | Recent-auth theo policy OD-002 |
| Revoke all/sign out all | Adult account | ALLOW | IAM account aggregate | Self account | [OWNER DECISION REQUIRED] Recent-auth chỉ khi action matrix OD-002 đã duyệt yêu cầu |
| Xem/revoke auth session của adult khác | R-OWNER/R-COADMIN/R-CAREGIVER | DENY mặc định an toàn | IAM subject equality guard | Không có | [OWNER DECISION REQUIRED] ODG-007 nếu muốn ngoại lệ có căn cứ |
| Quản lý shared household device relation | R-OWNER/R-COADMIN | ALLOW/LIMITED theo permission và policy | Household membership + device relationship guard | Household relation, không credential/session riêng của adult khác | Adult gate bắt buộc; recent-auth theo action matrix OD-002 đã duyệt |
| Dùng shared mode | Adult member/caregiver được cấp | LIMITED | Adult gate + membership + ChildProfile scope + lease | Household/ChildProfile được cấp | Adult gate; không child login |
| Security investigation/revoke | R-SECURITY | LIMITED | Ticket/case, purpose, policy và approval guard | Case-scoped, masked | OD-065..067/UC-SEC-001; không tự quyết định threshold |
| Support assistance | R-SUPPORT | LIMITED | Ticket + field masking + allowlist | Case/self-service assist | Không impersonation; sensitive action trả về user verification/step-up chỉ khi policy có thẩm quyền yêu cầu |
| AI Agent | R-AGENT | DENY | Service policy | Không có | Không approve, publish, change policy, unlock hoặc revoke |

Recent-auth requirements:

1. Backend kiểm tra auth_time, AMR/factor class, session status, actor, action, resource và policy version; client timestamp không có thẩm quyền.
2. Challenge phải gắn action/resource/correlation, nonce dùng một lần và hết hiệu lực theo policy.
3. Mọi risk directive có thể buộc step-up bất kể cửa sổ thông thường, nhưng threshold và action mapping thuộc UC-SEC-002.
4. [OWNER DECISION REQUIRED] OD-002 phải chốt TTL/AMR cho: register/trust change, revoke one, revoke all, shared-mode entry/exit, report-not-mine và security alert action.
5. Không ghi TTL số vào client/domain logic trước khi OD-002 được phê duyệt và contract versioned.

## 12. Màn hình và trạng thái UI

| Screen ID | Trạng thái | Điều kiện vào | Hành động khả dụng | Hành động bị vô hiệu hóa/ẩn | Điểm thoát |
|---|---|---|---|---|---|
| F-001 | LOADING; READY; MAINTENANCE; FORCE_UPDATE; OFFLINE; CONFIG_ERROR; NETWORK_ERROR | App launch | Retry/update/sign-in theo state | Không dùng token cache đã revoke như bằng chứng | F-041 hoặc UC-FAM-001 |
| F-041 | READY; UNKNOWN_DEVICE; REAUTH_REQUIRED; bổ sung loading/empty/offline/conflict/degraded là requirement gap | Adult authenticated | Xem self devices/sessions; revoke; sign out one/all | Dữ liệu adult khác; secret; action khi stale/offline | F-042/F-044/sign-in |
| F-042 | TRUSTED; LIMITED; REVOKED; ATTESTATION_FAIL; loading/conflict/degraded | Device thuộc self/scope hợp lệ | Xem metadata tối thiểu; revoke; report not mine | Raw attestation, token, private key, GPS | F-041/F-044 |
| F-044 | UNREAD; RESOLVED; EXPIRED_ACTION; loading/offline | Security alert thuộc self account | Confirm; secure account | Secret trong notification; one-click destructive action không recent-auth | F-041/UC-FAM-001 |
| F-051 | EDIT; SAVED | Adult settings | Accessibility/notification preference | Không tắt bắt buộc security control nếu policy chưa cho phép | F-041 |
| F-052 | OFFLINE; MAINTENANCE; RECALL | System state | View/retry/update | Không báo revoke thành công khi offline | F-041 |
| O-028 | READY; RESTRICTED; ACCESS_DENIED | Ticket hợp lệ | Hướng dẫn/escalate với masked data | Direct unlock, secret view, impersonation | Ticket/security escalation |
| O-029 | NORMAL; REVIEW; BLOCKED; SIGNAL_DELAY | Security role/case | Investigate/require step-up theo policy | Hard lock chỉ từ IP/GPS; auto high-impact action chưa duyệt | O-030 |
| O-030 | READY; COMPROMISED; INSUFFICIENT_EVIDENCE | Authorized case | Xem timeline đã mask; revoke/reauth theo policy | Unscoped search; secret export | O-029/O-033 |

Shared Household Device Mode chưa có canonical Screen ID/state. [OWNER DECISION REQUIRED] ODG-007 phải chốt screen/state catalogue. Tối thiểu phải có: adult-gate-required, active, offline-limited, scope-revoked, lease-conflict, exit-confirmation và recovery; các trạng thái này là requirement semantics, chưa phải state IDs production.

Accessibility:

- Tất cả trust, current-device, revoked, alert và conflict state có text/icon/accessible name, không chỉ màu.
- Confirmation mô tả rõ thiết bị/session nào và tác động; focus không nhảy; hỗ trợ screen reader, bàn phím, large text, reduced motion.
- Không dùng countdown ngắn buộc người dùng thao tác; nếu security timeout bắt buộc, state được lưu an toàn và cho xác thực lại.
- Thông điệp risk/lock trung tính, không trừng phạt; cung cấp recovery rõ.

## 13. Kiểm tra hợp lệ

| Mã | Trường / aggregate | Quy tắc | Điểm thực thi | Lỗi |
|---|---|---|---|---|
| VAL-01 | actor/account | Subject từ verified token phải là adult account active | Auth middleware/IAM | AUTH_ACCOUNT_SUSPENDED hoặc auth error |
| VAL-02 | device_id | Opaque server-issued identifier; không chấp nhận ID client làm ownership proof | API/domain | [ERROR GAP] invalid device reference |
| VAL-03 | device key binding | Challenge signature hợp lệ, nonce chưa dùng và gắn session/account | IAM | [ERROR GAP] TBD_DEVICE_ATTESTATION_INVALID |
| VAL-04 | attestation | Verify qua gateway/registry; raw proof không lưu quá nhu cầu; result không tự cấp quyền | Gateway/IAM | [ERROR GAP] attestation invalid/unavailable |
| VAL-05 | display_name | Chuỗi đã trim, giới hạn/character policy và chống control/bidi spoofing cần contract hóa; không chứa secret | API/domain | [CONTRACT/ERROR GAP] |
| VAL-06 | session_id | Thuộc self account, chưa bị revoke tại thời điểm guard | IAM | [ERROR GAP] session not found/revoked, không enumerate |
| VAL-07 | aggregate_version | Khớp version hiện tại cho revoke/rename/trust transition | Domain | [ERROR GAP] version conflict |
| VAL-08 | idempotency_key | Đúng format, scope actor+operation; payload hash canonical | API/idempotency store | [ERROR GAP] idempotency conflict |
| VAL-09 | correlation_id | UUID hợp lệ và được truyền xuyên transaction/outbox/provider | API/telemetry | TRACE_CONTEXT_MISSING |
| VAL-10 | recent-auth | auth_time/AMR/challenge/action/resource hợp policy server | IAM | AUTH_RECENT_LOGIN_REQUIRED |
| VAL-11 | household_id | Membership active và role/scope từ backend | IAM/Household | FAMILY_ACCESS_DENIED |
| VAL-12 | child_profile scope | Profile active và actor được cấp; không nhận child credential | IAM/Household | FAMILY_ACCESS_DENIED |
| VAL-13 | lease | Scope, holder, resource class, policy version và expiry hợp lệ; server clock authoritative | IAM lease guard | [ERROR GAP] concurrent-use conflict |
| VAL-14 | notification payload | Allowlist field; không secret, token, child PII, raw IP, precise location | Notification gateway | [ERROR GAP] notification payload rejected |
| VAL-15 | location/network signal | Không dùng precise GPS; IP/network chỉ là một signal, không hard lock | IAM/risk boundary | Không có location-specific denial |

## 14. Đọc, thay đổi dữ liệu và quyền riêng tư

| Entity / aggregate | Module owner | Thao tác | Trường / phân loại | Bất biến | Retention / deletion |
|---|---|---|---|---|---|
| [DATA GAP] DeviceTrust aggregate | MOD-IAM | create/read/version/revoke | opaque_device_id; adult_account_id; key reference; trust state; attestation result class; policy_version; created/last_seen; version — PERSONAL/SECURITY | Một binding thuộc một adult account; không private key/raw token; revoke không bị đảo ngầm | [OWNER DECISION REQUIRED] Privacy/Legal |
| [DATA GAP] AuthSession aggregate/projection | MOD-IAM | read/revoke | opaque_session_id; adult_account_id; device_id; auth_time; AMR class; created/last_active; revoked_at; version — PERSONAL/SECURITY | Không ChildProfile principal; auth session khác play session | [OWNER DECISION REQUIRED] retention; revoke marker đủ lâu để chống replay |
| [DATA GAP] SharedDeviceContext | MOD-IAM | create/read/expire/revoke | device, household, adult actor, allowed scope, policy version — PERSONAL; CHILD_RELATED nếu có profile reference | Không credential dùng chung; scope tối thiểu | Exact TTL/retention [OWNER DECISION REQUIRED] |
| [DATA GAP] ConcurrentUseLease | MOD-IAM hoặc module được Owner chốt | acquire/renew/release/expire | opaque holder/resource, policy version, expiry, version — INTERNAL/PERSONAL tối thiểu | Atomic capacity; không chứa child behavior | [OWNER DECISION REQUIRED] |
| [DATA GAP] SecurityNotificationIntent | MOD-IAM/MOD-AUDIT | append/delivery status | template, adult account destination reference, coarse metadata, correlation — PERSONAL | Không secret/child PII/raw IP/GPS | [OWNER DECISION REQUIRED] channel retention |
| audit.domain_event_outbox | MOD-AUDIT | append/dispatch | event envelope, actor/action/target/version/correlation | Cùng transaction domain mutation; immutable dispatch identity | Theo audit/Legal policy, chưa chốt |
| Audit log | MOD-AUDIT | append/read masked | actor/service, purpose, before/after version, reason, policy, result | Append-only; correction bằng record mới | [OWNER DECISION REQUIRED] OD-041 dependency |
| Offline authorization summary | MOD-ENT/MOD-PACK | read/revoke handoff | entitlement/license reference và status đã mask | Device revoke không thay đổi owned digital core | Theo contract module phụ thuộc |

### 14.1 Privacy

- Data minimization: chỉ thu device/session metadata cần cho bảo mật và self-service; không thu exact child DOB/media/voice/biometric/school/free-text profile/precise location.
- Device fingerprint không được biến thành advertising profile hoặc cross-context tracking ID.
- Raw IP, raw user-agent, attestation proof, notification token và key material không xuất hiện trong UI, business event hoặc general telemetry; security storage nếu bắt buộc cần purpose, encryption, access control và retention được phê duyệt.
- Household Owner không mặc nhiên có quyền đọc auth-session history của adult member khác.
- Notification preview trên lock screen phải tối thiểu và không nêu ChildProfile, Household secret hoặc hành động nhạy cảm.
- Export/support view phải mask. Mọi privileged read có purpose/ticket/correlation audit.
- [OWNER DECISION REQUIRED] OD-041/OD-043 dependency phải chốt retention và analytics consent; security telemetry không được dùng cho quảng cáo hay child scoring.

## 15. Ranh giới giao dịch

### 15.1 Đăng ký thiết bị

Trong một transaction: kiểm tra idempotency và duplicate/key binding; khóa hoặc CAS account device-capacity aggregate; tạo/version DeviceTrust; liên kết auth session nếu hợp lệ; append audit; append event/notification outbox; lưu idempotency result. Commit là thời điểm device binding có hiệu lực. Gọi attestation provider nếu cần diễn ra trước commit qua gateway với timeout/replay protection; notification delivery diễn ra sau commit. Provider thông báo lỗi không rollback registration, nhưng outbox phải retry và quan sát được. Audit/outbox write lỗi làm rollback.

### 15.2 Thu hồi thiết bị/auth session

Trong một transaction: kiểm tra authorization/recent-auth/version; đặt revocation marker và tăng version; revoke auth session/refresh capability thuộc phạm vi; append audit/outbox; lưu idempotency result. Commit là điểm mọi protected online request phải bị từ chối. Xóa token local, cache invalidation, notification và phân phối offline revocation evidence nằm ngoài transaction và phải retry. Không được trả success trước commit.

Với sign out all, implementation phải bảo đảm “all-or-clearly-partial”: ưu tiên một account-level revocation epoch/atomic marker. Nếu contract chọn batch workflow, response phải nêu trạng thái, retry/compensation và không cho session bị bỏ sót im lặng. [OWNER DECISION REQUIRED] contract/state machine.

### 15.3 Concurrent-use lease

Acquire/renew/release dùng transaction hoặc atomic conditional write trên policy scope. Capacity check và lease create phải là một commit point; audit/outbox/idempotency đi cùng mutation. External cleanup không được dùng làm điều kiện duy nhất để cấp slot. Lease stale được expire theo server time/policy, nhưng exact TTL và heartbeat là [OWNER DECISION REQUIRED] OD-003.

### 15.4 Shared mode

Tạo shared context chỉ sau adult gate và membership/scope check. Context + lease nếu cùng một command phải commit atomically hoặc có compensation giải phóng lease khi context tạo thất bại. Membership/ChildProfile revoke không bị rollback bởi shared-device failure; IAM phải invalidate context ở lần online authorization tiếp theo.

## 16. Tính an toàn khi gọi lặp

| Command / callback | Key | Phạm vi | Cùng key + cùng payload | Cùng key + payload khác | Retention |
|---|---|---|---|---|---|
| Đăng ký device | Idempotency-Key + verified key-binding digest | adult account + operation | Trả cùng opaque device ID/trust state/version; không alert/audit nghĩa nghiệp vụ trùng | Conflict; không merge/update | [OWNER DECISION REQUIRED] policy |
| Revoke device | Idempotency-Key | actor + device + operation | Trả receipt/effective_at trước; không tạo revoke trùng | Conflict | Phải dài hơn retry/replay window; exact value chưa chốt |
| Revoke auth session | Idempotency-Key | actor + session + operation | Trả kết quả trước kể cả session đã revoke bởi chính command | Conflict | [OWNER DECISION REQUIRED] |
| Sign out all | Idempotency-Key | adult account + operation | Trả cùng account revocation epoch/batch result | Conflict | [OWNER DECISION REQUIRED] |
| Tạo/đóng shared context | Idempotency-Key | actor + device + household + intent | Trả context/result trước, không tạo context/lease thứ hai | Conflict | Không vượt context lifetime; exact value chưa chốt |
| Acquire/renew/release lease | Idempotency-Key + lease intent ID | policy scope + holder + operation | Trả lease/result trước | Conflict; không đổi holder/resource | Phải bao phủ lease retry window; exact value chưa chốt |
| Xử lý attestation response/callback | Provider event ID/challenge nonce | provider registry + challenge | Không đổi state/audit hai lần | Reject/audit mismatch | Theo replay policy chưa chốt |
| Notification delivery callback | Provider delivery ID + notification intent ID | provider + intent | Ghi một delivery transition | Reject/audit mismatch | Theo notification retention chưa chốt |
| Security alert action | One-time action nonce + authenticated command key | adult account + alert + action | Trả kết quả trước | Conflict/recent-auth lại | Nonce dùng một lần; exact TTL theo policy |

Quy tắc chung:

- Mọi POST command tương lai phải yêu cầu cả Idempotency-Key và X-Correlation-Id. OpenAPI baseline hiện để CorrelationId không bắt buộc, vì vậy đây là contract gap cần compatibility analysis/versioning.
- Idempotency record lưu payload hash canonical và result reference, không lưu token, credential, raw attestation hoặc notification secret.
- Retry sau timeout không được làm tăng quota, phát thông báo “new device” trùng hoặc tạo thêm concurrent lease.
- Idempotency không thay authorization: mọi replay vẫn kiểm tra actor/session hiện tại; kết quả cũ không được dùng để vượt một revocation mới.

## 17. Xử lý đồng thời

| Tình huống | Cơ chế phát hiện | Guard | Hành vi kỳ vọng | Test |
|---|---|---|---|---|
| Hai request đăng ký cùng verified key | Unique key/account binding + idempotency | key-binding digest; account ID | Một device; request còn lại nhận same result hoặc duplicate-safe result | FAM003-IDEM-01 |
| Hai device tranh capacity còn lại | Serialized counter/CAS/unique allocation | policy version + account/household capacity | Không vượt limit; winner commit, loser nhận current state/recovery | FAM003-CON-01 |
| Revoke device đồng thời refresh auth session | Revocation epoch/version checked tại token/refresh commit | device/account version | Nếu revoke commit trước thì refresh bị từ chối; nếu refresh commit trước, protected call sau revoke vẫn bị từ chối | FAM003-CON-03 |
| Revoke session đồng thời self request | Session revocation marker checked tại authorization point | session version/epoch | Không request protected nào được cho phép sau revoke commit | FAM003-03 |
| Sign out all đồng thời login mới | Account revocation epoch hoặc serialized workflow | account epoch; login issuance version | Contract phải định nghĩa ordering; không để session “lọt” không quan sát được | [OWNER DECISION REQUIRED] test FAM003-CON-04 |
| Hai use request tranh concurrent lease | Atomic lease capacity/unique holder | policy scope + active lease set | Không oversubscribe; loser có conflict/recovery, không negative child message | FAM003-CON-02 |
| Lease renew đồng thời revoke device/membership | Authorization + revocation version trong renew transaction | device/membership version | Revoke thắng hoặc renew bị vô hiệu ngay sau revoke; không gia hạn quyền đã thu hồi | FAM003-OFF-01 |
| Shared context tạo đồng thời membership/ChildProfile revoke | Optimistic version + authorization recheck tại commit | membership/profile version | Không tạo context với scope đã revoke; nếu revoke sau, lần auth tiếp theo invalidates | FAM003-SEC-09 |
| Rename/revoke từ hai client | Optimistic aggregate version | device version | Không lost update; stale client refresh và xác nhận lại | FAM003-CON-05 |
| Hai action “not mine” dùng cùng link | One-time nonce + idempotency | alert/action version | Một security action; replay bị từ chối/return prior result | FAM003-SEC-05 |

Không được giải quyết race chỉ bằng UI disable hoặc cache client. Exact quota, lease TTL, heartbeat, stale cleanup và ordering login-vs-sign-out-all thuộc [OWNER DECISION REQUIRED] OD-003/ODG-007.

## 18. Ánh xạ API

OpenAPI 1.0 hiện không có dedicated operation cho device trust, auth session, Shared Household Device Mode, concurrent-use lease hoặc security notification. Operation createSession tại /v1/sessions là play session và tuyệt đối không được tái sử dụng như auth-session contract. Bảng dưới mô tả contract gap theo semantics; Method/path/schema/operationId đều chưa được phê duyệt.

| Operation ID | Method / path | Request schema | Response schema | Auth / permission | Idempotency | Correlation | Khoảng trống contract |
|---|---|---|---|---|---|---|---|
| [MISSING] đăng ký device | TBD; không có trong baseline | [MISSING] key binding, minimal metadata, integrity signal reference | [MISSING] device receipt/trust/version | Adult self; backend policy | Required nếu POST | Required | Operation, schemas, state/error/versioning |
| [MISSING] list self devices | TBD | Query/filter allowlist | [MISSING] masked device list | Adult self | N/A read | Required | Pagination, current marker, stale/offline semantics |
| [MISSING] get self device | TBD | Opaque device ID | [MISSING] masked detail | Adult self hoặc case-scoped operator | N/A read | Required | Field-level authorization/masking |
| [MISSING] rename device | TBD | display name + expected version | Device/version receipt | Adult self | Required nếu POST | Required | Validation, conflict error |
| [MISSING] revoke device | TBD | device ID, expected version, reason, recent-auth context reference | Revocation receipt/effective_at | Adult self; LIMITED operator via workflow | Required | Required | Immediate online revoke semantics, error/state |
| [MISSING] list self auth sessions | TBD | Query/filter allowlist | [MISSING] masked auth-session list | Adult self | N/A read | Required | Không được lẫn /v1/sessions play API |
| [MISSING] revoke auth session | TBD | session ID, expected version, reason | Revocation receipt | Adult self | Required | Required | Session schema/state/errors |
| [MISSING] sign out all | TBD | account intent, expected revocation version/mode | Account revocation receipt/batch status | Adult self; recent-auth conditional theo OD-002 | Required | Required | Atomic/async semantics và login race |
| [MISSING] create/close shared context | TBD | device, household, allowed scope, adult-gate evidence reference | [MISSING] scoped context | R-OWNER/R-COADMIN hoặc adult member theo policy | Required | Required | Toàn bộ Shared Mode contract chịu ODG-007 |
| [MISSING] acquire/renew/release concurrent lease | TBD | resource scope, holder, policy version | Lease/deny receipt | Authenticated authorized adult context | Required | Required | Quota, TTL, heartbeat, errors, ownership module |
| [MISSING] list/act on security alerts | TBD | Alert/action reference, one-time nonce, recent-auth context | Alert/action receipt | Adult self | Required cho command | Required | Kênh, signed-link, expiry, redaction |
| [MISSING] attestation gateway exchange | Internal contract TBD | Provider-neutral challenge/evidence reference | Provider-neutral result class | IAM service identity | Replay-safe | Required | Provider registry, timeout/fallback, DPA |

Contract work bắt buộc:

1. Thêm versioned OpenAPI/JSON Schema sau compatibility analysis; không sửa silent baseline.
2. Mọi command đi qua Core API; không cho mobile/web gọi provider hay database trực tiếp.
3. Chuẩn hóa error envelope, expected/current version, policy version, effective_at, idempotent replay và correlation.
4. Tách auth session schema/namespace khỏi session-plan/session-event của play runtime.
5. Security review phải chứng minh backend authorization, replay protection và RLS defense-in-depth.

## 19. Sự kiện

Event Catalogue hiện không có event nào cho device/auth session/shared mode/lease/security notification. Các dòng sau là semantic event gaps để future contract định nghĩa; tên trong cột “Sự kiện” không phải EventType production được duyệt.

| Sự kiện | Bên phát | Bên nhận | Điểm kích hoạt | Schema payload tối thiểu | Thứ tự | Idempotency | Chuyển giao / thử lại |
|---|---|---|---|---|---|---|---|
| [EVENT GAP] device registration committed | MOD-IAM | MOD-AUDIT; notification dispatcher | Cùng commit MF-A04 | event_id, opaque account/device refs, trust class, policy/version, occurred_at, correlation; không secret | Per device/account | event_id | Domain outbox; at-least-once |
| [EVENT GAP] device trust state changed | MOD-IAM | MOD-AUDIT; risk boundary | Trust/version commit | old/new class, reason code, actor, version, correlation | Per device | event_id + aggregate version | Outbox/retry |
| [EVENT GAP] device revoked | MOD-IAM | API edge; MOD-ENT/MOD-PACK; MOD-AUDIT | Revoke commit | opaque refs, effective_at, reason class, account epoch/version | Per device/account | event_id | Outbox; consumers idempotent |
| [EVENT GAP] auth session revoked | MOD-IAM | API edge; MOD-AUDIT | Revoke commit | opaque session/account/device refs, effective_at, version | Per account/session | event_id | Outbox/retry |
| [EVENT GAP] all sessions revoked | MOD-IAM | API edge; MOD-AUDIT | Account-level commit | opaque account ref, revocation epoch/effective_at, result class | Per account | event_id/epoch | Outbox/retry |
| [EVENT GAP] shared context opened/closed/invalidated | MOD-IAM | runtime; MOD-AUDIT | Context transition commit | opaque context/device/household refs, scope class, policy/version | Per context | event_id/version | Outbox/retry |
| [EVENT GAP] concurrent lease acquired/released/expired/denied | Owner module TBD | runtime; MOD-AUDIT/telemetry | Lease transition | opaque scope/holder, result reason, policy/version; không child behavior | Per policy scope | event_id/lease intent | Outbox or runtime/audit; idempotent |
| [EVENT GAP] security notification requested | MOD-IAM | Notification dispatcher | Device commit | notification intent, template/version, destination ref, redacted metadata | Per device registration | event_id/intent_id | Outbox/retry/dead-letter |
| [EVENT GAP] notification delivery status changed | Dispatcher | MOD-AUDIT/observability | Provider response/timeout | intent ID, channel class, status, attempt, provider ref đã mask | Per intent | provider delivery ID | Callback verification/reconciliation |
| [EVENT GAP] adult security alert actioned | MOD-IAM | MOD-AUDIT; security boundary | Confirm/not-mine commit | alert ID, action class, actor, auth context class, correlation | Per alert | event_id/action nonce | Outbox/retry |

Không event nào được chứa token, private/public credential material đủ để replay, raw attestation, ChildProfile data, precise location, raw IP hoặc provider secret. Event order phải rõ theo account/device aggregate; consumer không được suy diễn total order toàn hệ thống.

## 20. Lỗi và khôi phục

| Mã lỗi | Điểm kích hoạt | HTTP / workflow | Thông điệp | Thử lại | Khôi phục | Audit / cảnh báo |
|---|---|---|---|---|---|---|
| AUTH_RECENT_LOGIN_REQUIRED | Sensitive action thiếu recent-auth | 403 theo catalogue | Vui lòng xác thực lại để tiếp tục | Có sau step-up | UC-FAM-001; challenge mới | Audit required |
| AUTH_ACCOUNT_SUSPENDED | Account LOCKED/SUSPENDED | 403 | Tài khoản đang được bảo vệ; dùng recovery/hỗ trợ | Không trực tiếp | Recovery/support workflow | Audit/security ticket |
| AUTH_INVALID_CREDENTIALS | Session/auth evidence không hợp lệ | 401 | Thông tin xác thực không hợp lệ, không enumerate | Có kiểm soát | Sign in/recovery | Rate-limit/audit |
| FAMILY_ACCESS_DENIED | Household/shared scope không hợp lệ | 403 | Không có quyền thực hiện thao tác này | Không đến khi scope đổi | Chọn context self/được cấp | Audit denied access |
| SERVICE_PERMISSION_DENIED | Service identity gọi resource/tool bị cấm | 403 | Dịch vụ không có quyền | Không | Sửa service policy/identity qua workflow có thẩm quyền | Audit/alert service denial |
| RATE_LIMITED | Quá nhiều challenge/replay/action | 429 | Vui lòng thử lại sau | Có theo server hint | Chờ/recovery | Audit theo policy |
| AUDIT_WRITE_FAILED | Không ghi audit/outbox bắt buộc | 503 | Chưa thể hoàn tất an toàn | Có | Retry cùng idempotency key | Operational alert |
| TRACE_CONTEXT_MISSING | Thiếu correlation | 500 hiện tại; future contract nên validation rõ | Chưa thể xử lý yêu cầu | Có sau sửa request | Gửi correlation hợp lệ | Alert nếu service lỗi |
| [ERROR GAP] AUTH_SESSION_REVOKED | Revoked session gọi online API | TBD, dự kiến auth denial | Phiên không còn hiệu lực; đăng nhập lại | Không với session cũ | Sign in/recovery | Security audit |
| [ERROR GAP] DEVICE_NOT_IN_SCOPE | Device khác account/không tồn tại | TBD, anti-enumeration | Không thể thực hiện thao tác | Không | Refresh self list | Cross-account audit |
| [ERROR GAP] TBD_AUTH_PRINCIPAL_NOT_ELIGIBLE | Subject không phải eligible adult auth principal | TBD, anti-enumeration | Không thể xác thực bằng hồ sơ này | Không | Người lớn đăng nhập bằng account riêng | Denied actor class, không child identifier |
| [ERROR GAP] TBD_OPERATOR_SCOPE_DENIED | Human operator vượt ticket/case/purpose/approval scope | TBD, authorization denial | Không đủ quyền thực hiện thao tác | Không | Escalate đúng workflow | Privileged denial audit |
| [ERROR GAP] DEVICE_LIMIT_REACHED | Policy capacity hết | TBD conflict | Đã đạt giới hạn theo chính sách; quản lý thiết bị cũ | Sau revoke/policy change | F-041/support | Policy/version audit |
| [ERROR GAP] DEVICE_VERSION_CONFLICT | Expected version stale | TBD conflict | Thiết bị đã thay đổi; tải lại để tiếp tục | Có | Refresh/reconfirm | Concurrency audit |
| [ERROR GAP] DEVICE_ATTESTATION_UNAVAILABLE/INVALID | Provider timeout/evidence invalid | TBD degraded/denied | Không thể xác minh đầy đủ; thử lại hoặc xác thực bổ sung | Tùy loại | Limited/step-up/retry | Provider health/security |
| [ERROR GAP] CONCURRENT_USE_CONFLICT | Không acquire được lease | TBD conflict | Đang có lượt sử dụng khác theo policy; đóng/chờ/thử lại | Có điều kiện | Release stale/close other use | Lease audit, không child blame |
| [ERROR GAP] SHARED_MODE_ADULT_GATE_REQUIRED | Shared context/sensitive action thiếu adult gate | TBD | Cần người lớn xác thực để tiếp tục | Có | Adult gate | Audit tối thiểu |
| [ERROR GAP] NOTIFICATION_DELIVERY_DEGRADED | Provider không chuyển được alert | Async state | Không hiển thị “đã gửi”; in-app pending | Có tự động | Retry/reconcile | Alert theo SLO |
| [ERROR GAP] IDEMPOTENCY_CONFLICT | Same key khác payload | 409 semantic | Yêu cầu trùng khóa nhưng khác nội dung | Không với key cũ | Tạo intent/key mới | Payload hashes/correlation |

Mọi error gap phải được thêm vào Error Catalogue và contract versioned trước implementation. Không tái sử dụng ORDER_IDEMPOTENCY_CONFLICT hoặc SESSION_STATE_CONFLICT của Commerce/Play cho auth device/session.

## 21. Kiểm toán và nguồn gốc

### 21.1 Command audit bắt buộc

Mỗi register, trust transition, rename, revoke one/all, shared-context transition, lease mutation, privileged read/action và security-alert action phải ghi:

- event/audit ID, occurred_at theo server, actor adult/service/operator identity và actor role;
- service identity, action, opaque target IDs, account/household scope class;
- before/after state và aggregate version, policy version, reason code;
- recent-auth class/AMR và auth_time class đủ kiểm chứng nhưng không credential/token;
- idempotency key digest, correlation ID, request/result class;
- provider class và evidence/delivery reference đã mask khi áp dụng;
- ticket/case/purpose/approval reference cho R-SUPPORT/R-SECURITY;
- offline revocation handoff status nếu có.

Audit là append-only; sửa sai tạo record bù, không update/delete record cũ. Không ghi raw token, OTP, recovery code, private key, raw attestation, notification token, raw IP, precise GPS hoặc ChildProfile data. Security/support export được mask và chính hành vi export cũng được audit.

### 21.2 Fail-closed và separation

- Audit/outbox write bắt buộc cùng domain transaction; AUDIT_WRITE_FAILED rollback command.
- Dispatcher không được sửa domain state và consumer phải idempotent.
- Support không tự approve privileged action; Security không tự đặt policy/threshold trong Use Case này.
- AI/service agent không approve, publish, unlock account, thay policy hoặc cấp quyền.

## 22. Dữ liệu vận hành

| Signal | Loại | Chiều dữ liệu | Hạn chế PII | Mục đích SLO / alert | Sampling |
|---|---|---|---|---|---|
| iam.device.register | Trace/business metric | result class, trust class, policy version, provider class, latency class | Opaque IDs; không key/token/raw proof/IP/GPS | Registration failure/degraded trend | Command traces giữ đủ để điều tra; retention theo policy |
| iam.device.revoke | Trace/security metric | self/privileged, result, online enforcement, policy/version | Không device display name/PII | Alert nếu protected request được phép sau commit | Không sample security failure cần audit |
| iam.auth_session.revoke | Trace/security metric | one/all/current, result, epoch/version | Opaque session ref | Revoke reliability/replay | Không sample failure |
| iam.authorization.denied | Metric/log | reason class, actor class, resource class, policy version | Không raw subject/resource IDs trong metric label | Cross-account/revoked-session alert | Log policy chưa chốt |
| iam.shared_mode.transition | Trace/metric | enter/exit/invalidate, result, gate class | Không ChildProfile ID/behavior | Shared-mode reliability/security | Không dùng quảng cáo |
| iam.concurrent_lease | Metric/trace | acquire/renew/release/expire/deny, policy version | Không child outcome; cardinality bounded | Capacity/race/stale lease | Theo observability policy |
| iam.attestation | Metric/trace | provider class, supported/degraded/invalid, latency/result | Không raw evidence/device fingerprint | Provider health/degraded alert | Không raw payload |
| iam.security_notification | Metric/trace | channel class, queued/delivered/retry/dead-letter, latency | Không destination/preview text | Delivery SLO | No marketing reuse |
| iam.audit_write | Metric/alert | success/failure, operation class | Không payload | Immediate operational alert on failure | 100% failures |

Telemetry phải truyền correlation xuyên Core API, IAM, outbox, gateway và callback. Metric labels phải bounded cardinality. Không child score/rank/diagnosis/wrong-answer state, không advertising profile, không precise location. Exact provider, SLO, sampling và retention là [OWNER DECISION REQUIRED].

## 23. Yêu cầu phi chức năng

| NFR ID | Thuộc tính | Mục tiêu kiểm thử được | Cách xác minh | Ưu tiên | Owner / quyết định |
|---|---|---|---|---|---|
| NFR-FAM003-SEC-01 | Security/revocation | 100% protected online requests bắt đầu sau revoke commit bị từ chối, kể cả token cũ | Integration/e2e race tests | Required | IAM/Security |
| NFR-FAM003-SEC-02 | Isolation | 100% cross-account/cross-household negative cases không trả metadata hay mutation | TEST-FAM-001 + Gherkin security suite | Required | IAM/Security |
| NFR-FAM003-SEC-03 | Credential safety | Không private key/raw token/OTP/recovery code/notification secret trong DB rows, logs, events, notifications | Schema/log/static/security scan | Required | Security |
| NFR-FAM003-SEC-04 | Policy | Không client hard-code quota, TTL, provider, risk threshold; server trả policy/version | Contract/code review tương lai | Required | OD-002; OD-003 |
| NFR-FAM003-REL-01 | Idempotency | Retry/replay tạo đúng một domain effect/audit nghĩa nghiệp vụ/notification intent/lease | Integration fault injection | Required | IAM |
| NFR-FAM003-REL-02 | Concurrency | Không vượt device/concurrent capacity dưới race; không lost revoke | Parallel integration tests | Required | OD-003 |
| NFR-FAM003-REL-03 | Delivery | Outbox không mất event; notification failure có retry/dead-letter/reconciliation | Fault injection/worker tests | Required | [OWNER DECISION REQUIRED] delivery SLO |
| NFR-FAM003-OFF-01 | Offline safety | UI không báo revoke hoàn tất trên offline device khi chưa có evidence; server không cấp/gia hạn quyền mới sau commit | Offline e2e/clock tests | Required | UC-PACK/UC-ENT; exact max window OPEN |
| NFR-FAM003-PERF-01 | Performance | List/register/revoke latency target và notification latency phải được SLO hóa trước implementation | Load test against approved target | Blocked | [OWNER DECISION REQUIRED] không đặt số |
| NFR-FAM003-AVAIL-01 | Availability | Khi policy/audit/authz không xác định được, sensitive command fail closed với recovery; không silent success | Chaos/fault injection | Required | IAM/Security |
| NFR-FAM003-PRIV-01 | Privacy | Không precise location; không IP/GPS hard lock; không child PII trong device/session/notification telemetry | Privacy review + payload tests | Required | Privacy |
| NFR-FAM003-A11Y-01 | Accessibility | WCAG 2.2 AA; F-041/F-042/F-044/shared mode dùng được bằng screen reader/keyboard/large text/reduced motion; touch target tối thiểu 48dp; state không chỉ bằng màu | Accessibility acceptance test | Required | UX; Family_App_IA baseline |
| NFR-FAM003-OBS-01 | Observability | 100% command có correlation và audit/outbox; mọi failure class có recovery signal | Trace/audit completeness test | Required | MOD-AUDIT |
| NFR-FAM003-SAFE-01 | Child safety | Shared device không tạo child login, không autoplay, bắt buộc SCREEN_HANDOFF và không runtime AI | E2E boundary test | Required | Product/Safety |

## 24. Tiêu chí chấp nhận bằng Gherkin

File thực thi: tests/acceptance/identity_household/UC-FAM-003_device_session_trust.feature.

| Scenario ID | Mục đích | Nhóm |
|---|---|---|
| FAM003-01 | Đăng ký device bằng verified adult account và tạo alert outbox | Happy path |
| FAM003-02 | Xem self devices/auth sessions với metadata tối thiểu | Happy path/privacy |
| FAM003-03 | Revoke device có hiệu lực online ngay sau commit | Happy/security |
| FAM003-04 | Revoke một auth session và current-session recovery | Happy/recovery |
| FAM003-05 | Sign out all qua recent-auth | Sensitive action |
| FAM003-06 | Shared Household Device Mode qua adult gate, no child login/no autoplay/SCREEN_HANDOFF/no runtime AI | Safety |
| FAM003-07 | Concurrent-use lease được cấp khi policy cho phép | Happy/concurrency |
| FAM003-DEG-01 | Attestation provider suy giảm không tự TRUSTED | Degraded/provider |
| FAM003-DEG-02 | Notification provider lỗi được retry và không rollback registration | Degraded/compensation |
| FAM003-OFF-01 | Offline device revoke boundary được trình bày và enforce đúng | Offline |
| FAM003-A11Y-01 | Accessibility và recovery | Accessibility |
| FAM003-SEC-01 | ChildProfile không thể login/register device | Negative security |
| FAM003-SEC-02 | Cross-account isolation | Negative security |
| FAM003-SEC-03 | Household role không cho đọc auth session riêng của adult khác | Negative security/privacy |
| FAM003-SEC-04 | Revoked session không gọi protected API | Negative security |
| FAM003-SEC-05 | Recent-auth nonce replay bị từ chối | Replay |
| FAM003-SEC-06 | Locked account không đăng ký/refresh | Risk boundary |
| FAM003-SEC-07 | IP/network change hoặc thiếu GPS không hard lock | Privacy/security |
| FAM003-SEC-08 | Support/Security vượt LIMITED scope bị từ chối | Privileged access |
| FAM003-SEC-09 | Shared context bị invalidate khi membership/scope revoke | Authorization race |
| FAM003-IDEM-01 | Same key/same payload trả same result | Idempotency |
| FAM003-IDEM-02 | Same key/different payload conflict | Replay conflict |
| FAM003-CON-01 | Device quota race không vượt capacity | Concurrency |
| FAM003-CON-02 | Lease race không oversubscribe | Concurrency |
| FAM003-CON-03 | Revoke-vs-refresh ordering không cho access sau commit | Concurrency/security |
| FAM003-CON-04 | Sign-out-all vs login mới có ordering quan sát được | Concurrency/owner decision |
| FAM003-CON-05 | Stale aggregate version không lost update | Concurrency |
| FAM003-PRIV-01 | Notification không chứa secret/child PII/IP/GPS | Privacy |
| FAM003-PRIV-02 | Telemetry/audit redaction | Privacy/observability |
| FAM003-AUD-01 | Audit failure rollback command | Rollback/fail closed |
| FAM003-OBS-01 | Audit/telemetry/correlation evidence đầy đủ | Evidence |

Các scenario mang tag owner_decision_required hoặc contract_gap không được chuyển thành test “pass” bằng giá trị hard-code. Test fixture phải inject một policy version có giá trị synthetic, không biến giá trị đó thành production decision.

### Negative-security bắt buộc

- Không child auth, shared adult credential hoặc cross-account enumeration.
- Không cấp quyền chỉ vì device TRUSTED, Household role trên UI, IP/GPS hoặc client claim.
- Không request online nào qua được sau revoke commit.
- Không operator impersonation, secret exposure hoặc unscoped investigation.
- Không replay recent-auth challenge/idempotency key/provider callback để thay đổi state lần hai.
- Không notification, event, log hoặc telemetry chứa secret/child data/precise location.

## 25. Truy vết

| Chiều truy vết | ID / tham chiếu | Trạng thái | Ghi chú |
|---|---|---|---|
| Capability | CAP-04 | PARTIAL | Device/session state-event lifecycle thiếu canonical source |
| Feature | FAM-003 | PLANNED_WITH_OWNER_DECISIONS | PROGRAMME_DERIVED; priority UNASSIGNED |
| Use Case | UC-FAM-003 | DRAFT-BLOCKED | [OWNER DECISION REQUIRED] ODG-007 |
| Journey | J-08; J-09; J-10 | PARTIAL_COMPOSITE/DIRECT | J-08/J-10 phụ thuộc candidate này |
| Programme trace | TR-025 | PLANNED_GAP | Nguồn trace programme |
| Coverage | COV-055; COV-084; COV-098; COV-099; COV-100 | Partial/indexed | Không đồng nghĩa approval |
| Business rule | BR-IAM-001; BR-IAM-002; BR-IAM-003; BR-IAM-006; BR-IAM-008; BR-SEC-001..006 | Partial | BR-SEC chi tiết thuộc UC-SEC-001 |
| Role / permission | R-OWNER manage_devices ALLOW; R-COADMIN ALLOW; R-CAREGIVER DENY; R-SUPPORT LIMITED; R-SECURITY LIMITED | Partial | Self-account vs household-device split cần ODG-007 |
| Screen | F-001; F-041; F-042; F-044; F-051; F-052; O-028; O-029; O-030; O-032; O-033 | Partial | Shared mode screen/state còn thiếu; hai catalogue chưa có precedence |
| State | TRUSTED; LIMITED; REVOKED UI semantics; [MISSING DEVICE/AUTH SESSION/SHARED/LEASE STATE MACHINES] | Gap | State Transition Matrix không có các machine này |
| API | contracts/openapi/platform-api-1.0.yaml | Gap | Không dedicated operations; /v1/sessions là play session |
| Schema/data | data/Data_Dictionary.md; [MISSING DEVICE/AUTH SESSION/SHARED/LEASE SCHEMAS] | Gap | Chỉ family/child/outbox có canonical rows liên quan |
| Event | contracts/Event_Catalogue.csv | Gap | Không device/session events |
| Error | AUTH_RECENT_LOGIN_REQUIRED; AUTH_ACCOUNT_SUSPENDED; SERVICE_PERMISSION_DENIED; RATE_LIMITED; AUDIT_WRITE_FAILED; TRACE_CONTEXT_MISSING; error gaps tại §20 | Partial | Không dùng Commerce/Play error sai domain |
| Test source | TEST-FAM-001 | Partial | Chỉ family isolation canonical; chưa có TEST-FAM-003 |
| Acceptance | tests/acceptance/identity_household/UC-FAM-003_device_session_trust.feature | Draft | 31 scenarios |
| Decision | OD-002 OPEN; OD-003 OPEN; ODG-007 GAP | Blocked | Không decision nào được đóng |
| Security/privacy | security/Threat_Model.md; Data_Classification_and_Retention.md | Partial | Retention/threshold/provider còn mở |

## 26. Quyết định của Product Owner và giả định

### 26.1 Quyết định của Product Owner

| Decision / gap | Câu hỏi | Tác động | Cổng | Trạng thái |
|---|---|---|---|---|
| OD-002 | Recent-auth TTL/AMR cho register, trust change, revoke one/all, shared gate và alert action là gì? | Authorization, UX, test boundary | Trước contract/implementation | OPEN — [OWNER DECISION REQUIRED] |
| OD-003 | Device/account/household capacity, concurrent-use definition/limit, lease TTL/heartbeat và exception là gì? | Quota, race, UI, error, SLO | Trước contract/implementation | OPEN — [OWNER DECISION REQUIRED] |
| ODG-007 | Accept, revise, defer hay reject candidate UC-FAM-003; owner/priority/scope cuối là gì? | Toàn bộ Use Case | Trước approval/delivery task | GAP — [OWNER DECISION REQUIRED] |
| ODG-019 | Canonical device/auth-session/shared/lease/notification state, API, data, event và error contract là gì? | State/API/data/events/errors | Contract design gate | GAP — [OWNER DECISION REQUIRED] |
| ODG-007 + ODG-019 | Attestation provider, evidence policy, fallback và trust transition nào được phép? | Security/provider/degraded flow | Security/privacy/provider gate | GAP — [OWNER DECISION REQUIRED] |
| ODG-016 | Shared Household Device Mode cho phép capability/scope nào, ai bật/tắt, adult-gate/timeout/offline lifetime ra sao? | Permission/UI/privacy/safety | Product/Safety gate | GAP — [OWNER DECISION REQUIRED] |
| ODG-017 | Concurrent-use resource/quota/lease/renew/release/expiry/offline/appeal semantics là gì? | Capacity/race/degraded UX | Product/Runtime gate | GAP — [OWNER DECISION REQUIRED] |
| ODG-018 | Security notification kênh nào bắt buộc, consent/opt-out, preview, retry/dead-letter và delivery SLO ra sao? | Privacy/recovery/telemetry | Product/Privacy gate | GAP — [OWNER DECISION REQUIRED] |
| ODG-007 + ODG-016 + ODG-017 | Maximum offline revocation exposure và signed authorization/lease behavior là gì? | Security/offline UX | UC-ENT/UC-PACK contract gate | GAP — [OWNER DECISION REQUIRED] |
| ODG-021 | Support/Security LIMITED actions, canonical Adult actor, ticket/case evidence và approval/break-glass cụ thể là gì? | Privileged authz/audit | UC-SEC-001/OD-065..067 gate | GAP — [OWNER DECISION REQUIRED] |
| OD-041/OD-043 dependency | Device/session/audit/notification/telemetry retention và analytics consent ra sao? | Privacy/deletion/observability | Privacy/Legal gate | OPEN — không chốt trong UC này |

Không dòng nào ở trên là APPROVED. Mọi proposal trong Owner_Decision_Gaps.csv chỉ là PROPOSED_FOR_OWNER_REVIEW và không được dùng làm production constant.

### 26.2 Giả định

| Giả định | Lý do | Owner xác minh | Hạn hiệu lực / cổng |
|---|---|---|---|
| [ASSUMPTION] TRUSTED/LIMITED/REVOKED hiện chỉ được dùng như UI semantics từ F-042, chưa phải canonical domain state machine | State Transition Matrix không có DEVICE/AUTH_SESSION | IAM Domain Owner | Hết hiệu lực khi state contract được duyệt |
| [ASSUMPTION] Notification delivery ở ngoài registration transaction và dùng outbox retry | Phù hợp audit.domain_event_outbox invariant và tránh provider làm transaction phân tán | IAM/Audit Owner | Contract/event review |
| [ASSUMPTION] Household Owner/Co-admin chỉ quản lý shared-device relationship; không đọc auth sessions riêng của adult khác | Bảo vệ separate adult accounts và privacy | Product/Security/Privacy Owner | ODG-007 triage |
| [ASSUMPTION] Concurrent-use lease là server-side policy construct; module owner cuối có thể không phải MOD-IAM | Nguồn nêu concurrent lease nhưng Module Contract chưa canonical | Product/Architecture Owner | Module-contract gate |

## 27. Phụ thuộc

| Loại | Phụ thuộc | Trạng thái | Ảnh hưởng khi không sẵn sàng |
|---|---|---|---|
| Requirement | UC-FAM-001 | SOURCE_REVIEW; OD-001..003 OPEN | Không có login/recent-auth/recovery/session issuance contract |
| Requirement | UC-FAM-002 | SOURCE_REVIEW; OD-004..006 OPEN | Không xác định membership/ChildProfile scope shared mode |
| Security control | UC-SEC-001 | SOURCE_REVIEW; OD-065..067 OPEN | Backend authz/service identity/audit/break-glass chưa canonical |
| Risk boundary | UC-SEC-002 | SOURCE_GAP; ODG-007 | Không được tự định nghĩa risk threshold/lock/recovery case |
| Offline/entitlement | UC-ENT-001; UC-ENT-002; UC-PACK-001 | Partial/open decisions | Không chốt offline revocation maximum và propagation |
| Decision | OD-002 | OPEN | Chặn recent-auth acceptance boundaries |
| Decision | OD-003 | OPEN | Chặn quota/concurrency/lease contract |
| Governance | ODG-007 | GAP | Chặn approval/priority/scope của toàn UC |
| Contract | OpenAPI 1.0 + Module Contracts | MISSING/PARTIAL | Không có operation/schema/version/error cho implementation |
| State | State Transition Matrix | MISSING | Không có domain lifecycle để generate task/code |
| Event | Event Catalogue | MISSING | Không có outbox/consumer contract |
| Data | Data Dictionary | MISSING | Không có canonical device/auth-session/shared/lease entities |
| Error | Error Catalogue | PARTIAL | Chỉ có generic auth/security errors |
| UI | Hai Screen Catalogues | PARTIAL/precedence gap | F-041..F-044 tồn tại nhưng shared mode và state bổ sung chưa canonical |
| Test | TEST-FAM-001 | PARTIAL | Chưa có canonical TEST-FAM-003 và contract/integration test IDs |
| Privacy | Retention/consent decisions | OPEN | Chặn production retention/sampling/notification policy |
| Provider | Auth/attestation/notification registry/gateway | UNSELECTED | Không được hard-code provider hoặc fallback |

## 28. Định nghĩa Sẵn sàng

- [x] Capability, Feature và Use Case ID tồn tại trong programme maps.
- [x] Module owner MOD-IAM và actor catalogue liên quan đã được xác định ở mức programme.
- [x] Luồng, permission boundary, privacy, failure, idempotency, concurrency, audit, telemetry và acceptance draft đã được mô tả.
- [x] Đã ghi rõ contract/state/data/event/error/test gaps; không phát minh endpoint production.
- [x] Đã giữ OD-002, OD-003 ở OPEN và ODG-007 ở GAP.
- [ ] Product Owner đã triage ODG-007 và xác nhận scope/priority/owner. BLOCKED.
- [ ] OD-002 được phê duyệt với action-to-TTL/AMR mapping. BLOCKED.
- [ ] OD-003 được phê duyệt với quota/concurrency/lease policy. BLOCKED.
- [ ] Shared Mode, attestation, notification, offline revocation và operator LIMITED questions có quyết định có thẩm quyền. BLOCKED.
- [ ] Versioned OpenAPI/JSON Schema/error/event/state/data contracts được review compatibility/security/privacy. BLOCKED.
- [ ] Canonical test IDs, contract/integration plan và reviewer độc lập được phân công. BLOCKED.
- [x] Không đưa child login, shared adult credential, runtime AI, autoplay hoặc hành vi theo chủ đề ví dụ vào requirement.

Kết luận DoR: CHƯA SẴN SÀNG CHO IMPLEMENTATION; đủ làm bản BA draft để Owner/Architecture/Security/Privacy review.

## 29. Định nghĩa Hoàn thành

### 29.1 Hoàn thành BA draft hiện tại

- [x] Có main, alternative, exception, cancellation, offline, degraded, recovery và accessibility flows.
- [x] Backend authorization, self-account isolation, shared-device boundary và negative security được nêu.
- [x] Data/privacy/transaction/idempotency/concurrency/audit/telemetry/NFR được nêu.
- [x] API/event/error/state/data gaps không bị trình bày như contract đã duyệt.
- [x] Gherkin bao phủ positive, negative, replay, race, provider failure, offline, audit và telemetry.
- [x] Owner Decisions không bị đóng hoặc đánh dấu APPROVED.

### 29.2 Hoàn thành requirement để sinh implementation task

- [ ] ODG-007 được Product Owner triage với evidence và status canonical.
- [ ] Tất cả decision/gap tại §26 có kết quả có thẩm quyền; OD-002/OD-003 không còn OPEN.
- [ ] API/schema/error/event/state/data contract versioned, compatibility analysis và rollback/forward-fix strategy được phê duyệt.
- [ ] Security/privacy threat review xác nhận session revocation, offline boundary, attestation, notification và privileged access.
- [ ] Gherkin được QA review và ánh xạ tới canonical test IDs; acceptance/contract/integration/security suites chạy pass.
- [ ] Immediate revoke, quota/lease race, idempotency, audit fail-closed, notification retry và offline tests có bằng chứng.
- [ ] Accessibility review hoàn tất.
- [ ] Traceability không orphan; BA review và Owner sign-off hoàn tất.
- [ ] Không AI nào tự approve/publish requirement, policy, content hoặc release.

Kết luận DoD hiện tại: BA AUTHORING DRAFT COMPLETE, GOVERNANCE/CONTRACT/IMPLEMENTATION DoD CHƯA ĐẠT.

## 30. Lịch sử thay đổi

| Phiên bản | Ngày | Thay đổi | Người biên soạn / người phê duyệt | Quyết định / ADR |
|---|---|---|---|---|
| 0.1-draft-blocked | 2026-07-14 | Tạo FRS chi tiết UC-FAM-003 và acceptance mapping; ghi rõ programme-derived/contract gaps | Business Analyst / Chưa có phê duyệt | OD-002 OPEN; OD-003 OPEN; [OWNER DECISION REQUIRED] ODG-007 |
