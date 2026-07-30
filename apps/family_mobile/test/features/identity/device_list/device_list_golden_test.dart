import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:family_mobile/features/identity/device_list/presentation/device_list_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const bool _goldenReviewEnabled = bool.fromEnvironment('AP_GOLDEN_REVIEW');
const String _goldenMaterialIconsPath = String.fromEnvironment(
  'AP_GOLDEN_MATERIAL_ICONS_PATH',
);
const String _goldenFontAsset =
    'packages/ap_design_system/assets/fonts/BeVietnamPro[wght].ttf';

void main() {
  setUpAll(_loadGoldenFonts);

  final List<_GoldenState> states = <_GoldenState>[
    _GoldenState(id: 'DEFAULT', model: _model()),
    _GoldenState(
      id: 'LOADING',
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenLoading<DeviceListSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'EMPTY',
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenEmpty<DeviceListSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(step: DeviceListViewStep.success),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        screenState: const ApScreenRecoverableError<DeviceListSnapshot>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        failureReason: DeviceListFailureReason.timeout,
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenBlockingError<DeviceListSnapshot>(
          ApFailure(code: ApErrorCode.unknown, message: 'synthetic'),
        ),
        failureReason: DeviceListFailureReason.malformedProjection,
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        screenState: ApScreenOfflineWithCache<DeviceListSnapshot>(_snapshot),
        failureReason: DeviceListFailureReason.offline,
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenPermissionDenied<DeviceListSnapshot>(),
        failureReason: DeviceListFailureReason.accessDenied,
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenSessionExpired<DeviceListSnapshot>(),
        failureReason: DeviceListFailureReason.sessionExpired,
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      model: _model(
        snapshot: _readOnlySnapshot,
        screenState: ApScreenReadOnly<DeviceListSnapshot>(_readOnlySnapshot),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(
        step: DeviceListViewStep.confirmation,
        selectedDevice: _otherDevice,
      ),
    ),
    _GoldenState(
      id: 'DESTRUCTIVE_CONFIRMATION',
      model: _model(step: DeviceListViewStep.destructiveConfirmation),
    ),
    _GoldenState(id: 'REDUCED_MOTION', model: _model(), reducedMotion: true),
    _GoldenState(id: 'LARGE_TEXT', model: _model(), textScale: 2),
  ];

  for (final _GoldenState candidate in states) {
    for (final Size viewport in <Size>[
      ...ApGoldenViewports.mobile,
      ApGoldenViewports.tablet,
    ]) {
      final String viewportId =
          '${viewport.width.toInt()}x${viewport.height.toInt()}';
      testWidgets('F-041 ${candidate.id} $viewportId candidate', (
        WidgetTester tester,
      ) async {
        await tester.binding.setSurfaceSize(viewport);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(
            theme: ApTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ApGoldenHarness(
              logicalSize: viewport,
              textScale: candidate.textScale,
              reducedMotion: candidate.reducedMotion,
              child: DeviceListView(
                model: candidate.model,
                onBack: () {},
                onHelp: () {},
                onRetry: () {},
                onSelect: (_) {},
                onRequestSignOutOthers: () {},
                onCancelConfirmation: () {},
                onSignIn: () {},
                onDeviceSelected: (_) {},
                onSignOutOtherDevices: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(DeviceListView),
        );
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('design/brand/active-playbook-mark.png'),
            imageContext,
          ),
        );
        await tester.pump();
        for (var frame = 0; frame < 25; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .pixels,
          0,
        );

        await expectLater(
          find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-041__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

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

final AdultDeviceSummary _tabletDevice = AdultDeviceSummary(
  deviceId: '70000000-0000-4000-8000-000000000043',
  displayName: 'Máy tính bảng',
  platform: AdultDevicePlatform.ios,
  appVersion: '1.1.0',
  trustState: AdultDeviceTrustState.trusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 14, 11, 20),
  version: 2,
  authorizationVersion: 2,
  isCurrentDevice: false,
);

final DeviceListSnapshot _snapshot = DeviceListSnapshot(
  devices: <AdultDeviceSummary>[_currentDevice, _otherDevice, _tabletDevice],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
  canManageDevices: true,
);

final DeviceListSnapshot _readOnlySnapshot = DeviceListSnapshot(
  devices: _snapshot.devices,
  updatedAtUtc: _snapshot.updatedAtUtc,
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

Future<void> _loadGoldenFonts() async {
  if (!_goldenReviewEnabled) {
    return;
  }
  if (_goldenMaterialIconsPath.isEmpty) {
    throw StateError(
      'Golden review requires the Material Icons font path from the installed '
      'Flutter SDK.',
    );
  }
  final File materialIcons = File(_goldenMaterialIconsPath);
  if (!materialIcons.existsSync()) {
    throw StateError('Material Icons font was not found.');
  }
  final FontLoader beVietnamPro = FontLoader(ApTypography.resolvedFamily)
    ..addFont(rootBundle.load(_goldenFontAsset));
  final FontLoader material = FontLoader('MaterialIcons')
    ..addFont(materialIcons.readAsBytes().then(ByteData.sublistView));
  await Future.wait(<Future<void>>[beVietnamPro.load(), material.load()]);
}

final class _GoldenState {
  const _GoldenState({
    required this.id,
    required this.model,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final DeviceListModel model;
  final double textScale;
  final bool reducedMotion;
}
