import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

const _canvas = Color(0xFFF4F7FB);
const _warm = Color(0xFFFFF9F3);
const _surface = Color(0xFFFFFFFF);
const _ink = Color(0xFF081A36);
const _soft = Color(0xFF52637B);
const _border = Color(0xFFDDE5F0);
const _night = Color(0xFF06142D);
const _navy = Color(0xFF01235E);
const _teal = Color(0xFF01AAA6);
const _coral = Color(0xFFFD5149);
const _blue = Color(0xFF018BFD);

ui.Image? batchABrandLogo;

void setBatchABrandLogo(ui.Image image) {
  batchABrandLogo = image;
}

enum StageKind {
  activation,
  scan,
  manual,
  processing,
  recalled,
  already,
  claimed,
  loading,
  blocked,
}

enum PanelKind {
  steps,
  scanHint,
  form,
  progress,
  message,
  permission,
  skeleton,
}

enum Tone { neutral, info, warning, blocking, success }

class SurfaceSpec {
  const SurfaceSpec({
    required this.eyebrow,
    required this.title,
    required this.lead,
    required this.stage,
    required this.panel,
    required this.primary,
    this.secondary,
    this.assurance,
    this.panelTitle,
    this.panelBody,
    this.items = const [],
    this.tone = Tone.neutral,
    this.primaryDisabled = false,
  });

  final String eyebrow;
  final String title;
  final String lead;
  final StageKind stage;
  final PanelKind panel;
  final String primary;
  final String? secondary;
  final String? assurance;
  final String? panelTitle;
  final String? panelBody;
  final List<String> items;
  final Tone tone;
  final bool primaryDisabled;
}

class RenderScenario {
  const RenderScenario(
    this.screenId,
    this.stateId,
    this.surfaceId, {
    this.largeText = false,
    this.reducedMotion = false,
  });

  final String screenId;
  final String stateId;
  final String surfaceId;
  final bool largeText;
  final bool reducedMotion;
}

const batchAScenarios = <RenderScenario>[
  RenderScenario('F-018', 'DEFAULT', 'activate-intro'),
  RenderScenario('F-018', 'OFFLINE', 'offline-intro'),
  RenderScenario('F-018', 'SESSION_EXPIRED', 'signin-intro'),
  RenderScenario(
    'F-018',
    'REDUCED_MOTION',
    'activate-intro',
    reducedMotion: true,
  ),
  RenderScenario('F-018', 'LARGE_TEXT', 'activate-intro', largeText: true),
  RenderScenario('F-019', 'DEFAULT', 'scan-secret'),
  RenderScenario('F-019', 'ERROR_RECOVERABLE', 'public-id'),
  RenderScenario('F-019', 'OFFLINE', 'offline-scan'),
  RenderScenario('F-019', 'PERMISSION_REQUIRED', 'camera-needed'),
  RenderScenario('F-019', 'PERMISSION_DENIED', 'camera-denied'),
  RenderScenario('F-019', 'SESSION_EXPIRED', 'signin-scan'),
  RenderScenario('F-019', 'REDUCED_MOTION', 'scan-secret', reducedMotion: true),
  RenderScenario('F-019', 'LARGE_TEXT', 'scan-secret', largeText: true),
  RenderScenario('F-020', 'DEFAULT', 'manual-secret'),
  RenderScenario('F-020', 'LOADING', 'verifying'),
  RenderScenario('F-020', 'ERROR_RECOVERABLE', 'invalid-secret'),
  RenderScenario('F-020', 'ERROR_BLOCKING', 'try-later'),
  RenderScenario('F-020', 'OFFLINE', 'offline-manual'),
  RenderScenario('F-020', 'SESSION_EXPIRED', 'signin-manual'),
  RenderScenario(
    'F-020',
    'REDUCED_MOTION',
    'manual-secret',
    reducedMotion: true,
  ),
  RenderScenario('F-020', 'LARGE_TEXT', 'manual-secret', largeText: true),
  RenderScenario('F-021', 'DEFAULT', 'claim-confirm'),
  RenderScenario('F-021', 'LOADING', 'claim-summary-loading'),
  RenderScenario('F-021', 'ERROR_BLOCKING', 'pack-recalled'),
  RenderScenario('F-021', 'SESSION_EXPIRED', 'signin-confirm'),
  RenderScenario('F-021', 'CONFIRMATION', 'claim-confirm'),
  RenderScenario(
    'F-021',
    'REDUCED_MOTION',
    'pack-recalled',
    reducedMotion: true,
  ),
  RenderScenario('F-021', 'LARGE_TEXT', 'pack-recalled', largeText: true),
  RenderScenario('F-022', 'SUCCESS', 'activation-success'),
  RenderScenario('F-022', 'READ_ONLY', 'already-self'),
  RenderScenario(
    'F-022',
    'REDUCED_MOTION',
    'already-self',
    reducedMotion: true,
  ),
  RenderScenario('F-022', 'LARGE_TEXT', 'already-self', largeText: true),
  RenderScenario('F-023', 'DEFAULT', 'dispute-intro'),
  RenderScenario('F-023', 'LOADING', 'dispute-submitting'),
  RenderScenario('F-023', 'ERROR_BLOCKING', 'claimed-other'),
  RenderScenario('F-023', 'SUCCESS', 'dispute-received'),
  RenderScenario('F-023', 'SESSION_EXPIRED', 'signin-support'),
  RenderScenario(
    'F-023',
    'REDUCED_MOTION',
    'claimed-other',
    reducedMotion: true,
  ),
  RenderScenario('F-023', 'LARGE_TEXT', 'claimed-other', largeText: true),
  RenderScenario('F-025', 'DEFAULT', 'detail-owned'),
  RenderScenario('F-025', 'LOADING', 'detail-loading'),
  RenderScenario('F-025', 'ERROR_RECOVERABLE', 'detail-refresh'),
  RenderScenario('F-025', 'ERROR_BLOCKING', 'detail-blocked'),
  RenderScenario('F-025', 'OFFLINE', 'detail-offline'),
  RenderScenario('F-025', 'SESSION_EXPIRED', 'detail-signin'),
  RenderScenario('F-025', 'READ_ONLY', 'detail-shared'),
  RenderScenario(
    'F-025',
    'REDUCED_MOTION',
    'detail-owned',
    reducedMotion: true,
  ),
  RenderScenario('F-025', 'LARGE_TEXT', 'detail-owned', largeText: true),
  RenderScenario('F-045', 'DEFAULT', 'ownership-center'),
  RenderScenario('F-045', 'LOADING', 'ownership-loading'),
  RenderScenario('F-045', 'EMPTY', 'ownership-empty'),
  RenderScenario('F-045', 'ERROR_RECOVERABLE', 'ownership-refresh'),
  RenderScenario('F-045', 'ERROR_BLOCKING', 'ownership-unavailable'),
  RenderScenario('F-045', 'OFFLINE', 'ownership-offline'),
  RenderScenario('F-045', 'PERMISSION_DENIED', 'ownership-denied'),
  RenderScenario('F-045', 'SESSION_EXPIRED', 'signin-ownership'),
  RenderScenario('F-045', 'READ_ONLY', 'ownership-shared'),
  RenderScenario(
    'F-045',
    'REDUCED_MOTION',
    'ownership-center',
    reducedMotion: true,
  ),
  RenderScenario('F-045', 'LARGE_TEXT', 'ownership-center', largeText: true),
];

