@visual @batch_c @UC-COM-001
Feature: Visual Batch C cho Order Subscription và Order Problem

  Scenario: Chi tiết Order tách bốn sự thật
    Given F-017 hiển thị một Order của người lớn
    Then payment digital fulfillment physical fulfillment và rights có trạng thái riêng
    And verified payment không được trình bày như verified fulfillment hoặc quyền đã được cấp

  Scenario: Báo vấn đề từ Order không thay đổi hệ thống
    Given người lớn mở F-017
    When người lớn chọn báo vấn đề đơn hàng
    Then màn xác nhận nói rõ báo cáo chỉ mở yêu cầu kiểm tra
    And payment fulfillment ownership và entitlement chưa thay đổi

  Scenario: Order Problem là provisional chứ không phải canonical mới
    Given SCREEN-COP-ORDER-PROBLEM và SCREEN-COP-ORDER-PROBLEM-STATUS có visual evidence
    Then manifest giữ authority PROVISIONAL_PENDING_ODG_009
    And evidence không được hiểu là phê duyệt Screen ID canonical

  Scenario: Optional evidence không chặn báo cáo
    Given người lớn không cấp quyền truy cập tệp
    When mở PERMISSION_DENIED của Order Problem
    Then người lớn vẫn có thể tiếp tục bằng mô tả
    And không có dữ liệu thanh toán thô hoặc dữ liệu trẻ em được yêu cầu

  Scenario: Case creation là inert
    Given người lớn xác nhận một báo cáo hợp lệ
    When trạng thái SUCCESS được hiển thị
    Then copy nói vấn đề đã được ghi nhận
    And không hứa kết quả thời hạn thay đổi tiền hoặc thay đổi quyền

  Scenario: Mandatory Remedy cần verified source và independent approval
    Given Order Problem Status đang kiểm tra căn cứ
    Then copy giải thích chỉ căn cứ đã xác minh và ảnh hưởng chính xác mới được xem xét
    And người có thẩm quyền khác phải xác nhận trước khi áp dụng
    And Support hoặc người đề xuất không có direct effect control

  Scenario: Exact Mandatory Remedy outcome fail closed
    Given exact effect và Legal wording chưa được Owner phê duyệt
    Then SCREEN-COP-ORDER-PROBLEM-STATUS SUCCESS là RENDER_BLOCKED
    And không có PNG cho state đó

  Scenario: Owned core còn lại khi subscription không hoạt động
    Given F-047 ở trạng thái EMPTY hoặc READ_ONLY
    Then phần nội dung đã mua vẫn được trình bày là giữ riêng
    And renewal price retry date proration và cancellation effect không bị bịa

  Scenario: Subscription decisions bị khóa không có ảnh giả
    Given renewal timing và cancellation effect chưa được quyết định
    Then F-047 CONFIRMATION và DESTRUCTIVE_CONFIRMATION là RENDER_BLOCKED
    And không có PNG cho hai state đó

  Scenario: Không có refund flow trong Batch C
    Given Visual Batch C đã thay legacy Refund branch
    Then không có Refund Eligibility Refund Request Refund Status Refund Queue hoặc Refund Review screen
    And không có refund CTA entity state event hoặc direct entitlement mutation

  Scenario: Render evidence xuất phát từ runnable source
    Given 49 state có thể render trên bốn screen Batch C
    When Chrome headless render hai viewport cho mỗi state
    Then có đúng 98 PNG qua user-facing language gate
    And human visual approval vẫn PENDING
