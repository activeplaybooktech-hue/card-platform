import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/features/identity/app_settings/presentation/app_settings_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default view exposes the six understandable preferences', (
    WidgetTester tester,
  ) async {
    await _pump(tester);

    expect(find.text('Hiển thị và chuyển động'), findsOneWidget);
    expect(find.text('Ngôn ngữ và dữ liệu'), findsOneWidget);
    expect(find.text('Cỡ chữ'), findsOneWidget);
    expect(find.text('Giảm chuyển động'), findsOneWidget);
    expect(find.text('Luôn hiện phụ đề khi có'), findsOneWidget);
    expect(find.text('Ngôn ngữ'), findsOneWidget);
    expect(find.text('Tiết kiệm dữ liệu'), findsOneWidget);
    expect(find.text('Thông báo trên thiết bị này'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notification permission explains its isolated effect', (
    WidgetTester tester,
  ) async {
    await _pump(tester, visualState: AppSettingsVisualState.permissionRequired);

    expect(find.text('Chỉ thông báo cần quyền này'), findsOneWidget);
    expect(
      find.text(
        'Cỡ chữ, chuyển động, phụ đề, ngôn ngữ và tiết kiệm dữ liệu '
        'không bị ảnh hưởng.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cho phép thông báo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all applicable states reflow at canonical width edges', (
    WidgetTester tester,
  ) async {
    for (final Size size in <Size>[
      const Size(320, 568),
      const Size(390, 844),
      const Size(839, 900),
      const Size(840, 900),
      const Size(1024, 1366),
      const Size(1200, 700),
    ]) {
      for (final AppSettingsVisualState state
          in AppSettingsVisualState.values) {
        await _pump(
          tester,
          size: size,
          visualState: state,
          textScale: state == AppSettingsVisualState.largeText ? 2 : 1,
          disableAnimations: state == AppSettingsVisualState.reducedMotion,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'viewport=$size state=${state.name}',
        );
        expect(
          tester.getSize(
            find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          ),
          size,
        );
      }
    }
  });

  testWidgets('200 percent text and a short window preserve the save action', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      visualState: AppSettingsVisualState.largeText,
      textScale: 2,
      disableAnimations: true,
    );

    expect(find.byType(Scrollable), findsWidgets);
    await tester.ensureVisible(find.text('Tiếp tục để lưu'));
    expect(find.text('Tiếp tục để lưu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('user-facing copy excludes implementation vocabulary', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final String visibleText = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .join(' ');

    for (final String forbidden in <String>[
      'F-051',
      'API',
      'payload',
      'telemetry',
      'correlation',
      'analytics',
      'OD-043',
      'OD-070',
      'session',
      'recovery',
    ]) {
      expect(visibleText, isNot(contains(forbidden)));
    }
  });
}

Future<void> _pump(
  WidgetTester tester, {
  AppSettingsVisualState visualState = AppSettingsVisualState.defaultView,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: ApTheme.light(),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: AppSettingsView(
          model: appSettingsPresentationModel(visualState),
          forcedVisualState: visualState,
          onBack: () {},
          onHelp: () {},
          onSignIn: () {},
          onOpenDeviceSettings: () {},
          onCompleted: () {},
          onRetry: () {},
          onTextSizeChanged: (_) {},
          onReduceMotionChanged: (_) {},
          onCaptionsChanged: (_) {},
          onLanguageChanged: (_) {},
          onDataSaverChanged: (_) {},
          onDeviceNotificationsChanged: (_) {},
          onRestoreDefaults: () {},
          onReviewSave: () {},
          onCancelReview: () {},
          onRequestNotificationPermission: () {},
          onSave: () {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