const surfaceSpecs = <String, SurfaceSpec>{
  'activate-intro': SurfaceSpec(
    eyebrow: 'KÍCH HOẠT BỘ THẺ',
    title: 'Dùng mã riêng đi kèm bộ thẻ',
    lead:
        'Mã riêng chỉ dùng một lần. Mã trên từng thẻ dùng để nhận diện nội dung và không cấp quyền sở hữu.',
    stage: StageKind.activation,
    panel: PanelKind.steps,
    items: [
      'Tìm mã riêng trong phần đóng gói',
      'Quét hoặc nhập mã bằng tay',
      'Chờ kết quả xác minh',
    ],
    primary: 'Quét mã riêng',
    secondary: 'Nhập mã bằng tay',
    assurance: 'Không dùng mã nhận diện trên từng thẻ để kích hoạt.',
  ),
  'offline-intro': SurfaceSpec(
    eyebrow: 'CHƯA CÓ KẾT NỐI MẠNG',
    title: 'Bạn vẫn có thể xem hướng dẫn',
    lead:
        'Cần có kết nối mạng để kiểm tra mã và hoàn tất kích hoạt. Chưa có quyền nào được thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Khi có kết nối trở lại',
    panelBody: 'Quay lại đây để quét mã riêng hoặc nhập mã bằng tay.',
    primary: 'Thử kết nối lại',
    secondary: 'Để sau',
    tone: Tone.warning,
  ),
  'signin-intro': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Bảo vệ quyền của bạn',
    lead:
        'Vui lòng đăng nhập lại trước khi kích hoạt. Chưa có quyền nào được thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Mã của bạn vẫn chưa được dùng',
    panelBody: 'Bạn có thể quay lại bước kích hoạt sau khi đăng nhập.',
    primary: 'Đăng nhập lại',
    secondary: 'Quay lại',
    tone: Tone.info,
  ),
  'scan-secret': SurfaceSpec(
    eyebrow: 'QUÉT MÃ RIÊNG',
    title: 'Đưa mã vào giữa khung',
    lead: 'Chỉ quét mã kích hoạt riêng trong phần đóng gói của bộ thẻ.',
    stage: StageKind.scan,
    panel: PanelKind.scanHint,
    panelTitle: 'Giữ mã rõ nét và đủ sáng',
    panelBody: 'Bạn có thể nhập mã bằng tay bất cứ lúc nào.',
    primary: 'Bật đèn',
    secondary: 'Nhập mã bằng tay',
    assurance: 'Khung hình camera không được lưu trong luồng này.',
  ),
  'public-id': SurfaceSpec(
    eyebrow: 'CHƯA ĐÚNG LOẠI MÃ',
    title: 'Đây là mã nhận diện thẻ',
    lead:
        'Mã này giúp mở đúng nội dung nhưng không dùng để kích hoạt hoặc cấp quyền sở hữu.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Hãy tìm mã kích hoạt riêng',
    panelBody:
        'Mã riêng nằm trong phần đóng gói dành cho người mua, tách biệt với mã trên từng thẻ.',
    primary: 'Quét mã khác',
    secondary: 'Nhập mã bằng tay',
    assurance: 'Chưa có quyền nào được thay đổi.',
    tone: Tone.warning,
  ),
  'offline-scan': SurfaceSpec(
    eyebrow: 'CHƯA CÓ KẾT NỐI MẠNG',
    title: 'Chưa thể kiểm tra mã',
    lead:
        'Bạn có thể thử lại khi có kết nối. Camera đã dừng và chưa có quyền nào được thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Mã chưa được gửi đi',
    panelBody: 'Giữ mã riêng ở nơi an toàn và quay lại sau.',
    primary: 'Thử kết nối lại',
    secondary: 'Quay lại',
    tone: Tone.warning,
  ),
  'camera-needed': SurfaceSpec(
    eyebrow: 'CHO PHÉP DÙNG CAMERA',
    title: 'Quét mã nhanh hơn',
    lead:
        'Camera chỉ được dùng để đọc mã kích hoạt khi bạn đang ở màn hình này.',
    stage: StageKind.scan,
    panel: PanelKind.permission,
    items: [
      'Bạn có thể từ chối và nhập mã bằng tay',
      'Luồng này không yêu cầu lưu khung hình',
    ],
    primary: 'Tiếp tục với camera',
    secondary: 'Nhập mã bằng tay',
    tone: Tone.info,
  ),
  'camera-denied': SurfaceSpec(
    eyebrow: 'CAMERA CHƯA ĐƯỢC CHO PHÉP',
    title: 'Bạn vẫn có thể tiếp tục',
    lead: 'Nhập mã riêng bằng tay hoặc mở cài đặt nếu bạn muốn quét.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Không có thay đổi nào',
    panelBody: 'Việc từ chối camera không ảnh hưởng đến quyền hiện có của bạn.',
    primary: 'Nhập mã bằng tay',
    secondary: 'Mở cài đặt',
    tone: Tone.warning,
  ),
  'signin-scan': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Camera đã dừng',
    lead:
        'Vui lòng đăng nhập lại để tiếp tục. Không có hình ảnh hoặc mã nào được giữ lại.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Chưa có quyền nào thay đổi',
    panelBody: 'Sau khi đăng nhập, bạn có thể bắt đầu quét lại.',
    primary: 'Đăng nhập lại',
    secondary: 'Quay lại',
    tone: Tone.info,
  ),
  'manual-secret': SurfaceSpec(
    eyebrow: 'NHẬP MÃ RIÊNG',
    title: 'Nhập mã kích hoạt',
    lead:
        'Dùng mã riêng đi kèm bộ thẻ, không dùng mã nhận diện in trên từng thẻ.',
    stage: StageKind.manual,
    panel: PanelKind.form,
    primary: 'Kiểm tra mã',
    secondary: 'Quét bằng camera',
    assurance: 'Không có mã thật trong bản thiết kế này.',
  ),
  'verifying': SurfaceSpec(
    eyebrow: 'ĐANG KIỂM TRA',
    title: 'Đang xác minh mã riêng',
    lead: 'Vui lòng giữ màn hình này mở trong giây lát.',
    stage: StageKind.processing,
    panel: PanelKind.progress,
    panelTitle: 'Đang kiểm tra tính hợp lệ',
    panelBody: 'Chỉ hoàn tất khi toàn bộ bước xác minh được ghi nhận.',
    primary: 'Đang kiểm tra…',
    secondary: 'Quay lại',
    assurance:
        'Rời màn hình không hủy yêu cầu. Quyền chỉ được xác nhận sau khi có kết quả.',
    primaryDisabled: true,
  ),
  'invalid-secret': SurfaceSpec(
    eyebrow: 'MÃ CHƯA HỢP LỆ',
    title: 'Hãy kiểm tra mã riêng',
    lead: 'Mã vừa nhập chưa đúng. Chưa có quyền nào được thay đổi.',
    stage: StageKind.manual,
    panel: PanelKind.form,
    panelBody: 'Kiểm tra lại chữ, số và khoảng cách trên phần đóng gói.',
    primary: 'Kiểm tra lại',
    secondary: 'Tìm mã ở đâu?',
    tone: Tone.blocking,
  ),
  'try-later': SurfaceSpec(
    eyebrow: 'TẠM DỪNG KIỂM TRA',
    title: 'Vui lòng thử lại sau',
    lead:
        'Có nhiều lần kiểm tra liên tiếp. Mã chưa được dùng và chưa có quyền nào được thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Giữ mã ở nơi an toàn',
    panelBody:
        'Bạn có thể quay lại màn hình kích hoạt sau. Nếu cần, hãy mở phần trợ giúp.',
    primary: 'Quay lại',
    secondary: 'Mở trợ giúp',
    tone: Tone.warning,
  ),
  'offline-manual': SurfaceSpec(
    eyebrow: 'CHƯA CÓ KẾT NỐI MẠNG',
    title: 'Chưa xác nhận được kết quả',
    lead:
        'Kết nối bị gián đoạn. Yêu cầu có thể đã được ghi nhận, vì vậy đừng nhập một mã khác.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Quyền hiện tại chưa được xác nhận',
    panelBody:
        'Khi có mạng, hãy kiểm tra lại cùng yêu cầu để nhận đúng kết quả.',
    primary: 'Kiểm tra lại kết quả',
    secondary: 'Quay lại',
    tone: Tone.warning,
  ),
  'signin-manual': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Mã đã được xóa khỏi màn hình',
    lead:
        'Vui lòng đăng nhập lại rồi nhập mã từ đầu. Chưa có quyền nào được thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Mã riêng không được giữ lại',
    panelBody:
        'Điều này giúp tránh để mã xuất hiện khi lần đăng nhập đã kết thúc.',
    primary: 'Đăng nhập lại',
    secondary: 'Quay lại',
    tone: Tone.info,
  ),
  'claim-confirm': SurfaceSpec(
    eyebrow: 'XÁC NHẬN KÍCH HOẠT',
    title: 'Thêm bộ thẻ vào tài khoản của bạn',
    lead:
        'Bộ thẻ sẽ thuộc tài khoản này. Quyền dùng của những người khác trong gia đình không tự thay đổi.',
    stage: StageKind.activation,
    panel: PanelKind.message,
    panelTitle: 'Kiểm tra trước khi xác nhận',
    panelBody: 'Mã riêng chỉ dùng một lần sau khi bạn xác nhận kích hoạt.',
    items: [
      'Bộ thẻ: Khám phá thế giới quanh em',
      'Thêm vào tài khoản của bạn',
      'Chưa chia sẻ thêm cho người khác',
    ],
    primary: 'Xác nhận kích hoạt',
    secondary: 'Quay lại',
    assurance: 'Bạn có thể quản lý quyền dùng trong gia đình sau đó.',
    tone: Tone.info,
  ),
  'claim-summary-loading': SurfaceSpec(
    eyebrow: 'ĐANG MỞ THÔNG TIN',
    title: 'Đang chuẩn bị bước xác nhận',
    lead: 'Vui lòng chờ để chúng tôi kiểm tra đúng bộ thẻ của bạn.',
    stage: StageKind.loading,
    panel: PanelKind.skeleton,
    primary: 'Đang tải…',
    secondary: 'Quay lại',
    assurance: 'Mã chưa được dùng và chưa có quyền nào thay đổi.',
    primaryDisabled: true,
  ),
  'signin-confirm': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Bước xác nhận đã được dừng',
    lead:
        'Vui lòng đăng nhập lại rồi bắt đầu kiểm tra mã từ đầu. Chưa có quyền nào thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Mã riêng không được giữ lại',
    panelBody: 'Điều này giúp bảo vệ bộ thẻ khi lần đăng nhập kết thúc.',
    primary: 'Đăng nhập lại',
    secondary: 'Quay lại',
    tone: Tone.info,
  ),
  'pack-recalled': SurfaceSpec(
    eyebrow: 'KHÔNG THỂ KÍCH HOẠT',
    title: 'Bộ thẻ đang được thu hồi',
    lead: 'Bộ thẻ này hiện không thể kích hoạt. Vui lòng xem hướng dẫn hỗ trợ.',
    stage: StageKind.recalled,
    panel: PanelKind.message,
    panelTitle: 'Không tiếp tục dùng mã',
    panelBody:
        'Mã chưa được dùng để cấp quyền. Hướng dẫn hỗ trợ sẽ giúp bạn biết bước tiếp theo.',
    primary: 'Xem hướng dẫn hỗ trợ',
    secondary: 'Quay lại',
    tone: Tone.blocking,
  ),
  'activation-success': SurfaceSpec(
    eyebrow: 'KÍCH HOẠT HOÀN TẤT',
    title: 'Bộ thẻ đã được thêm vào tài khoản',
    lead:
        'Bạn đã sở hữu nội dung đi kèm bộ thẻ. Quyền dùng trong gia đình chưa tự thay đổi.',
    stage: StageKind.already,
    panel: PanelKind.message,
    panelTitle: 'Mọi bước đã được ghi nhận',
    panelBody: 'Bạn có thể mở nội dung ngay hoặc quản lý quyền dùng sau.',
    primary: 'Mở thư viện',
    secondary: 'Xong',
    assurance: 'Chỉ một quyền sở hữu được tạo cho lần kích hoạt này.',
    tone: Tone.success,
  ),
  'already-self': SurfaceSpec(
    eyebrow: 'ĐÃ CÓ TRONG TÀI KHOẢN',
    title: 'Bạn đã kích hoạt bộ thẻ này',
    lead:
        'Yêu cầu vừa rồi không tạo thêm quyền mới và không thay đổi quyền dùng trong gia đình.',
    stage: StageKind.already,
    panel: PanelKind.message,
    panelTitle: 'Đã được ghi nhận trước đó',
    panelBody: 'Bạn có thể quay lại thư viện để tiếp tục.',
    primary: 'Mở thư viện',
    secondary: 'Xong',
    tone: Tone.success,
  ),
  'claimed-other': SurfaceSpec(
    eyebrow: 'CẦN XÁC MINH THÊM',
    title: 'Bộ thẻ này đã được kích hoạt',
    lead:
        'Chúng tôi không thể hiển thị thông tin của người đã kích hoạt. Nếu đây là sản phẩm của bạn, hãy yêu cầu hỗ trợ.',
    stage: StageKind.claimed,
    panel: PanelKind.message,
    panelTitle: 'Bạn vẫn có thể được hỗ trợ',
    panelBody:
        'Bộ phận hỗ trợ sẽ hướng dẫn bước xác minh phù hợp. Không có quyền nào được tự động chuyển hoặc thay đổi.',
    primary: 'Yêu cầu hỗ trợ',
    secondary: 'Quay lại',
    tone: Tone.warning,
  ),
  'dispute-intro': SurfaceSpec(
    eyebrow: 'YÊU CẦU XÁC MINH',
    title: 'Cho chúng tôi biết vấn đề của bạn',
    lead:
        'Chỉ gửi thông tin tối thiểu để xác minh sản phẩm. Danh tính người đã kích hoạt luôn được giữ riêng tư.',
    stage: StageKind.claimed,
    panel: PanelKind.form,
    panelTitle: 'Thông tin có thể dùng',
    panelBody:
        'Biên nhận mua hàng hoặc ảnh phần đóng gói không chứa mã kích hoạt.',
    primary: 'Gửi yêu cầu xác minh',
    secondary: 'Quay lại',
    assurance: 'Gửi yêu cầu không tự chuyển hoặc thay đổi quyền.',
    tone: Tone.info,
  ),
  'dispute-submitting': SurfaceSpec(
    eyebrow: 'ĐANG GỬI YÊU CẦU',
    title: 'Đang ghi nhận thông tin',
    lead: 'Vui lòng chờ trong giây lát và không gửi lại lần nữa.',
    stage: StageKind.processing,
    panel: PanelKind.progress,
    panelTitle: 'Đang kiểm tra thông tin đã gửi',
    panelBody: 'Kết quả xác minh sẽ được thông báo sau khi xem xét.',
    primary: 'Đang gửi…',
    secondary: 'Quay lại',
    assurance: 'Chưa có quyền nào được thay đổi.',
    primaryDisabled: true,
  ),
  'dispute-received': SurfaceSpec(
    eyebrow: 'ĐÃ NHẬN YÊU CẦU',
    title: 'Chúng tôi sẽ xem xét thông tin',
    lead:
        'Bạn có thể theo dõi yêu cầu từ phần trợ giúp. Việc gửi yêu cầu chưa thay đổi quyền sở hữu.',
    stage: StageKind.already,
    panel: PanelKind.message,
    panelTitle: 'Bước tiếp theo',
    panelBody:
        'Chỉ cung cấp thêm thông tin khi có hướng dẫn trong yêu cầu của bạn.',
    primary: 'Xem yêu cầu',
    secondary: 'Về thư viện',
    assurance: 'Thông tin của người đã kích hoạt không được hiển thị.',
    tone: Tone.success,
  ),
  'signin-support': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Bảo vệ thông tin hỗ trợ',
    lead:
        'Vui lòng đăng nhập lại trước khi bắt đầu. Chưa có yêu cầu hoặc thay đổi quyền nào được tạo.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Thông tin kích hoạt vẫn được giữ riêng tư',
    panelBody:
        'Sau khi đăng nhập, bạn có thể quay lại để xem cách nhận hỗ trợ.',
    primary: 'Đăng nhập lại',
    secondary: 'Quay lại',
    tone: Tone.info,
  ),
  'detail-owned': SurfaceSpec(
    eyebrow: 'CHI TIẾT BỘ THẺ',
    title: 'Quyền của bạn, được giải thích rõ',
    lead:
        'Điều thuộc tài khoản và điều đang dùng trong gia đình luôn được hiển thị riêng.',
    stage: StageKind.already,
    panel: PanelKind.message,
    primary: 'Mở nội dung',
    secondary: 'Quản lý quyền dùng',
    tone: Tone.success,
  ),
  'detail-loading': SurfaceSpec(
    eyebrow: 'ĐANG MỞ CHI TIẾT',
    title: 'Đang kiểm tra quyền dùng',
    lead: 'Chúng tôi đang đối chiếu từng quyền liên quan.',
    stage: StageKind.loading,
    panel: PanelKind.skeleton,
    primary: 'Đang tải…',
    secondary: 'Quay lại',
    primaryDisabled: true,
  ),
  'detail-refresh': SurfaceSpec(
    eyebrow: 'CHƯA CẬP NHẬT ĐƯỢC',
    title: 'Một vài thông tin chưa sẵn sàng',
    lead: 'Quyền đã xác minh vẫn được giữ nguyên. Bạn có thể thử cập nhật lại.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    primary: 'Thử lại',
    secondary: 'Quay lại',
    tone: Tone.warning,
  ),
  'detail-blocked': SurfaceSpec(
    eyebrow: 'CHƯA THỂ HIỂN THỊ',
    title: 'Thông tin quyền chưa sẵn sàng',
    lead:
        'Chúng tôi chưa thể xác minh quyền dùng lúc này. Không có quyền nào bị thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    primary: 'Về thư viện',
    secondary: 'Mở trợ giúp',
    tone: Tone.blocking,
  ),
  'detail-offline': SurfaceSpec(
    eyebrow: 'ĐANG XEM THÔNG TIN ĐÃ LƯU',
    title: 'Quyền dùng gần nhất của bạn',
    lead:
        'Bạn có thể xem nội dung đã tải. Cần kết nối mạng để cập nhật hoặc quản lý quyền dùng.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    primary: 'Xem nội dung đã tải',
    secondary: 'Thử kết nối lại',
    tone: Tone.info,
  ),
  'detail-signin': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Thông tin quyền đã được ẩn',
    lead: 'Đăng nhập lại để tiếp tục. Không có quyền nào bị thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    primary: 'Đăng nhập lại',
    secondary: 'Về thư viện',
    tone: Tone.info,
  ),
  'detail-shared': SurfaceSpec(
    eyebrow: 'ĐƯỢC CHIA SẺ TRONG GIA ĐÌNH',
    title: 'Bạn có thể dùng bộ thẻ này',
    lead:
        'Quyền sử dụng đến từ gia đình của bạn. Thông tin người sở hữu luôn được giữ riêng tư.',
    stage: StageKind.already,
    panel: PanelKind.message,
    primary: 'Mở nội dung',
    secondary: 'Quay lại',
    tone: Tone.success,
  ),
  'ownership-center': SurfaceSpec(
    eyebrow: 'QUYỀN CỦA BẠN',
    title: 'Sở hữu và sử dụng, luôn tách riêng',
    lead:
        'Xem bộ thẻ thuộc tài khoản của bạn và những nội dung đang được chia sẻ ở hai nhóm rõ ràng.',
    stage: StageKind.already,
    panel: PanelKind.message,
    panelTitle: 'Bộ thẻ thuộc tài khoản',
    panelBody: '2 bộ thẻ • 1 bộ thẻ đang được dùng trong gia đình',
    items: [
      'Quyền sở hữu — thuộc tài khoản của bạn',
      'Quyền sử dụng — được chia sẻ hoặc theo gói',
    ],
    primary: 'Mở chi tiết',
    secondary: 'Về thư viện',
    assurance: 'Thành viên gia đình không tự trở thành người sở hữu.',
    tone: Tone.success,
  ),
  'ownership-loading': SurfaceSpec(
    eyebrow: 'QUYỀN CỦA BẠN',
    title: 'Đang tải thông tin',
    lead: 'Vui lòng chờ trong giây lát.',
    stage: StageKind.loading,
    panel: PanelKind.skeleton,
    primary: 'Đang tải…',
    secondary: 'Quay lại',
    primaryDisabled: true,
  ),
  'ownership-empty': SurfaceSpec(
    eyebrow: 'QUYỀN CỦA BẠN',
    title: 'Chưa có bộ thẻ trong nhóm này',
    lead:
        'Nhóm đang xem chưa có nội dung. Điều này không làm mất quyền ở nhóm còn lại.',
    stage: StageKind.already,
    panel: PanelKind.message,
    panelTitle: 'Bạn có thể đổi nhóm để kiểm tra',
    panelBody:
        'Bộ thẻ đã mua và nội dung được chia sẻ luôn được hiển thị riêng.',
    primary: 'Khám phá thư viện',
    secondary: 'Đổi nhóm',
    tone: Tone.neutral,
  ),
  'ownership-refresh': SurfaceSpec(
    eyebrow: 'CHƯA CẬP NHẬT ĐỦ',
    title: 'Một vài thông tin chưa sẵn sàng',
    lead:
        'Những quyền đã xác minh vẫn được giữ nguyên. Bạn có thể thử cập nhật phần còn thiếu.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Không có quyền nào bị xóa',
    panelBody: 'Các mục khác vẫn được hiển thị nếu đã xác minh.',
    primary: 'Thử lại',
    secondary: 'Về thư viện',
    tone: Tone.warning,
  ),
  'ownership-unavailable': SurfaceSpec(
    eyebrow: 'CHƯA THỂ MỞ',
    title: 'Thông tin quyền hiện chưa sẵn sàng',
    lead:
        'Không có quyền nào bị thay đổi. Bạn có thể thử lại hoặc quay về thư viện.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Dữ liệu chưa được hiển thị',
    panelBody: 'Điều này giúp tránh cho bạn thấy thông tin chưa được xác minh.',
    primary: 'Thử lại',
    secondary: 'Về thư viện',
    tone: Tone.blocking,
  ),
  'ownership-offline': SurfaceSpec(
    eyebrow: 'ĐANG XEM THÔNG TIN ĐÃ LƯU',
    title: 'Quyền gần nhất của bạn',
    lead:
        'Bạn có thể xem nội dung đã tải. Cần kết nối mạng để cập nhật hoặc quản lý quyền dùng.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Chỉ xem trong lúc chưa có mạng',
    panelBody: 'Thông tin sẽ được kiểm tra lại khi thiết bị kết nối.',
    primary: 'Xem nội dung đã tải',
    secondary: 'Thử kết nối lại',
    tone: Tone.info,
  ),
  'ownership-denied': SurfaceSpec(
    eyebrow: 'CHƯA THỂ HIỂN THỊ',
    title: 'Bạn chưa thể xem thông tin này',
    lead: 'Hãy quay về thư viện hoặc đăng nhập lại nếu bạn vừa đổi tài khoản.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Thông tin khác vẫn được giữ riêng tư',
    panelBody: 'Không có quyền nào bị thay đổi bởi lần mở này.',
    primary: 'Về thư viện',
    secondary: 'Đăng nhập lại',
    tone: Tone.blocking,
  ),
  'signin-ownership': SurfaceSpec(
    eyebrow: 'CẦN ĐĂNG NHẬP LẠI',
    title: 'Thông tin quyền đã được ẩn',
    lead: 'Vui lòng đăng nhập lại để xem. Không có quyền nào bị thay đổi.',
    stage: StageKind.blocked,
    panel: PanelKind.message,
    panelTitle: 'Bảo vệ thông tin tài khoản',
    panelBody: 'Sau khi đăng nhập, bạn sẽ quay lại đúng nơi này.',
    primary: 'Đăng nhập lại',
    secondary: 'Về thư viện',
    tone: Tone.info,
  ),
  'ownership-shared': SurfaceSpec(
    eyebrow: 'QUYỀN ĐƯỢC CHIA SẺ',
    title: 'Bạn có thể dùng nội dung này',
    lead:
        'Quyền sử dụng đến từ gia đình của bạn. Thông tin người sở hữu không được hiển thị.',
    stage: StageKind.already,
    panel: PanelKind.message,
    panelTitle: 'Chỉ xem và sử dụng',
    panelBody: 'Bạn không thể thay đổi người sở hữu hoặc cách chia sẻ từ đây.',
    primary: 'Mở nội dung',
    secondary: 'Về thư viện',
    tone: Tone.success,
  ),
};

