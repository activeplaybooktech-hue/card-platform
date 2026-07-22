@fulfillment @UC-COM-001 @COP-SF-006 @COP-SF-008
Feature: Order và fulfillment độc lập

  Scenario: Verified payment tạo hai request cho combo
    Given Order PAID có digital line và physical line
    When fulfillment workflow xử lý OrderPaid
    Then tạo một Digital FulfillmentRequest và một Physical FulfillmentRequest idempotently
    And hai request có trạng thái độc lập

  Scenario: Digital hoàn tất trước physical
    Given combo Order có digital request COMPLETED và physical request PROCESSING
    When Order projection được cập nhật
    Then Order là PARTIALLY_FULFILLED
    And người mua thấy rõ nội dung số đã sẵn sàng còn hàng vật lý đang được giao

  Scenario: Verified fulfillment mới được gửi sang MOD-ENT
    Given Digital FulfillmentRequest đang PROCESSING
    When adapter gửi fact chưa xác minh
    Then không phát verified fulfillment source sang MOD-ENT
    When fact được xác minh và request chuyển COMPLETED
    Then phát một source fact/command idempotent cho MOD-ENT
    And Commerce không ghi OwnershipRight hoặc Entitlement trực tiếp

  Scenario: Stock unavailable sau payment giữ payment evidence
    Given Order đã PAID nhưng physical allocation thất bại
    When workflow ghi nhận STOCK_UNAVAILABLE
    Then verified payment và Order history vẫn tồn tại
    And tạo OrderProblemCase hoặc compensation-required path
    And không tự trả tiền hoặc thu hồi quyền

  Scenario: Fulfillment duplicate không provisioning hai lần
    Given fulfillment fact F đã được áp dụng
    When F được gửi lại
    Then trả lại outcome ổn định
    And không tạo event hoặc rights effect thứ hai
