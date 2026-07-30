import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/data_transparency/application/data_transparency_controller.dart';
import 'package:family_mobile/features/household/data_transparency/domain/data_transparency.dart';
import 'package:family_mobile/features/household/data_transparency/presentation/data_transparency_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('F-007 opening is transparent and keeps one primary action', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    expect(find.byType(ApTrustDataHeader), findsOneWidget);
    expect(find.text('MINH BẠCH NGAY TỪ ĐẦU'), findsOneWidget);
    expect(find.text('Bạn luôn biết điều gì được dùng'), findsOneWidget);
    expect(find.text('Màn này chưa lưu thay đổi'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Xem các lựa chọn'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('choices require confirmation before invoking a destination', (
    WidgetTester tester,
  ) async {
    var choicesRequested = 0;
    await _pumpScreen(tester, onChoicesRequested: () => choicesRequested += 1);

    await _tapPrimary(tester, 'Xem các lựa chọn');
    await tester.pumpAndSettle();

    expect(find.text('Bạn muốn xem từng lựa chọn?'), findsOneWidget);
    expect(
      find.text('Mở phần tiếp theo không đồng nghĩa với chấp thuận.'),
      findsOneWidget,
    );
    expect(choicesRequested, 0);

    await _tapPrimary(tester, 'Mở phần lựa chọn');
    await tester.pump();
    expect(choicesRequested, 1);
  });

  testWidgets('missing approved choices fail closed after confirmation', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester);

    await _tapPrimary(tester, 'Xem các lựa chọn');
    await tester.pumpAndSettle();
    await _tapPrimary(tester, 'Mở phần lựa chọn');
    await tester.pumpAndSettle();

    expect(find.text('Phần này chưa sẵn sàng'), findsOneWidget);
    expect(find.text('Không có lựa chọn nào được ghi nhận.'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Quay lại'), findsOneWidget);
  });

  testWidgets('all applicable status states explain impact', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      const _StateCopyCase(
        state: ApScreenInitial<DataTransparencyContent>(),
        title: 'Bạn luôn biết điều gì được dùng',
        impact: 'Màn này chưa lưu thay đổi',
      ),
      const _StateCopyCase(
        state: ApScreenLoading<DataTransparencyContent>(),
        title: 'Đang mở phần giải thích',
        impact: 'Không có lựa chọn nào được ghi nhận trong lúc chờ.',
      ),
      const _StateCopyCase(
        state: ApScreenContent<DataTransparencyContent>(
          DataTransparencyReady(),
        ),
        title: 'Bạn có thể xem từng lựa chọn',
        impact: 'Chưa có lựa chọn nào được ghi nhận.',
      ),
      const _StateCopyCase(
        state: ApScreenContent<DataTransparencyContent>(
          DataTransparencyConfirmation(),
        ),
        title: 'Bạn muốn xem từng lựa chọn?',
        impact: 'Chưa có gì được lưu.',
      ),
      const _StateCopyCase(
        state: ApScreenRecoverableError<DataTransparencyContent>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        title: 'Mình thử lại nhé?',
        impact: 'Không có lựa chọn nào được ghi nhận.',
      ),
      const _StateCopyCase(
        state: ApScreenBlockingError<DataTransparencyContent>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        title: 'Phần này chưa sẵn sàng',
        impact: 'Không có lựa chọn nào được ghi nhận.',
      ),
      const _StateCopyCase(
        state: ApScreenOfflineWithoutCache<DataTransparencyContent>(),
        title: 'Kết nối để xem thông tin mới nhất',
        impact: 'Không có lựa chọn nào được lưu khi chưa kết nối.',
      ),
      const _StateCopyCase(
        state: ApScreenSessionExpired<DataTransparencyContent>(),
        title: 'Lần đăng nhập đã hết hạn',
        impact: 'Không có thay đổi nào được gửi.',
      ),
      const _StateCopyCase(
        state: ApScreenReadOnly<DataTransparencyContent>(),
        title: 'Bạn vẫn có thể đọc thông tin',
        impact: 'Xem thông tin không làm thay đổi lựa chọn hiện có.',
      ),
    ]) {
      await _pumpView(
        tester,
        model: DataTransparencyModel(screenState: candidate.state),
      );
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.textContaining(candidate.impact), findsWidgets);
      expect(find.byType(FilledButton), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  for (final double width in <double>[
    320,
    360,
    390,
    430,
    599,
    600,
    839,
    840,
    1024,
    1200,
  ]) {
    testWidgets('reflows without overflow at ${width.toInt()} logical pixels', (
      WidgetTester tester,
    ) async {
      await _pumpView(tester, surfaceSize: Size(width, 960));

      expect(find.text('Bạn luôn biết điều gì được dùng'), findsOneWidget);
      expect(find.text('Xem các lựa chọn'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet owns one continuous background and readable rail', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, surfaceSize: const Size(1024, 1366));

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-trust-identity-background')),
      ),
      const Size(1024, 1366),
    );
    expect(
      tester
          .getSize(
            find.byKey(
              const ValueKey<String>('ap-trust-identity-content-rail'),
            ),
          )
          .width,
      lessThan(1024),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'large text remains scrollable with header and action reachable',
    (WidgetTester tester) async {
      await _pumpView(tester, textScale: 2, surfaceSize: const Size(320, 800));

      await tester.scrollUntilVisible(
        find.text('Xem các lựa chọn'),
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('không bị cắt'), findsOneWidget);
      expect(find.text('Trợ giúp'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reduced motion keeps meaning and zeroes transitions', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, disableAnimations: true);

    expect(find.textContaining('chuyển động không cần thiết'), findsOneWidget);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every((AnimatedSwitcher item) => item.duration == Duration.zero),
      isTrue,
    );
  });

  testWidgets('header and actions meet the preferred touch target', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    for (final Finder finder in <Finder>[
      find.byType(IconButton).first,
      find.widgetWithText(FilledButton, 'Xem các lựa chọn'),
      find.widgetWithText(TextButton, 'Quay lại'),
    ]) {
      final Size size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('visible and accessibility copy excludes internal vocabulary', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);
    final RegExp prohibited = RegExp(
      r'\b(section|state|actor|fixture|token|backend|frontend|api|payload|'
      r'telemetry|session|recovery|fallback|challenge|factor|registry|'
      r'policy|scope|role)\b',
      caseSensitive: false,
    );
    final Iterable<String> visibleCopy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final Iterable<String> accessibilityCopy = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((Semantics widget) => widget.properties.label ?? '')
        .where((String value) => value.isNotEmpty);

    expect(visibleCopy.where(prohibited.hasMatch), isEmpty);
    expect(accessibilityCopy.where(prohibited.hasMatch), isEmpty);
  });

  testWidgets('minimal-data explanation contains no forbidden child inputs', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.textContaining('ngày sinh chính xác'), findsOneWidget);
    expect(find.textContaining('ảnh hoặc giọng nói'), findsOneWidget);
    expect(find.textContaining('nhắm quảng cáo'), findsOneWidget);
  });
}

Future<void> _pumpView(
  WidgetTester tester, {
  DataTransparencyModel? model,
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: ApTheme.light(),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: child!,
      ),
      home: DataTransparencyView(
        model: model ?? DataTransparencyModel.initial(),
        onBack: () {},
        onHelp: () {},
        onPrimary: () {},
        onSecondary: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  VoidCallback? onChoicesRequested,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: ApTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DataTransparencyScreen(
          onBack: () {},
          onHelp: () {},
          onSignIn: () {},
          onChoicesRequested: onChoicesRequested,
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _tapPrimary(WidgetTester tester, String label) async {
  final Finder action = find.widgetWithText(FilledButton, label);
  await tester.scrollUntilVisible(
    action,
    ApSpacing.groupLarge,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(action);
}

final class _StateCopyCase {
  const _StateCopyCase({
    required this.state,
    required this.title,
    required this.impact,
  });

  final ApScreenState<DataTransparencyContent> state;
  final String title;
  final String impact;
}
