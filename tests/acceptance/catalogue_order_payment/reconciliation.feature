@reconciliation @UC-COM-001 @COP-SF-012
Feature: Reconciliation không sửa dữ liệu âm thầm

  Scenario: Giao dịch khớp được đóng với evidence
    Given provider settlement, PaymentAttempt và Order có exact tuple giống nhau
    When reconciliation run so sánh
    Then ReconciliationRecord chuyển MATCHED rồi CLOSED
    And lưu source snapshot/hash và run reference

  Scenario: Mismatch tạo queue và không fulfillment
    Given provider báo success nhưng amount hoặc Order reference không khớp
    When reconciliation run phát hiện chênh lệch
    Then record chuyển MISMATCH
    And tạo auditable review item
    And không tự chuyển Order PAID hoặc tạo fulfillment

  Scenario: Correction giữ giao dịch gốc
    Given mismatch đã có verified source và independent approval
    When allowlisted workflow áp dụng PaymentCorrection
    Then tạo correction reference append-only
    And original transaction và audit history không bị sửa hoặc xóa

  Scenario: Cùng resolution command không áp dụng hai lần
    Given reconciliation resolution đã hoàn tất với idempotency key K
    When K và cùng payload được gửi lại
    Then trả outcome ban đầu
    And không tạo correction thứ hai

  Scenario: Thiếu một fact bắt buộc không được coi là match
    Given provider source đã được xác thực nhưng thiếu merchant account hoặc payable balance
    When reconciliation run so sánh exact tuple
    Then record chuyển MISMATCH
    And không tự chuyển Order PAID
    And không tạo fulfillment hoặc ownership effect

  Scenario: Expected version cũ không áp dụng correction
    Given reconciliation record đã thay đổi sau khi operator tải dữ liệu
    When resolution command gửi expected version cũ
    Then trả RECONCILIATION_STATE_CONFLICT
    And không tạo correction
    And original transaction không thay đổi

  Scenario: Cùng idempotency key nhưng payload khác bị từ chối
    Given reconciliation resolution đã nhận idempotency key K với payload P1
    When K được dùng lại với payload P2 khác P1
    Then command bị từ chối theo idempotency conflict contract đã duyệt
    And không tạo correction hoặc audit outcome thứ hai

  Scenario: Proposer không được tự phê duyệt điều chỉnh
    Given operator A đã đề xuất correction có money hoặc ownership impact
    When cùng operator A cố phê duyệt đề xuất đó
    Then trả MANUAL_ADJUSTMENT_APPROVAL_REQUIRED hoặc self-approval denial đã được contract hóa
    And correction vẫn chưa được áp dụng
    And ghi audit denial không chứa dữ liệu thanh toán thô

  Scenario Outline: Identity không được phép không thể áp dụng correction
    Given <identity> có thể xem projection đúng phạm vi nhưng không có quyền apply
    When <identity> gửi resolution command
    Then trả SERVICE_PERMISSION_DENIED
    And không thay đổi money fulfillment ownership hoặc entitlement

    Examples:
      | identity  |
      | Support   |
      | AI Agent  |

  Scenario: Audit bền vững thất bại thì mutation fail closed
    Given correction có verified source và independent approval hợp lệ
    And durable audit store không thể ghi evidence bắt buộc
    When allowlisted workflow cố áp dụng correction
    Then trả AUDIT_WRITE_FAILED hoặc giữ explicit unapplied state
    And không commit correction outbox fulfillment hoặc rights effect
    When cùng idempotency key được retry sau khi audit phục hồi
    Then correction được áp dụng nhiều nhất một lần

  Scenario: Success thứ hai không fulfillment hai lần
    Given payable balance đã có một verified successful capture
    When một provider success khác cho cùng payable balance được xác thực
    Then tạo mismatch hoặc security review record
    And không tạo fulfillment thứ hai
    And không ghi entitlement trực tiếp

  Scenario: Webhook đến muộn hoặc sai thứ tự không sửa terminal state âm thầm
    Given reconciliation đã ghi source version hiện tại
    When webhook hợp lệ nhưng cũ hơn hoặc đến sai thứ tự
    Then workflow so sánh với server state và source version hiện tại
    And tạo stable duplicate hoặc mismatch outcome phù hợp
    And không đảo Order payment fulfillment hoặc rights state âm thầm

  Scenario: PaymentCorrection không ghi entitlement trực tiếp
    Given một PaymentCorrection đã được xác minh và áp dụng hợp lệ
    When correction event được phát qua outbox
    Then Commerce không ghi ownership hoặc entitlement trực tiếp
    And nếu có rights effect thì Commerce chỉ phát exact source-scoped fact theo contract đã duyệt
    And MOD-ENT tự đánh giá rights effect theo authority của mình
    And unrelated owned digital core không thay đổi

  Scenario: Reconciliation không tạo refund flow
    Given consumer v1 không có voluntary hoặc self-service refund
    When mismatch hoặc Order problem được mở
    Then không tạo RefundRequest refund state refund queue hoặc refund CTA
    And chỉ verified mandatory remedy PaymentCorrection hoặc external chargeback workflow có thể xử lý exception
