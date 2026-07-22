@commerce @UC-COM-001 @COP-SF-005 @COP-SF-006
Feature: Checkout và Order snapshot

  Scenario: Checkout yêu cầu người lớn đăng nhập
    Given khách có Cart hợp lệ nhưng chưa có phiên người lớn
    When khách bắt đầu Checkout
    Then hệ thống yêu cầu đăng nhập bằng tài khoản người lớn
    And không tạo Order

  Scenario: Chỉ Household target được server cho phép mới được chọn
    Given người lớn đã đăng nhập và server trả danh sách target hợp lệ
    When client gửi một Household ID ngoài danh sách
    Then backend từ chối HOUSEHOLD_TARGET_REQUIRED hoặc SERVICE_PERMISSION_DENIED
    And không tạo quyền cho Household đó

  Scenario: Tạo Order tiêu thụ đúng một Quote
    Given Checkout đầy đủ và Quote version Q đang VALID
    When người lớn xác nhận điều khoản hiện hành và tạo Order
    Then Order lưu snapshot bất biến của Q, giá, currency, tax status, shipping và terms version
    And Q chuyển CONSUMED
    And Order ở PENDING_PAYMENT chứ chưa PAID

  Scenario: Duplicate Order request không tạo đơn thứ hai
    Given create Order đã thành công với idempotency key K
    When cùng K và cùng payload được gửi lại
    Then trả lại Order ban đầu
    And chỉ có một OrderCreated event

  Scenario: Hủy Order chưa thanh toán không tạo money-return workflow
    Given Order đang PENDING_PAYMENT và chưa có verified payment
    When người mua gửi cancel hợp lệ
    Then Order chuyển CANCELLED
    And không có money adjustment, OwnershipRight hoặc Entitlement effect

  Scenario: Order đã thanh toán không được hủy như đường tắt hoàn tiền
    Given Order đang PAID
    When người mua gửi cancel thông thường
    Then hệ thống trả ORDER_CANCEL_NOT_ALLOWED
    And gợi ý báo vấn đề đơn hàng nếu có sự cố
    And không tự trả tiền hoặc thu hồi quyền