void main() {
  runApp(
    const MaterialApp(
      home: BatchAScreen(
        scenario: RenderScenario('F-018', 'DEFAULT', 'activate-intro'),
      ),
    ),
  );
}

class BatchAScreen extends StatelessWidget {
  const BatchAScreen({super.key, required this.scenario});

  final RenderScenario scenario;

  @override
  Widget build(BuildContext context) {
    final spec = surfaceSpecs[scenario.surfaceId]!;
    final scaler = scenario.largeText
        ? const TextScaler.linear(1.22)
        : TextScaler.noScaling;
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _navy,
          brightness: Brightness.light,
        ),
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: scaler,
          disableAnimations: scenario.reducedMotion,
        ),
        child: Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              final tablet = constraints.maxWidth >= 700;
              return ColoredBox(
                color: _canvas,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_surface, Color(0xFFFBFDFF), _canvas],
                          stops: [0, .58, 1],
                        ),
                      ),
                      child: Stack(
                        children: [
                          const Positioned(
                            top: 76,
                            right: -112,
                            child: _Glow(color: Color(0x1601AAA6), size: 242),
                          ),
                          const Positioned(
                            bottom: 90,
                            left: -132,
                            child: _Glow(color: Color(0x10018BFD), size: 270),
                          ),
                          Column(
                            children: [
                              _Header(tablet: tablet),
                              Expanded(
                                child: _FlowComposition(
                                  scenario: scenario,
                                  spec: spec,
                                  tablet: tablet,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

enum _FlowLayout {
  intro,
  scanner,
  education,
  permission,
  manual,
  verifying,
  notice,
  recall,
  receipt,
  privacySupport,
  entitlementDetail,
  ownership,
}

_FlowLayout _layoutFor(String surfaceId) {
  if (surfaceId == 'activate-intro') return _FlowLayout.intro;
  if (surfaceId == 'scan-secret') return _FlowLayout.scanner;
  if (surfaceId == 'public-id') return _FlowLayout.education;
  if (surfaceId == 'camera-needed' || surfaceId == 'camera-denied')
    return _FlowLayout.permission;
  if (surfaceId == 'manual-secret' || surfaceId == 'invalid-secret')
    return _FlowLayout.manual;
  if (surfaceId == 'verifying') return _FlowLayout.verifying;
  if (surfaceId == 'pack-recalled') return _FlowLayout.recall;
  if (surfaceId == 'already-self') return _FlowLayout.receipt;
  if (surfaceId == 'claimed-other') return _FlowLayout.privacySupport;
  if (surfaceId.startsWith('detail-')) return _FlowLayout.entitlementDetail;
  if (surfaceId.startsWith('ownership-') || surfaceId == 'signin-ownership')
    return _FlowLayout.ownership;
  return _FlowLayout.notice;
}

class _FlowComposition extends StatelessWidget {
  const _FlowComposition({
    required this.scenario,
    required this.spec,
    required this.tablet,
  });
  final RenderScenario scenario;
  final SurfaceSpec spec;
  final bool tablet;

  EdgeInsets get _padding =>
      EdgeInsets.fromLTRB(tablet ? 56 : 20, 0, tablet ? 56 : 20, 28);

  @override
  Widget build(BuildContext context) {
    final layout = _layoutFor(scenario.surfaceId);
    return SingleChildScrollView(
      padding: _padding,
      child: switch (layout) {
        _FlowLayout.intro => _IntroComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.scanner => _ScannerComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.education => _EducationComposition(
            spec: spec,
            tablet: tablet,
          ),
        _FlowLayout.permission => _PermissionComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.manual => _ManualComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.verifying => _VerifyingComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.notice => _NoticeComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.recall => _RecallComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.receipt => _ReceiptComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.privacySupport => _PrivacySupportComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.entitlementDetail => _EntitlementDetailComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
        _FlowLayout.ownership => _OwnershipComposition(
            spec: spec,
            scenario: scenario,
            tablet: tablet,
          ),
      },
    );
  }
}

class _IntroComposition extends StatelessWidget {
  const _IntroComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          _ActivationStage(
            kind: spec.stage,
            compact: scenario.largeText,
            reducedMotion: scenario.reducedMotion,
            tablet: tablet,
          ),
          _HeroCopy(spec: spec, tablet: tablet),
          const SizedBox(height: 14),
          _Panel(spec: spec),
          if (spec.assurance != null) ...[
            const SizedBox(height: 10),
            _Assurance(text: spec.assurance!),
          ],
          const SizedBox(height: 10),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _ScannerComposition extends StatelessWidget {
  const _ScannerComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(
              spec.eyebrow,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF007D79),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            spec.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _navy,
              fontSize: tablet ? 34 : 28,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.65,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            spec.lead,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _soft, fontSize: 14, height: 1.48),
          ),
          const SizedBox(height: 18),
          _CameraPortal(tablet: tablet, reducedMotion: scenario.reducedMotion),
          const SizedBox(height: 12),
          _ScanControlStrip(title: spec.panelTitle!, body: spec.panelBody!),
          if (spec.assurance != null) ...[
            const SizedBox(height: 10),
            _Assurance(text: spec.assurance!),
          ],
          const SizedBox(height: 10),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _CameraPortal extends StatelessWidget {
  const _CameraPortal({
    required this.tablet,
    required this.reducedMotion,
    this.showInstruction = true,
  });
  final bool tablet;
  final bool reducedMotion;
  final bool showInstruction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Vùng quét mã kích hoạt',
      image: true,
      child: Container(
        width: double.infinity,
        height: tablet ? 310 : 250,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_night, Color(0xFF0A315F)],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(38),
            topRight: Radius.circular(38),
            bottomRight: Radius.circular(38),
            bottomLeft: Radius.circular(12),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3006142D),
              blurRadius: 38,
              offset: Offset(0, 18),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _CameraGuidePainter())),
            Positioned(
              left: 16,
              top: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x24FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 14, color: _surface),
                    SizedBox(width: 6),
                    Text(
                      'Mã riêng',
                      style: TextStyle(
                        color: _surface,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              right: 16,
              top: 16,
              child: _CameraAction(
                icon: Icons.flashlight_on_rounded,
                label: 'Đèn',
              ),
            ),
            if (showInstruction)
              const Positioned(
                left: 18,
                right: 18,
                bottom: 15,
                child: Text(
                  'Giữ mã trong khung đến khi máy nhận diện',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xDFFFFFFF),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CameraGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final guide = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: math.min(230, size.width - 88),
        height: math.min(150, size.height - 90),
      ),
      topLeft: const Radius.circular(25),
      topRight: const Radius.circular(25),
      bottomRight: const Radius.circular(25),
      bottomLeft: const Radius.circular(8),
    );
    canvas.drawRRect(
      guide,
      Paint()
        ..color = const Color(0xEAFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    final lineY = size.height / 2;
    canvas.drawLine(
      Offset(guide.left + 24, lineY),
      Offset(guide.right - 24, lineY),
      Paint()
        ..color = _teal
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    final slip = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 64,
        height: 82,
      ),
      const Radius.circular(16),
    );
    canvas.drawRRect(slip, Paint()..color = const Color(0x16FFFFFF));
    final dots = Paint()..color = const Color(0xCCFFFFFF);
    for (var i = 0; i < 4; i++)
      canvas.drawCircle(
        Offset(size.width / 2 - 13.5 + i * 9, size.height / 2 + 21),
        2,
        dots,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CameraAction extends StatelessWidget {
  const _CameraAction({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        width: 50,
        height: 50,
        decoration: const BoxDecoration(
          color: Color(0x24FFFFFF),
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _surface, size: 17),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: _surface,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _ScanControlStrip extends StatelessWidget {
  const _ScanControlStrip({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFE8FBFA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.center_focus_strong_rounded,
                color: Color(0xFF007D79),
                size: 19,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: _MessageCopy(title: title, body: body),
            ),
          ],
        ),
      );
}

class _EducationComposition extends StatelessWidget {
  const _EducationComposition({required this.spec, required this.tablet});
  final SurfaceSpec spec;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1D5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.compare_arrows_rounded,
              color: Color(0xFF8A5A00),
              size: 23,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            spec.eyebrow,
            style: const TextStyle(
              color: Color(0xFF007D79),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            spec.title,
            style: TextStyle(
              color: _navy,
              fontSize: tablet ? 35 : 29,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.65,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.lead,
            style: const TextStyle(color: _soft, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 18),
          tablet
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _CodeTypeCard(publicCode: true)),
                    SizedBox(width: 12),
                    Expanded(child: _CodeTypeCard(publicCode: false)),
                  ],
                )
              : const Column(
                  children: [
                    _CodeTypeCard(publicCode: true),
                    SizedBox(height: 10),
                    _CodeTypeCard(publicCode: false),
                  ],
                ),
          if (spec.assurance != null) ...[
            const SizedBox(height: 10),
            _Assurance(text: spec.assurance!),
          ],
          const SizedBox(height: 12),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _CodeTypeCard extends StatelessWidget {
  const _CodeTypeCard({required this.publicCode});
  final bool publicCode;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: publicCode ? const Color(0xFFFFFBF3) : const Color(0xFFF7FFFD),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color:
                publicCode ? const Color(0x44FDA504) : const Color(0x4401AAA6),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: publicCode
                    ? const Color(0xFFFFF1D5)
                    : const Color(0xFFE8FBFA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                publicCode ? Icons.qr_code_2_rounded : Icons.key_rounded,
                color: publicCode
                    ? const Color(0xFF8A5A00)
                    : const Color(0xFF007D79),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    publicCode ? 'Mã trên từng thẻ' : 'Mã riêng đi kèm bộ thẻ',
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    publicCode
                        ? 'Dùng để nhận diện nội dung. Không cấp quyền sở hữu.'
                        : 'Dùng một lần để bắt đầu xác minh kích hoạt.',
                    style: const TextStyle(
                      color: _soft,
                      fontSize: 12,
                      height: 1.48,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _PermissionComposition extends StatelessWidget {
  const _PermissionComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SizedBox(height: 16),
          Text(
            spec.eyebrow,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF007D79),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            spec.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _navy,
              fontSize: tablet ? 34 : 28,
              height: 1.16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: tablet ? 348 : 320,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: Opacity(
                    opacity: .56,
                    child: _CameraPortal(
                      tablet: tablet,
                      reducedMotion: scenario.reducedMotion,
                      showInstruction: false,
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 0,
                  child: _Panel(spec: spec),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _ManualComposition extends StatelessWidget {
  const _ManualComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: scenario.largeText ? 136 : 132,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        spec.eyebrow,
                        style: const TextStyle(
                          color: Color(0xFF007D79),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        spec.title,
                        style: TextStyle(
                          color: _navy,
                          fontSize: tablet ? 34 : 28,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: tablet ? 180 : 112,
                  child: _ActivationStage(
                    kind: StageKind.manual,
                    compact: true,
                    reducedMotion: scenario.reducedMotion,
                    tablet: false,
                  ),
                ),
              ],
            ),
          ),
          Text(
            spec.lead,
            style: const TextStyle(color: _soft, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 16),
          _Panel(spec: spec),
          if (spec.assurance != null) ...[
            const SizedBox(height: 10),
            _Assurance(text: spec.assurance!),
          ],
          const SizedBox(height: 12),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _VerifyingComposition extends StatelessWidget {
  const _VerifyingComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          _ActivationStage(
            kind: StageKind.processing,
            compact: false,
            reducedMotion: scenario.reducedMotion,
            tablet: tablet,
          ),
          Text(
            spec.eyebrow,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF007D79),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            spec.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _navy,
              fontSize: tablet ? 35 : 29,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.lead,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _soft, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),
          const _VerificationRail(),
          if (spec.assurance != null) ...[
            const SizedBox(height: 10),
            _Assurance(text: spec.assurance!),
          ],
          const SizedBox(height: 12),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _VerificationRail extends StatelessWidget {
  const _VerificationRail();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10081A36),
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: const Column(
          children: [
            _RailStep(label: 'Đã nhận mã', done: true),
            _RailStep(label: 'Đang kiểm tra tính hợp lệ', active: true),
            _RailStep(label: 'Chờ ghi nhận kết quả'),
          ],
        ),
      );
}

class _RailStep extends StatelessWidget {
  const _RailStep({
    required this.label,
    this.done = false,
    this.active = false,
  });
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 45,
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: done
                    ? const Color(0xFFE8FBFA)
                    : active
                        ? const Color(0xFFEAF5FF)
                        : const Color(0xFFF0F3F7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                done
                    ? Icons.check_rounded
                    : active
                        ? Icons.more_horiz_rounded
                        : Icons.circle_outlined,
                color: done
                    ? const Color(0xFF007D79)
                    : active
                        ? _blue
                        : const Color(0xFF9BA8B8),
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: active || done ? _ink : _soft,
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (active)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: _teal,
                  backgroundColor: Color(0xFFDCE5EF),
                ),
              ),
          ],
        ),
      );
}

class _NoticeComposition extends StatelessWidget {
  const _NoticeComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          _NoticeSymbol(tone: spec.tone),
          const SizedBox(height: 18),
          Text(
            spec.eyebrow,
            style: const TextStyle(
              color: Color(0xFF007D79),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Text(
              spec.title,
              style: TextStyle(
                color: _navy,
                fontSize: tablet ? 36 : 30,
                height: 1.14,
                fontWeight: FontWeight.w800,
                letterSpacing: -.7,
              ),
            ),
          ),
          const SizedBox(height: 9),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Text(
              spec.lead,
              style: const TextStyle(color: _soft, fontSize: 14, height: 1.52),
            ),
          ),
          const SizedBox(height: 22),
          _Panel(spec: spec),
          const SizedBox(height: 14),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _NoticeSymbol extends StatelessWidget {
  const _NoticeSymbol({required this.tone});
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (tone) {
      Tone.warning => (
          const Color(0xFFFFF1D5),
          const Color(0xFF8A5A00),
          Icons.hourglass_top_rounded,
        ),
      Tone.blocking => (
          const Color(0xFFFFEBE9),
          const Color(0xFFA9342E),
          Icons.priority_high_rounded,
        ),
      Tone.info => (const Color(0xFFEAF5FF), _navy, Icons.lock_outline_rounded),
      Tone.success => (
          const Color(0xFFE8FBFA),
          const Color(0xFF007D79),
          Icons.check_rounded,
        ),
      Tone.neutral => (
          const Color(0xFFEEF4FB),
          _navy,
          Icons.info_outline_rounded,
        ),
    };
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(icon, color: foreground, size: 28),
    );
  }
}

class _RecallComposition extends StatelessWidget {
  const _RecallComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              tablet ? 28 : 20,
              24,
              tablet ? 28 : 20,
              22,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFAF7),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(34),
                topRight: Radius.circular(34),
                bottomRight: Radius.circular(34),
                bottomLeft: Radius.circular(12),
              ),
              border: Border.all(color: _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spec.eyebrow,
                            style: const TextStyle(
                              color: Color(0xFFA9342E),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            spec.title,
                            style: TextStyle(
                              color: _navy,
                              fontSize: tablet ? 35 : 29,
                              height: 1.14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.65,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: tablet ? 180 : 112,
                      height: 112,
                      child: _ActivationStage(
                        kind: StageKind.recalled,
                        compact: true,
                        reducedMotion: scenario.reducedMotion,
                        tablet: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  spec.lead,
                  style:
                      const TextStyle(color: _soft, fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Panel(spec: spec),
          const SizedBox(height: 14),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _ReceiptComposition extends StatelessWidget {
  const _ReceiptComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          _ActivationStage(
            kind: StageKind.already,
            compact: scenario.largeText,
            reducedMotion: scenario.reducedMotion,
            tablet: tablet,
          ),
          _HeroCopy(spec: spec, tablet: tablet),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0x4401AAA6)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1401AAA6),
                  blurRadius: 34,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: const Column(
              children: [
                _ReceiptRow(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Đã được ghi nhận trước đó',
                  body: 'Không tạo thêm quyền mới',
                ),
                Divider(height: 22, color: _border),
                _ReceiptRow(
                  icon: Icons.home_outlined,
                  title: 'Quyền dùng trong gia đình',
                  body: 'Không có thay đổi từ yêu cầu này',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.icon,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8FBFA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF007D79), size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style:
                      const TextStyle(color: _soft, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      );
}

class _PrivacySupportComposition extends StatelessWidget {
  const _PrivacySupportComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SizedBox(height: 20),
          const _MaskedClaimVisual(),
          const SizedBox(height: 18),
          _HeroCopy(spec: spec, tablet: tablet),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _warm,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(26),
                topRight: Radius.circular(26),
                bottomRight: Radius.circular(26),
                bottomLeft: Radius.circular(9),
              ),
              border: Border.all(color: const Color(0x44FDA504)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1D5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Color(0xFF8A5A00),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        spec.panelTitle!,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  spec.panelBody!,
                  style:
                      const TextStyle(color: _soft, fontSize: 13, height: 1.52),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Color(0xFF8A5A00),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Không hiển thị danh tính người đã kích hoạt',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _MaskedClaimVisual extends StatelessWidget {
  const _MaskedClaimVisual();

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 118,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 190,
              height: 78,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x3301AAA6)),
                borderRadius:
                    const BorderRadius.all(Radius.elliptical(190, 78)),
              ),
            ),
            Transform.rotate(
              angle: -.12,
              child: Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0x22018BFD),
                    style: BorderStyle.solid,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 78,
              child: Container(
                width: 58,
                height: 66,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9E1EA),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _surface, width: 5),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Color(0xFF8290A2),
                  size: 32,
                ),
              ),
            ),
            Positioned(
              right: 76,
              bottom: 14,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D5),
                  shape: BoxShape.circle,
                  border: Border.all(color: _surface, width: 4),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFF8A5A00),
                  size: 17,
                ),
              ),
            ),
          ],
        ),
      );
}

