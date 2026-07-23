import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const bool _goldenReviewEnabled = bool.fromEnvironment('AP_GOLDEN_REVIEW');
const ApStateCopy _stateCopy = ApStateCopy(
  loading: 'Đang tải nội dung',
  emptyTitle: 'Chưa có nội dung',
  emptyMessage: 'Nội dung sẽ xuất hiện khi đã sẵn sàng.',
  offlineWithCache: 'Không có kết nối mạng. Nội dung đã lưu vẫn có thể xem.',
  offlineWithoutCacheTitle: 'Chưa thể tải nội dung',
  offlineWithoutCacheMessage: 'Chưa có bản đã lưu.',
  recoverableErrorTitle: 'Chưa tải được nội dung',
  recoverableErrorMessage: 'Bạn có thể thử lại.',
  blockingErrorTitle: 'Chưa thể tiếp tục',
  blockingErrorMessage: 'Dữ liệu chưa bị thay đổi.',
  permissionRequiredTitle: 'Cần quyền truy cập',
  permissionRequiredMessage: 'Hãy cho phép để tiếp tục.',
  permissionDeniedTitle: 'Quyền truy cập chưa được cho phép',
  permissionDeniedMessage: 'Bạn có thể tiếp tục theo cách khác.',
  sessionExpiredTitle: 'Cần đăng nhập lại',
  sessionExpiredMessage: 'Dữ liệu đã lưu không bị xoá.',
  readOnlyTitle: 'Chỉ có thể xem',
  readOnlyMessage: 'Bạn chưa thể thay đổi nội dung.',
  retryAction: 'Thử lại',
  permissionAction: 'Cho phép truy cập',
  signInAction: 'Đăng nhập lại',
);

Widget _candidate({
  required Widget child,
  Size viewport = ApGoldenViewports.mobileMedium,
  double textScale = ApGoldenTextScales.normal,
  bool reducedMotion = false,
}) => MaterialApp(
  theme: ApTheme.light(),
  home: ApGoldenHarness(
    logicalSize: viewport,
    textScale: textScale,
    reducedMotion: reducedMotion,
    child: child,
  ),
);

