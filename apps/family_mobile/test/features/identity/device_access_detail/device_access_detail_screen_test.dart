import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_access_detail/presentation/device_access_detail_screen.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default detail shows only the approved safe projection', (
    WidgetTester tester,
  ) async {
    await _pump(tester);

    expect(find.text('Máy tính gia đình'), findsOneWidget);
    expect(find.text('Đang được phép truy cập'), findsOneWidget);
    expect(find.text('Phiên bản 1.1.0'), findsOneWidget);
    expect(find.textContaining(_otherDeviceId), findsNothing);
    expect(find.textContaining(_otherSessionId), findsNothing);
    expect(find.textContaining('192.0.2.10'), findsNothing);
    expect(find.textContaining('TP. Hồ Chí Minh'), findsNothing);
    expect(find.text('Không thu thập vị trí chính xác'), findsOneWidget);
    expect(tester.getSize(find.byType(ApTrustSecurityHeader)).height, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'confirmation and destructive confirmation invoke separate steps',
    (WidgetTester tester) async {
      var continued = false;
      var confirmed = false;
      await _pump(
        tester,
        visualState: DeviceAccessDetailVisualState.confirmation,
        onContinue: () => continued = true,
        onConfirm: () => confirmed = true,
      );
      await tester.ensureVisible(find.text('Tiếp tục'));
      await tester.tap(find.text('Tiếp tục'));
      expect(continued, isTrue);
      expect(confirmed, isFalse);

      await _pump(
        tester,
        visualState: DeviceAccessDetailVisualState.destructiveConfirmation,
        onContinue: () => continued = true,
        onConfirm: () => confirmed = true,
      );
      await tester.ensureVisible(find.text('Xác nhận ngừng quyền truy cập'));
      await tester.tap(find.text('Xác nhận ngừng quyền truy cập'));
      expect(confirmed, isTrue);
    },
  );

  testWidgets('protected states do not expose cached account access details', (
    WidgetTester tester,
  ) async {
    for (final DeviceAccessDetailVisualState state
        in <DeviceAccessDetailVisualState>[
          DeviceAccessDetailVisualState.blocking,
          DeviceAccessDetailVisualState.permissionDenied,
          DeviceAccessDetailVisualState.sessionExpired,
        ]) {
      await _pump(tester, visualState: state);
      expect(find.text('Máy tính gia đình'), findsNothing);
      expect(find.text('1.1.0'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('read-only and offline states hide the destructive action', (
    WidgetTester tester,
  ) async {
    for (final DeviceAccessDetailVisualState state
        in <DeviceAccessDetailVisualState>[
          DeviceAccessDetailVisualState.readOnly,
          DeviceAccessDetailVisualState.offline,
        ]) {
      await _pump(tester, visualState: state);
      expect(find.text('Ngừng quyền truy cập'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'all 13 applicable states reflow across compact and tablet sizes',
    (WidgetTester tester) async {
      for (final Size size in <Size>[
        const Size(320, 720),
        const Size(360, 800),
        const Size(390, 844),
        const Size(430, 932),
        const Size(600, 900),
        const Size(840, 900),
        const Size(1024, 900),
      ]) {
        for (final DeviceAccessDetailVisualState state
            in DeviceAccessDetailVisualState.values) {
          await _pump(
            tester,
            visualState: state,
            size: size,
            textScale: state == DeviceAccessDetailVisualState.largeText ? 2 : 1,
            disableAnimations:
                state == DeviceAccessDetailVisualState.reducedMotion,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'viewport=$size state=${state.name}',
          );
        }
      }
    },
  );

  testWidgets('copy gate excludes route, contract and operational labels', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final String visibleText = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .join(' ');

    for (final String forbidden in <String>[
      'F-042',
      'API',
      'payload',
      'telemetry',
      'correlation',
      'authorization_version',
      'session',
      _otherDeviceId,
      _otherSessionId,
    ]) {
      expect(visibleText, isNot(contains(forbidden)));
    }
  });
}

Future<void> _pump(
  WidgetTester tester, {
  DeviceAccessDetailVisualState visualState =
      DeviceAccessDetailVisualState.defaultView,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
  VoidCallback? onContinue,
  VoidCallback? onConfirm,
}) async {
  await tester.binding.setSurfaceSize(size);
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
        child: DeviceAccessDetailView(
          model: _model(),
          forcedVisualState: visualState,
          onBack: () {},
          onHelp: () {},
          onRetry: () {},
          onReviewImpact: () {},
          onContinue: onContinue ?? () {},
          onCancel: () {},
          onConfirm: onConfirm ?? () {},
          onSignIn: () {},
          onRecentAuthentication: () {},
          onCompleted: () {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _otherDeviceId = '70000000-0000-4000-8000-000000000042';
const String _otherSessionId = '72000000-0000-4000-8000-000000000042';

const DeviceAccessDetailContext _context = DeviceAccessDetailContext(
  targetKind: DeviceAccessTargetKind.device,
  targetId: _otherDeviceId,
  currentDeviceId: _currentDeviceId,
);

final AdultDeviceSummary _device = AdultDeviceSummary(
  deviceId: _otherDeviceId,
  displayName: 'Máy tính gia đình',
  platform: AdultDevicePlatform.web,
  appVersion: '1.1.0',
  trustState: AdultDeviceTrustState.untrusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
  version: 4,
  authorizationVersion: 4,
  isCurrentDevice: false,
);

final AdultSessionSummary _session = AdultSessionSummary(
  sessionId: _otherSessionId,
  deviceId: _otherDeviceId,
  state: AdultSessionState.active,
  issuedAtUtc: DateTime.utc(2027, 7, 10, 14, 15),
  lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
  expiresAtUtc: DateTime.utc(2027, 8, 10, 14, 15),
  authorizationVersion: 4,
  version: 4,
  isCurrentSession: false,
);

final DeviceAccessDetailSnapshot _snapshot = DeviceAccessDetailSnapshot(
  context: _context,
  device: _device,
  session: null,
  linkedSessions: <AdultSessionSummary>[_session],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
);

DeviceAccessDetailModel _model() => DeviceAccessDetailModel(
  context: _context,
  screenState: ApScreenContent<DeviceAccessDetailSnapshot>(_snapshot),
  lastKnown: _snapshot,
  step: DeviceAccessDetailStep.detail,
  operation: DeviceAccessDetailOperation.none,
);