class _EntitlementDetailComposition extends StatelessWidget {
  const _EntitlementDetailComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });

  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  bool get _loading => scenario.surfaceId == 'detail-loading';
  bool get _shared => scenario.surfaceId == 'detail-shared';
  bool get _offline => scenario.surfaceId == 'detail-offline';
  bool get _issue =>
      scenario.surfaceId == 'detail-refresh' ||
      scenario.surfaceId == 'detail-blocked' ||
      scenario.surfaceId == 'detail-signin';

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          _DetailHeading(
            spec: spec,
            tablet: tablet,
            compact: scenario.largeText,
          ),
          const SizedBox(height: 14),
          if (_loading)
            const _DetailLoadingBody()
          else if (_issue)
            _DetailIssueBody(spec: spec, surfaceId: scenario.surfaceId)
          else if (_shared)
            const _SharedDetailBody()
          else
            _OwnedDetailBody(
              offline: _offline,
              compact: scenario.largeText,
            ),
          const SizedBox(height: 14),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _DetailHeading extends StatelessWidget {
  const _DetailHeading({
    required this.spec,
    required this.tablet,
    required this.compact,
  });

  final SurfaceSpec spec;
  final bool tablet;
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.eyebrow,
                  style: const TextStyle(
                    color: Color(0xFF007D79),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.05,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  spec.title,
                  style: TextStyle(
                    color: _navy,
                    fontSize: tablet
                        ? 35
                        : compact
                            ? 27
                            : 29,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.65,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  spec.lead,
                  style: const TextStyle(
                    color: _soft,
                    fontSize: 13.5,
                    height: 1.46,
                  ),
                ),
              ],
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 14),
            const _AccessCompass(),
          ],
        ],
      );
}

