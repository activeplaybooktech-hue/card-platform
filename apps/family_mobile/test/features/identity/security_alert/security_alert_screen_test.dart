import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/security_alert/application/security_alert_controller.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:family_mobile/features/identity/security_alert/presentation/security_alert_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default view matches the approved trust hierarchy', (
    WidgetTester tester,
  ) async {
    await _pump(tester);

    expect(find.text('Hoạt động cần bạn xem'), findsOneWidget);
    expect(find.text('CẦN BẠN XEM'), findsOneWidget);
    expect(find.text('Một thiết bị vừa hoạt động'), findsOneWidget);
    expect(find.text('Điện thoại Android'), findsOneWidget);
    expect(find.text('Hôm nay, 09:42'), findsOneWidget);
    expect(find.text('Không hiển thị vị trí chính xác'), findsOneWidget);
    expect(find.textContaining(_alertId), findsNothing);
    expect(find.textContaining(_deviceId), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('device review and acknowledgement are separate actions', (
    WidgetTester tester,
  ) async {
    String? openedDeviceId;
    var reviewRequested = false;
    await _pump(
      tester,
      onOpenDevice: (String value) => openedDeviceId = value,
      onReviewAcknowledgement: () => reviewRequested = true,
    );

    await tester.ensureVisible(find.text('Xem thiết bị'));
    await tester.tap(find.text('Xem thiết bị'));
    expect(openedDeviceId, _deviceId);
    expect(reviewRequested, isFalse);

    await tester.ensureVisible(find.text('Đánh dấu đã xem'));
    await tester.tap(find.text('Đánh dấu đã xem'));
    expect(reviewRequested, isTrue);
  });

  testWidgets('confirmation explains the exact non-security effect', (
    WidgetTester tester,
  ) async {
    var acknowledged = false;
    var cancelled = false;
    await _pump(
      tester,
      visualState: SecurityAlertVisualState.confirmation,
      onAcknowledge: () => acknowledged = true,
      onCancelAcknowledgement: () => cancelled = true,
    );

    expect(
      find.text(
        'Thao tác này chỉ đổi trạng thái hiển thị. '
        'Quyền truy cập của thiết bị không thay đổi.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Đánh dấu đã xem'));
    await tester.tap(find.text('Đánh dấu đã xem'));
    expect(acknowledged, isTrue);
    expect(cancelled, isFalse);
  });

  testWidgets('protected states do not expose alert or device details', (
    WidgetTester tester,
  ) async {
    for (final SecurityAlertVisualState state in <SecurityAlertVisualState>[
      SecurityAlertVisualState.blocking,
      SecurityAlertVisualState.permissionDenied,
      SecurityAlertVisualState.sessionExpired,
    ]) {
      await _pump(tester, visualState: state);
      expect(find.text('Một thiết bị vừa hoạt động'), findsNothing);
      expect(find.text('Điện thoại Android'), findsNothing);
      expect(find.textContaining(_alertId), findsNothing);
      expect(find.textContaining(_deviceId), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('read-only state exposes no mutating or detail action', (
    WidgetTester tester,
  ) async {
    await _pump(tester, visualState: SecurityAlertVisualState.readOnly);

    expect(find.text('Đánh dấu đã xem'), findsNothing);
    expect(find.text('Xem thiết bị'), findsNothing);
    expect(find.text('Trợ giúp'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all 13 applicable states reflow across canonical width edges', (
    WidgetTester tester,
  ) async {
    for (final Size size in <Size>[
      const Size(320, 720),
      const Size(360, 800),
      const Size(390, 844),
      const Size(430, 932),
      const Size(599, 900),
      const Size(600, 900),
      const Size(839, 900),
      const Size(840, 900),
      const Size(1024, 1366),
      const Size(1200, 700),
    ]) {
      for (final SecurityAlertVisualState state
          in SecurityAlertVisualState.values) {
        await _pump(
          tester,
          visualState: state,
          size: size,
          textScale: state == SecurityAlertVisualState.largeText ? 2 : 1,
          disableAnimations: state == SecurityAlertVisualState.reducedMotion,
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
          reason: 'full-window background at $size',
        );
      }
    }
  });

  testWidgets('large text and short height preserve actions by scrolling', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      textScale: 2,
      disableAnimations: true,
      visualState: SecurityAlertVisualState.largeText,
    );

    expect(find.byType(Scrollable), findsWidgets);
    await tester.ensureVisible(find.text('Xem thiết bị'));
    expect(find.text('Xem thiết bị'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('user-facing copy excludes internal and secret-bearing labels', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final String visibleText = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .join(' ');

    for (final String forbidden in <String>[
      'F-044',
      'API',
      'payload',
      'telemetry',
      'correlation',
      'authorization_version',
      'taxonomy',
      'channel',
      'session',
      'recovery',
      _alertId,
      _deviceId,
    ]) {
      expect(visibleText, isNot(contains(forbidden)));
    }
  });
}

Future<void> _pump(
  WidgetTester tester, {
  SecurityAlertVisualState visualState = SecurityAlertVisualState.defaultView,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
  ValueChanged<String>? onOpenDevice,
  VoidCallback? onReviewAcknowledgement,
  VoidCallback? onCancelAcknowledgement,
  VoidCallback? onAcknowledge,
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
        child: SecurityAlertView(
          model: _model(),
          forcedVisualState: visualState,
          onBack: () {},
          onHelp: () {},
          onRetry: () {},
          onReviewAcknowledgement: onReviewAcknowledgement ?? () {},
          onCancelAcknowledgement: onCancelAcknowledgement ?? () {},
          onAcknowledge: onAcknowledge ?? () {},
          onSignIn: () {},
          onOpenDevice: onOpenDevice ?? (_) {},
          onOpenDeviceList: () {},
          onCompleted: () {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

const String _alertId = '44000000-0000-4000-8000-000000000044';
const String _deviceId = '70000000-0000-4000-8000-000000000042';

SecurityAlertModel _model() => SecurityAlertModel(
  context: const SecurityAlertContext(alertId: _alertId),
  screenState: ApScreenContent<SecurityAlertSnapshot>(
    syntheticSecurityAlertPresentationSnapshot,
  ),
  lastKnown: syntheticSecurityAlertPresentationSnapshot,
  step: SecurityAlertStep.overview,
  operation: SecurityAlertOperation.none,
);
