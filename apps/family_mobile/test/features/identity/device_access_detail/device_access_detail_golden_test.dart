import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_access_detail/presentation/device_access_detail_screen.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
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
    _GoldenState(
      id: 'DEFAULT',
      visualState: DeviceAccessDetailVisualState.defaultView,
      model: _model(),
    ),
    _GoldenState(
      id: 'LOADING',
      visualState: DeviceAccessDetailVisualState.loading,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenLoading<DeviceAccessDetailSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      visualState: DeviceAccessDetailVisualState.success,
      model: _model(step: DeviceAccessDetailStep.success, receipt: _receipt),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      visualState: DeviceAccessDetailVisualState.recoverable,
      model: _model(
        screenState: const ApScreenRecoverableError<DeviceAccessDetailSnapshot>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        failureReason: DeviceAccessDetailFailureReason.timeout,
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      visualState: DeviceAccessDetailVisualState.blocking,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenBlockingError<DeviceAccessDetailSnapshot>(
          ApFailure(code: ApErrorCode.unknown, message: 'synthetic'),
        ),
        failureReason: DeviceAccessDetailFailureReason.malformedProjection,
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      visualState: DeviceAccessDetailVisualState.offline,
      model: _model(
        screenState: ApScreenOfflineWithCache<DeviceAccessDetailSnapshot>(
          _snapshot,
        ),
        failureReason: DeviceAccessDetailFailureReason.offline,
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      visualState: DeviceAccessDetailVisualState.permissionDenied,
      model: _model(
        clearSnapshot: true,
        screenState:
            const ApScreenPermissionDenied<DeviceAccessDetailSnapshot>(),
        failureReason: DeviceAccessDetailFailureReason.accessDenied,
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      visualState: DeviceAccessDetailVisualState.sessionExpired,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenSessionExpired<DeviceAccessDetailSnapshot>(),
        failureReason: DeviceAccessDetailFailureReason.sessionExpired,
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      visualState: DeviceAccessDetailVisualState.readOnly,
      model: _model(
        screenState: ApScreenReadOnly<DeviceAccessDetailSnapshot>(_snapshot),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      visualState: DeviceAccessDetailVisualState.confirmation,
      model: _model(step: DeviceAccessDetailStep.impactConfirmation),
    ),
    _GoldenState(
      id: 'DESTRUCTIVE_CONFIRMATION',
      visualState: DeviceAccessDetailVisualState.destructiveConfirmation,
      model: _model(step: DeviceAccessDetailStep.destructiveConfirmation),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      visualState: DeviceAccessDetailVisualState.reducedMotion,
      model: _model(),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      visualState: DeviceAccessDetailVisualState.largeText,
      model: _model(),
      textScale: 2,
    ),
  ];

  for (final _GoldenState candidate in states) {
    for (final Size viewport in <Size>[
      ...ApGoldenViewports.mobile,
      ApGoldenViewports.tablet,
    ]) {
      final String viewportId =
          '${viewport.width.toInt()}x${viewport.height.toInt()}';
      testWidgets('F-042 ${candidate.id} $viewportId candidate', (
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
              child: DeviceAccessDetailView(
                model: candidate.model,
                forcedVisualState: candidate.visualState,
                onBack: () {},
                onHelp: () {},
                onRetry: () {},
                onReviewImpact: () {},
                onContinue: () {},
                onCancel: () {},
                onConfirm: () {},
                onSignIn: () {},
                onRecentAuthentication: () {},
                onCompleted: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(DeviceAccessDetailView),
        );
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('design/brand/active-playbook-mark.png'),
            imageContext,
          ),
        );
        await tester.pump(ApMotionTokens.page);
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
            'F-042__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _otherSessionId = '72000000-0000-4000-8000-000000000042';

const DeviceAccessDetailContext _context = DeviceAccessDetailContext(
  targetKind: DeviceAccessTargetKind.device,
  targetId: _currentDeviceId,
  currentDeviceId: _currentDeviceId,
);

final AdultDeviceSummary _device = AdultDeviceSummary(
  deviceId: _currentDeviceId,
  displayName: 'Điện thoại của bạn',
  platform: AdultDevicePlatform.android,
  appVersion: '1.8.0',
  trustState: AdultDeviceTrustState.trusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 20, 2, 42),
  version: 4,
  authorizationVersion: 4,
  isCurrentDevice: true,
);

final AdultSessionSummary _session = AdultSessionSummary(
  sessionId: _otherSessionId,
  deviceId: _currentDeviceId,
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

const DeviceAccessRevokeReceipt _receipt = DeviceAccessRevokeReceipt(
  targetKind: DeviceAccessTargetKind.device,
  resourceId: _currentDeviceId,
  version: 5,
  authorizationVersion: 5,
  wasCurrentTarget: true,
);

DeviceAccessDetailModel _model({
  bool clearSnapshot = false,
  ApScreenState<DeviceAccessDetailSnapshot>? screenState,
  DeviceAccessDetailStep step = DeviceAccessDetailStep.detail,
  DeviceAccessRevokeReceipt? receipt,
  DeviceAccessDetailFailureReason? failureReason,
}) => DeviceAccessDetailModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<DeviceAccessDetailSnapshot>(_snapshot),
  lastKnown: clearSnapshot ? null : _snapshot,
  step: step,
  operation: DeviceAccessDetailOperation.none,
  receipt: receipt,
  failureReason: failureReason,
);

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
    required this.visualState,
    required this.model,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final DeviceAccessDetailVisualState visualState;
  final DeviceAccessDetailModel model;
  final double textScale;
  final bool reducedMotion;
}