void main() {
  for (final Size viewport in <Size>[
    ...ApGoldenViewports.mobile,
    ApGoldenViewports.tablet,
  ]) {
    for (final double textScale in ApGoldenTextScales.all) {
      testWidgets('Vietnamese typography candidate ${viewport.width}x'
          '${viewport.height} at $textScale', (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(viewport);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          _candidate(
            viewport: viewport,
            textScale: textScale,
            child: const ApPageScaffold(
              body: ApSafeScrollView(
                child: ApSection(
                  title: 'Tiếng Việt rõ ràng ở mọi kích thước',
                  child: Text(
                    'Bé khám phá chú hươu cao cổ, quả bưởi và '
                    'những điều kỳ diệu dịu dàng.',
                  ),
                ),
              ),
            ),
          ),
        );

        await expectLater(
          find.byType(ApPageScaffold),
          matchesGoldenFile(
            'pending/vietnamese-${viewport.width.toInt()}x'
            '${viewport.height.toInt()}-$textScale.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }

  final List<(String, ApScreenState<String>)> states =
      <(String, ApScreenState<String>)>[
        ('initial', const ApScreenInitial<String>()),
        ('loading', const ApScreenLoading<String>()),
        ('content', const ApScreenContent<String>('Nội dung minh hoạ')),
        ('empty', const ApScreenEmpty<String>()),
        (
          'offline-with-cache',
          const ApScreenOfflineWithCache<String>('Nội dung đã lưu'),
        ),
        ('offline-without-cache', const ApScreenOfflineWithoutCache<String>()),
        (
          'recoverable-error',
          const ApScreenRecoverableError<String>(
            ApFailure(code: ApErrorCode.timeout, message: 'synthetic'),
          ),
        ),
        (
          'blocking-error',
          const ApScreenBlockingError<String>(
            ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
          ),
        ),
        ('permission-required', const ApScreenPermissionRequired<String>()),
        ('permission-denied', const ApScreenPermissionDenied<String>()),
        ('session-expired', const ApScreenSessionExpired<String>()),
        ('read-only', const ApScreenReadOnly<String>('Nội dung chỉ để xem')),
      ];

  for (final (String id, ApScreenState<String> state) in states) {
    testWidgets('common state candidate $id', (WidgetTester tester) async {
      await tester.pumpWidget(
        _candidate(
          child: ApPageScaffold(
            body: ApStateView<String>(
              state: state,
              copy: _stateCopy,
              initialBuilder: (BuildContext context) =>
                  const Center(child: Text('Sẵn sàng')),
              contentBuilder: (BuildContext context, String value) =>
                  Center(child: Text(value)),
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(ApPageScaffold),
        matchesGoldenFile('pending/state-$id-390x844.png'),
      );
    }, skip: !_goldenReviewEnabled);
  }

  final List<(String, Widget)> shellCandidates = <(String, Widget)>[
    (
      'parent',
      const ApParentShell(
        title: 'Khu vực phụ huynh',
        body: Center(child: Text('Thông tin rõ ràng và bình tĩnh')),
      ),
    ),
    (
      'play',
      const ApPlayShell(
        title: 'Khoảnh khắc khám phá',
        backLabel: 'Quay lại',
        body: Center(child: Text('Một lựa chọn chính')),
      ),
    ),
    (
      'scan',
      const ApScanShell(
        title: 'Đưa thẻ vào khung hình',
        closeLabel: 'Đóng',
        body: Center(child: Text('Khung hình không được lưu')),
      ),
    ),
    (
      'onboarding',
      const ApOnboardingShell(
        title: 'Chào mừng gia đình',
        body: Text('Mọi bước đều có thể dừng lại.'),
      ),
    ),
    (
      'modal',
      const ApModalShell(
        title: 'Thông tin',
        closeLabel: 'Đóng',
        body: Center(child: Text('Dữ liệu chưa bị thay đổi.')),
      ),
    ),
  ];

  for (final (String id, Widget shell) in shellCandidates) {
    testWidgets('explicit shell candidate $id', (WidgetTester tester) async {
      await tester.pumpWidget(_candidate(child: shell));
      await expectLater(
        find.byType(ApPageScaffold),
        matchesGoldenFile('pending/shell-$id-390x844.png'),
      );
    }, skip: !_goldenReviewEnabled);
  }

  testWidgets('header variants candidate', (WidgetTester tester) async {
    await tester.pumpWidget(
      _candidate(
        child: ApPageScaffold(
          body: ApSafeScrollView(
            child: Column(
              children: <Widget>[
                const ApBrandHeader(title: 'Active Playbook'),
                const ApParentAppBar(title: 'Khu vực phụ huynh'),
                ApPlayHeader(
                  title: 'Khoảnh khắc khám phá',
                  backLabel: 'Quay lại',
                ),
                ApScanOverlayHeader(title: 'Quét thẻ', closeLabel: 'Đóng'),
                ApModalHeader(title: 'Thông tin', closeLabel: 'Đóng'),
                const ApTrustCenterHeader(title: 'Quyền riêng tư'),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(ApPageScaffold),
      matchesGoldenFile('pending/header-variants-390x844.png'),
    );
  }, skip: !_goldenReviewEnabled);

  testWidgets('reduced-motion candidate', (WidgetTester tester) async {
    await tester.pumpWidget(
      _candidate(
        reducedMotion: true,
        child: const ApPageScaffold(
          body: ApStatusBanner(
            message: 'Giảm chuyển động đang bật.',
            semanticLabel: 'Giảm chuyển động đang bật.',
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(ApPageScaffold),
      matchesGoldenFile('pending/reduced-motion-390x844.png'),
    );
  }, skip: !_goldenReviewEnabled);
}
