import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/bootstrap/application/identity_bootstrap_controller.dart';
import 'package:family_mobile/features/identity/bootstrap/presentation/identity_bootstrap_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses the system shell, state renderer, logo, and tokens', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const ApScreenInitial<IdentityBootstrapReady>());

    expect(find.byType(ApTrustLaunchShell), findsOneWidget);
    expect(find.byType(ApStateView<IdentityBootstrapReady>), findsOneWidget);
    expect(find.byType(ApLogo), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Sẵn sàng trên thiết bị này. '
        'Chưa có thay đổi nào khi bạn chưa chọn tiếp tục',
      ),
      findsOneWidget,
    );
    expect(find.text('Mọi thứ đã sẵn sàng'), findsOneWidget);
  });

  testWidgets('continues to the destination returned by bootstrap', (
    WidgetTester tester,
  ) async {
    IdentityBootstrapDestination? selected;
    await _pump(
      tester,
      const ApScreenContent<IdentityBootstrapReady>(
        IdentityBootstrapReady(
          destination: IdentityBootstrapDestination.parentHome,
          completed: true,
        ),
      ),
      onContinue: (IdentityBootstrapDestination value) => selected = value,
    );

    await tester.tap(find.text('Tiếp tục'));
    expect(selected, IdentityBootstrapDestination.parentHome);
    expect(find.text('Đã chuẩn bị xong'), findsOneWidget);
  });

  testWidgets('offline explains impact and provides two safe actions', (
    WidgetTester tester,
  ) async {
    var retryCount = 0;
    var offlineCount = 0;
    await _pump(
      tester,
      const ApScreenOfflineWithoutCache<IdentityBootstrapReady>(),
      onRetry: () => retryCount += 1,
      onUseOffline: () => offlineCount += 1,
    );

    expect(find.text('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('Chưa có thay đổi nào được gửi'), findsOneWidget);
    await tester.tap(find.text('Thử kết nối lại'));
    await tester.scrollUntilVisible(
      find.text('Dùng khi không có mạng'),
      ApSpacing.groupLarge,
    );
    await tester.tap(find.text('Dùng khi không có mạng'));
    expect(retryCount, 1);
    expect(offlineCount, 1);
  });

  testWidgets('large text keeps actions reachable without overflow', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const ApScreenInitial<IdentityBootstrapReady>(),
      textScale: 2,
    );

    await tester.scrollUntilVisible(
      find.text('Tiếp tục'),
      ApSpacing.groupLarge,
    );
    expect(find.text('Tiếp tục'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('visible copy excludes internal implementation vocabulary', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const ApScreenSessionExpired<IdentityBootstrapReady>());
    final Iterable<String> visibleCopy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final RegExp prohibited = RegExp(
      r'\b(session|backend|frontend|api|payload|telemetry|'
      r'fallback|challenge|factor|registry|policy|scope|role)\b',
      caseSensitive: false,
    );

    expect(visibleCopy.where(prohibited.hasMatch), isEmpty);
    expect(find.text('Bạn cần đăng nhập lại'), findsOneWidget);
  });

  for (final double scale in <double>[1, 1.3, 2]) {
    testWidgets('touch targets remain at least 48 logical pixels at $scale', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const ApScreenInitial<IdentityBootstrapReady>(),
        textScale: scale,
      );
      await tester.scrollUntilVisible(
        find.text('Tiếp tục'),
        ApSpacing.groupLarge,
      );

      expect(tester.getSize(find.text('Tiếp tục')).height, greaterThan(0));
      expect(
        tester.getSize(find.widgetWithText(FilledButton, 'Tiếp tục')).height,
        greaterThanOrEqualTo(ApComponentTokens.buttonMinHeight),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet uses the full canvas and an adaptive content rail', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const ApScreenInitial<IdentityBootstrapReady>(),
      surfaceSize: const Size(1024, 768),
    );

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-trust-launch-background')),
      ),
      const Size(1024, 768),
    );
    expect(
      tester.getSize(find.byType(ApTrustLaunchHeader)).width,
      closeTo(928, 0.01),
    );
    expect(
      tester.getSize(find.byType(ApTrustLaunchActions)).width,
      lessThanOrEqualTo(ApLayoutTokens.readableMaxWidth),
    );
    expect(
      tester.getCenter(find.byType(ApLogo)).dx,
      lessThan(tester.getCenter(find.text('Mọi thứ đã sẵn sàng')).dx),
    );
    expect(tester.takeException(), isNull);
  });

  for (final double width in <double>[599, 600, 839, 840, 1199, 1200]) {
    testWidgets('reflows safely at the $width logical-pixel boundary', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const ApScreenInitial<IdentityBootstrapReady>(),
        surfaceSize: Size(width, 960),
      );

      expect(find.text('Khởi động an toàn'), findsOneWidget);
      expect(find.text('Tiếp tục'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tall tablet keeps the hero and details in one vertical flow', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const ApScreenInitial<IdentityBootstrapReady>(),
      surfaceSize: const Size(1024, 1366),
    );

    expect(
      tester.getCenter(find.byType(ApLogo)).dy,
      lessThan(tester.getCenter(find.text('Mọi thứ đã sẵn sàng')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses canonical motion when the bootstrap state changes', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const ApScreenInitial<IdentityBootstrapReady>());
    expect(find.byType(ApStateTransition), findsNWidgets(2));
    expect(find.byType(ApMotionTransform), findsNWidgets(3));

    await _pump(
      tester,
      const ApScreenContent<IdentityBootstrapReady>(
        IdentityBootstrapReady(
          destination: IdentityBootstrapDestination.publicEntry,
          completed: true,
        ),
      ),
    );

    expect(tester.hasRunningAnimations, isTrue);
    expect(find.text('Mọi thứ đã sẵn sàng'), findsOneWidget);
    expect(find.text('Đã chuẩn bị xong'), findsOneWidget);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every(
            (AnimatedSwitcher widget) =>
                widget.duration == ApMotionTokens.component,
          ),
      isTrue,
    );

    await tester.pumpAndSettle();

    expect(find.text('Mọi thứ đã sẵn sàng'), findsNothing);
    expect(find.text('Đã chuẩn bị xong'), findsOneWidget);
  });

  testWidgets('reduced motion preserves offline meaning and actions', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const ApScreenOfflineWithoutCache<IdentityBootstrapReady>(),
      disableAnimations: true,
    );

    expect(find.text('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('Chưa có thay đổi nào được gửi'), findsOneWidget);
    expect(find.text('Đã giảm chuyển động'), findsNothing);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every((AnimatedSwitcher widget) => widget.duration == Duration.zero),
      isTrue,
    );
    expect(
      tester
          .widgetList<AnimatedSlide>(find.byType(AnimatedSlide))
          .every((AnimatedSlide widget) => widget.duration == Duration.zero),
      isTrue,
    );
    expect(tester.hasRunningAnimations, isFalse);
  });
}

Future<void> _pump(
  WidgetTester tester,
  ApScreenState<IdentityBootstrapReady> state, {
  ValueChanged<IdentityBootstrapDestination>? onContinue,
  VoidCallback? onUseOffline,
  VoidCallback? onSafeExit,
  VoidCallback? onRetry,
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
      home: IdentityBootstrapView(
        state: state,
        onContinue: onContinue ?? (_) {},
        onUseOffline: onUseOffline ?? () {},
        onSafeExit: onSafeExit ?? () {},
        onRetry: onRetry ?? () {},
      ),
    ),
  );
  await tester.pump();
}
