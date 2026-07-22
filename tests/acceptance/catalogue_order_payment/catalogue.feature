@catalogue @UC-CAT-001 @COP-SF-001 @COP-SF-002
Feature: Catalogue và quyền lợi sản phẩm
  Người lớn cần hiểu rõ phần số, phần vật lý và quyền theo gói trước khi mua.

  Scenario: Khách xem danh mục đa chủ đề mà không cần tài khoản
    Given có nhiều ProductVersion đã phát hành cho các độ tuổi và chủ đề khác nhau
    When khách mở danh mục và lọc theo độ tuổi, chủ đề và loại sản phẩm
    Then chỉ các phiên bản đang phát hành và phù hợp kênh được hiển thị
    And không có dữ liệu quyền sở hữu riêng tư hoặc dữ liệu trẻ

  Scenario: Chi tiết combo tách phần thuộc sở hữu và phần theo gói
    Given một Product combo đã phát hành có phần vật lý, owned digital core và quyền theo subscription
    When người lớn mở chi tiết Product
    Then giao diện tách rõ những gì giao tận nơi, những gì thuộc về người mua và những gì chỉ có khi gói còn hiệu lực
    And không ngụ ý payment hoặc fulfillment đã xảy ra

  Scenario: Badge đã sở hữu chỉ là dữ liệu tham khảo của đúng người lớn
    Given người lớn A đã đăng nhập và có một OwnershipRight phù hợp
    When A mở Product tương ứng
    Then A thấy trạng thái đã có từ projection được phân quyền
    And trạng thái đó không tự thêm sản phẩm vào Cart hoặc tạo quyền mới
    And người lớn B không thể yêu cầu badge của A bằng cách đổi account hoặc Household ID

  Scenario: Product hết bán không thể được đưa vào Quote
    Given ProductVersion đã RETIRED
    When khách mở liên kết cũ
    Then hệ thống cho biết sản phẩm không còn được bán
    And không hiển thị CTA mua
    And lịch sử Order cũ vẫn không bị thay đổi

  Scenario: Catalogue không hard-code một chủ đề mẫu
    Given các fixture chứa nhiều chủ đề và nhiều Product type
    When người lớn lọc và mở từng nhóm
    Then kết quả dựa trên metadata đã phát hành
    And không có logic đặc biệt cho một con vật hoặc hành động cụ thể

  Scenario: Không phát minh giá khi quyết định công bố giá chưa được duyệt
    Given quyết định về mức công bố giá công khai vẫn chưa được chốt
    When khách mở Catalogue hoặc Product Detail
    Then giao diện không tạo một số tiền giả
    And CTA mua bị chặn ở bước cần giá được xác nhận
