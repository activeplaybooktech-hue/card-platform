@commerce @UC-COM-001 @COP-SF-003 @COP-SF-004
Feature: Cart và server-authoritative Quote

  Scenario: Cart không tạo ownership
    Given một người lớn có Cart trống
    When người lớn thêm một Offer hợp lệ
    Then Cart có line item và version mới
    And không có OwnershipRight, Entitlement, PaymentIntent hoặc FulfillmentRequest được tạo
    And Cart không tuyên bố giữ stock

  Scenario: Server tạo Quote và bỏ qua amount phía client
    Given Cart có một Offer hợp lệ
    When client gửi yêu cầu Quote kèm amount đã bị sửa
    Then server tính lại line amount, discount, tax status, shipping và total từ nguồn đã phát hành
    And Quote chứa version và expiry
    And amount phía client không trở thành nguồn sự thật

  Scenario: Quote hết hạn không được dùng để tạo Order
    Given Quote đã EXPIRED
    When người lớn bắt đầu Checkout bằng Quote đó
    Then hệ thống trả PRICE_QUOTE_EXPIRED
    And tạo Quote mới chỉ khi người lớn yêu cầu
    And người lớn phải xem và xác nhận thay đổi trước khi tạo Order

  Scenario: Promotion không kết hợp không tự chọn thay người dùng
    Given Cart có hai Promotion không được kết hợp
    When server đánh giá Quote
    Then hệ thống trả PROMOTION_NOT_COMBINABLE và các lựa chọn hợp lệ
    And không tự giữ phương án đắt hơn hoặc tự áp một mã không được chọn

  Scenario: Duplicate Cart command có kết quả ổn định
    Given một add-line command đã hoàn tất với idempotency key K
    When cùng K và cùng payload được gửi lại
    Then server trả cùng Cart outcome
    And không tạo line thứ hai

  Scenario: Cùng idempotency key với payload khác bị từ chối
    Given một Cart command đã dùng idempotency key K
    When K được dùng lại với Product hoặc quantity khác
    Then server trả conflict
    And Cart giữ nguyên kết quả đầu tiên
