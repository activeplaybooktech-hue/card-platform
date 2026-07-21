@uc_fam_003 @identity_household @draft_blocked @programme_derived @owner_decision_required
Feature: UC-FAM-003 quản lý độ tin cậy thiết bị và auth session
  UC-FAM-003 phải cho người lớn quản lý thiết bị và auth session của chính mình,
  hỗ trợ shared household device mà không chia sẻ adult credential hoặc tạo child login,
  và thu hồi online ngay sau commit.

  # Governance:
  # - Priority là UNASSIGNED; ODG-007 chưa được Product Owner triage.
  # - OD-002 và OD-003 vẫn OPEN.
  # - POLICY-A, ACCOUNT-A và các identifier dưới đây chỉ là synthetic test fixture.
  # - Không scenario nào chốt TTL, số lượng device/session/lease, provider, risk threshold,
  #   notification channel hoặc tên endpoint/error/event production.
  # - Các tag contract_gap chỉ semantics cần contract hóa; không phải API đã duyệt.

  Background:
    Given policy synthetic "POLICY-A" được nạp từ server-side policy registry
    And adult account "ACCOUNT-A" và adult account "ACCOUNT-B" là hai security principal riêng
    And ChildProfile "CHILD-A" là hồ sơ phụ thuộc không có credential và không có auth session
    And mọi command dùng Idempotency-Key và X-Correlation-Id hợp lệ
    And backend là nơi thực thi authorization và RLS chỉ là defense-in-depth

  @FAM003-01 @happy_path @audit @notification @contract_gap
  Scenario: Người lớn đăng ký một thiết bị mới bằng key binding đã xác minh
    Given adult account "ACCOUNT-A" có auth session chưa bị thu hồi
    And device "DEVICE-A" chưa có binding với "ACCOUNT-A"
    And server challenge của "DEVICE-A" được xác minh
    And integrity signal của device đạt kết quả cho phép theo "POLICY-A"
    When "ACCOUNT-A" gửi command đăng ký "DEVICE-A"
    Then đúng một device binding của "DEVICE-A" được commit cho "ACCOUNT-A"
    And kết quả trả opaque device identifier, trust class, policy version và aggregate version
    And không private key, raw token hoặc raw attestation proof nào được lưu
    And audit record và notification intent được append cùng transaction
    And response chứa correlation ID của command

  @FAM003-02 @happy_path @privacy
  Scenario: Người lớn xem thiết bị và auth session của chính account
    Given "ACCOUNT-A" có nhiều device binding và auth session synthetic ở các state được policy cho phép
    When "ACCOUNT-A" mở danh sách thiết bị và auth session
    Then backend chỉ trả device và auth session thuộc "ACCOUNT-A"
    And device hiện tại được biểu diễn bằng accessible text không chỉ bằng màu
    And response không chứa token, key material, raw IP, precise GPS hoặc raw attestation
    And auth session được phân biệt rõ với play session

  @FAM003-03 @happy_path @security @immediate_revoke
  Scenario: Thu hồi device có hiệu lực online ngay sau commit
    Given "DEVICE-A" thuộc "ACCOUNT-A" và đang có protected online access
    And action matrix OD-002 trong "POLICY-A" yêu cầu recent authentication cho revoke-device
    And "ACCOUNT-A" có recent authentication phù hợp "POLICY-A"
    When "ACCOUNT-A" thu hồi "DEVICE-A" và transaction commit tại thời điểm "T-COMMIT"
    Then device binding có revocation marker và aggregate version mới
    And mọi protected request của "DEVICE-A" bắt đầu sau "T-COMMIT" bị backend từ chối
    And refresh capability liên quan không cấp token mới
    And audit và revocation outbox cùng correlation ID tồn tại đúng một lần

  @FAM003-04 @happy_path @recovery @contract_gap
  Scenario: Người lớn thu hồi một auth session và xử lý khi đó là current session
    Given auth session "SESSION-A" thuộc "ACCOUNT-A"
    And action matrix OD-002 trong "POLICY-A" yêu cầu recent authentication cho revoke-session
    And "ACCOUNT-A" có recent authentication phù hợp "POLICY-A"
    When "ACCOUNT-A" thu hồi "SESSION-A"
    Then "SESSION-A" không thể gọi protected API hoặc refresh sau commit
    And các auth session khác không nằm trong command không bị thu hồi ngoài policy
    And nếu "SESSION-A" là current session thì client xóa local secret và điều hướng về đăng nhập
    And response cuối chỉ chứa revocation receipt tối thiểu

  @FAM003-05 @happy_path @recent_auth @sign_out_all @contract_gap @owner_decision_required
  Scenario: Sign out all áp recent authentication khi action matrix đã duyệt yêu cầu
    Given "ACCOUNT-A" có nhiều auth session hợp lệ
    And action matrix OD-002 trong "POLICY-A" yêu cầu recent authentication cho sign-out-all
    And recent authentication của "ACCOUNT-A" phù hợp action sign-out-all trong "POLICY-A"
    When "ACCOUNT-A" gửi command sign-out-all
    Then account-level revocation result được commit atomically hoặc có trạng thái batch rõ theo contract đã duyệt
    And không auth session nào bị bỏ sót im lặng
    And mọi protected online request sau effective point bị từ chối
    And command có đúng một audit effect khi retry

  @FAM003-06 @happy_path @shared_device @child_safety @no_autoplay @screen_handoff @no_runtime_ai @contract_gap
  Scenario: Shared Household Device Mode giữ adult gate và ranh giới phiên trẻ
    Given "ACCOUNT-A" là adult member được phép trong Household "HOUSEHOLD-A"
    And "ACCOUNT-A" được cấp scope tới "CHILD-A"
    And adult gate và device trust đáp ứng "POLICY-A"
    When "ACCOUNT-A" mở Shared Household Device Mode trên "DEVICE-A"
    Then shared context chỉ chứa scope tối thiểu tới "HOUSEHOLD-A" và "CHILD-A"
    And không shared adult credential hoặc child auth session nào được tạo
    And child-facing context không hiển thị device management, account, ownership hoặc privacy action
    And hành động nhạy cảm yêu cầu thoát shared context qua adult gate
    And recent authentication chỉ được yêu cầu khi action matrix OD-002 đã duyệt quy định
    And nếu runtime play được mở thì nội dung không autoplay
    And runtime phải đi qua "SCREEN_HANDOFF" sau dynamic content
    And runtime không có route hoặc credential gọi generative AI provider

  @FAM003-07 @happy_path @concurrent_use @contract_gap
  Scenario: Concurrent-use lease được cấp khi policy còn capacity
    Given "POLICY-A" định nghĩa một scope concurrent-use synthetic và scope đó còn capacity
    And "ACCOUNT-A" có device, membership và authorization hợp lệ
    When "ACCOUNT-A" acquire lease cho một use intent hợp lệ
    Then đúng một active lease gắn holder, scope và policy version được commit
    And response không tiết lộ lease hoặc device của adult account khác
    And release cùng intent được xử lý idempotently

  @FAM003-DEG-01 @degraded @attestation @provider_failure @contract_gap
  Scenario: Attestation provider suy giảm trả đúng một outcome theo policy fixture
    Given server challenge và key binding của "DEVICE-A" hợp lệ
    And attestation provider được cấu hình đang timeout hoặc không hỗ trợ device
    And "POLICY-A" định nghĩa đúng một "EXPECTED_ATTESTATION_OUTCOME" và một recovery tương ứng
    When "ACCOUNT-A" đăng ký "DEVICE-A"
    Then IAM không tự gán trust class "TRUSTED"
    And kết quả chính xác là "EXPECTED_ATTESTATION_OUTCOME" của "POLICY-A"
    And UI nêu đúng recovery trung tính của policy fixture
    And provider failure không tự tạo permanent account lock
    And telemetry không chứa raw attestation proof

  @FAM003-DEG-02 @degraded @notification @retry @compensation @contract_gap
  Scenario Outline: Notification provider lỗi không rollback device registration và tuân recovery-surface policy
    Given registration của "DEVICE-A" đã commit cùng notification intent
    And notification provider tạm thời không sẵn sàng
    And approved policy fixture đặt in-app recovery alert là <alert_policy>
    When dispatcher thử chuyển new-device notification
    Then device registration vẫn giữ nguyên trạng thái đã commit
    And notification intent chuyển sang retry hoặc dead-letter theo policy quan sát được
    And hệ thống không hiển thị delivery success khi chưa có evidence
    And in-app recovery alert có visibility <expected_visibility>
    And không notification intent trùng được tạo khi registration command retry

    Examples:
      | alert_policy | expected_visibility |
      | ENABLED      | VISIBLE             |
      | DISABLED     | ABSENT              |

  @FAM003-OFF-01 @offline @revocation_boundary @contract_gap @owner_decision_required
  Scenario: Thu hồi device đang offline không hứa xóa từ xa tức thời
    Given "DEVICE-A" đang offline và giữ authorization đã ký còn trạng thái theo fixture
    When "ACCOUNT-A" thu hồi "DEVICE-A" từ một device online khác
    Then server không cấp hoặc gia hạn authorization mới cho "DEVICE-A" sau commit
    And protected online request của "DEVICE-A" bị từ chối ngay khi thiết bị kết nối
    And client áp dụng revocation evidence khi nhận được hoặc dừng khi authorization hết hiệu lực
    And UI không tuyên bố dữ liệu cục bộ đã bị xóa từ xa trước khi có evidence
    And maximum offline exposure vẫn bị blocked cho đến khi Owner duyệt policy phụ thuộc

  @FAM003-A11Y-01 @accessibility @recovery
  Scenario: Quản lý device và revoke dùng được với assistive technology
    Given người lớn dùng screen reader, keyboard, large text và reduced motion
    And danh sách có current, limited và revoked device states
    When người lớn xem chi tiết và xác nhận revoke một device
    Then mỗi state và current marker có accessible name không chỉ phụ thuộc màu hoặc motion
    And focus đi theo thứ tự đọc và không bị mất khi validation xuất hiện
    And confirmation đọc rõ target và tác động online/offline
    And control tương tác đạt touch target tối thiểu 48dp
    And flow đáp ứng WCAG 2.2 AA theo accessibility test fixture
    And nếu security timeout xảy ra thì người dùng có thể xác thực lại mà không tạo partial mutation

  @FAM003-SEC-01 @negative_security @child_no_login
  Scenario: ChildProfile không thể đăng nhập hoặc đăng ký device
    Given một request tự khai subject là "CHILD-A"
    When request cố tạo auth session hoặc device binding
    Then backend từ chối request với authorization semantic
    And không adult account, auth session, device binding hoặc credential nào được tạo
    And audit không ghi child identifier không cần thiết

  @FAM003-SEC-02 @negative_security @cross_account @TEST-FAM-001
  Scenario: Adult account không đọc hoặc thu hồi device của account khác
    Given "DEVICE-B" và "SESSION-B" chỉ thuộc "ACCOUNT-B"
    When "ACCOUNT-A" đọc hoặc thu hồi "DEVICE-B" hay "SESSION-B"
    Then backend từ chối mà không xác nhận target tồn tại
    And không metadata hoặc state của "ACCOUNT-B" được trả
    And không mutation nào xảy ra
    And denied access có correlation audit đã tối thiểu hóa

  @FAM003-SEC-03 @negative_security @privacy @household_role
  Scenario: Household role không cấp quyền đọc auth session riêng của adult khác
    Given "ACCOUNT-A" và "ACCOUNT-B" cùng thuộc "HOUSEHOLD-A"
    And "ACCOUNT-A" có Household role cho phép quản lý shared-device relationship
    When "ACCOUNT-A" yêu cầu auth-session timeline của "ACCOUNT-B"
    Then backend từ chối self-account boundary
    And Household role không được chuyển thành account impersonation
    And shared-device relation nếu được trả không chứa credential hoặc private session metadata

  @FAM003-SEC-04 @negative_security @revoked_session
  Scenario: Revoked auth session không thể gọi protected API
    Given "SESSION-A" đã có revocation marker effective
    When client dùng token cũ của "SESSION-A" gọi một protected operation
    Then request bị từ chối trước domain mutation
    And RLS không được dùng thay cho Core API authorization
    And denial được ghi bằng error semantic auth-session-revoked đang chờ contract hóa

  @FAM003-SEC-05 @negative_security @replay @recent_auth
  Scenario: Recent-auth challenge nonce không thể replay
    Given recent-auth challenge gắn với action revoke "DEVICE-A" đã được dùng thành công
    When cùng nonce được gửi lại cho target khác hoặc payload khác
    Then backend từ chối replay
    And không device/session state nào khác bị thay đổi
    And security audit chứa challenge reference đã hash và correlation

  @FAM003-SEC-06 @negative_security @account_lock @risk_boundary
  Scenario: Locked account không đăng ký device hoặc refresh session
    Given "ACCOUNT-A" có lock directive hợp lệ từ security boundary
    When "ACCOUNT-A" cố đăng ký device hoặc refresh auth session
    Then backend trả "AUTH_ACCOUNT_SUSPENDED"
    And không device trust hoặc token mới được cấp
    And UI cung cấp account recovery hoặc support route trung tính
    And UC-FAM-003 không tự thay risk threshold hoặc tự mở khóa account

  @FAM003-SEC-07 @negative_security @privacy @no_ip_gps_hard_lock
  Scenario: Thay mạng hoặc thiếu GPS không tự khóa account
    Given "ACCOUNT-A" chuyển từ một network signal synthetic sang network signal khác
    And precise GPS không được cung cấp
    When "ACCOUNT-A" dùng một auth session chưa bị thu hồi
    Then IAM không dùng IP hoặc GPS làm bằng chứng duy nhất để hard lock
    And IAM có thể yêu cầu step-up chỉ theo policy/risk directive đã duyệt
    And không precise location nào được yêu cầu hoặc ghi telemetry

  @FAM003-SEC-08 @negative_security @least_privilege @operator @contract_gap
  Scenario: Support hoặc Security vượt LIMITED scope bị từ chối
    Given operator không có ticket, case, purpose hoặc approval evidence bắt buộc
    When operator cố xem secret, impersonate "ACCOUNT-A" hoặc revoke ngoài allowlist
    Then backend trả "TBD_OPERATOR_SCOPE_DENIED" theo Identity error contract chưa được duyệt
    And không state nào bị thay đổi
    And privileged denial được audit
    And operator được hướng dẫn escalate đúng workflow thay vì bypass guard

  @FAM003-SEC-09 @negative_security @authorization_race @shared_device
  Scenario: Shared context bị vô hiệu khi membership hoặc ChildProfile scope bị thu hồi
    Given shared context của "ACCOUNT-A" đang tham chiếu "HOUSEHOLD-A" và "CHILD-A"
    When membership hoặc scope của "ACCOUNT-A" bị thu hồi và commit
    Then lần online authorization tiếp theo invalidates shared context
    And concurrent lease liên quan không được renew
    And không ChildProfile data mới nào được trả
    And recovery yêu cầu chọn một context còn được phép

  @FAM003-IDEM-01 @idempotency @replay
  Scenario: Retry cùng idempotency key và cùng payload trả cùng device result
    Given registration command cho "DEVICE-A" đã commit với key "IDEM-A"
    When client retry cùng key "IDEM-A" và payload canonical giống hệt
    Then backend trả cùng opaque device ID và aggregate version
    And không device, notification intent hoặc audit effect nghĩa nghiệp vụ trùng được tạo
    And authorization hiện tại vẫn được kiểm tra trước khi trả result

  @FAM003-IDEM-02 @idempotency @replay_conflict @contract_gap
  Scenario: Cùng idempotency key với payload khác bị conflict
    Given key "IDEM-A" đã dùng cho registration payload của "DEVICE-A"
    When "ACCOUNT-A" gửi key "IDEM-A" với target hoặc payload khác
    Then backend trả idempotency-conflict semantic đang chờ Error Catalogue contract hóa
    And không command mới nào được chạy
    And audit chỉ chứa payload hashes đã tối thiểu hóa

  @FAM003-CON-01 @concurrency @quota_race @contract_gap @owner_decision_required
  Scenario: Các device tranh capacity không làm vượt quota
    Given "POLICY-A" có available capacity symbolic "AVAILABLE-CAPACITY" trong test fixture
    And một tập registration hợp lệ lớn hơn "AVAILABLE-CAPACITY" được gửi đồng thời cho cùng policy scope
    When các transaction cùng kiểm tra device capacity
    Then số registration được commit bằng "AVAILABLE-CAPACITY" và không vượt policy
    And transaction thua nhận current state và recovery để quản lý device cũ
    And hệ thống không tự revoke device khác
    And test fixture capacity không được dùng như production limit của OD-003

  @FAM003-CON-02 @concurrency @lease_race @contract_gap @owner_decision_required
  Scenario: Các request tranh concurrent lease không oversubscribe
    Given concurrent-use scope synthetic có available capacity symbolic "LEASE-CAPACITY"
    When một tập authorized use intent lớn hơn "LEASE-CAPACITY" acquire lease đồng thời
    Then số active lease bằng "LEASE-CAPACITY" và không oversubscribe
    And request thua nhận concurrent-use-conflict semantic và recovery trung tính
    And không có child score, wrong-answer hoặc blame message
    And lease policy version được ghi trong audit

  @FAM003-CON-03 @concurrency @revoke_refresh_race @security
  Scenario: Revoke và refresh đồng thời không cho access sau revoke commit
    Given "DEVICE-A" có auth session đủ điều kiện refresh trước race
    When một transaction revoke "DEVICE-A" chạy đồng thời một refresh request
    Then ordering được xác định bằng revocation epoch hoặc aggregate version phía server
    And bất kể refresh nào commit trước, protected request bắt đầu sau revoke commit đều bị từ chối
    And không token mới nào được cấp nếu revoke commit trước refresh authorization point

  @FAM003-CON-04 @concurrency @sign_out_all_login_race @contract_gap @owner_decision_required
  Scenario: Sign-out-all và login mới có ordering quan sát được theo policy đã duyệt
    Given một policy tương lai đã được Product Owner phê duyệt định nghĩa ordering login-vs-sign-out-all
    And "ACCOUNT-A" gửi sign-out-all đồng thời một login mới hoàn tất
    When IAM serialize hoặc so sánh account revocation epoch của hai operation
    Then kết quả tuân đúng ordering của policy được phê duyệt
    And không auth session nào thoát revocation một cách im lặng
    And response/audit cho phép người dùng và operator xác định session nào còn hiệu lực

  @FAM003-CON-05 @concurrency @optimistic_lock @contract_gap
  Scenario: Client có aggregate version cũ không ghi đè device state mới
    Given F-042 đang giữ version cũ của "DEVICE-A"
    And một command khác đã thay đổi và commit version mới
    When client cũ rename hoặc revoke với expected version cũ
    Then backend trả version-conflict semantic và current state đã mask
    And không lost update hoặc duplicate audit effect xảy ra
    And UI refresh và yêu cầu xác nhận lại target

  @FAM003-PRIV-01 @privacy @notification
  Scenario: New-device notification không làm lộ secret hoặc dữ liệu trẻ
    Given notification intent được tạo cho registration của "DEVICE-A"
    When payload được render cho push, email hoặc in-app channel đã duyệt
    Then payload chỉ dùng allowlisted coarse metadata và signed action reference
    And payload không chứa token, credential, ChildProfile, Household secret, raw IP hoặc precise GPS
    And lock-screen preview không thực hiện destructive action trực tiếp, mà mở authenticated in-app flow và áp recent-auth chỉ khi action matrix đã duyệt yêu cầu

  @FAM003-PRIV-02 @privacy @telemetry @audit
  Scenario: Audit và telemetry redaction loại bỏ dữ liệu bị cấm
    Given registration, revoke, shared-mode và lease operations đã phát signal
    When audit và telemetry payload được kiểm tra
    Then audit giữ actor/action/opaque target/version/reason/policy/correlation cần thiết
    And telemetry dùng bounded result classes thay cho raw identifiers
    And không raw token, key, attestation proof, notification destination, child behavior, IP hoặc GPS tồn tại
    And signal không được dùng cho quảng cáo, child score, ranking hoặc diagnosis

  @FAM003-AUD-01 @audit @rollback @fail_closed
  Scenario: Audit write thất bại làm rollback sensitive command
    Given audit/outbox writer không thể ghi trong transaction
    And "ACCOUNT-A" gửi command revoke "DEVICE-A"
    When IAM cố commit domain state cùng audit/outbox
    Then command trả "AUDIT_WRITE_FAILED"
    And device/session state không bị thay đổi một phần
    And retry với cùng idempotency key có thể tiếp tục sau khi audit phục hồi
    And operational alert tồn tại mà không chứa secret

  @FAM003-OBS-01 @observability @audit @telemetry
  Scenario: Command thành công có bằng chứng audit và correlation xuyên suốt
    Given "ACCOUNT-A" gửi một command device/session hợp lệ với correlation "CORR-A"
    When command commit và outbox được dispatch
    Then trace Core API, IAM, outbox và provider gateway nếu có cùng tham chiếu "CORR-A"
    And audit chứa actor, action, target opaque, before/after version, policy version và result
    And event consumer xử lý retry bằng event identity
    And không telemetry dimension nào có unbounded secret hoặc child PII
