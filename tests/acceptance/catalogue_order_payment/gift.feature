@gift @UC-COM-001 @COP-SF-010
Feature: Gift order bảo vệ người nhận

  Scenario: Gift không tạo ChildProfile
    Given người mua chọn mua làm quà
    When người mua nhập thông tin liên hệ tối thiểu của người lớn nhận quà
    Then GiftOrderReference được tạo sau Order/payment theo workflow
    And không tạo ChildProfile hoặc auth account cho trẻ

  Scenario: Người mua không xem Household người nhận
    Given quà đã được gửi tới một người lớn khác
    When người mua xem trạng thái quà
    Then chỉ thấy trạng thái giao/claim an toàn
    And không thấy Household, ChildProfile, device hoặc play history của người nhận

  Scenario: Payment success không tự claim quà
    Given Gift Order đã có verified payment
    When gift fulfillment bắt đầu
    Then tạo invitation/claim reference
    And không tạo OwnershipRight cho người nhận cho đến verified claim/fulfillment theo MOD-ENT