class _AccessCompass extends StatelessWidget {
  const _AccessCompass();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Quyền sở hữu và quyền dùng được trình bày riêng',
        image: true,
        child: SizedBox(
          width: 74,
          height: 82,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F8F6),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x3301AAA6)),
                ),
              ),
              Transform.rotate(
                angle: -.34,
                child: Container(
                  width: 48,
                  height: 70,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0x33018BFD)),
                    borderRadius: const BorderRadius.all(
                      Radius.elliptical(48, 70),
                    ),
                  ),
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: _navy,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x2401235E),
                      blurRadius: 18,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.key_rounded,
                  color: _surface,
                  size: 19,
                ),
              ),
              const Positioned(
                right: 0,
                bottom: 8,
                child: _TinyStatusDot(),
              ),
            ],
          ),
        ),
      );
}

class _TinyStatusDot extends StatelessWidget {
  const _TinyStatusDot();

  @override
  Widget build(BuildContext context) => Container(
        width: 25,
        height: 25,
        decoration: BoxDecoration(
          color: _teal,
          shape: BoxShape.circle,
          border: Border.all(color: _surface, width: 3),
        ),
        child: const Icon(Icons.check_rounded, color: _surface, size: 13),
      );
}

class _OwnedDetailBody extends StatelessWidget {
  const _OwnedDetailBody({required this.offline, required this.compact});

