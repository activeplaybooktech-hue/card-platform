const fs = require('node:fs');
const path = require('node:path');

const repo = path.resolve(__dirname, '../..');
const states = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE',
  'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED',
  'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT',
];
const viewports = ['390x844', '360x800', '430x932', '1024x1366'];
const task = 'docs/requirements/02_ownership_entitlement/REMEDIATION_TASK_BRIEF.md';
const prototype = 'prototypes/ownership-entitlement/lib/main.dart';
const acceptance = 'tests/acceptance/02_ownership_entitlement/ui/UC-ENT-001_ownership_entitlement_visual.feature';
const reviewFile = 'docs/reviews/OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A_REVIEW.md';
const accessibilityFile = 'docs/reviews/OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A_ACCESSIBILITY.md';

const commonNarrowScope = 'Không có semantics độc lập trong phạm vi screen-state đã duyệt của Visual Batch A.';
const screens = [
  {
    id: 'F-018', name: 'Giới thiệu kích hoạt', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-ACT-001', 'BR-ACT-005', 'BR-ACT-007', 'BR-ENT-001'],
    decisions: ['OE-ODG-010'],
    moments: 'Activate Pack Intro',
    purpose: 'Giúp người lớn phân biệt mã kích hoạt riêng với mã nhận diện công khai trước khi bắt đầu.',
    primary: 'Quét mã riêng', secondary: 'Nhập mã bằng tay',
    composition: 'Hành trình ba bước với minh họa bộ thẻ; CTA được đặt sau giải thích về mã riêng.',
    risk: 'Quét nhầm Public Card ID hoặc nghĩ mã công khai cấp quyền sở hữu.',
    evidence: 'Giải thích mã riêng chỉ dùng một lần; nêu rõ mã trên từng thẻ không cấp quyền sở hữu.',
    rendered: {
      DEFAULT: ['Mở từ thư viện hoặc tờ hướng dẫn', 'Giới thiệu ba bước kích hoạt', 'Quét mã riêng', 'Có thể nhập tay hoặc quay lại', 'Chưa có quyền nào thay đổi'],
      OFFLINE: ['Thiết bị không có kết nối', 'Giải thích cần mạng để kiểm tra mã', 'Thử lại', 'Có thể quay lại', 'Không gửi lệnh ghi'],
      SESSION_EXPIRED: ['Phiên đăng nhập hết hạn', 'Yêu cầu đăng nhập lại trước khi kích hoạt', 'Đăng nhập lại', 'Quay lại', 'Không gửi hoặc giữ mã'],
      REDUCED_MOTION: ['Người dùng bật giảm chuyển động', 'Minh họa tĩnh và cùng nội dung DEFAULT', 'Quét mã riêng', 'Nhập mã bằng tay', 'Không đổi dữ liệu'],
      LARGE_TEXT: ['Cỡ chữ hệ thống tăng', 'Nội dung reflow thành một cột', 'Quét mã riêng', 'Nhập mã bằng tay', 'Không đổi dữ liệu'],
    },
  },
  {
    id: 'F-019', name: 'Quét mã kích hoạt riêng', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-ACT-003', 'BR-ACT-004', 'BR-ACT-007', 'BR-ENT-001'],
    decisions: ['OE-ODG-010'],
    moments: 'Scan Private Secret; Public Card ID Scanned',
    purpose: 'Đọc mã kích hoạt riêng bằng camera mà không lưu khung hình và chuyển Public Card ID sang hướng dẫn an toàn.',
    primary: 'Bật đèn', secondary: 'Nhập mã bằng tay',
    composition: 'Camera portal tối, scan frame lớn, điều khiển đèn và fallback nhập tay; state Public ID dùng thẻ so sánh hai loại mã.',
    risk: 'Lưu ảnh camera, lộ mã riêng hoặc hiểu nhầm Public Card ID là bằng chứng ownership.',
    evidence: 'Nêu rõ khung hình không được lưu; Public Card ID chỉ nhận diện thẻ và không tạo quyền.',
    rendered: {
      DEFAULT: ['Camera sẵn sàng', 'Khung quét và chỉ dẫn giữ mã ở giữa', 'Bật đèn', 'Nhập mã bằng tay', 'Chưa gửi secret'],
      ERROR_RECOVERABLE: ['Scanner nhận Public Card ID', 'So sánh mã trên thẻ với mã riêng trong đóng gói', 'Quét mã riêng', 'Nhập mã bằng tay', 'Không cấp quyền'],
      OFFLINE: ['Mất kết nối khi quét', 'Cho biết chưa thể kiểm tra mã', 'Thử lại khi có mạng', 'Nhập mã sau', 'Không claim offline'],
      PERMISSION_REQUIRED: ['Camera chưa được cho phép', 'Preview mục đích và quyền từ chối', 'Tiếp tục với camera', 'Nhập mã bằng tay', 'Chưa mở camera'],
      PERMISSION_DENIED: ['Quyền camera bị từ chối', 'Giải thích cách dùng nhập tay hoặc mở cài đặt', 'Nhập mã bằng tay', 'Mở cài đặt', 'Không chặn đường thay thế'],
      SESSION_EXPIRED: ['Phiên hết hạn trước khi quét', 'Yêu cầu đăng nhập lại', 'Đăng nhập lại', 'Quay lại', 'Không lưu frame hoặc secret'],
      REDUCED_MOTION: ['Giảm chuyển động được bật', 'Scan line đứng yên, vẫn có framing cues', 'Bật đèn', 'Nhập mã bằng tay', 'Không đổi dữ liệu'],
      LARGE_TEXT: ['Cỡ chữ tăng', 'Camera portal co hợp lý, hướng dẫn reflow', 'Bật đèn', 'Nhập mã bằng tay', 'Không đổi dữ liệu'],
    },
  },
  {
    id: 'F-020', name: 'Nhập và xác minh mã riêng', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-ACT-003', 'BR-ACT-004', 'BR-ACT-009', 'BR-ACT-010', 'BR-ACT-014', 'BR-ACT-015'],
    decisions: ['OE-ODG-005', 'OE-ODG-010', 'OE-ODG-011'],
    moments: 'Manual Secret Entry; Verifying; Invalid Secret',
    purpose: 'Cho phép nhập mã thủ công, xác minh an toàn và phục hồi lỗi mà không echo hoặc lưu mã thật trong bằng chứng.',
    primary: 'Kiểm tra mã', secondary: 'Quét bằng camera',
    composition: 'Form-first cho nhập mã; verifying chuyển sang progress rail ba bước; lỗi dùng notice card có recovery cụ thể.',
    risk: 'Secret xuất hiện trong log/screenshot, retry tạo claim trùng hoặc lỗi mơ hồ khiến nhập liên tục.',
    evidence: 'Fixture chỉ dùng dấu chấm; progress nói rõ chưa có quyền nào thay đổi; retry dựa vào idempotency phía server.',
    rendered: {
      DEFAULT: ['Người dùng chọn nhập tay', 'Trường mã được che và helper chỉ cách tìm mã', 'Kiểm tra mã', 'Quét bằng camera', 'Chưa gửi khi chưa xác nhận'],
      LOADING: ['Đã gửi yêu cầu kiểm tra', 'Progress rail nhận mã, kiểm tra, chờ kết quả', 'Đang kiểm tra…', 'Quay lại', 'Rời màn hình không hủy yêu cầu; chưa công bố quyền trước kết quả đã commit'],
      ERROR_RECOVERABLE: ['Mã không hợp lệ', 'Nêu mã chưa đúng và cách kiểm tra lại', 'Nhập lại mã', 'Quét bằng camera', 'Không có quyền thay đổi'],
      ERROR_BLOCKING: ['Server chặn tiếp tục hoặc audit thất bại', 'Nêu chưa thể hoàn tất và đường thoát an toàn', 'Quay lại', 'Nhận trợ giúp nếu áp dụng', 'Rollback toàn bộ'],
      OFFLINE: ['Mất mạng trước hoặc trong kiểm tra', 'Nêu kết quả chưa xác định và command có thể đã được ghi nhận', 'Kiểm tra lại kết quả', 'Quay lại', 'Không tuyên bố quyền chưa đổi; retry giữ cùng intent/idempotency'],
      SESSION_EXPIRED: ['Phiên hết hạn', 'Yêu cầu đăng nhập lại, không giữ secret', 'Đăng nhập lại', 'Quay lại', 'Không gửi lại tự động'],
      REDUCED_MOTION: ['Giảm chuyển động được bật', 'Progress dùng trạng thái tĩnh và text', 'Kiểm tra mã', 'Quay lại', 'Giữ cùng transaction semantics'],
      LARGE_TEXT: ['Cỡ chữ tăng', 'Form và progress reflow, không che CTA', 'Kiểm tra mã', 'Quét bằng camera', 'Không đổi dữ liệu'],
    },
  },
  {
    id: 'F-021', name: 'Xác nhận claim', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-ACT-008', 'BR-ACT-009', 'BR-ACT-014'],
    decisions: ['OE-ODG-003', 'OE-ODG-011'],
    moments: 'Claim Confirmation; Claiming; Pack Recalled',
    purpose: 'Cho người lớn kiểm tra đúng bộ thẻ và xác nhận một lần trước transaction; chặn rõ pack đã thu hồi.',
    primary: 'Xác nhận kích hoạt', secondary: 'Quay lại',
    composition: 'Receipt-style confirmation và progress rail cho nhánh bình thường; safety notice coral riêng cho pack thu hồi.',
    risk: 'Kích hoạt nhầm bộ thẻ, tưởng quyền gia đình tự đổi hoặc tiếp tục với pack đã thu hồi.',
    evidence: 'Nêu rõ bộ thẻ sẽ được thêm vào tài khoản người lớn; quyền dùng trong gia đình không tự thay đổi; nhánh thu hồi không consume credential.',
    rendered: {
      DEFAULT: ['Mã đã được xác minh cho bộ thẻ đủ điều kiện', 'Tóm tắt bộ thẻ, tài khoản nhận quyền và điều chưa thay đổi', 'Xác nhận kích hoạt', 'Quay lại', 'Chưa consume credential trước xác nhận'],
      LOADING: ['Đang tải tóm tắt đã xác minh', 'Skeleton giữ chỗ, chưa công bố dữ liệu hoặc cho xác nhận', 'Đang tải…', 'Quay lại', 'Không mutation'],
      ERROR_BLOCKING: ['Pack được xác định recalled', 'Thông báo chặn và lý do an toàn ở mức được phép', 'Xem hướng dẫn hỗ trợ', 'Quay lại', 'Không consume credential hoặc tạo quyền'],
      SESSION_EXPIRED: ['Đăng nhập đã hết hiệu lực trước xác nhận', 'Ẩn tóm tắt và yêu cầu đăng nhập lại', 'Đăng nhập lại', 'Quay lại', 'Không giữ hoặc gửi lại secret'],
      CONFIRMATION: ['Người lớn chủ động xác nhận', 'Tóm tắt một lần nữa quyền sẽ thêm và quyền gia đình không tự đổi', 'Xác nhận kích hoạt', 'Quay lại', 'Chỉ gửi command sau xác nhận'],
      REDUCED_MOTION: ['Giảm chuyển động được bật', 'Cùng safety notice, minh họa tĩnh', 'Xem hướng dẫn hỗ trợ', 'Quay lại', 'Không đổi dữ liệu'],
      LARGE_TEXT: ['Cỡ chữ tăng', 'Safety notice reflow một cột', 'Xem hướng dẫn hỗ trợ', 'Quay lại', 'Không đổi dữ liệu'],
    },
  },
  {
    id: 'F-022', name: 'Kết quả kích hoạt', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-ACT-010', 'BR-ACT-012', 'BR-OWN-008'],
    decisions: ['OD-014', 'OE-ODG-001', 'OE-ODG-003'],
    moments: 'Activation Success; Already Claimed by Self',
    purpose: 'Hiển thị outcome kích hoạt ổn định, phân biệt success mới với already-self và không tạo quyền dùng gia đình ngầm.',
    primary: 'Mở thư viện', secondary: 'Xong',
    composition: 'Receipt card hai dòng giải thích “đã ghi nhận trước đó” và “quyền dùng trong gia đình”; restrained delight, không pháo hoa.',
    risk: 'Tạo duplicate ownership, gộp Household thành owner hoặc khiến người dùng tưởng cả gia đình tự nhận quyền.',
    evidence: 'Success thêm bộ thẻ vào tài khoản người lớn; already-self không tạo quyền mới; cả hai không tự đổi quyền dùng trong gia đình.',
    rendered: {
      SUCCESS: ['Activation committed atomically', 'Receipt xác nhận bộ thẻ đã thêm vào tài khoản và quyền gia đình chưa tự đổi', 'Mở thư viện', 'Xong', 'Một OwnershipRight; không duplicate hoặc silent grant'],
      READ_ONLY: ['Server trả already-self ổn định', 'Receipt giải thích đã có trong tài khoản', 'Mở thư viện', 'Xong', 'Không tạo ownership/grant mới'],
      REDUCED_MOTION: ['Giảm chuyển động được bật cho kết quả already-self', 'Receipt tĩnh giải thích đã có trong tài khoản', 'Mở thư viện', 'Xong', 'Không tạo ownership/grant mới'],
      LARGE_TEXT: ['Cỡ chữ tăng cho kết quả already-self', 'Receipt reflow giải thích đã có trong tài khoản', 'Mở thư viện', 'Xong', 'Không tạo ownership/grant mới'],
    },
  },
  {
    id: 'F-023', name: 'Kích hoạt cần hỗ trợ', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-ACT-013', 'BR-ACT-016', 'BR-ENT-014'],
    decisions: ['OE-ODG-007'],
    moments: 'Claimed by Other; Claim Dispute',
    purpose: 'Thông báo claimed-by-other không đổ lỗi, cho phép mở yêu cầu xác minh riêng tư và không tự override quyền.',
    primary: 'Yêu cầu hỗ trợ', secondary: 'Quay lại',
    composition: 'Privacy-support composition với claimant visual đã mask; intake card tối giản, progress và receipt không hứa kết quả.',
    risk: 'Lộ danh tính người đã claim, gợi ý đổ lỗi hoặc hứa support sẽ chuyển quyền.',
    evidence: 'Không hiển thị tên, Household, device, order hay thời điểm claim; support chỉ xác minh, không direct grant.',
    rendered: {
      DEFAULT: ['Người lớn chọn yêu cầu xác minh', 'Chỉ xin loại bằng chứng tối thiểu và không hiển thị claimant', 'Gửi yêu cầu xác minh', 'Quay lại', 'Không tự chuyển hoặc grant quyền'],
      LOADING: ['Yêu cầu đang được gửi', 'Progress tĩnh, không gửi lại bằng chứng trùng', 'Đang gửi…', 'Quay lại', 'Không công bố kết quả hoặc đổi quyền'],
      ERROR_BLOCKING: ['Credential đã claim bởi account khác', 'Thông báo trung tính và privacy-safe', 'Yêu cầu hỗ trợ', 'Quay lại', 'Không tiết lộ hoặc thay đổi quyền'],
      SUCCESS: ['Yêu cầu xác minh đã được ghi nhận', 'Receipt có mã vụ việc và bước tiếp theo, không hứa ownership transfer', 'Xem yêu cầu', 'Về thư viện', 'Không có quyền nào tự thay đổi'],
      SESSION_EXPIRED: ['Phiên hết hạn trước khi mở hỗ trợ', 'Yêu cầu đăng nhập lại', 'Đăng nhập lại', 'Quay lại', 'Không gửi dispute evidence'],
      REDUCED_MOTION: ['Giảm chuyển động được bật', 'Claimant visual và support card tĩnh', 'Yêu cầu hỗ trợ', 'Quay lại', 'Không đổi dữ liệu'],
      LARGE_TEXT: ['Cỡ chữ tăng', 'Privacy notice reflow và CTA không bị che', 'Yêu cầu hỗ trợ', 'Quay lại', 'Không đổi dữ liệu'],
    },
  },
  {
    id: 'F-025', name: 'Chi tiết quyền và nguồn truy cập', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-OWN-001', 'BR-OWN-004', 'BR-GRANT-001', 'BR-ENT-010', 'BR-ENT-013'],
    decisions: ['OD-014', 'OE-ODG-003', 'OE-ODG-006', 'OE-ODG-008', 'OE-ODG-009'],
    decisionStatus: 'APPROVED bởi Product Owner; consumer v1 không mở rộng sang B2B/school. Co-admin, transfer và offline behavior dùng quyết định đã ký ngày 2026-07-21.',
    moments: 'Ownership Detail; Access Source Detail',
    purpose: 'Tách OwnershipRight khỏi HouseholdAccessGrant và giải thích nguồn Effective Entitlement trong chi tiết pack.',
    primary: 'Mở nội dung', secondary: 'Quản lý quyền dùng',
    composition: 'Provenance compass, ownership card, household access rail và source-specific stack; read-only view chuyển sang access-first và ẩn owner identity.',
    risk: 'Gộp ownership với Household, làm membership thành ownership hoặc che nguồn quyền còn hiệu lực.',
    evidence: 'Adult PersonAccount ownership được trình bày riêng với HouseholdAccessGrant; source-specific merge giữ từng nguồn giải thích được và safety deny đúng phạm vi.',
    rendered: {
      DEFAULT: ['Mở chi tiết quyền từ thư viện', 'Ownership card, household access rail và từng nguồn quyền được giải thích riêng', 'Mở nội dung', 'Quản lý quyền dùng', 'Chỉ đọc projection; không mutation'],
      LOADING: ['Đang tải projection đã authorize', 'Skeleton giữ cấu trúc ownership/access nhưng chưa công bố dữ liệu', 'Đang tải…', 'Quay lại', 'Không mutation'],
      ERROR_RECOVERABLE: ['Một hoặc nhiều nguồn chưa đồng bộ', 'Giữ thông tin đã xác minh và nói rõ có thể thử lại', 'Thử lại', 'Quay lại', 'Không xóa nguồn quyền'],
      ERROR_BLOCKING: ['Authorization hoặc version không đủ để giải thích quyền', 'Ẩn chi tiết nhạy cảm, nêu chưa thể mở và không có quyền nào thay đổi', 'Về thư viện', 'Mở trợ giúp', 'Deny view bị ảnh hưởng; không mutation'],
      OFFLINE: ['Mất mạng nhưng có projection đã lưu', 'Banner thông tin đã lưu; ownership và nguồn quyền chỉ đọc', 'Xem nội dung đã tải', 'Thử kết nối lại', 'Không grant hoặc revoke offline'],
      SESSION_EXPIRED: ['Phiên adult hết hạn', 'Ẩn toàn bộ ownership/source projection và yêu cầu đăng nhập lại', 'Đăng nhập lại', 'Về thư viện', 'Không mutation'],
      READ_ONLY: ['Adult member mở pack được chia sẻ', 'Access-first view; không hiện owner identity, payment hoặc proof', 'Mở nội dung', 'Quay lại', 'Không mutation'],
      REDUCED_MOTION: ['Giảm chuyển động được bật', 'Composition tĩnh, không phụ thuộc animation để giải thích quyền', 'Mở nội dung', 'Quản lý quyền dùng', 'Không mutation'],
      LARGE_TEXT: ['Cỡ chữ tăng', 'Ownership/access/source stack reflow, không cắt CTA hoặc nội dung', 'Mở nội dung', 'Quản lý quyền dùng', 'Không mutation'],
    },
  },
  {
    id: 'F-045', name: 'Trung tâm quyền của bạn', actor: 'ADULT_AUTHENTICATED', feature: 'ENT-001',
    rules: ['BR-OWN-001', 'BR-OWN-002', 'BR-OWN-004', 'BR-GRANT-002', 'BR-ENT-010'],
    decisions: ['OD-014', 'OE-ODG-003', 'OE-ODG-009'],
    moments: 'Ownership Center',
    purpose: 'Cho người lớn xem ownership và access theo hai lớp riêng; không biến Household thành owner.',
    primary: 'Mở chi tiết', secondary: 'Về thư viện',
    composition: 'Dashboard có hai tab “Quyền sở hữu/Quyền sử dụng”, summary cards, source labels, skeleton, empty và error panels.',
    risk: 'Danh sách trộn tài sản đã sở hữu với quyền dùng được chia sẻ hoặc subscription.',
    evidence: 'Hai tab và source wording giữ ownership/access riêng; loading/error không công bố dữ liệu chưa xác minh.',
    rendered: {
      DEFAULT: ['Mở trung tâm quyền', 'Hai tab tách bộ thẻ thuộc tài khoản với quyền đang được chia sẻ hoặc theo gói', 'Mở chi tiết', 'Về thư viện', 'Chỉ đọc; không mutation'],
      LOADING: ['Mở trung tâm quyền', 'Skeleton ba dòng dưới hai tab riêng', 'Đang tải…', 'Quay lại', 'Chưa công bố dữ liệu'],
      EMPTY: ['Không có bộ thẻ thuộc tài khoản hoặc quyền dùng trong tab hiện tại', 'Giải thích rõ tab đang xem và không suy ra mất quyền ở tab kia', 'Khám phá thư viện', 'Đổi tab', 'Không mutation'],
      ERROR_RECOVERABLE: ['Một nguồn quyền tạm chưa sẵn sàng', 'Giữ các mục đã xác minh và cho thử lại phần còn thiếu', 'Thử lại', 'Về thư viện', 'Không xóa source hợp lệ'],
      ERROR_BLOCKING: ['Không thể resolve nguồn quyền', 'Nêu chưa có quyền nào bị thay đổi', 'Thử lại', 'Về thư viện', 'Không dùng cache không xác minh'],
      OFFLINE: ['Không có kết nối nhưng có thông tin đã lưu còn hạn', 'Hiển thị chỉ đọc với thời điểm kiểm tra gần nhất', 'Xem nội dung đã tải', 'Thử kết nối lại', 'Không quản lý quyền khi offline'],
      PERMISSION_DENIED: ['Caller không được xem tài nguyên', 'Ẩn resource và nêu không thể mở thông tin này', 'Về thư viện', 'Đăng nhập lại', 'Không xác nhận resource cross-account'],
      SESSION_EXPIRED: ['Phiên hết hạn khi mở dashboard', 'Yêu cầu đăng nhập lại', 'Đăng nhập lại', 'Về thư viện', 'Không lộ nguồn cross-account'],
      READ_ONLY: ['Thành viên người lớn xem quyền được chia sẻ', 'Tab quyền sử dụng chỉ hiện nguồn an toàn, ẩn owner, payment và proof', 'Mở nội dung', 'Về thư viện', 'Không có điều khiển quản lý'],
      REDUCED_MOTION: ['Giảm chuyển động được bật', 'Dashboard tĩnh với cùng phân tách hai tab', 'Mở chi tiết', 'Về thư viện', 'Không đổi dữ liệu'],
      LARGE_TEXT: ['Cỡ chữ tăng', 'Cards và tabs reflow một cột, không cắt nguồn hoặc CTA', 'Mở chi tiết', 'Về thư viện', 'Không đổi dữ liệu'],
    },
  },
];

