@subscription @UC-COM-001 @COP-SF-009
Feature: Subscription billing và owned core

  Scenario: Renewal thành công dùng verified payment
    Given subscription source đến kỳ gia hạn
    When BillingAttempt có verified payment khớp exact tuple
    Then phát SubscriptionBillingSucceeded idempotently
    And subscription source được cập nhật qua MOD-ENT
    And không tạo OwnershipRight mới

  Scenario: Renewal thất bại không xóa owned core
    Given người lớn có owned digital core độc lập và subscription source
    When renewal payment thất bại
    Then subscription đi theo retry/past-due/grace policy được duyệt
    And owned digital core vẫn có hiệu lực

  Scenario: Hủy gia hạn không dùng dark pattern
    Given subscription đang ACTIVE
    When người lớn mở thao tác hủy
    Then nút hủy dễ tìm
    And giao diện nêu ngày hiệu lực khi dữ liệu đã được duyệt
    And nói rõ phần đã mua vẫn còn
    And không guilt, urgency hoặc bước cản trở giả

  Scenario: Không phát minh lịch retry hoặc proration
    Given Owner Decision về retry hoặc proration chưa được chốt
    When UI và API proposal được kiểm tra
    Then không có ngày, tỷ lệ hoặc amount production bị hard-code
    And hành động thay đổi plan bị đánh dấu blocked
