Feature: Visual Batch B cho Cart Checkout và Payment Result
  Visual evidence phải giữ ranh giới nghiệp vụ, accessibility và ethical conversion của Commerce.

  Scenario: Cart nói rõ chưa tạo Order payment hoặc quyền
    Given người lớn mở giỏ hàng có lựa chọn tổng hợp
    When F-014 hiển thị ở trạng thái mặc định
    Then màn hình nói rõ giỏ hàng chưa tạo đơn hàng hoặc khoản thanh toán
    And màn hình không tuyên bố đã giữ chỗ sản phẩm

  Scenario: Cart không dùng giá do client hoặc giá giả
    Given giá thuế phí giao hàng và promotion chưa được Owner duyệt
    When F-014 hiển thị summary
    Then mọi thành phần tiền ở trạng thái chờ xác nhận
    And CTA chỉ mở bước kiểm tra chứ không tạo Order

  Scenario: Checkout fail closed khi commercial facts còn mở
    Given final price tax shipping invoice và Legal terms chưa được duyệt
    When người lớn mở F-015
    Then màn hình cho biết từng thông tin còn thiếu
    And hành động đặt hàng bị vô hiệu hóa
    And không có Order payment ownership hoặc entitlement nào được tạo

  Scenario: Checkout confirmation và success không có ảnh giả
    Given F-015 CONFIRMATION và SUCCESS phụ thuộc commercial facts đã duyệt
    When Visual Batch B được đóng gói
    Then hai state là APPLICABLE với delivery status RENDER_BLOCKED
    And manifest không tham chiếu PNG cho hai state đó

  Scenario: Payment return chưa được xác minh vẫn là pending
    Given người lớn quay lại từ một bề mặt thanh toán
    And backend chưa có bằng chứng thanh toán đáng tin cậy
    When F-016 hiển thị
    Then màn hình không tuyên bố thanh toán thành công
    And người lớn được nhắc chưa cần thanh toán lại

  Scenario: Verified payment tách khỏi fulfillment và rights
    Given backend đã xác minh đúng PaymentIntent
    When F-016 hiển thị SUCCESS
    Then màn hình xác nhận payment
    And màn hình nói rõ tiến trình giao sản phẩm được theo dõi riêng
    And payment success không được trình bày như quyền sử dụng đã được cấp trực tiếp

  Scenario: Payment unknown không gây áp lực retry
    Given kết quả payment đang unknown hoặc cần reconciliation
    When F-016 hiển thị ERROR_RECOVERABLE hoặc OFFLINE
    Then màn hình không hiển thị urgency scarcity hoặc CTA trả lại ngay
    And bước tiếp theo là kiểm tra trạng thái sau

  Scenario: Commerce Batch B không xuất hiện trong Child Play
    Given actor là ChildProfile hoặc đang ở Child Play
    When actor cố mở F-014 F-015 hoặc F-016
    Then backend từ chối commerce capability
    And không có paywall purchase CTA hoặc child commerce telemetry

  Scenario Outline: State áp dụng có evidence từ source xác định
    Given screen <screen> có state <state> được đánh dấu APPLICABLE và renderable
    When renderer chạy ở viewport 390x844 và 1440x1024
    Then mỗi PNG được tạo từ static prototype không phụ thuộc mạng
    And visible text cùng accessibility text vượt language gate
    And human visual approval vẫn là PENDING

    Examples:
      | screen | state                 |
      | F-014  | DEFAULT               |
      | F-014  | DESTRUCTIVE_CONFIRMATION |
      | F-015  | DEFAULT               |
      | F-015  | LARGE_TEXT            |
      | F-016  | SUCCESS               |
      | F-016  | ERROR_RECOVERABLE     |

  Scenario: Không có Refund UI trong Batch B
    Given no-voluntary-refund policy đã được Product Owner duyệt
    When Visual Batch B được review
    Then không có Refund eligibility request status hoặc queue screen
    And Order problem mandatory remedy và chargeback vẫn là controlled workflows riêng