const totalRenderedStateCount = screens.reduce(
  (total, screen) => total + Object.keys(screen.rendered).length,
  0,
);
const totalPngCount = totalRenderedStateCount * viewports.length;

function write(relative, content) {
  const target = path.join(repo, relative);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, content.replace(/\r\n/g, '\n'), 'utf8');
}

function csvCell(value) {
  return `"${String(value ?? '').replace(/"/g, '""')}"`;
}

function csvLine(values) {
  return values.map(csvCell).join(',');
}

function parseCsv(text) {
  const rows = [];
  let row = [], field = '', quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') { field += '"'; i += 1; }
      else if (char === '"') quoted = false;
      else field += char;
    } else if (char === '"') quoted = true;
    else if (char === ',') { row.push(field); field = ''; }
    else if (char === '\n') { row.push(field.replace(/\r$/, '')); rows.push(row); row = []; field = ''; }
    else field += char;
  }
  if (field.length || row.length) { row.push(field); rows.push(row); }
  return rows.filter(candidate => candidate.some(value => value !== ''));
}

function stateRecord(screen, state) {
  if (screen.rendered[state]) {
    return { applicability: 'APPLICABLE', reason: screen.rendered[state][1], delivery: 'REVIEW_PENDING' };
  }
  if (screen.blocked?.[state]) {
    return { applicability: 'APPLICABLE', reason: screen.blocked[state], delivery: 'RENDER_BLOCKED' };
  }
  return { applicability: 'NOT APPLICABLE', reason: commonNarrowScope, delivery: 'NOT_APPLICABLE' };
}

