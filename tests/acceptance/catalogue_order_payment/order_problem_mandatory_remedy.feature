@mandatory_remedy @UC-COM-001 @COP-SF-013
Feature: Báo vấn đề đơn hàng và biện pháp khắc phục bắt buộc

  Scenario: Báo vấn đề không thay đổi tiền hoặc quyền
    Given người lớn sở hữu Order của mình
    When người lớn báo một vấn đề hợp lệ
    Then tạo OrderProblemCase OPEN
    And Order payment fulfillment OwnershipRight và Entitlement giữ nguyên

  Scenario: Không có self-service voluntary refund command
    Given consumer v1 theo OD-012 đã được duyệt
    When client tìm hoặc gọi command hoàn tiền tự nguyện
    Then command không tồn tại hoặc trả COMMAND_NOT_AVAILABLE
    And người dùng được hướng tới luồng báo vấn đề nếu có sự cố thực tế

  Scenario: Mandatory remedy cần verified source
    Given Support đã triage OrderProblemCase
    But chưa có Commerce, Legal, recall hoặc reconciliation fact đáng tin
    When proposer cố tạo money/rights effect
    Then trả MANDATORY_REMEDY_SOURCE_UNVERIFIED
    And không áp dụng thay đổi

  Scenario: Người đề xuất không tự duyệt
    Given một adjustment đã được proposer P tạo từ verified case
    When P cố phê duyệt adjustment đó
    Then trả MANUAL_ADJUSTMENT_APPROVAL_REQUIRED
    And adjustment vẫn chưa được áp dụng

  Scenario: Verified mandatory correction được áp dụng append-only
    Given case đã VERIFIED và adjustment có exact approved effect
    And approver độc lập hợp lệ
    When allowlisted workflow áp dụng adjustment với audit sẵn sàng
    Then ghi MandatoryRemedyAdjustmentRecorded đúng một lần
    And chỉ gửi source-scoped effect sang MOD-ENT nếu cần
    And quyền từ nguồn không liên quan vẫn còn

  Scenario: Không dùng câu tuyệt đối phủ nhận mọi biện pháp khắc phục
    Given customer-facing terms đang được review
    When copy gate chạy
    Then câu khẳng định không trả tiền trong mọi trường hợp bị chặn
    And copy cuối cần Legal phê duyệt các ngoại lệ bắt buộc
