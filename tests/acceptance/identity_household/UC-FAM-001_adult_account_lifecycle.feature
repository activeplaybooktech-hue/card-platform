@UC-FAM-001 @FAM-001 @CAP-02 @p0 @draft
Feature: Vòng đời tài khoản người lớn
  Người lớn cần account, authenticator và session riêng
  để đăng ký, đăng nhập, khôi phục và bảo vệ quyền truy cập
  mà không tạo Auth User cho trẻ hoặc làm thay đổi ownership ngoài workflow có thẩm quyền.

  # OD-001, OD-002, OD-003 và OD-041..OD-043 vẫn OPEN.
  # Mọi method, TTL và policy value trong fixture chỉ phục vụ test, không phải production approval.
  # Auth/account/session/recovery API, schema, state và event còn là contract gap,
  # ngoại trừ createPrivacyRequest trong OpenAPI 1.0.0.

  Background:
    Given dữ liệu kiểm thử là synthetic và không chứa secret production
    And auth provider chỉ được truy cập qua platform backend boundary
    And adult account và ChildProfile là hai subject type tách biệt
    And mọi POST có Idempotency-Key và X-Correlation-Id hợp lệ trừ khi scenario nói rõ ngược lại
    And một policy fixture có version cung cấp method và TTL cho test mà không phê duyệt production policy

  @GH-001 @happy @registration @passkey
  Scenario: Người lớn đăng ký account riêng bằng passkey được policy test cho phép
    Given một người lớn synthetic chưa có account
    And policy fixture cho phép đăng ký bằng passkey
    When người lớn hoàn tất passkey ceremony với challenge mới qua platform backend
    Then đúng một adult account có thể đăng nhập được tạo
    And đúng một identity binding public-metadata được gắn với adult account đó
    And không có private key hoặc passkey assertion raw được lưu
    And một auth session self-scope được tạo
    And audit và outbox semantic cùng correlation được ghi tại commit point

  @GH-002 @negative-security @child-auth
  Scenario: ChildProfile không thể trở thành Auth User
    Given một ChildProfile synthetic tồn tại dưới một Household
    When bất kỳ client, service hoặc AI identity yêu cầu tạo credential cho ChildProfile đó
    Then backend từ chối trước mọi provider call
    And không có account, authenticator, session hoặc recovery subject nào được tạo cho trẻ
    And denied action được audit mà không chứa child data ngoài opaque subject reference

  @GH-003 @negative-security @anti-enumeration
  Scenario: Login và recovery không tiết lộ identifier có account hay không
    Given identifier A thuộc một adult account
    And identifier B chưa thuộc account nào
    And Security fixture "ANTI_ENUM_TIMING_A" định nghĩa response class và timing tolerance đã được duyệt
    When client bắt đầu cùng một login hoặc recovery flow cho A và B
    Then public status class, response schema và user message của hai request không tiết lộ sự tồn tại account
    And response timing của cả hai request đạt fixture "ANTI_ENUM_TIMING_A"
    And chỉ audit nội bộ có quyền mới phân biệt outcome

  @GH-004 @idempotency @registration
  Scenario: Retry đăng ký cùng idempotency key không tạo account thứ hai
    Given một registration command hợp lệ chưa được xử lý
    When client gửi cùng payload và cùng Idempotency-Key hai lần
    Then cả hai response tham chiếu cùng challenge hoặc kết quả business
    And chỉ một adult account và một initial session được commit
    And không có business audit effect lặp

  @GH-005 @idempotency @negative
  Scenario: Cùng idempotency key với payload khác bị từ chối
    Given một registration Idempotency-Key đã gắn với payload A
    When client dùng lại key đó với payload B khác A
    Then backend trả conflict theo IAM error contract cần được version hóa
    And không account, credential binding hoặc session mới nào được tạo
    And conflict được audit với payload digest chứ không ghi raw credential data

  @GH-006 @concurrency @registration
  Scenario: Hai đăng ký đồng thời cùng identity chỉ có một winner
    Given hai valid registration command dùng hai idempotency key khác nhau cho cùng normalized identity
    When hai command đến commit boundary đồng thời
    Then unique identity guard cho phép tối đa một adult account được tạo
    And command còn lại không tạo account hoặc session
    And response phía public không tiết lộ thêm account data
    And cả winner và loser có cùng correlation trace family phù hợp

  @GH-007 @happy @passkey @login
  Scenario: Adult Account Holder đăng nhập bằng passkey
    Given adult account đang cho phép đăng nhập
    And passkey credential thuộc account đó được policy fixture cho phép
    When holder ký một challenge mới đúng origin và relying-party qua platform backend
    Then backend xác minh signature, binding và account state
    And đúng một self-scope auth session được commit cho command
    And auth method class, auth time và policy version được ghi mà không ghi assertion raw

  @GH-008 @negative-security @passkey @replay @concurrency
  Scenario: Passkey challenge không thể bị replay
    Given một valid signed passkey assertion cho challenge C
    When assertion C được submit đồng thời bằng hai completion command
    Then chỉ một command có thể consume challenge C
    And tối đa một auth session được tạo
    And command còn lại bị từ chối bằng generic authentication response
    And replay signal được audit mà không lộ credential

  @GH-009 @alternative @passkey @fallback @accessibility
  Scenario: Hủy hoặc không hỗ trợ passkey vẫn giữ fallback flow an toàn
    Given policy fixture có ít nhất một fallback method được cho phép
    And passkey system sheet đang hiển thị
    When người lớn hủy system sheet hoặc thiết bị báo NOT_SUPPORTED
    Then không account, credential binding hoặc session nào bị tạo một phần
    And F-003 hiển thị fallback method đang enabled
    And flow không làm lộ account có passkey hay không
    And focus accessibility quay về fallback action có label rõ

  @GH-010 @happy @otp @fallback
  Scenario: Người lớn đăng nhập bằng OTP fallback
    Given OTP method được policy fixture cho phép
    And một adult account có verified identity binding tương ứng
    When holder nhận challenge qua backend adapter và submit OTP hợp lệ chưa dùng
    Then OTP challenge được consume đúng một lần
    And đúng một auth session self-scope được commit
    And OTP plaintext và destination raw không xuất hiện trong audit, log hoặc telemetry

  @GH-011 @negative-security @otp @validation
  Scenario Outline: OTP không hợp lệ không tạo session và không tiết lộ account
    Given một OTP challenge ở trạng thái <challenge_state>
    When client submit OTP cho challenge đó
    Then backend trả AUTH_INVALID_CREDENTIALS hoặc generic equivalent theo contract
    And không auth session nào được tạo
    And user được phép tạo challenge mới trong rate policy nếu recovery là <recovery>

    Examples:
      | challenge_state | recovery |
      | INVALID         | allowed  |
      | EXPIRED         | allowed  |
      | ALREADY_USED    | allowed  |
      | WRONG_PURPOSE   | blocked  |

  @GH-012 @negative-security @rate-limit
  Scenario: Login, OTP send và recovery bị rate-limit theo policy server-side
    Given một public subject context đã vượt threshold của policy fixture
    When client tiếp tục gửi auth command
    Then backend trả RATE_LIMITED và Retry-After theo policy
    And không provider delivery, account mutation hoặc session issuance mới xảy ra
    And response không tiết lộ threshold nội bộ hoặc account existence
    And security telemetry nhận reason class đã redaction

  @GH-013 @degraded @provider @rollback @recovery
  Scenario: Provider timeout không tạo partial account hoặc session
    Given provider adapter timeout sau khi command đã có correlation
    When registration hoặc login đang chờ provider result
    Then platform không trả authenticated success
    And không có usable orphan account, credential binding hoặc session
    And UI hiển thị DEGRADED với retry hoặc fallback đã được policy cho phép
    And retry cùng idempotency key trả một kết quả business sau reconciliation
    And partial-commit alert giữ cùng correlation ID

  @GH-014 @negative-security @architecture
  Scenario: Mobile client không gọi trực tiếp auth provider
    Given network spy theo dõi một registration, passkey, OTP và recovery flow
    When Family App thực hiện từng flow
    Then mọi auth request từ app chỉ đi tới platform boundary được cấu hình
    And provider request chỉ xuất phát từ service identity được cho phép
    And app bundle, storage và log không chứa provider secret hoặc service-role credential

  @GH-015 @happy @logout @session
  Scenario: Logout current chỉ thu hồi phiên hiện tại
    Given adult account có current session S1 và session S2 khác
    When holder logout current từ S1
    Then S1 bị revoke và không thể refresh hoặc gọi protected API
    And S2 vẫn giữ trạng thái trước command
    And client S1 xóa local credential sau acknowledgement
    And audit ghi target session S1 và correlation

  @GH-016 @happy @logout-all @recent-auth @owner-decision
  Scenario Outline: Logout all tuân mode revocation và recent-auth trong policy đã duyệt
    Given adult account có nhiều active session
    And approved contract fixture chọn revocation mode <revocation_mode>
    And action matrix OD-002 yêu cầu recent-auth cho logout-all trong fixture này
    And holder có recent-auth evidence hợp lệ cho action logout-all và account đó
    When holder gửi logout-all command
    Then holder nhận revocation receipt hoặc batch status đúng <revocation_mode>
    And không session nào bị bỏ sót im lặng
    And mọi token/session nằm trong effective revocation bị từ chối ở online backend
    And holder được điều hướng về F-003
    And không session của adult account khác bị thay đổi

    Examples:
      | revocation_mode       |
      | ACCOUNT_LEVEL_ATOMIC  |
      | OBSERVABLE_BATCH      |

  @GH-017 @negative-security @logout-all @recent-auth
  Scenario: Logout all bị chặn khi recent-auth hết hạn
    Given adult account có nhiều active session
    And action matrix OD-002 của policy fixture yêu cầu recent-auth cho logout-all
    And recent-auth evidence không còn hợp lệ theo policy fixture
    When holder gửi logout-all command
    Then backend trả AUTH_RECENT_LOGIN_REQUIRED
    And không revocation generation hoặc session state nào thay đổi
    And F-004 hoặc F-005 được mở để step-up theo method enabled

  @GH-018 @negative-security @isolation @logout
  Scenario: Adult không thể revoke session của adult khác
    Given adult A và adult B có account và session riêng
    When adult A gửi logout/revoke command nhắm tới session của B
    Then backend từ chối tại self-subject guard
    And response không tiết lộ session B có tồn tại hay không
    And session B không thay đổi
    And denied cross-account attempt được audit

  @GH-019 @happy @recovery @ownership
  Scenario: Recovery phục hồi cùng account mà không chuyển Household hoặc ownership
    Given adult account A mất quyền truy cập authenticator cũ
    And recovery evidence đạt policy fixture
    When recovery workflow hoàn tất qua backend boundary
    Then recovered principal vẫn có account ID A
    And credential/session cũ được revoke hoặc rotate theo policy
    And Household membership snapshot không thay đổi
    And OwnershipRight và entitlement ledger không có entry grant, revoke hoặc transfer do recovery
    And recovery completion được audit và notification semantic không chứa secret

  @GH-020 @negative-security @recovery @support
  Scenario: Recovery evidence không đủ không tạo takeover
    Given requester chỉ có Public Card ID, network signal hoặc một evidence không đủ
    When requester yêu cầu recovery một adult account
    Then backend không tạo session, credential mới hoặc account thay thế
    And backend không chuyển Household role, OwnershipRight hoặc entitlement
    And requester nhận generic support-review path
    And Support chỉ thấy case đã mask và không thể tự approve override

  @GH-021 @concurrency @recovery
  Scenario: Hai recovery completion đồng thời chỉ rotate credential một lần
    Given recovery case R có một valid one-time challenge
    When hai completion command cùng expected version đến đồng thời
    Then chỉ một command consume challenge và commit credential transition
    And command còn lại nhận current state hoặc conflict theo versioned contract
    And không orphan factor, duplicate session hoặc ownership mutation xuất hiện

  @GH-022 @happy @step-up @recent-auth
  Scenario: Recent-auth evidence chỉ dùng cho action và resource đã ràng buộc
    Given sensitive command A trên resource X yêu cầu recent-auth
    When holder hoàn tất step-up intent gắn session, action A và resource X
    Then backend chấp nhận sensitive command A trên X trong policy fixture
    And evidence ghi auth time, method class và policy version
    And evidence không cấp quyền tổng quát cho action hoặc resource khác

  @GH-023 @negative-security @step-up @replay
  Scenario Outline: Recent-auth evidence sai binding hoặc không còn hiệu lực bị từ chối
    Given recent-auth evidence có trạng thái hoặc binding <condition>
    When client dùng evidence cho sensitive command
    Then backend trả <expected_error>
    And sensitive command không mutation
    And denied use được audit theo reason class

    Examples:
      | condition          | expected_error                  |
      | EXPIRED            | TBD_AUTH_CHALLENGE_EXPIRED      |
      | ALREADY_CONSUMED   | TBD_AUTH_CHALLENGE_REPLAYED     |
      | WRONG_ACTION       | AUTH_RECENT_LOGIN_REQUIRED      |
      | WRONG_RESOURCE     | AUTH_RECENT_LOGIN_REQUIRED      |
      | WRONG_SESSION      | AUTH_RECENT_LOGIN_REQUIRED      |

  @GH-024 @negative-security @account-lock @concurrency
  Scenario: Account lock đã commit thắng login đang đồng thời
    Given account A đang active và một login verification đang chạy
    When authorized risk control commit trạng thái protected trước session commit
    Then login không tạo usable session
    And client nhận AUTH_ACCOUNT_SUSPENDED với message không lộ risk detail
    And F-006 hoặc support route được hiển thị
    And lock và denied login cùng được audit theo thứ tự account version

  @GH-025 @negative-security @account-lock @support @ai-deny
  Scenario: Support hoặc AI không thể tự unlock account
    Given account A đang ở trạng thái protected
    When R-SUPPORT hoặc R-AGENT gửi unlock command không có decision có thẩm quyền
    Then backend từ chối command
    And account A vẫn protected
    And không session hoặc credential mới được phát
    And attempt tạo security audit hoặc alert theo threshold

  @GH-026 @happy @privacy @delete-initiation @recent-auth
  Scenario: Adult Account Holder khởi tạo DELETE privacy request
    Given action matrix OD-002 trong policy fixture yêu cầu recent-auth cho DELETE initiation
    And holder có session và recent-auth hợp lệ cho DELETE chính account
    When client gọi POST /v1/privacy/requests với request_type DELETE
    Then createPrivacyRequest trả một request_id và status theo OpenAPI 1.0.0
    And privacy request được tạo đúng một lần với correlation ID
    And request được chuyển sang UC-PRIV-001
    And account không bị purge trong transaction khởi tạo

  @GH-027 @idempotency @privacy @delete-initiation
  Scenario: Retry DELETE initiation trả cùng privacy request
    Given một DELETE privacy request command đã commit cho account A
    When client retry cùng payload và cùng Idempotency-Key
    Then response trả cùng request_id và status hiện hành
    And không privacy request, audit business effect hoặc deletion workflow thứ hai được tạo

  @GH-028 @privacy @negative @entitlement-boundary
  Scenario: DELETE initiation không trực tiếp xóa Household hoặc entitlement
    Given adult account A có Household membership, OwnershipRight và entitlement linkage
    When DELETE privacy request của A được tạo nhưng chưa có authorized completion outcome
    Then MOD-IAM chưa deactivate login theo assumption đang chờ Owner review
    And Household, ChildProfile, order, OwnershipRight và entitlement ledger không bị UC-FAM-001 thay đổi
    And F-050 hiển thị REQUEST_PENDING thay vì success purge

  @GH-029 @blocked-owner-decision @privacy @delete-completion @transaction
  Scenario: IAM deactivation chỉ xảy ra sau privacy và entitlement disposition có thẩm quyền
    Given Privacy Workflow có verified completion outcome cho account A
    And các disposition reference bắt buộc bởi OD-041, OD-042, UC-FAM-002 và UC-ENT đã được phê duyệt
    When authorized Privacy Workflow service gửi idempotent IAM completion command
    Then account authentication của A bị deactivated atomically
    And mọi auth session của A bị revoked
    And audit và outbox semantic cùng commit
    And MOD-IAM không tự xóa hoặc transfer entitlement, Household data hay legal-hold record

  @GH-030 @negative-security @privacy @isolation
  Scenario: Adult không thể khởi tạo hoặc hoàn tất xóa account khác
    Given adult A và adult B có account riêng
    When adult A gửi DELETE request hoặc IAM completion nhắm tới account B
    Then backend từ chối self-scope hoặc service-scope
    And response không tiết lộ dữ liệu của B
    And account, session, Household và entitlement của B không thay đổi
    And denied action được audit

  @GH-031 @negative @audit @fail-closed @rollback
  Scenario: Critical audit failure ngăn session hoặc account mutation
    Given passkey hoặc recovery proof đã verify nhưng critical audit store không khả dụng
    When command đến commit point
    Then backend trả AUDIT_WRITE_FAILED
    And account, credential transition, session và recent-auth evidence không commit một phần
    And token đã được external provider tạo nếu có bị revoke hoặc quarantine
    And platform phát critical operational alert không chứa secret

  @GH-032 @negative @correlation @validation
  Scenario: POST thiếu correlation bị từ chối trước mutation
    Given một valid auth POST command không có X-Correlation-Id
    When command tới API edge
    Then backend trả TRACE_CONTEXT_MISSING theo Error Catalogue hiện hành
    And không provider call, account mutation, challenge consumption hoặc session issuance xảy ra
    And client có thể retry với correlation UUID hợp lệ

  @GH-033 @privacy @telemetry @audit
  Scenario: Auth và recovery telemetry không chứa secret hoặc child data
    Given registration, login failure, OTP, recovery, step-up, logout và DELETE initiation đã được thực hiện
    When authorized test đọc captured application log, trace, metric, event và audit payload
    Then không payload nào chứa OTP plaintext, bearer/refresh token, private key, passkey assertion, raw challenge hoặc recovery secret
    And không payload nào chứa exact child DOB, child media, precise location hoặc advertising profile
    And identifier raw chỉ xuất hiện nếu một approved purpose/schema cho phép và quyền truy cập phù hợp
    And mọi critical trace có correlation ID

  @GH-034 @accessibility @recovery @mobile
  Scenario: Auth và recovery flow dùng được với accessibility settings
    Given screen reader, large text và reduced motion đang bật
    And passkey system sheet bị hủy
    When người lớn chuyển sang fallback, đọc inline error và mở recovery
    Then F-003..F-006 có accessible name, focus order và error association đúng
    And nội dung không bị cắt hoặc chỉ truyền đạt bằng màu/chuyển động
    And touch target đáp ứng baseline tham chiếu 48dp
    And người dùng quay lại flow mà không phải nhập lại dữ liệu không cần thiết

  @GH-035 @assumption @offline @logout @recovery
  Scenario: Logout current khi offline xóa local credential và chờ remote revocation
    Given current session tồn tại trên thiết bị đang offline
    When holder chọn logout current
    Then local credential bị xóa ngay theo assumption cần Security và UX phê duyệt
    And UI hiển thị remote revocation đang pending thay vì khẳng định đã revoke server
    And không cached ChildProfile nào trở thành auth principal
    And khi có mạng command được retry với cùng idempotency context và server session bị revoke

  @GH-036 @concurrency @delete-completion @session
  Scenario: Deactivation commit trước login không cho phát session mới
    Given account A có authorized IAM deletion completion đang chạy
    And một login verification của A đang đồng thời
    When deactivation transaction commit account version trước session transaction
    Then session transaction bị từ chối do current account state/version
    And không usable session nào tồn tại sau deactivation
    And completion retry vẫn idempotent
    And audit thể hiện thứ tự hai command bằng account version và correlation