function renderPaths(screenId, state) {
  return viewports.map(viewport => `design/screens/ownership-entitlement/${screenId}/${screenId}__${state}__${viewport}__v1.png`);
}

function errorRowsFor(screen) {
  if (screen.id === 'F-025' || screen.id === 'F-045') {
    return `| OWNERSHIP_NOT_FOUND | Không có OwnershipRight trong caller scope | ERROR_BLOCKING hoặc READ_ONLY khi một nguồn dùng khác còn hợp lệ | Không tìm thấy quyền sở hữu trong tài khoản này | Quay lại; vẫn đánh giá nguồn dùng độc lập | Không xác nhận resource ngoài scope |
| ENTITLEMENT_NOT_FOUND | Không có source nào cho resource đã authorize | ERROR_BLOCKING | Chưa tìm thấy quyền dùng cho nội dung này | Về thư viện hoặc mở trợ giúp | Ghi category tối thiểu |
| ENTITLEMENT_SOURCE_UNAVAILABLE | Một source chưa đồng bộ hoặc tạm unavailable | ERROR_RECOVERABLE | Một vài thông tin chưa sẵn sàng | Thử lại; không xóa source khác | Correlation; không raw provider data |
| HOUSEHOLD_ACCESS_DENIED | Membership, Household hoặc ChildProfile scope không hợp lệ | ERROR_BLOCKING | Bạn chưa thể xem quyền dùng này | Quay lại; không tiết lộ owner hoặc Household khác | Audit denial theo policy |
| SERVICE_PERMISSION_DENIED | Backend từ chối actor/resource | ERROR_BLOCKING | Bạn chưa thể mở thông tin này | Về thư viện hoặc đăng nhập lại khi áp dụng | Không xác nhận resource existence |`;
  }
  return `| PUBLIC_CARD_ID_NOT_ACTIVATION_SECRET | Public ID đi vào activation | ERROR_RECOVERABLE | Đây là mã nhận diện thẻ; hãy dùng mã riêng | Quét/nhập mã riêng | Không tạo quyền |
| ACTIVATION_SECRET_INVALID | Secret không hợp lệ | ERROR_RECOVERABLE | Mã kích hoạt chưa đúng | Nhập lại hoặc quét | Không log secret |
| PACK_RECALLED | Pack/batch recalled | ERROR_BLOCKING | Bộ thẻ hiện không thể kích hoạt | Hướng dẫn hỗ trợ | Audit safety denial |
| ACTIVATION_SECRET_ALREADY_CLAIMED | Claimed bởi account khác | ERROR_BLOCKING | Không tiết lộ claimant; có đường hỗ trợ | Yêu cầu hỗ trợ | Audit privacy-safe |
| AUDIT_WRITE_FAILED | Mandatory audit không commit | ERROR_BLOCKING | Chưa thể hoàn tất; không có quyền nào thay đổi | Thử lại an toàn | Rollback toàn bộ |`;
}

