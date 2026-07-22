@security @negative @UC-COM-001
Feature: Chống giả mạo và lạm dụng commerce

  Scenario Outline: Client không thể áp đặt dữ liệu nhạy cảm
    Given client gửi <field> không khớp server context
    When backend xử lý Quote Checkout Order hoặc Payment
    Then giá trị client bị từ chối hoặc bỏ qua
    And không có payment, fulfillment hoặc rights effect trái phép

    Examples:
      | field |
      | amount |
      | currency |
      | buyer_account_id |
      | household_id không được phép |
      | payment_success |

  Scenario: Cross-account Order read không tiết lộ tồn tại
    Given người lớn A biết một Order ID của người lớn B
    When A yêu cầu Order detail
    Then backend từ chối theo resource guard
    And phản hồi không tiết lộ payment, address, recipient hoặc Order history của B

  Scenario: Support không trực tiếp thay đổi quyền
    Given Support đang xử lý OrderProblemCase
    When Support cố ghi OwnershipRight hoặc Entitlement
    Then backend từ chối
    And ghi audit sự kiện bị từ chối

  Scenario: Agent không approve hoặc publish
    Given actor là AI Agent
    When actor cố activate Offer, approve adjustment hoặc grant rights
    Then mọi thao tác bị từ chối

  Scenario: Audit lỗi làm money mutation fail closed
    Given một sensitive correction đã đủ approval
    But durable audit không sẵn sàng
    When workflow cố áp dụng correction
    Then trả AUDIT_WRITE_FAILED
    And không có thay đổi tiền hoặc quyền được áp dụng

  Scenario: Raw card data không xuất hiện trong artefact
    Given fixtures, logs, errors, webhook receipts và screenshots của module
    When security review quét dữ liệu
    Then không có PAN, CVV, provider secret hoặc raw card authentication data
