@payment @security @UC-COM-001 @COP-SF-007
Feature: Webhook verification, replay và ordering

  Scenario: Webhook chữ ký không hợp lệ bị từ chối
    Given webhook body có signature hoặc timestamp không hợp lệ
    When provider adapter xác minh receipt
    Then receipt chuyển REJECTED
    And không tạo PaymentSucceeded, OrderPaid hoặc FulfillmentRequest
    And security audit chỉ chứa hash và reason category an toàn

  Scenario: Duplicate webhook không tạo side effect lần hai
    Given provider_event_id E đã được xử lý thành công
    When E được gửi lại với cùng nội dung
    Then server trả acknowledgement idempotent
    And receipt được nhận diện duplicate
    And không tạo charge, fulfillment hoặc provisioning thứ hai

  Scenario: Event cũ đến sau success không làm lùi trạng thái
    Given PaymentAttempt đã SUCCEEDED từ verified event mới
    When event PENDING cũ hơn đến sau
    Then event được ghi nhận theo ordering evidence
    And PaymentAttempt vẫn SUCCEEDED
    And Order vẫn PAID hoặc ở fulfillment state mạnh hơn

  Scenario: Webhook đúng chữ ký nhưng sai currency bị chặn
    Given webhook signature hợp lệ
    But currency không khớp PaymentIntent
    When workflow chuẩn hóa fact
    Then receipt có thể VERIFIED nhưng không được áp dụng thành payment success
    And tạo reconciliation mismatch
    And không fulfillment

  Scenario: Provider-named path không chứng minh provider đã được chọn
    Given OpenAPI 1.1 có path mang tên một provider
    When BA đánh giá contract target
    Then path đó được ghi là compatibility baseline
    And domain proposal vẫn provider-neutral
    And production provider vẫn cần Owner Decision