function manifestFor(screen) {
  const stateEntries = {};
  const traceability = [];
  for (const state of states) {
    const record = stateRecord(screen, state);
    const rendered = record.delivery === 'REVIEW_PENDING';
    const applicable = record.applicability === 'APPLICABLE';
    const renders = rendered ? renderPaths(screen.id, state) : [];
    const prototypeRefs = rendered ? [`${prototype}#${screen.id}-${state}`] : [];
    stateEntries[state] = {
      applicability: record.applicability,
      reason: record.reason,
      delivery_status: record.delivery,
      viewports: rendered ? viewports : [],
      prototype_refs: prototypeRefs,
      render_files: renders,
      acceptance_test_refs: [acceptance],
      codex_task_refs: [task],
    };
    traceability.push({
      use_case_id: 'UC-ENT-001',
      business_rule_id: screen.rules.join(';'),
      screen_id: screen.id,
      state_id: state,
      prototype_source: rendered ? prototypeRefs[0] : applicable ? '[RENDER BLOCKED]' : '[NOT APPLICABLE]',
      screenshot: rendered ? renders.join(';') : applicable ? '[RENDER BLOCKED]' : '[NOT APPLICABLE]',
      acceptance_test: acceptance,
      codex_task: task,
      status: rendered ? 'READY_FOR_REVIEW' : applicable ? 'BLOCKED' : 'NOT_APPLICABLE',
    });
  }
  const blockers = [...new Set([
    'Human visual approval remains PENDING.',
    ...Object.values(screen.blocked || {}),
  ])];
  return {
    screen_id: screen.id,
    screen_id_authority: 'CANONICAL_APPROVED',
    name: screen.name,
    module: 'MOD-ENT',
    actor: screen.actor,
    feature_ids: [screen.feature],
    use_case_ids: ['UC-ENT-001'],
    business_rule_ids: screen.rules,
    plane: 'PARENT',
    layer: 'TRUST',
    source: {
      requirement_file: `docs/requirements/02_ownership_entitlement/screens/${screen.id}.md`,
      prototype_source: prototype,
      render_method: 'FLUTTER_GOLDEN',
    },
    token_version: '1.0.0',
    brand_assets: ['design/brand/active-playbook-mark.png'],
    logo_variant: 'MARK',
    states: stateEntries,
    emotional_trust_design: {
      desired_emotional_state: 'Bình tĩnh, hiểu đúng nguồn quyền và biết bước tiếp theo.',
      primary_perceived_risk: screen.risk,
      trust_evidence: screen.evidence,
      cognitive_load_budget: 'Tối đa ba nhóm thông tin, một CTA chính và một hành động phụ nổi bật.',
      autonomy: 'Có thể quay lại, dừng hoặc chọn đường thay thế mà không bị gây áp lực.',
      competence: 'Copy nói rõ điều xảy ra, bước tiếp theo và điều chưa thay đổi.',
      relatedness: 'Ngôn ngữ tiếng Việt bình tĩnh, không đổ lỗi người dùng hoặc claimant khác.',
      delight_moment: screen.id === 'F-022' ? 'Restrained delight bằng dấu xác nhận và khoảng thở; không pháo hoa.' : 'Chỉ dùng điểm nhấn nhỏ để định hướng, không lấn Trust Layer.',
      ethical_conversion: 'Không giá, upsell, scarcity, urgency hoặc dark pattern.',
      child_safety: 'Luồng Parent/Adult; ChildProfile không phải security principal; không commerce hướng tới trẻ.',
      exit_feeling: 'Biết chắc quyền đã hoặc chưa thay đổi và có đường thoát an toàn.',
    },
    traceability,
    review_evidence: {
      accessibility: { applicability: 'APPLICABLE', reason: 'Mobile screen cần kiểm tra contrast, touch target, large text, reduced motion và semantics.', status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [accessibilityFile] },
      trust: { applicability: 'APPLICABLE', reason: 'Ownership và entitlement thuộc Trust Layer.', status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [reviewFile] },
      child_safety: { applicability: 'APPLICABLE', reason: 'Phải xác nhận ChildProfile không trở thành principal và không có commerce hướng tới trẻ.', status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [reviewFile] },
      ethical_conversion: { applicability: 'APPLICABLE', reason: 'Phải xác nhận không có dark pattern, upsell hoặc claim chưa được duyệt.', status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [reviewFile] },
    },
    human_visual_approval: { approval_authority: 'HUMAN_ONLY', status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [], approved_baseline_files: [] },
    owner_decisions: screen.decisions,
    blockers,
    status: Object.keys(screen.blocked || {}).length ? 'DRAFT' : 'PENDING_HUMAN_REVIEW',
  };
}

