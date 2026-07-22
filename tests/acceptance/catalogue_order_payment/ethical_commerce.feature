@ethical_commerce @accessibility @UC-CAT-001 @UC-COM-001
Feature: Commerce bình tĩnh, minh bạch và không hướng tới trẻ

  Scenario: Child Play không hiển thị commerce
    Given ứng dụng đang ở Child Play Mode
    When nội dung số chưa thuộc quyền hiện tại
    Then không hiển thị giá, shop, premium banner, paywall hoặc CTA mua
    And không gửi telemetry commerce gắn với ChildProfile

  Scenario: Giá hôm nay và subscription được tách rõ
    Given một Offer subscription đã có dữ liệu thương mại được duyệt
    When người lớn xem Order Review
    Then số tiền phải trả hôm nay được trình bày rõ
    And chu kỳ, ngày gia hạn, auto-renewal, cách hủy và phần owned còn lại được trình bày riêng

  Scenario: Không preselect phương án đắt hơn
    Given có nhiều Offer hợp lệ
    When người lớn mở Offer selector
    Then không có phương án đắt nhất được chọn trước mà không có thông báo và lựa chọn chủ động
    And chỉ có một CTA chính

  Scenario Outline: Pattern gây áp lực bị chặn
    Given prototype commerce đang được copy review
    When prototype chứa <pattern>
    Then ethical-conversion review thất bại
    And screenshot không đủ điều kiện human visual review

    Examples:
      | pattern |
      | fake urgency |
      | fake scarcity |
      | fake review |
      | fake trust badge |
      | hidden cancellation |
      | guilt message |

  Scenario: Payment Pending giải thích không gây hoảng sợ
    Given payment chưa có verified terminal fact
    When người lớn mở Payment Pending
    Then thông báo nói đang kiểm tra điều gì
    And nói rõ chưa cần thanh toán lại
    And cung cấp hành động kiểm tra trạng thái

  Scenario: Payment Success không upsell ngay
    Given backend đã xác minh payment
    When người lớn mở Payment Success
    Then hiển thị amount, items và bước fulfillment tiếp theo
    And không hiển thị upsell ngay lập tức
