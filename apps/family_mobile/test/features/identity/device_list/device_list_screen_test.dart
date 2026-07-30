import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:family_mobile/features/identity/device_list/presentation/device_list_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default list shows minimal safe projection and current marker', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model());

    expect(find.text('Điện thoại của An'), findsOneWidget);
    expect(find.text('Máy tính gia đình'), findsOneWidget);
    expect(find.text('Thiết bị này'), findsOneWidget);
    expect(find.textContaining(_currentDeviceId), findsNothing);
    expect(find.textContaining('192.0.2.10'), findsNothing);
    expect(find.textContaining('TP. Hồ Chí Minh'), findsNothing);
    final Finder header = find.byType(ApTrustSecurityHeader);
    expect(tester.getSize(header).height, greaterThanOrEqualTo(44));
    expect(
      tester.getTopLeft(find.text('THIẾT BỊ ĐANG DÙNG TÀI KHOẢN')).dy,
      greaterThan(tester.getBottomLeft(header).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary review opens the selected-device callback boundary', (
    WidgetTester tester,
  ) async {
    AdultDeviceSummary? selected;
    await _pump(
      tester,
      _model(),
      onSelect: (AdultDeviceSummary value) => selected = value,
    );

    final Finder primary = find.byKey(
      const ValueKey<String>('device-list-primary'),
    );
    await tester.ensureVisible(primary);
    await tester.pump();
    await tester.tap(primary);
    await tester.pump();

    expect(selected?.deviceId, _otherDeviceId);
  });

  testWidgets('protected states hide cached device information', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<DeviceListSnapshot> state
        in <ApScreenState<DeviceListSnapshot>>[
          const ApScreenBlockingError<DeviceListSnapshot>(
            ApFailure(code: ApErrorCode.unknown, message: 'synthetic'),
          ),
          const ApScreenPermissionDenied<DeviceListSnapshot>(),
          const ApScreenSessionExpired<DeviceListSnapshot>(),
        ]) {
      await _pump(
        tester,
        _model(screenState: state, failureReason: _failureFor(state)),
      );
      expect(find.text('Điện thoại của An'), findsNothing);
      expect(find.text('Máy tính gia đình'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('offline and read-only lists expose no change action', (
    WidgetTester tester,
  ) async {
    for (final DeviceListModel model in <DeviceListModel>[
      _model(
        screenState: ApScreenOfflineWithCache<DeviceListSnapshot>(_snapshot),
        failureReason: DeviceListFailureReason.offline,
      ),
      _model(
        snapshot: _readOnlySnapshot,
        screenState: ApScreenReadOnly<DeviceListSnapshot>(_readOnlySnapshot),
      ),
    ]) {
      await _pump(tester, model);
      expect(find.text('Điện thoại của An'), findsOneWidget);
      expect(find.text('Xem'), findsNothing);
      expect(find.text('Đăng xuất khỏi các thiết bị khác'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('confirmation remains side-effect-free until callback', (
    WidgetTester tester,
  ) async {
    AdultDeviceSummary? selected;
    await _pump(
      tester,
      _model(
        step: DeviceListViewStep.confirmation,
        selectedDevice: _otherDevice,
      ),
      onDeviceSelected: (AdultDeviceSummary value) => selected = value,
    );

    expect(
      find.text('Mở chi tiết không tự đăng xuất thiết bị.'),
      findsOneWidget,
    );
    final Finder primary = find.byKey(
      const ValueKey<String>('device-list-primary'),
    );
    await tester.ensureVisible(primary);
    await tester.pump();
    await tester.tap(primary);
    await tester.pump();
    expect(selected?.deviceId, _otherDeviceId);
  });

  testWidgets('all applicable states reflow at compact and tablet widths', (
    WidgetTester tester,
  ) async {
    final List<DeviceListModel> states = <DeviceListModel>[
      _model(),
      _model(
        clearSnapshot: true,
        screenState: const ApScreenLoading<DeviceListSnapshot>(),
      ),
      _model(
        clearSnapshot: true,
        screenState: const ApScreenEmpty<DeviceListSnapshot>(),
      ),
      _model(step: DeviceListViewStep.success),
      _model(
        screenState: const ApScreenRecoverableError<DeviceListSnapshot>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        failureReason: DeviceListFailureReason.timeout,
      ),
      _model(
        clearSnapshot: true,
        screenState: const ApScreenBlockingError<DeviceListSnapshot>(
          ApFailure(code: ApErrorCode.unknown, message: 'synthetic'),
        ),
        failureReason: DeviceListFailureReason.malformedProjection,
      ),
      _model(
        screenState: ApScreenOfflineWithCache<DeviceListSnapshot>(_snapshot),
        failureReason: DeviceListFailureReason.offline,
      ),
      _model(
        clearSnapshot: true,
        screenState: const ApScreenPermissionDenied<DeviceListSnapshot>(),
        failureReason: DeviceListFailureReason.accessDenied,
      ),
      _model(
        clearSnapshot: true,
        screenState: const ApScreenSessionExpired<DeviceListSnapshot>(),
        failureReason: DeviceListFailureReason.sessionExpired,
      ),
      _model(
        snapshot: _readOnlySnapshot,
        screenState: ApScreenReadOnly<DeviceListSnapshot>(_readOnlySnapshot),
      ),
      _model(
        step: DeviceListViewStep.confirmation,
        selectedDevice: _otherDevice,
      ),
      _model(step: DeviceListViewStep.destructiveConfirmation),
      _model(),
      _model(),
    ];
    for (final Size size in <Size>[
      const Size(320, 720),
      const Size(600, 900),
      const Size(1024, 900),
    ]) {
      for (var index = 0; index < states.length; index += 1) {
        await _pump(
          tester,
          states[index],
          size: size,
          textScale: index == states.length - 1 ? 2 : 1,
          disableAnimations: index == states.length - 2,
        );
        final Object? layoutException = tester.takeException();
        expect(
          layoutException,
          isNull,
          reason: 'viewport=$size state-index=$index',
        );
      }
    }
  });

  testWidgets('copy gate excludes operational labels and technical codes', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model());
    final String visibleText = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .join(' ');

    for (final String forbidden in <String>[
      'F-041',
      'API',
      'payload',
      'telemetry',
      'correlation',
      'authorization_version',
      _currentDeviceId,
    ]) {
      expect(visibleText, isNot(contains(forbidden)));
    }
  });
}

DeviceListFailureReason _failureFor(ApScreenState<DeviceListSnapshot> state) =>
    switch (state) {
      ApScreenPermissionDenied<DeviceListSnapshot>() =>
        DeviceListFailureReason.accessDenied,
      ApScreenSessionExpired<DeviceListSnapshot>() =>
        DeviceListFailureReason.sessionExpired,
      _ => DeviceListFailureReason.malformedProjection,
    };

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _otherDeviceId = '70000000-0000-4000-8000-000000000042';
const DeviceListContext _context = DeviceListContext(
  currentDeviceId: _currentDeviceId,
);

final AdultDeviceSummary _currentDevice = AdultDeviceSummary(
  deviceId: _currentDeviceId,
  displayName: 'Điện thoại của An',
  platform: AdultDevicePlatform.android,
  appVersion: '1.1.0',
  trustState: AdultDeviceTrustState.trusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
  version: 2,
  authorizationVersion: 2,
  isCurrentDevice: true,
);

final AdultDeviceSummary _otherDevice = AdultDeviceSummary(
  deviceId: _otherDeviceId,
  displayName: 'Máy tính gia đình',
  platform: AdultDevicePlatform.web,
  appVersion: '1.1.0',
  trustState: AdultDeviceTrustState.untrusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
  version: 1,
  authorizationVersion: 1,
  isCurrentDevice: false,
);

final DeviceListSnapshot _snapshot = DeviceListSnapshot(
  devices: <AdultDeviceSummary>[_currentDevice, _otherDevice],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
  canManageDevices: true,
);

final DeviceListSnapshot _readOnlySnapshot = DeviceListSnapshot(
  devices: <AdultDeviceSummary>[_currentDevice, _otherDevice],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
  canManageDevices: false,
);

DeviceListModel _model({
  DeviceListSnapshot? snapshot,
  bool clearSnapshot = false,
  ApScreenState<DeviceListSnapshot>? screenState,
  DeviceListViewStep step = DeviceListViewStep.list,
  AdultDeviceSummary? selectedDevice,
  DeviceListFailureReason? failureReason,
}) {
  final DeviceListSnapshot resolvedSnapshot = snapshot ?? _snapshot;
  return DeviceListModel(
    context: _context,
    screenState:
        screenState ?? ApScreenContent<DeviceListSnapshot>(resolvedSnapshot),
    lastKnown: clearSnapshot ? null : resolvedSnapshot,
    step: step,
    selectedDevice: selectedDevice,
    failureReason: failureReason,
  );
}

Future<void> _pump(
  WidgetTester tester,
  DeviceListModel model, {
  Size size = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = true,
  ValueChanged<AdultDeviceSummary>? onSelect,
  ValueChanged<AdultDeviceSummary>? onDeviceSelected,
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
        child: DeviceListView(
          model: model,
          onBack: () {},
          onHelp: () {},
          onRetry: () {},
          onSelect: onSelect ?? (_) {},
          onRequestSignOutOthers: () {},
          onCancelConfirmation: () {},
          onSignIn: () {},
          onDeviceSelected: onDeviceSelected ?? (_) {},
          onSignOutOtherDevices: () {},
        ),
      ),
    ),
  );
  await tester.pump();
}