function requirementFor(screen) {
  const rows = states.map(state => {
    const record = stateRecord(screen, state);
    if (record.delivery === 'REVIEW_PENDING') {
      const detail = screen.rendered[state];
      const pngs = renderPaths(screen.id, state).map(file => `[PNG](../../../../${file})`).join(' · ');
      return `| ${state} | APPLICABLE | ${record.reason} | ${detail[0]} | ${detail[1]} | ${detail[2]} | ${detail[3]} | ${detail[4]} | \`${prototype}#${screen.id}-${state}\` | ${pngs} |`;
    }
    if (record.delivery === 'RENDER_BLOCKED') {
      return `| ${state} | APPLICABLE | ${record.reason} | Owner-decision/scope gate | Không render nội dung chưa được duyệt | Không áp dụng | Thoát an toàn | Không thay đổi dữ liệu | \`RENDER_BLOCKED\` | \`RENDER_BLOCKED\` |`;
    }
    return `| ${state} | NOT APPLICABLE | ${record.reason} | — | — | — | — | Không thay đổi dữ liệu | — | — |`;
  }).join('\n');

  const evidenceRows = [];
  const embeds = [];
  for (const state of Object.keys(screen.rendered)) {
    for (const viewport of viewports) {
      const file = `design/screens/ownership-entitlement/${screen.id}/${screen.id}__${state}__${viewport}__v1.png`;
      evidenceRows.push(`| ${screen.id}/${state} | ${viewport} | Tài liệu này | \`${prototype}\` | FLUTTER_GOLDEN | [PNG](../../../../${file}) | 1.0.0 | \`active-playbook-mark.png\` | [manifest](../../../../design/screens/ownership-entitlement/${screen.id}/screen-manifest.json) | PENDING_HUMAN_REVIEW |`);
    }
    embeds.push(`### ${screen.id} / ${state} / 390x844\n\n![${screen.name} — ${state}](../../../../design/screens/ownership-entitlement/${screen.id}/${screen.id}__${state}__390x844__v1.png)`);
  }
  if (embeds.length === 0) embeds.push('Không có ảnh được render: mọi state data-bearing trong phạm vi màn hình này đang `RENDER_BLOCKED` bởi Owner Decision; không tạo mockup giả.');

  const blockerText = Object.entries(screen.blocked || {}).map(([state, reason]) => `- [OWNER DECISION REQUIRED] ${state}: ${reason}`).join('\n') || '- Human visual approval chưa được thực hiện.';
  const dataRows = screen.id === 'F-019'
    ? '| Camera frame | READ transient | Không persist | Device camera | Không có transaction | Không cache | Không lưu mặc định |\n| Activation secret | WRITE command-only | Giá trị nhập/quét; không echo | Core API candidate 1.2 | Atomic claim khi submit | Không cache | Không log hoặc đưa vào screenshot |'
    : '| Ownership/access projection hoặc command intent | READ/WRITE theo state | Chỉ field tối thiểu đã authorize | Core API candidate 1.2 | Mutation phải atomic/idempotent/audited | Không giả định write offline | Không lộ claimant/secret/child data |';

  return `# ${screen.id} — ${screen.name}

## 1. SCREEN ID VÀ METADATA

- Screen ID: \`${screen.id}\`
- Screen name: ${screen.name}
- Screen ID authority: \`CANONICAL_APPROVED\`
- Feature ID: \`${screen.feature}\`
- Use Case ID: \`UC-ENT-001\`
- Module: \`MOD-ENT\`
- Plane: \`PARENT\`
- Layer: \`TRUST\`
- Status: \`REQUIREMENT_BASELINE_APPROVED; VISUAL_PENDING_HUMAN_REVIEW\`
- Requirement owner: Product Owner / Entitlement Owner
- Human visual reviewer: \`UNASSIGNED\`
- Token version: \`1.0.0\`
- Brand asset version: \`PROVISIONAL_RASTER_MASTERS\`
- Screen manifest: \`design/screens/ownership-entitlement/${screen.id}/screen-manifest.json\`
- Owner Decisions: ${screen.decisions.join('; ')}
- Decision status: ${screen.decisionStatus || 'Các quyết định P0 liên quan đã APPROVED hoặc PROVISIONAL_PRODUCT_OWNER_SIGNED ngày 2026-07-21.'}
- Flow moments: ${screen.moments}
- Blockers:
${blockerText}

## 2. SCREEN PURPOSE

- Mục tiêu nghiệp vụ: ${screen.purpose}
- Mục tiêu người dùng: Hiểu ngay điều đang xảy ra, việc cần làm và quyền đã hay chưa thay đổi.
- Ngoài phạm vi: Giá, transfer/gift không thuộc P0 screen, voluntary refund, production runtime, migration, RLS và mọi hành vi ngoài quyết định đã ký.
- Kết quả đo được: Người dùng chọn đúng CTA; không dùng Public Card ID để claim; không lộ secret hoặc claimant khác.

## 3. ACTOR

- Actor chính: \`${screen.actor}\`.
- Actor phụ: Core entitlement service được allowlist; Support chỉ ở phạm vi được nêu.
- Trạng thái xác thực: Adult authenticated; recent-auth được server quyết định khi command nhạy cảm.
- Household/role scope: Household chỉ là target của HouseholdAccessGrant, không phải owner mặc định.
- Parent gate: Toàn bộ luồng nằm trong Parent/Adult context.
- Actor không được phép: ChildProfile, R-AGENT và client không được grant/approve/publish entitlement.

## 4. ENTRY POINT

| Entry point | Trigger | Điều kiện | Source screen/state | Deep link/route |
|---|---|---|---|---|
| Ownership/Activation flow | Người lớn chọn tác vụ phù hợp | Lần đăng nhập người lớn hợp lệ; tài nguyên thuộc phạm vi được phép | Catalogue mapping | Route ứng dụng sẽ map vào contract candidate 1.2 |

## 5. EXIT POINT

- Success exit: Chỉ sang state/screen có outcome đã được server xác nhận.
- Cancel/back exit: Quay lại screen trước hoặc thư viện.
- Safe stop: Dừng mà không tự retry command hoặc giữ secret.
- Session-expiry exit: Đăng nhập lại; không gửi lại command tự động.
- Blocking-error exit: Hỗ trợ hoặc thư viện theo error mapping.
- Dữ liệu phải bảo toàn khi thoát: Chỉ idempotency/correlation phía server; không bảo toàn plaintext secret.

## 6. PRIMARY CTA

- Label tiếng Việt: **${screen.primary}**.
- Mục tiêu: Thực hiện đúng bước duy nhất của composition hiện tại.
- Điều kiện enable/disable: Dựa trên input/state; authorization cuối cùng tại backend.
- Backend command hoặc navigation: Navigation trong trạng thái thông tin; command map vào versioned contract candidate 1.2 và vẫn cần runtime implementation.
- Idempotency/correlation: Mọi POST command phải có idempotency và correlation ID; client không tự tạo business outcome.
- Phản hồi: Copy nêu điều xảy ra, bước tiếp theo và tác động đến quyền.

### User-facing language gate

- Audience: Người lớn dùng Family App; tiếng Việt đời thường.
- Thuật ngữ cần giải thích: “mã kích hoạt riêng” được đặt đối chiếu với “mã nhận diện trên thẻ”.
- Cách gọi đã chọn: “quyền của bạn”, “không có kết nối mạng”, “đăng nhập lại”, “yêu cầu hỗ trợ”.
- Visible text: PASS automated source scan; không có ID hoặc thuật ngữ vận hành trên UI.
- Accessibility text: PASS source inventory; human assistive-technology review còn PENDING.
- Copy gate: Mọi state P0 áp dụng đã có microcopy đời thường và visual evidence; không hiển thị ID hoặc thuật ngữ vận hành.

## 7. SECONDARY ACTIONS

| Action | Actor/permission | Điều kiện | Kết quả | Có thể hủy/quay lại? |
|---|---|---|---|---|
| ${screen.secondary} | Adult authenticated | State cho phép | Điều hướng an toàn; không đổi ownership | Có |
| Trợ giúp | Adult authenticated | Error/support applicable | Mở hướng dẫn hoặc intake được duyệt; không direct grant | Có |

## 8. BACKEND AUTHORIZATION

- Enforcement point: Core API/service boundary, không dựa vào control visibility.
- Permission: Actor/resource allowlist, own-scope, recent-auth purpose do server quyết định.
- Resource scope: PersonAccount ownership riêng với HouseholdAccessGrant/effective scope.
- Ownership/entitlement check: Deny by default khi source, scope hoặc version không xác định.
- Recent-auth/step-up: Server áp dụng purpose/TTL mapping đã ký theo action; client không tự khẳng định kết quả.
- Denial behavior: Privacy-safe; không xác nhận tài nguyên hoặc claimant ngoài scope.
- Audit: Mọi mutation ownership/grant phải commit cùng ledger, audit, outbox và idempotency outcome.

## 9. DATA READ/WRITE

| Data/entity | READ/WRITE | Fields tối thiểu | Source/API | Transaction boundary | Offline/cache | Privacy/retention |
|---|---|---|---|---|---|---|
${dataRows}

- Prototype dùng fixture xác định, không có production data hoặc secret thật.
- Camera frame không được lưu mặc định.

## 10. BUSINESS RULES

| Business Rule ID | Nội dung áp dụng | Cách thể hiện trên UI | State liên quan | Owner Decision |
|---|---|---|---|---|
${screen.rules.map(rule => `| ${rule} | Theo Business_Rules.csv | Copy và composition không gộp ownership/access, không tạo claim giả | Các state áp dụng | ${screen.decisions.join('; ')} |`).join('\n')}

## 11. ERROR MAPPING

| Error | Trigger | State | Microcopy | Recovery | Audit |
|---|---|---|---|---|---|
${errorRowsFor(screen)}

## 12. TELEMETRY

| Event | Trigger | Thuộc tính cho phép | Dữ liệu bị cấm | Correlation | Signal |
|---|---|---|---|---|---|
| Screen outcome | Enter/exit/error | screen/state category, result category | Secret, camera frame, claimant PII, raw child data | Correlation ID | success/failure/abandon |

- Analytics consent theo baseline; không tự tạo consent behavior.
- Không ghi secret, raw child data, camera frame hoặc PII không cần thiết.

## 13. RESPONSIVE RULES

- Primary: \`390×844\`; compact: \`360×800\`; large phone: \`430×932\`; tablet: \`1024×1366\`.
- Tablet dùng content rail tối đa khoảng 720 px, không kéo giãn CTA toàn canvas.
- Mobile margin 20 px; scroll/reflow thay cho cắt nội dung; keyboard không che CTA/form.
- Portrait là bằng chứng hiện tại; landscape chưa thuộc scope.
- LARGE_TEXT reflow; touch target tối thiểu 44×44, ưu tiên 48×48.

## 14. COMPONENT INVENTORY

| Component | Vai trò | Token/source | States | Accessibility | Dependency |
|---|---|---|---|---|---|
| Header + canonical mark | Nhận diện và back/help | brand mark + canvas.surface | Tất cả render | Clear target/label | Local asset |
| ${screen.composition} | Composition phân biệt flow | Active Playbook tokens 1.0.0 | Theo state | Text không nằm trong CustomPainter | Fixture xác định |
| Primary action | Một CTA chính | brand.navy, radius.button | Actionable states | 48 px | Authorization server-side |
| Assurance/error card | Nêu tác động thật | teal/coral + text/icon | Trust/error | Không chỉ dùng màu | Error/BR mapping |

### Brand application

- Logo: \`design/brand/active-playbook-mark.png\`; giữ tỷ lệ, nền trắng/sáng, không recolor/shadow/crop.
- Color distribution: navy làm hành động chính, teal làm định hướng, coral chỉ cảnh báo.
- AP Opening Shape: đường cong mảnh trong illustration; không thay logo.
- Font: BA renderer dùng Segoe UI system fallback vì binary Be Vietnam Pro chưa có trong repo; production typography asset cần được cung cấp trước implementation.

## 15. STATE MATRIX

| State ID | Applicability | Lý do | Trigger | Nội dung/feedback | Primary action | Recovery/exit | Auth/data effect | Prototype | Screenshot |
|---|---|---|---|---|---|---|---|---|---|
${rows}

## EMOTIONAL AND TRUST DESIGN

### Desired emotional state

Bình tĩnh, hiểu nguồn quyền và biết mình đang ở bước nào.

### Primary perceived risk

${screen.risk}

### Trust evidence

${screen.evidence}

### Cognitive-load budget

Tối đa ba nhóm thông tin; một CTA chính; một hành động phụ nổi bật.

### Autonomy

Có thể quay lại, dừng, nhập tay hoặc mở hỗ trợ mà không bị gây áp lực.

### Competence

Mỗi state nói rõ điều xảy ra, việc tiếp theo và quyền đã/chưa đổi.

### Relatedness

Copy tiếng Việt bình tĩnh; không đổ lỗi hoặc phán đoán claimant khác.

### Delight moment

Trust-first. Success chỉ dùng restrained delight; không pháo hoa hoặc upsell hướng tới trẻ.

### Ethical conversion

Không giá, urgency, scarcity, review/badge giả, subscription upsell hoặc dark pattern.

### Child safety

Parent/Adult flow; ChildProfile không phải Auth User/security principal; không commerce, autoplay, score hoặc pressure hướng tới trẻ.

### Exit feeling

Người dùng biết chắc quyền nào chưa đổi và đường tiếp theo an toàn.

## 17. VISUAL DESIGN EVIDENCE

Source là Flutter golden harness cô lập, không phải production code. Theo yêu cầu task, không có static HTML.

| Screen/State | Viewport | Requirement | Prototype source | Render method | PNG render | Token | Logo | Manifest | Visual status |
|---|---|---|---|---|---|---|---|---|---|
${evidenceRows.join('\n') || '| — | — | Tài liệu này | RENDER_BLOCKED | FLUTTER_GOLDEN | RENDER_BLOCKED | 1.0.0 | canonical mark | manifest | DRAFT |'}

${embeds.join('\n\n')}

## 18. ACCESSIBILITY ACCEPTANCE

- [x] Bốn viewport đã render cho mỗi state có evidence.
- [x] Touch targets thiết kế tối thiểu 44 px; CTA 48 px.
- [x] Không dùng màu làm tín hiệu duy nhất; có icon và text.
- [x] LARGE_TEXT/REDUCED_MOTION render khi semantics đã được duyệt.
- [x] Copy gate tự động không phát hiện thuật ngữ vận hành trên bề mặt người dùng.
- [ ] Screen-reader, switch/keyboard và contrast cần human/device review: PENDING.
- Review chi tiết: \`${accessibilityFile}\`.

## 19. HUMAN VISUAL APPROVAL

- Approval authority: \`HUMAN_ONLY\`
- Status: \`PENDING\`
- Human reviewer: \`UNASSIGNED\`
- Reviewed at: —
- Approved baseline files: Không có; PNG hiện tại là review candidates, không phải golden baseline đã duyệt.

## 20. TRACEABILITY

Chuỗi: \`UC-ENT-001 → ${screen.rules.join(';')} → ${screen.id} → State → Flutter harness → PNG cho mọi state áp dụng → ${acceptance} → ${task} → PENDING human approval\`.

Chi tiết 15 state nằm trong manifest và \`docs/traceability/Screen_Visual_Traceability.csv\`.

### Screen-level acceptance

\`\`\`gherkin
Scenario: Màn hình giải thích outcome mà không thay đổi quyền ngoài contract
  Given một người lớn đã xác thực vào đúng state được phép
  When màn hình hiển thị outcome từ service đã authorize
  Then người dùng hiểu điều xảy ra, bước tiếp theo và điều chưa thay đổi
  And không có secret, claimant khác hoặc quyền chưa commit bị công bố
\`\`\`

### Definition of Ready

- [x] Use Case, Business Rules, errors và Owner Decisions đã ánh xạ.
- [x] Đủ 15 state cùng applicability/lý do.
- [x] Mọi state P0 áp dụng có behavior đã ký và fail closed khi chưa xác minh được dữ liệu.
- [x] Prototype source, render method và reviewer gate được xác định.

### Definition of Done

- [x] Requirement, source, manifest, PNG hiện có và traceability được tạo.
- [x] Mọi state P0 APPLICABLE đã được render ở bốn viewport.
- [x] Automated layout, copy, contrast và manifest validation hoàn tất.
- [ ] Human/device accessibility review hoàn tất.
- [ ] Human reviewer phê duyệt visual baseline.
`;
}

