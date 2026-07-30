import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/features/identity/shared_device_mode/presentation/shared_device_mode_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default view explains protection without implementation terms', (
    WidgetTester tester,
  ) async {
    await _pump(tester);

    expect(
      find.text('Giữ phần dành cho người lớn được bảo vệ'),
      findsOneWidget,
    );
    expect(find.text('Tự khóa sau 5 phút'), findsOneWidget);
    expect(find.text('Mỗi người lớn dùng tài khoản riêng'), findsOneWidget);
    final String visibleText = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .join(' ');
    for (final String forbidden in <String>[
      'F-055',
      'API',
      'payload',
      'telemetry',
      'correlation',
      'OD-076',
      'backend',
      'session',
      'recovery',
    ]) {
      expect(visibleText, isNot(contains(forbidden)));
    }
  });

  testWidgets('all applicable states reflow across compact and tablet widths', (
    WidgetTester tester,
  ) async {
    for (final Size size in <Size>[
      const Size(320, 568),
      const Size(360, 800),
      const Size(390, 844),
      const Size(430, 932),
      const Size(839, 900),
      const Size(840, 900),
      const Size(1024, 1366),
    ]) {
      for (final SharedDeviceModeVisualState state
          in SharedDeviceModeVisualState.values) {
        await _pump(
          tester,
          size: size,
          visualState: state,
          textScale: state == SharedDeviceModeVisualState.largeText ? 2 : 1,
          disableAnimations: state == SharedDeviceModeVisualState.reducedMotion,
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

  testWidgets('200 percent text preserves the primary action', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      visualState: SharedDeviceModeVisualState.largeText,
      textScale: 2,
      disableAnimations: true,
    );

    expect(find.byType(Scrollable), findsWidgets);
    await tester.ensureVisible(find.text('Vào phần dành cho người lớn'));
    expect(find.text('Vào phần dành cho người lớn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  SharedDeviceModeVisualState visualState =
      SharedDeviceModeVisualState.defaultView,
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
        child: SharedDeviceModeView(
          model: sharedDeviceModePresentationModel(visualState),
          forcedVisualState: visualState,
          onBack: () {},
          onHelp: () {},
          onSignIn: () {},
          onRecentAuthentication: () {},
          onRetry: () {},
          onReviewEnable: () {},
          onEnterParent: () {},
          onExitParent: () {},
          onReviewDisable: () {},
          onCancelReview: () {},
          onConfirm: () {},
          onCompleted: () {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