  final bool offline;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (offline) ...[
            const _DetailBanner(
              icon: Icons.cloud_off_outlined,
              text: 'Đang xem thông tin đã lưu gần nhất',
            ),
            const SizedBox(height: 10),
          ] else if (!compact) ...[
            const _DetailBanner(
              icon: Icons.check_circle_outline_rounded,
              text: 'Sẵn sàng để sử dụng',
            ),
            const SizedBox(height: 10),
          ],
          const _OwnershipRightCard(),
          const SizedBox(height: 10),
          _HouseholdGrantRail(compact: compact),
          const SizedBox(height: 12),
          _EntitlementReasonList(
            offline: offline,
            sharedOnly: false,
            compact: compact,
          ),
        ],
      );
}

class _DetailBanner extends StatelessWidget {
  const _DetailBanner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF8F7),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF007D79)),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Color(0xFF075F5D),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}

class _OwnershipRightCard extends StatelessWidget {
  const _OwnershipRightCard();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_night, Color(0xFF0A3569)],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
            bottomRight: Radius.circular(25),
            bottomLeft: Radius.circular(9),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2806142D),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailIconBox(
              icon: Icons.inventory_2_outlined,
              background: Color(0x1FFFFFFF),
              foreground: _surface,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'THUỘC TÀI KHOẢN CỦA BẠN',
                    style: TextStyle(
                      color: Color(0xFF83E6DD),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .9,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Bộ thẻ đã kích hoạt',
                    style: TextStyle(
                      color: _surface,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Quyền sở hữu vẫn được giữ khi gói dịch vụ kết thúc.',
                    style: TextStyle(
                      color: Color(0xFFD6E4F5),
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Icon(
              Icons.lock_outline_rounded,
              color: Color(0xFF83E6DD),
              size: 18,
            ),
          ],
        ),
      );
}

class _HouseholdGrantRail extends StatelessWidget {
  const _HouseholdGrantRail({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            const _DetailIconBox(
              icon: Icons.home_outlined,
              background: Color(0xFFE8F8F6),
              foreground: Color(0xFF007D79),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quyền dùng trong gia đình',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    compact ? 'Đang chia sẻ' : 'Đang chia sẻ với một gia đình',
                    style: const TextStyle(color: _soft, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const _StatusPill(label: 'Đang dùng'),
          ],
        ),
      );
}

class _EntitlementReasonList extends StatelessWidget {
  const _EntitlementReasonList({
    required this.offline,
    required this.sharedOnly,
    required this.compact,
  });

  final bool offline;
  final bool sharedOnly;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFD),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE7EDF5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'VÌ SAO BẠN CÓ QUYỀN DÙNG',
              style: TextStyle(
                color: _soft,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: .85,
              ),
            ),
            const SizedBox(height: 7),
            if (!sharedOnly)
              _ReasonRow(
                icon: Icons.key_rounded,
                title: 'Bộ thẻ đã kích hoạt',
                detail: offline
                    ? 'Đã xác minh trong lần kết nối gần nhất'
                    : 'Không hết hạn cùng gói dịch vụ',
              ),
            if (!sharedOnly) const Divider(height: 1, color: _border),
            _ReasonRow(
              icon: Icons.group_outlined,
              title: 'Chia sẻ trong gia đình',
              detail: compact
                  ? 'Không chuyển quyền sở hữu'
                  : 'Quyền dùng không chuyển quyền sở hữu',
            ),
          ],
        ),
      );
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: _navy, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: _soft,
                      fontSize: 10.8,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF9AA7B7),
              size: 19,
            ),
          ],
        ),
      );
}

class _SharedDetailBody extends StatelessWidget {
  const _SharedDetailBody();

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE7F8F6), Color(0xFFF1F6FF)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
                bottomRight: Radius.circular(10),
                bottomLeft: Radius.circular(28),
              ),
              border: Border.all(color: const Color(0x3301AAA6)),
            ),
            child: const Row(
              children: [
                _DetailIconBox(
                  icon: Icons.diversity_1_outlined,
                  background: _surface,
                  foreground: Color(0xFF007D79),
                ),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bạn được dùng trong gia đình',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Quyền này đang hoạt động và chỉ áp dụng trong phạm vi được chia sẻ.',
                        style: TextStyle(
                          color: _soft,
                          fontSize: 11.5,
                          height: 1.38,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                _TinyStatusDot(),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const _DetailBanner(
            icon: Icons.visibility_off_outlined,
            text: 'Thông tin người sở hữu được giữ riêng tư',
          ),
          const SizedBox(height: 10),
          const _EntitlementReasonList(
            offline: false,
            sharedOnly: true,
            compact: false,
          ),
        ],
      );
}