function buildStateMatrix() {
  const header = ['screen_id', 'screen_name', 'flow_moments', 'state_id', 'applicability', 'rationale', 'delivery_status', 'prototype_source', 'render_files', 'owner_decisions', 'human_visual_approval'];
  const lines = [csvLine(header)];
  for (const screen of screens) for (const state of states) {
    const record = stateRecord(screen, state);
    lines.push(csvLine([
      screen.id, screen.name, screen.moments, state, record.applicability, record.reason, record.delivery,
      record.delivery === 'REVIEW_PENDING' ? `${prototype}#${screen.id}-${state}` : record.delivery,
      record.delivery === 'REVIEW_PENDING' ? renderPaths(screen.id, state).join(';') : record.delivery,
      screen.decisions.join(';'), 'PENDING',
    ]));
  }
  write('docs/requirements/02_ownership_entitlement/Visual_Batch_A_State_Matrix.csv', `${lines.join('\n')}\n`);
}

function buildGallery() {
  const momentRows = screens.map(screen => `| ${screen.moments} | ${screen.id} | ${screen.composition} | ${Object.keys(screen.rendered).join('; ') || 'RENDER_BLOCKED'} |`).join('\n');
  const images = screens.flatMap(screen => Object.keys(screen.rendered).slice(0, 2).map(state => `### ${screen.id} — ${screen.name} — ${state}\n\n![${screen.id} ${state}](../../../design/screens/ownership-entitlement/${screen.id}/${screen.id}__${state}__390x844__v1.png)`)).join('\n\n');
  write('docs/design/galleries/OWNERSHIP_ENTITLEMENT_SCREEN_GALLERY.md', `# Ownership & Entitlement — Visual Batch A Gallery

Status: **PENDING HUMAN VISUAL APPROVAL**. Đây là review candidates render từ Flutter harness, không phải approved regression baseline.

## Flow architecture

| Flow moment | Canonical screen | Visual composition | Delivered states |
|---|---|---|---|
${momentRows}

## Visual evidence

${images}

## Render contract

- Source: \`${prototype}\`.
- Method: \`FLUTTER_GOLDEN\`; deterministic fixture; không network/production data/secret.
- Viewports: ${viewports.join(', ')}.
- Canonical logo: \`design/brand/active-playbook-mark.png\` trên nền trắng/sáng.
- ${totalPngCount} PNG review candidates; mọi state P0 áp dụng có đủ bốn viewport.
- Static HTML đã được loại khỏi deliverable theo yêu cầu trực tiếp của task.
`);
}

