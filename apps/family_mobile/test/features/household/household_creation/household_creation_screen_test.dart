import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/household_creation/application/household_creation_controller.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:family_mobile/features/household/household_creation/presentation/household_creation_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('F-008 opening matches the approved first-direction content', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('BẮT ĐẦU GỌN GÀNG'), findsOneWidget);
    expect(find.text('Tạo không gian cho gia đình'), findsOneWidget);
    expect(find.text('Tên hiển thị'), findsOneWidget);
    expect(find.text('Không bắt buộc'), findsOneWidget);
    expect(find.text('Việt Nam'), findsOneWidget);
    expect(find.text('Tiếng Việt'), findsOneWidget);
    expect(
      find.text('Bạn sẽ quản lý không gian này trước tiên'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(FilledButton, 'Tạo không gian gia đình'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('opening the screen performs no create command', (
    WidgetTester tester,
  ) async {
    final _CountingGateway gateway = _CountingGateway();
    await _pumpScreen(tester, gateway: gateway);

    expect(gateway.count, 0);
    expect(find.text('Không gian gia đình đã sẵn sàng'), findsNothing);
  });

  testWidgets(
    'one explicit create reaches success and waits for continuation',
    (WidgetTester tester) async {
      final _CountingGateway gateway = _CountingGateway();
      var completed = 0;
      await _pumpScreen(
        tester,
        gateway: gateway,
        onCompleted: (_) => completed += 1,
      );

      await tester.enterText(find.byType(TextField), 'Nhà Hoa Nắng');
      await _tapPrimary(tester, 'Tạo không gian gia đình');
      await tester.pumpAndSettle();

      expect(gateway.count, 1);
      expect(find.text('Không gian gia đình đã sẵn sàng'), findsOneWidget);
      expect(
        find.text('Chưa có hồ sơ trẻ hoặc lời mời nào được tạo.'),
        findsOneWidget,
      );
      expect(completed, 0);

      await _tapPrimary(tester, 'Tiếp tục');
      expect(completed, 1);
    },
  );

  testWidgets('all applicable command states explain the real data effect', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      _StateCopyCase(
        model: HouseholdCreationModel.initial(),
        title: 'Tạo không gian cho gia đình',
        impact: 'Chưa có hồ sơ trẻ hoặc lời mời nào được tạo ở bước này.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          screenState: ApScreenLoading<HouseholdCreationReceipt>(),
        ),
        title: 'Đang tạo không gian gia đình',
        impact: 'Nút tạo đã được khóa để tránh gửi lặp.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          screenState: ApScreenContent<HouseholdCreationReceipt>(
            HouseholdCreationReceipt(familyId: 'synthetic-family'),
          ),
        ),
        title: 'Không gian gia đình đã sẵn sàng',
        impact: 'Chưa có hồ sơ trẻ hoặc lời mời nào được tạo.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          failureReason: HouseholdCreationFailureReason.timeout,
          screenState: ApScreenRecoverableError<HouseholdCreationReceipt>(
            ApFailure(
              code: ApErrorCode.timeout,
              message: 'synthetic',
              retryable: true,
            ),
          ),
        ),
        title: 'Chưa thể xác nhận kết quả',
        impact: 'Thử lại tiếp tục cùng yêu cầu trước đó để tránh tạo trùng.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          failureReason: HouseholdCreationFailureReason.auditFailed,
          screenState: ApScreenBlockingError<HouseholdCreationReceipt>(
            ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
          ),
        ),
        title: 'Không gian chưa được tạo',
        impact: 'Không có không gian hoặc quyền quản lý một phần được giữ lại.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          failureReason: HouseholdCreationFailureReason.offline,
          screenState: ApScreenOfflineWithoutCache<HouseholdCreationReceipt>(),
        ),
        title: 'Kết nối để tạo không gian',
        impact: 'Ứng dụng không báo hoàn tất khi chưa nhận được phản hồi.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          failureReason: HouseholdCreationFailureReason.accessDenied,
          screenState: ApScreenPermissionDenied<HouseholdCreationReceipt>(),
        ),
        title: 'Bạn chưa thể tạo không gian này',
        impact: 'Không có không gian, hồ sơ trẻ hoặc lời mời nào được tạo.',
      ),
      const _StateCopyCase(
        model: HouseholdCreationModel(
          draft: HouseholdCreationDraft(),
          failureReason: HouseholdCreationFailureReason.sessionExpired,
          screenState: ApScreenSessionExpired<HouseholdCreationReceipt>(),
        ),
        title: 'Lần đăng nhập đã hết hạn',
        impact: 'Thông tin trên màn hình không được gửi lại tự động.',
      ),
    ]) {
      await _pumpView(tester, model: candidate.model);
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.textContaining(candidate.impact), findsWidgets);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('member limit remains blocking with no commerce promise', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: const HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        failureReason: HouseholdCreationFailureReason.memberLimit,
        screenState: ApScreenBlockingError<HouseholdCreationReceipt>(
          ApFailure(code: ApErrorCode.conflict, message: 'synthetic'),
        ),
      ),
    );

    expect(
      find.text('Bạn đã đạt số không gian gia đình có thể tham gia.'),
      findsOneWidget,
    );
    expect(find.textContaining('nâng gói'), findsOneWidget);
    expect(find.textContaining('mua thêm'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'\d+[.,]?\d*\s*(₫|đ|VND)')),
      findsNothing,
    );
  });

  testWidgets('denied and expired states hide the local draft field', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<HouseholdCreationReceipt> state
        in <ApScreenState<HouseholdCreationReceipt>>[
          const ApScreenPermissionDenied<HouseholdCreationReceipt>(),
          const ApScreenSessionExpired<HouseholdCreationReceipt>(),
        ]) {
      await _pumpView(
        tester,
        model: HouseholdCreationModel(
          draft: const HouseholdCreationDraft(displayName: 'Tên riêng'),
          screenState: state,
        ),
      );
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Tên riêng'), findsNothing);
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

      expect(find.text('Tạo không gian cho gia đình'), findsOneWidget);
      expect(find.text('Tạo không gian gia đình'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('short viewport remains scrollable above an open keyboard', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, surfaceSize: const Size(390, 520));

    await tester.scrollUntilVisible(
      find.byType(TextField),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(() => tester.view.resetViewInsets());
    await tester.pump();
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Tạo không gian gia đình'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Tạo không gian gia đình'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet owns one continuous background and adaptive rail', (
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

  testWidgets('large text keeps header, settings, and action reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, textScale: 2, surfaceSize: const Size(320, 800));

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Tạo không gian gia đình'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Việt Nam'), findsOneWidget);
    expect(find.text('Tiếng Việt'), findsOneWidget);
    expect(find.text('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion preserves meaning and zeroes transitions', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, disableAnimations: true);

    expect(find.textContaining('chuyển động trang trí'), findsOneWidget);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every((AnimatedSwitcher item) => item.duration == Duration.zero),
      isTrue,
    );
  });

  testWidgets('header, input, and actions meet minimum touch geometry', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    for (final Finder finder in <Finder>[
      find.byType(IconButton).first,
      find.byType(TextField),
      find.widgetWithText(FilledButton, 'Tạo không gian gia đình'),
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

  testWidgets('F-008 asks for no child data or invitation recipient', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.textContaining('ngày sinh'), findsNothing);
    expect(find.textContaining('ảnh'), findsNothing);
    expect(find.textContaining('giọng nói'), findsNothing);
    expect(find.textContaining('email người được mời'), findsNothing);
  });
}

Future<void> _pumpView(
  WidgetTester tester, {
  HouseholdCreationModel? model,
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
      home: HouseholdCreationView(
        model: model ?? HouseholdCreationModel.initial(),
        onBack: () {},
        onHelp: () {},
        onNameChanged: (_) {},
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
  required HouseholdCreationGateway gateway,
  ValueChanged<HouseholdCreationReceipt>? onCompleted,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [householdCreationGatewayProvider.overrideWithValue(gateway)],
      child: MaterialApp(
        theme: ApTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HouseholdCreationScreen(
          onBack: () {},
          onHelp: () {},
          onSignIn: () {},
          onCompleted: onCompleted,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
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

final class _CountingGateway implements HouseholdCreationGateway {
  var count = 0;

  @override
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  ) async {
    count += 1;
    return const HouseholdCreationGatewaySucceeded(
      HouseholdCreationReceipt(familyId: 'synthetic-family'),
    );
  }
}

final class _StateCopyCase {
  const _StateCopyCase({
    required this.model,
    required this.title,
    required this.impact,
  });

  final HouseholdCreationModel model;
  final String title;
  final String impact;
}
