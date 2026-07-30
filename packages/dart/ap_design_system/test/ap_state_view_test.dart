import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ApStateCopy _copy = ApStateCopy(
  loading: 'Đang tải nội dung',
  emptyTitle: 'Chưa có nội dung',
  emptyMessage: 'Nội dung sẽ xuất hiện khi sẵn sàng.',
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

void main() {
  testWidgets('renders every common state through one exhaustive renderer', (
    WidgetTester tester,
  ) async {
    final List<ApScreenState<String>> states = <ApScreenState<String>>[
      const ApScreenInitial<String>(),
      const ApScreenLoading<String>(),
      const ApScreenContent<String>('Nội dung'),
      const ApScreenEmpty<String>(),
      const ApScreenOfflineWithCache<String>('Đã lưu'),
      const ApScreenOfflineWithoutCache<String>(),
      const ApScreenRecoverableError<String>(
        ApFailure(code: ApErrorCode.timeout, message: 'synthetic'),
      ),
      const ApScreenBlockingError<String>(
        ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      ),
      const ApScreenPermissionRequired<String>(),
      const ApScreenPermissionDenied<String>(),
      const ApScreenSessionExpired<String>(),
      const ApScreenReadOnly<String>('Chỉ xem'),
    ];

    for (final ApScreenState<String> state in states) {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            height: 800,
            child: ApStateView<String>(
              state: state,
              copy: _copy,
              initialBuilder: (BuildContext context) => const Text('Ban đầu'),
              contentBuilder: (BuildContext context, String value) =>
                  Text(value),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('cached and read-only content work inside a scroll view', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<String> state in <ApScreenState<String>>[
      const ApScreenOfflineWithCache<String>('Đã lưu'),
      const ApScreenReadOnly<String>('Chỉ xem'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(
            child: ApStateView<String>(
              state: state,
              copy: _copy,
              contentBuilder: (BuildContext context, String value) =>
                  Text(value),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('custom renderer preserves the resolved common state', (
    WidgetTester tester,
  ) async {
    const ApScreenState<String> state = ApScreenSessionExpired<String>();
    await tester.pumpWidget(
      MaterialApp(
        home: ApStateView<String>.custom(
          state: state,
          customBuilder:
              (BuildContext context, ApScreenState<String> resolvedState) =>
                  Text(resolvedState.runtimeType.toString()),
        ),
      ),
    );

    expect(find.text('ApScreenSessionExpired<String>'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
