@payment @UC-COM-001 @COP-SF-007
Feature: Payment Intent và nhiều Payment Attempt

  Scenario: Một Order có nhiều lần thử nhưng chỉ một payable balance
    Given Order đang PENDING_PAYMENT
    And PaymentAttempt đầu tiên đã FAILED
    When server cho phép người mua tạo lần thử tiếp theo
    Then PaymentAttempt mới có attempt number và idempotency riêng
    And không tạo Order mới

  Scenario: Return URL thành công không xác nhận payment
    Given provider chuyển người dùng về với tham số báo thành công
    But backend chưa có verified provider fact
    When màn kết quả đọc trạng thái từ server
    Then hiển thị đang kiểm tra hoặc chưa xác định
    And Order không chuyển PAID
    And không có fulfillment hoặc entitlement

  Scenario: Verified payment exact tuple chuyển Order sang PAID
    Given PaymentIntent có amount, currency và Order reference bất biến
    When backend xác minh provider fact khớp toàn bộ tuple
    Then PaymentAttempt chuyển SUCCEEDED
    And Order chuyển PAID idempotently
    And fulfillment được yêu cầu qua workflow riêng

  Scenario: Amount mismatch không được chấp nhận
    Given provider fact có amount khác PaymentIntent
    When backend xác minh giao dịch
    Then PaymentAttempt không chuyển SUCCEEDED
    And Order không chuyển PAID
    And tạo ReconciliationRecord hoặc security case

  Scenario: Client timeout nhưng provider success đến muộn
    Given client đã đóng ứng dụng và PaymentAttempt đang UNKNOWN
    When verified success hợp lệ đến sau đó
    Then cùng attempt có thể chuyển SUCCEEDED theo state guard
    And Order chuyển PAID đúng một lần
    And khi mở lại người dùng thấy server status hiện hành

  Scenario: Unknown payment không khuyến khích trả lần nữa
    Given PaymentAttempt đang UNKNOWN
    When người dùng mở Payment Result
    Then giao diện nói giao dịch đang được kiểm tra
    And CTA chính là kiểm tra trạng thái
    And nút thử thanh toán lại bị ẩn hoặc vô hiệu cho đến khi retry_safe là true

  Scenario: Không lưu dữ liệu thẻ thô
    Given payment được thực hiện qua hosted provider flow
    When Order, PaymentAttempt, audit và log được lưu
    Then không có PAN, CVV, provider secret hoặc raw card authentication data
    And chỉ có token hoặc opaque reference tối thiểu đã được phê duyệt