function buildReviews() {
  write(reviewFile, `# Ownership & Entitlement — Visual Batch A Review

## Kết luận

Rendered review candidates đạt hướng **modern mobile / Trust Layer** và cố ý dùng composition khác nhau theo flow. Trạng thái tổng thể vẫn **PENDING HUMAN VISUAL APPROVAL**; Codex không approve.

## Evidence

- 8 canonical screens; 14 flow moments; 15-state inventory cho từng screen.
- ${totalRenderedStateCount} screen-state scenarios × 4 viewport = **${totalPngCount} PNG** render từ Flutter harness.
- Mỗi PNG được render bằng một artboard/process riêng để không mất header, logo hoặc control do dùng chung canvas.
- Không có static HTML; visual harness không sửa production app, migration hoặc RLS. OpenAPI 1.2 là versioned candidate riêng.
- Không dùng production data, secret thật, claimant identity, giá hoặc security badge.

## Layout correction audit — 2026-07-19

| Phát hiện | Sửa tại nguồn | Kết quả evidence |
|---|---|---|
| \`F-020/LARGE_TEXT/360×800\` có dải chẩn đoán đỏ-vàng do title region thiếu chiều cao | Tăng vùng title và co illustration theo chiều rộng container | PASS — không còn \`RenderFlex overflow\`, không cắt chữ |
| \`F-019/PERMISSION_REQUIRED\` và \`PERMISSION_DENIED\` có sheet che một phần hướng dẫn scanner | Ẩn instruction phía sau khi permission sheet hiện | PASS — thông điệp và hai đường tiếp tục đều đọc trọn vẹn |
| Illustration của Manual Entry/Pack Recalled áp sát cột title | Thêm khoảng cách chữ–hình và scale compact theo container | PASS — tách lớp rõ tại 360×800 và LARGE_TEXT |
| Full coral border làm error card giống vạch lỗi kỹ thuật | Chuyển nền/viền sang neutral hoặc amber; giữ icon và copy làm tín hiệu | PASS — trạng thái vẫn rõ, không phụ thuộc riêng vào màu |
| Multi-artboard renderer đôi lúc bỏ header/logo | Chuyển sang deterministic single-artboard rendering | PASS — đủ header/control/logo trên review candidates |

Visual audit kiểm tra đủ ${totalPngCount} PNG: không phát hiện pure debug-red pixel, nội dung chạm đáy canvas, logo bị thiếu hoặc control Trợ giúp bị mất. Nền gradient chạm mép viewport là background chủ ý, không phải lỗi spacing.

## Composition review

| Flow | Composition | Kết quả |
|---|---|---|
| Activation Intro | Illustrated three-step journey | PASS — không giống form/scanner/error layout |
| Scan Private Secret | Dark camera portal | PASS — camera task nổi bật, manual fallback rõ |
| Public Card ID | Two-code education cards | PASS — giải thích, không cấp quyền |
| Camera Permission | Just-in-time preview/sheet | PASS — có đường nhập tay |
| Manual Entry | Form-first | PASS — không secret fixture |
| Verifying | Progress rail | PASS — nói rõ chưa có quyền thay đổi |
| Pack Recalled | Safety notice | PASS — không hứa compensation |
| Already Self | Receipt | PASS — không duplicate, restrained delight |
| Claimed Other | Masked claimant + support card | PASS — không lộ danh tính/đổ lỗi |
| Ownership Detail / Access Source Detail | Ownership compass + provenance stack | PASS — ownership, household access và từng nguồn hiệu lực tách riêng; read-only ẩn owner identity |
| Ownership Center | Two-source dashboard, empty, cached read-only and error variants | PASS — ownership và access tách riêng ở mọi state áp dụng |

## Trust and ethics

- Một CTA chính; secondary action có hierarchy thấp hơn.
- Không dark pattern, urgency/scarcity, review/trust badge giả hoặc upsell hướng tới trẻ.
- Public Card ID không cấp ownership; private secret chỉ xuất hiện dưới dạng che.
- Claim khác account không hiển thị tên, Household, device, order hoặc thời điểm.
- Support chỉ dẫn quy trình; không direct grant/approve/publish entitlement.
- Activation Success xác nhận đúng một owned core đã commit và nói rõ quyền dùng trong gia đình không tự thay đổi.

## Pending human gates and observations

- Canonical Be Vietnam Pro binary chưa có trong repo; BA harness dùng Segoe UI fallback và cần kiểm tra lại khi production typography asset được cung cấp.
- Human visual reviewer chưa được chỉ định; trạng thái vẫn \`PENDING\`, không có approved baseline.

## Human gate

- Status: **PENDING**
- Reviewer: **UNASSIGNED**
- Approved baseline: **NONE**
`);

  write(accessibilityFile, `# Ownership & Entitlement — Visual Batch A Accessibility Review

Status: **AUTOMATED/STATIC REVIEW COMPLETE; HUMAN/DEVICE REVIEW PENDING**.

| Check | Result | Evidence/limitation |
|---|---|---|
| Four target viewports | PASS | 390×844, 360×800, 430×932, 1024×1366 |
| Large text | PASS | Dedicated LARGE_TEXT PNG cho mọi màn hình P0 |
| Visual overflow/clipping | PASS | ${totalPngCount} PNG render riêng từng artboard; không có \`RenderFlex overflow\`, debug stripe hoặc nội dung chạm đáy |
| Text/illustration separation | PASS | Compact illustration scale theo container; khoảng cách chữ–hình được khóa ở Manual Entry và Pack Recalled |
| Reduced motion | PASS where rendered | Static progress/scan cues, no meaning dependent on animation |
| Touch target | PASS by source | Header controls ≥44 px; CTA 48 px |
| Color-only meaning | PASS | Status cards combine icon, title and explanatory text |
| Visible copy language gate | PASS | No banned technical/operational term on user-facing copy |
| Contrast | PASS for canonical foreground/background pairs | Validator calculates WCAG ratios; human optical review pending |
| Screen-reader semantics | PENDING | Material controls + selected Semantics labels exist; VoiceOver/TalkBack run not performed |
| Focus/switch order | PENDING | Requires implementation/device interaction review |
| Keyboard occlusion | PENDING | Static golden verifies reflow, not real IME behavior |

No image conveys required text. Camera/illustration CustomPainter output is decorative or accompanied by visible text. No secret, child data or claimant identity appears in accessibility copy.
`);

  const checklist = [
    ['FUNCTIONAL', 'FR-01', 'PASS', 'Use Case/BR/error/decision mapped in 8 requirements'],
    ['STATE', 'ST-01', 'PASS', '120 rows; exactly 15 states per screen'],
    ['STATE', 'ST-02', 'PASS', 'Zero applicable P0 state is render-blocked'],
    ['BRAND', 'BR-01', 'PASS', 'Canonical raster mark composited unmodified on light header'],
    ['BRAND', 'BR-02', 'OBSERVATION', 'Be Vietnam Pro binary absent; Segoe UI BA fallback must be rechecked with production asset'],
    ['UX', 'UX-01', 'PASS', 'One dominant CTA; distinct compositions by flow'],
    ['UX', 'UX-02', 'PASS', 'Layout correction audit passed: no debug stripe, edge contact, missing logo/help or permission-sheet overlap'],
    ['TRUST', 'TR-01', 'PASS', 'Ownership/access separation maintained in copy and tabs'],
    ['TRUST', 'TR-02', 'PASS', 'No claimant identity or secret disclosed'],
    ['ETHICS', 'ET-01', 'PASS', 'No dark pattern, fake badge, scarcity, price or child upsell'],
    ['A11Y', 'AX-01', 'PASS', 'Large text/reduced motion evidence where semantics approved'],
    ['A11Y', 'AX-03', 'PASS', `${totalPngCount} single-artboard PNG have no RenderFlex overflow or bottom-edge content clipping`],
    ['A11Y', 'AX-02', 'PENDING_HUMAN', 'Assistive technology and focus order need device review'],
    ['EVIDENCE', 'EV-01', 'PASS', `${totalPngCount} PNG from FLUTTER_GOLDEN source`],
    ['EVIDENCE', 'EV-02', 'PASS', 'Single-artboard renderer preserves header controls and canonical logo in each PNG'],
    ['TRACE', 'TC-01', 'PASS', '120 screen visual trace rows generated'],
    ['APPROVAL', 'AP-01', 'PENDING_HUMAN', 'Reviewer UNASSIGNED; no approved baseline'],
  ];
  write('docs/reviews/OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A_REVIEW_CHECKLIST.csv', `${csvLine(['category', 'item_id', 'result', 'evidence_or_blocker'])}\n${checklist.map(csvLine).join('\n')}\n`);
}

function updateBacklog() {
  const relative = 'docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv';
  const rows = parseCsv(fs.readFileSync(path.join(repo, relative), 'utf8'));
  const header = rows[0];
  const kept = rows.slice(1).filter(row => !screens.some(screen => screen.id === row[0]));
  for (const screen of screens) {
    const stateSummary = states.map(state => `${state}=${stateRecord(screen, state).applicability}`).join(';');
    kept.push([
      screen.id, screen.name, 'PARENT / Trust Layer', 'MOD-ENT', screen.actor, screen.feature, 'UC-ENT-001', 'P0', stateSummary,
      `docs/requirements/02_ownership_entitlement/screens/${screen.id}.md`, prototype, 'FLUTTER_GOLDEN',
      `${Object.keys(screen.rendered).length * viewports.length} PNG across ${Object.keys(screen.rendered).length} rendered states; zero applicable state blocked`,
      'design/brand/active-playbook-mark.png', '1.0.0', 'Bình tĩnh, hiểu đúng nguồn quyền và bước tiếp theo.', screen.risk, screen.evidence,
      Object.keys(screen.blocked || {}).length ? 'DRAFT_WITH_OWNER_DECISION' : 'PENDING_HUMAN_REVIEW', screen.decisions.join(';'),
      [...new Set(['Human visual approval pending.', ...Object.values(screen.blocked || {})])].join(' '), task, '[PENDING HUMAN REVIEW]',
    ]);
  }
  write(relative, `${csvLine(header)}\n${kept.map(csvLine).join('\n')}\n`);
}