class _DetailLoadingBody extends StatelessWidget {
  const _DetailLoadingBody();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Skeleton(width: 152, height: 12),
            SizedBox(height: 13),
            _Skeleton(width: double.infinity, height: 92, radius: 21),
            SizedBox(height: 12),
            _Skeleton(width: double.infinity, height: 68, radius: 18),
            SizedBox(height: 15),
            _Skeleton(width: 176, height: 10),
            SizedBox(height: 10),
            _Skeleton(width: double.infinity, height: 42, radius: 14),
            SizedBox(height: 8),
            _Skeleton(width: double.infinity, height: 42, radius: 14),
          ],
        ),
      );
}

class _DetailIssueBody extends StatelessWidget {
  const _DetailIssueBody({required this.spec, required this.surfaceId});

  final SurfaceSpec spec;
  final String surfaceId;

  @override
  Widget build(BuildContext context) {
    final signingIn = surfaceId == 'detail-signin';
    final recoverable = surfaceId == 'detail-refresh';
    final icon = signingIn
        ? Icons.lock_outline_rounded
        : recoverable
            ? Icons.sync_problem_rounded
            : Icons.shield_outlined;
    final note = signingIn
        ? 'Chi tiết đã được che cho đến khi bạn đăng nhập lại.'
        : recoverable
            ? 'Thông tin đã xác minh trước đó không bị xóa.'
            : 'Chỉ phần chưa xác minh được tạm ẩn.';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
          bottomLeft: Radius.circular(10),
        ),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10081A36),
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        children: [
          _IssueOrbit(icon: icon, recoverable: recoverable),
          const SizedBox(height: 12),
          Text(
            note,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _ink,
              fontSize: 13,
              height: 1.42,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.lead,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _soft, fontSize: 11.5, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _IssueOrbit extends StatelessWidget {
  const _IssueOrbit({required this.icon, required this.recoverable});

  final IconData icon;
  final bool recoverable;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 104,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 156,
              height: 66,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x22018BFD)),
                borderRadius:
                    const BorderRadius.all(Radius.elliptical(156, 66)),
              ),
            ),
            Transform.rotate(
              angle: -.45,
              child: Container(
                width: 82,
                height: 104,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0x2201AAA6)),
                  borderRadius:
                      const BorderRadius.all(Radius.elliptical(82, 104)),
                ),
              ),
            ),
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: recoverable
                    ? const Color(0xFFFFF3D9)
                    : const Color(0xFFEAF1FA),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: recoverable ? const Color(0xFF825800) : _navy,
                size: 27,
              ),
            ),
          ],
        ),
      );
}

class _DetailIconBox extends StatelessWidget {
  const _DetailIconBox({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: foreground, size: 21),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F8F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF007D79),
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class _OwnershipComposition extends StatelessWidget {
  const _OwnershipComposition({
    required this.spec,
    required this.scenario,
    required this.tablet,
  });
  final SurfaceSpec spec;
  final RenderScenario scenario;
  final bool tablet;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 22),
          Text(
            spec.eyebrow,
            style: const TextStyle(
              color: Color(0xFF007D79),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            spec.title,
            style: TextStyle(
              color: _navy,
              fontSize: tablet ? 36 : 30,
              height: 1.14,
              fontWeight: FontWeight.w800,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.lead,
            style: const TextStyle(color: _soft, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 18),
          const _OwnershipTabs(),
          const SizedBox(height: 12),
          if (spec.panel == PanelKind.skeleton)
            const _OwnershipSkeleton()
          else
            _Panel(spec: spec),
          const SizedBox(height: 14),
          _Actions(spec: spec, tablet: tablet),
        ],
      );
}

class _OwnershipTabs extends StatelessWidget {
  const _OwnershipTabs();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: 46,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFEDF2F8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Color(0x10081A36), blurRadius: 10),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Quyền sở hữu',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Quyền sử dụng',
                  style: TextStyle(
                    color: _soft,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _OwnershipSkeleton extends StatelessWidget {
  const _OwnershipSkeleton();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _border),
        ),
        child: const Column(
          children: [
            _OwnershipSkeletonRow(),
            Divider(height: 22, color: _border),
            _OwnershipSkeletonRow(),
            Divider(height: 22, color: _border),
            _OwnershipSkeletonRow(),
          ],
        ),
      );
}

