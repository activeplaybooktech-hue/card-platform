@dispute @UC-COM-001 @COP-SF-011
Feature: Chargeback là dispute có kiểm soát

  Scenario: Notification chưa xác minh không mở dispute
    Given một chargeback notification không có nguồn/chữ ký đáng tin
    When workflow nhận thông báo
    Then trả CHARGEBACK_SOURCE_UNVERIFIED
    And không suspend bất kỳ source nào

  Scenario: Chargeback chỉ ảnh hưởng source liên quan
    Given người lớn có hai owned sources độc lập
    And verified chargeback liên quan source thứ nhất
    When Dispute mở
    Then chỉ source thứ nhất và mutation xung đột có thể bị suspend theo rule
    And source thứ hai và dữ liệu người dùng vẫn được giữ nguyên

  Scenario: Outcome cần xác minh và phê duyệt độc lập
    Given Dispute đang UNDER_REVIEW
    When provider gửi outcome cuối
    Then outcome chưa được áp dụng cho đến khi nguồn được xác minh và approval guard đạt
    And mọi effect là append-only và source-scoped

  Scenario: Chargeback không phải self-service refund
    Given consumer v1 không có voluntary refund
    When người mua xem Order
    Then không có CTA dùng chargeback như cách hoàn tiền
    And dispute chỉ mở từ verified provider process hoặc support/legal route phù hợp