function updateScreenTraceability() {
  const relative = 'docs/traceability/Screen_Visual_Traceability.csv';
  const rows = parseCsv(fs.readFileSync(path.join(repo, relative), 'utf8'));
  const header = rows[0];
  const kept = rows.slice(1).filter(row => !screens.some(screen => screen.id === row[5]));
  let maxId = kept.reduce((max, row) => Math.max(max, Number((row[0] || '').replace('SVT-', '')) || 0), 0);
  for (const screen of screens) for (const state of states) {
    const record = stateRecord(screen, state);
    const rendered = record.delivery === 'REVIEW_PENDING';
    const applicable = record.applicability === 'APPLICABLE';
    maxId += 1;
    kept.push([
      `SVT-${String(maxId).padStart(4, '0')}`, 'CAP-06;CAP-07', screen.feature, 'UC-ENT-001', screen.rules.join(';'), screen.id, screen.name, state,
      record.applicability, record.reason, `docs/requirements/02_ownership_entitlement/screens/${screen.id}.md`,
      rendered ? `${prototype}#${screen.id}-${state}` : applicable ? '[RENDER BLOCKED]' : '[NOT APPLICABLE]',
      rendered ? 'FLUTTER_GOLDEN' : applicable ? 'RENDER_BLOCKED' : 'NOT_APPLICABLE',
      rendered ? renderPaths(screen.id, state).join(';') : applicable ? '[RENDER BLOCKED]' : '[NOT APPLICABLE]',
      `Screen Requirement acceptance for ${screen.id}/${state}`, acceptance, task,
      rendered ? 'PENDING_HUMAN_REVIEW' : applicable ? 'BLOCKED_OWNER_DECISION' : 'NOT_APPLICABLE', screen.decisions.join(';'),
      applicable && !rendered ? record.reason : 'Human visual approval remains pending.', '[PENDING HUMAN REVIEW]',
      `docs/design/galleries/OWNERSHIP_ENTITLEMENT_SCREEN_GALLERY.md;design/screens/ownership-entitlement/${screen.id}/screen-manifest.json`,
    ]);
  }
  write(relative, `${csvLine(header)}\n${kept.map(csvLine).join('\n')}\n`);
}

function updateOwnershipTraceability() {
  // Closure traceability is generated by sync-closure-baseline.cjs. Visual
  // synchronization must not restore pre-closure decision or contract gaps.
  return;
  const relative = 'docs/traceability/Ownership_Entitlement_Traceability.csv';
  const target = path.join(repo, relative);
  if (!fs.existsSync(target)) return;
  const rows = parseCsv(fs.readFileSync(target, 'utf8'));
  const header = rows[0];
  const visualIndex = header.indexOf('visual_status');
  const screenshotIndex = header.indexOf('screen_screenshot');
  const gherkinIndex = header.indexOf('gherkin_status');
  const implementationIndex = header.indexOf('implementation_status');
  const gapsIndex = header.indexOf('gaps');
  const actorsIndex = header.indexOf('actors');
  const businessRulesIndex = header.indexOf('business_rules');
  const sourceContractsIndex = header.indexOf('source_contracts');
  const capabilityIndex = header.indexOf('capability_id');
  const screenIdsIndex = header.indexOf('screen_ids');
  const ownerDecisionsIndex = header.indexOf('owner_decisions');
  for (const row of rows.slice(1)) {
    if (actorsIndex >= 0) row[actorsIndex] = row[actorsIndex].replace(/R-OWNER/g, 'ADULT_AUTHENTICATED');
    if (ownerDecisionsIndex >= 0) {
      row[ownerDecisionsIndex] = row[ownerDecisionsIndex]
        .split(';')
        .filter(decision => decision !== 'ODG-003')
        .join(';');
    }
    if ((row[0] || '').startsWith('TR-OE-P1-')) {
      if (gherkinIndex >= 0) row[gherkinIndex] = 'tests/acceptance/02_ownership_entitlement/UC-ENT-001_ownership_entitlement.feature';
      if (implementationIndex >= 0) row[implementationIndex] = 'DOCUMENTATION_REMEDIATION_AUTHORIZED;PRODUCTION_NOT_AUTHORIZED';
    }
    if (row[0] === 'TR-OE-P1-001') {
      if (visualIndex >= 0) row[visualIndex] = 'F025_RENDERED_PENDING_HUMAN_REVIEW;F045_PARTIAL';
      if (screenshotIndex >= 0) row[screenshotIndex] = 'F-025 36 PNG PENDING_HUMAN_REVIEW;F-045 PARTIAL';
      if (gapsIndex >= 0) row[gapsIndex] = 'Digital grant timing; retention/deletion; production API/event/data separation; canonical permission publication';
    }
    if (row[0] === 'TR-OE-P1-002') {
      if (visualIndex >= 0) row[visualIndex] = `${totalPngCount}_PNG_PENDING_HUMAN_REVIEW_WITH_BLOCKED_STATES`;
      if (screenshotIndex >= 0) row[screenshotIndex] = 'F-018..F-023 PARTIAL VISUAL BATCH A';
    }
    if (row[0] === 'TR-OE-P1-003') {
      if (actorsIndex >= 0) row[actorsIndex] = 'ADULT_AUTHENTICATED;R-COADMIN denied pending OE-ODG-008;R-CAREGIVER scoped read/use;ALLOWLISTED_ENTITLEMENT_SERVICE';
      if (visualIndex >= 0) row[visualIndex] = 'F-025_RENDERED_36_PNG_PENDING_HUMAN_REVIEW;F-045_PARTIAL';
      if (gapsIndex >= 0) row[gapsIndex] = 'Co-admin authority; recent-auth purpose; offline propagation; device/concurrency limits; production API/event/data model';
      if (screenIdsIndex >= 0) row[screenIdsIndex] = 'F-045;F-025';
    }
    if (row[0] === 'TR-OE-P1-004') {
      if (actorsIndex >= 0) row[actorsIndex] = 'ADULT_AUTHENTICATED;R-CAREGIVER scoped access';
      if (gapsIndex >= 0) row[gapsIndex] = 'Production OwnershipRight/HouseholdAccessGrant schemas and canonical command permissions remain unpublished';
    }
    if (row[0] === 'TR-OE-P1-005') {
      if (visualIndex >= 0) row[visualIndex] = 'PRIVACY_SAFE_VISUALS_PENDING_HUMAN_REVIEW';
      if (gapsIndex >= 0) row[gapsIndex] = 'Production log/APM redaction verification and dispute/support policy remain pending; BA negative/security Gherkin now exists';
    }
    if (row[0] === 'TR-OE-P1-006' && gapsIndex >= 0) {
      row[gapsIndex] = 'Production contract/code authorization, remaining policy decisions and human visual approval are still pending';
    }
    if (row[0] === 'TR-OE-P2-006' && businessRulesIndex >= 0) {
      row[businessRulesIndex] = 'BR-TRANSFER-001..011;BR-OWN-008..012';
    }
    if (row[0] === 'TR-OE-P2-007' && sourceContractsIndex >= 0) {
      row[sourceContractsIndex] = 'Phase 2 FRS; Business Rules; State Transitions; API/Event/Data/Permission matrices; Security_Privacy_Control_Matrix.csv; Effective_Entitlement_Merge_Matrix.csv';
    }
    if (row[0] === 'TR-OE-P2-007' && capabilityIndex >= 0) row[capabilityIndex] = 'CAP-06;CAP-08;CAP-11';
    if (row[0] === 'TR-OE-P2-009' && capabilityIndex >= 0) row[capabilityIndex] = 'CAP-06;CAP-07;CAP-13;CAP-17';
  }
  write(relative, `${csvLine(header)}\n${rows.slice(1).map(csvLine).join('\n')}\n`);
}

function updatePhaseDependencies() {
  const targets = [
    {
      relative: 'docs/requirements/02_ownership_entitlement/API_Gap_Matrix.csv',
      ids: new Set(['API-OE-001', 'API-OE-002', 'API-OE-003', 'API-OE-004', 'API-OE-005', 'API-OE-006', 'API-OE-007', 'API-OE-008', 'API-OE-009']),
    },
    {
      relative: 'docs/requirements/02_ownership_entitlement/Event_Matrix.csv',
      ids: new Set(['EV-OE-001', 'EV-OE-002', 'EV-OE-003', 'EV-OE-004', 'EV-OE-005', 'EV-OE-006']),
    },
  ];
  for (const target of targets) {
    const rows = parseCsv(fs.readFileSync(path.join(repo, target.relative), 'utf8'));
    const header = rows[0];
    const phaseIndex = header.indexOf('phase');
    if (phaseIndex < 0) throw new Error(`${target.relative} has no phase column`);
    for (const row of rows.slice(1)) {
      if (target.ids.has(row[0])) row[phaseIndex] = 'PHASE_1_AND_PHASE_2';
    }
    write(target.relative, `${csvLine(header)}\n${rows.slice(1).map(csvLine).join('\n')}\n`);
  }
}

for (const screen of screens) {
  write(`docs/requirements/02_ownership_entitlement/screens/${screen.id}.md`, requirementFor(screen));
  write(`design/screens/ownership-entitlement/${screen.id}/screen-manifest.json`, `${JSON.stringify(manifestFor(screen), null, 2)}\n`);
}
buildStateMatrix();
buildGallery();
buildReviews();
updateBacklog();
updateScreenTraceability();
updateOwnershipTraceability();
updatePhaseDependencies();
process.stdout.write(`Synced ${screens.length} requirements, manifests, 120 state rows and review evidence.\n`);