class _OwnershipSkeletonRow extends StatelessWidget {
  const _OwnershipSkeletonRow();
  @override
  Widget build(BuildContext context) => const Row(
        children: [
          _Skeleton(width: 48, height: 48, radius: 15),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Skeleton(width: 148, height: 12),
                SizedBox(height: 8),
                _Skeleton(width: 218, height: 9),
              ],
            ),
          ),
          SizedBox(width: 12),
          _Skeleton(width: 22, height: 22, radius: 11),
        ],
      );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.tablet});
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(tablet ? 56 : 20, 12, tablet ? 56 : 20, 2),
      child: SizedBox(
        height: 46,
        child: Row(
          children: [
            const _CircleButton(
              icon: Icons.arrow_back_rounded,
              semanticLabel: 'Quay lại',
            ),
            Expanded(
              child: Semantics(
                image: true,
                label: 'Active Playbook',
                child: Center(
                  child: RawImage(
                    image: batchABrandLogo,
                    width: 38,
                    height: 38,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(
              width: 72,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Trợ giúp',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.semanticLabel});
  final IconData icon;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _surface,
          shape: BoxShape.circle,
          border: Border.all(color: _border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F081A36),
              blurRadius: 18,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: const Icon(Icons.arrow_back_rounded, color: _navy, size: 20),
      ),
    );
  }
}

class _ActivationStage extends StatelessWidget {
  const _ActivationStage({
    required this.kind,
    required this.compact,
    required this.reducedMotion,
    required this.tablet,
  });
  final StageKind kind;
  final bool compact;
  final bool reducedMotion;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    final height = compact
        ? 112.0
        : tablet
            ? 204.0
            : 150.0;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _StagePainter(kind: kind, compact: compact, tablet: tablet),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.kind,
    required this.compact,
    required this.tablet,
  });
  final StageKind kind;
  final bool compact;
  final bool tablet;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + (compact ? 0 : 3));
    final compactScale = (size.width / 260).clamp(.43, .72).toDouble();
    final scale = compact
        ? compactScale
        : tablet
            ? 1.22
            : 1.0;
    if (kind == StageKind.scan) {
      _paintScan(canvas, center, scale);
      return;
    }
    final aura = Paint()
      ..shader = const RadialGradient(
        colors: [_surface, Color(0xFFE8FBFA), Color(0x00E8FBFA)],
        stops: [0, .52, 1],
      ).createShader(Rect.fromCircle(center: center, radius: 92 * scale));
    canvas.drawCircle(center, 92 * scale, aura);
    final orbit = Paint()
      ..color = (kind == StageKind.recalled || kind == StageKind.blocked)
          ? const Color(0x3DFD5149)
          : const Color(0x4701AAA6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.13);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 248 * scale,
        height: 104 * scale,
      ),
      orbit,
    );
    canvas.restore();
    final orbitTwo = Paint()
      ..color = const Color(0x33018BFD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, 70 * scale, orbitTwo);
    _paintConnection(canvas, center, scale);
    _paintPack(
      canvas,
      center + Offset(-44 * scale, 2),
      scale,
      subdued: kind == StageKind.loading || kind == StageKind.blocked,
    );
    _paintSlip(
      canvas,
      center + Offset(45 * scale, 1),
      scale,
      subdued: kind == StageKind.recalled ||
          kind == StageKind.claimed ||
          kind == StageKind.blocked,
    );
    _paintSignal(canvas, center + Offset(35 * scale, 25 * scale), scale);
  }

  void _paintConnection(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x0001AAA6), Color(0xAA01AAA6), Color(0x0001AAA6)],
      ).createShader(
        Rect.fromCenter(center: center, width: 110 * scale, height: 1),
      );
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 110 * scale, height: 1),
      paint,
    );
  }

  void _paintPack(
    Canvas canvas,
    Offset center,
    double scale, {
    bool subdued = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.08);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: 72 * scale,
        height: 82 * scale,
      ),
      Radius.circular(22 * scale),
    );
    canvas.drawRRect(
      rect.shift(Offset(0, 7 * scale)),
      Paint()..color = const Color(0x2001235E),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: subdued
              ? [const Color(0xFF8290A2), const Color(0xFFA8B2BF)]
              : [_navy, const Color(0xFF0A4D96)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect.outerRect),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = _surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * scale,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-21 * scale, -24 * scale, 42 * scale, 22 * scale),
        Radius.circular(9 * scale),
      ),
      Paint()..color = _surface.withAlpha(242),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-20 * scale, 15 * scale, 40 * scale, 8 * scale),
        Radius.circular(5 * scale),
      ),
      Paint()..color = _surface.withAlpha(205),
    );
    canvas.restore();
  }

  void _paintSlip(
    Canvas canvas,
    Offset center,
    double scale, {
    bool subdued = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(.08);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: 86 * scale,
        height: 68 * scale,
      ),
      Radius.circular(18 * scale),
    );
    canvas.drawRRect(
      rect.shift(Offset(0, 6 * scale)),
      Paint()..color = const Color(0x1D081A36),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = subdued ? const Color(0xFFF0F2F5) : const Color(0xFFFFFDF9),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = _surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * scale,
    );
    final keyColor = subdued ? const Color(0xFF9CA7B5) : _teal;
    canvas.drawCircle(
      Offset(-22 * scale, -10 * scale),
      7 * scale,
      Paint()
        ..color = keyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * scale,
    );
    canvas.drawLine(
      Offset(-22 * scale, -3 * scale),
      Offset(-22 * scale, 8 * scale),
      Paint()
        ..color = keyColor
        ..strokeWidth = 2.5 * scale
        ..strokeCap = StrokeCap.round,
    );
    final dotPaint = Paint()..color = subdued ? const Color(0xFF9CA7B5) : _navy;
    for (var i = 0; i < 4; i++)
      canvas.drawCircle(
        Offset((5 + i * 9) * scale, 13 * scale),
        2.1 * scale,
        dotPaint,
      );
    canvas.restore();
  }

  void _paintSignal(Canvas canvas, Offset center, double scale) {
    var color = _teal;
    IconData icon = Icons.check_rounded;
    if (kind == StageKind.recalled || kind == StageKind.blocked) {
      color = _coral;
      icon = Icons.priority_high_rounded;
    }
    if (kind == StageKind.claimed) {
      color = const Color(0xFFFFF1D5);
      icon = Icons.info_outline_rounded;
    }
    if (kind == StageKind.processing || kind == StageKind.loading) {
      color = _surface;
      icon = Icons.more_horiz_rounded;
    }
    canvas.drawCircle(
      center,
      19 * scale,
      Paint()..color = const Color(0x23081A36),
    );
    canvas.drawCircle(center, 17 * scale, Paint()..color = _surface);
    canvas.drawCircle(center, 13 * scale, Paint()..color = color);
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: kind == StageKind.claimed
              ? _navy
              : (kind == StageKind.processing || kind == StageKind.loading)
                  ? _teal
                  : _surface,
          fontSize: 15 * scale,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    painter.layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  void _paintScan(Canvas canvas, Offset center, double scale) {
    final rect = RRect.fromRectAndCorners(
      Rect.fromCenter(center: center, width: 230 * scale, height: 126 * scale),
      topLeft: Radius.circular(34 * scale),
      topRight: Radius.circular(34 * scale),
      bottomRight: Radius.circular(34 * scale),
      bottomLeft: Radius.circular(10 * scale),
    );
    canvas.drawRRect(
      rect.shift(Offset(0, 9 * scale)),
      Paint()..color = const Color(0x2506142D),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [_night, Color(0xFF0A315F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect.outerRect),
    );
    final guide = RRect.fromRectAndCorners(
      Rect.fromCenter(center: center, width: 148 * scale, height: 82 * scale),
      topLeft: Radius.circular(21 * scale),
      topRight: Radius.circular(21 * scale),
      bottomRight: Radius.circular(21 * scale),
      bottomLeft: Radius.circular(6 * scale),
    );
    canvas.drawRRect(
      guide,
      Paint()
        ..color = _surface.withAlpha(235)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * scale,
    );
    canvas.drawLine(
      center + Offset(-49 * scale, 0),
      center + Offset(49 * scale, 0),
      Paint()
        ..color = _teal
        ..strokeWidth = 2 * scale
        ..strokeCap = StrokeCap.round,
    );
    final slip = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 52 * scale, height: 60 * scale),
      Radius.circular(14 * scale),
    );
    canvas.drawRRect(slip, Paint()..color = const Color(0x1AFFFFFF));
    for (var i = 0; i < 3; i++)
      canvas.drawCircle(
        center + Offset((-9 + i * 9) * scale, 14 * scale),
        1.8 * scale,
        Paint()..color = _surface.withAlpha(220),
      );
  }

  @override
  bool shouldRepaint(covariant _StagePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.compact != compact ||
      oldDelegate.tablet != tablet;
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.spec, required this.tablet});
  final SurfaceSpec spec;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          spec.eyebrow,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF007D79),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          spec.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _navy,
            fontSize: tablet ? 36 : 29,
            height: 1.16,
            fontWeight: FontWeight.w800,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 7),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 520),
          child: Text(
            spec.lead,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _soft,
              fontSize: tablet ? 15 : 14,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.spec});
  final SurfaceSpec spec;

  @override
  Widget build(BuildContext context) {
    switch (spec.panel) {
      case PanelKind.steps:
        return _Card(
          child: Column(
            children: [
              for (var i = 0; i < spec.items.length; i++)
                _StepRow(index: i + 1, text: spec.items[i]),
            ],
          ),
        );
      case PanelKind.permission:
        return _Card(
          child: Column(
            children: [
              for (final item in spec.items) _PermissionRow(text: item),
            ],
          ),
        );
      case PanelKind.scanHint:
        return _Card(
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8FBFA),
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                ),
                child: const Icon(
                  Icons.center_focus_strong_rounded,
                  color: Color(0xFF007D79),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MessageCopy(
                  title: spec.panelTitle!,
                  body: spec.panelBody!,
                ),
              ),
            ],
          ),
        );
      case PanelKind.form:
        return _FormCard(spec: spec);
      case PanelKind.progress:
        return _Card(
          child: Column(
            children: [
              const SizedBox(height: 4),
              const SizedBox(
                width: 46,
                height: 46,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  color: _teal,
                  backgroundColor: Color(0xFFDCE5EF),
                ),
              ),
              const SizedBox(height: 14),
              _MessageCopy(
                title: spec.panelTitle!,
                body: spec.panelBody!,
                centered: true,
              ),
              const SizedBox(height: 2),
            ],
          ),
        );
      case PanelKind.message:
        return _MessageCard(spec: spec);
      case PanelKind.skeleton:
        return const _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Skeleton(width: 138, height: 13),
              SizedBox(height: 11),
              _Skeleton(width: 260, height: 10),
              SizedBox(height: 18),
              _Skeleton(width: double.infinity, height: 78, radius: 18),
            ],
          ),
        );
    }
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.color = _surface,
    this.borderColor = _border,
  });
  final Widget child;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12081A36),
                blurRadius: 34,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
      );
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.text});
  final int index;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: index == 3 ? 0 : 10),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFE4F7F3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: Color(0xFF007D79),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFFE8FBFA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF007D79),
                size: 17,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.spec});
  final SurfaceSpec spec;

  @override
  Widget build(BuildContext context) {
    final invalid = spec.tone == Tone.blocking;
    return _Card(
      color: invalid ? const Color(0xFFFFFBF5) : _surface,
      borderColor: invalid ? const Color(0x66FDA504) : _border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mã kích hoạt riêng',
            style: TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: invalid ? const Color(0xFFFFFCF8) : _surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color:
                    invalid ? const Color(0xFFD58A00) : const Color(0xFFBAC8DC),
                width: 1.4,
              ),
            ),
            child: const Text(
              '••••  ••••  ••••',
              style: TextStyle(
                color: Color(0xFF7D8B9E),
                fontSize: 17,
                letterSpacing: 2.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.panelBody ?? 'Giữ nguyên chữ và số như trên phần đóng gói.',
            style: TextStyle(
              color: invalid ? const Color(0xFF7A4B00) : _soft,
              fontSize: 12,
              height: 1.45,
              fontWeight: invalid ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.spec});
  final SurfaceSpec spec;

  @override
  Widget build(BuildContext context) {
    final (background, borderColor, iconColor, icon) = switch (spec.tone) {
      Tone.warning => (
          const Color(0xFFFFFBF3),
          const Color(0x55FDA504),
          const Color(0xFF8A5A00),
          Icons.info_outline_rounded,
        ),
      Tone.blocking => (
          const Color(0xFFFFFAF7),
          _border,
          const Color(0xFFA9342E),
          Icons.priority_high_rounded,
        ),
      Tone.success => (
          const Color(0xFFF7FFFD),
          const Color(0x4401AAA6),
          const Color(0xFF007D79),
          Icons.check_rounded,
        ),
      Tone.info => (
          const Color(0xFFF7FBFF),
          const Color(0x44018BFD),
          _navy,
          Icons.lock_outline_rounded,
        ),
      Tone.neutral => (_surface, _border, _navy, Icons.info_outline_rounded),
    };
    return _Card(
      color: background,
      borderColor: borderColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(24),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _MessageCopy(title: spec.panelTitle!, body: spec.panelBody!),
          ),
        ],
      ),
    );
  }
}

class _MessageCopy extends StatelessWidget {
  const _MessageCopy({
    required this.title,
    required this.body,
    this.centered = false,
  });
  final String title;
  final String body;
  final bool centered;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment:
            centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: const TextStyle(
              color: _navy,
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: const TextStyle(
              color: _soft,
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width, required this.height, this.radius = 8});
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFE7EDF5),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

class _Assurance extends StatelessWidget {
  const _Assurance({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FFFE),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0x3301AAA6)),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8FBFA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF007D79),
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: _soft,
                    fontSize: 11,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.spec, required this.tablet});
  final SurfaceSpec spec;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    final primary = Container(
      height: 52,
      decoration: BoxDecoration(
        color: spec.primaryDisabled ? const Color(0xFFE8EDF3) : _navy,
        borderRadius: BorderRadius.circular(16),
        boxShadow: spec.primaryDisabled
            ? null
            : const [
                BoxShadow(
                  color: Color(0x2401235E),
                  blurRadius: 20,
                  offset: Offset(0, 9),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Text(
        spec.primary,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: spec.primaryDisabled ? const Color(0xFF718096) : _surface,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    final secondary = spec.secondary == null
        ? null
        : Container(
            height: 48,
            decoration: BoxDecoration(
              color: tablet ? _surface : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: tablet ? Border.all(color: _border) : null,
            ),
            alignment: Alignment.center,
            child: Text(
              spec.secondary!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _navy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: tablet && secondary != null
          ? Row(
              children: [
                Expanded(flex: 4, child: primary),
                const SizedBox(width: 10),
                Expanded(flex: 3, child: secondary),
              ],
            )
          : Column(children: [primary, if (secondary != null) secondary]),
    );
  }
}
