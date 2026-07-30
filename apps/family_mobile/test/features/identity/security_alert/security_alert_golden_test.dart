import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/security_alert/application/security_alert_controller.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:family_mobile/features/identity/security_alert/presentation/security_alert_screen.dart';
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
      visualState: SecurityAlertVisualState.defaultView,
      model: _model(),
    ),
    _GoldenState(
      id: 'LOADING',
      visualState: SecurityAlertVisualState.loading,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenLoading<SecurityAlertSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'EMPTY',
      visualState: SecurityAlertVisualState.empty,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenEmpty<SecurityAlertSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      visualState: SecurityAlertVisualState.success,
      model: _model(
        step: SecurityAlertStep.success,
        receipt: _receipt,
        snapshot: _seenSnapshot,
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      visualState: SecurityAlertVisualState.recoverable,
      model: _model(
        screenState: const ApScreenRecoverableError<SecurityAlertSnapshot>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        failureReason: SecurityAlertFailureReason.timeout,
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      visualState: SecurityAlertVisualState.blocking,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenBlockingError<SecurityAlertSnapshot>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        failureReason: SecurityAlertFailureReason.contractUnavailable,
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      visualState: SecurityAlertVisualState.offline,
      model: _model(
        screenState: ApScreenOfflineWithCache<SecurityAlertSnapshot>(_snapshot),
        failureReason: SecurityAlertFailureReason.offline,
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      visualState: SecurityAlertVisualState.permissionDenied,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenPermissionDenied<SecurityAlertSnapshot>(),
        failureReason: SecurityAlertFailureReason.accessDenied,
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      visualState: SecurityAlertVisualState.sessionExpired,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenSessionExpired<SecurityAlertSnapshot>(),
        failureReason: SecurityAlertFailureReason.sessionExpired,
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      visualState: SecurityAlertVisualState.readOnly,
      model: _model(
        snapshot: _readOnlySnapshot,
        screenState: ApScreenReadOnly<SecurityAlertSnapshot>(_readOnlySnapshot),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      visualState: SecurityAlertVisualState.confirmation,
      model: _model(step: SecurityAlertStep.confirmation),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      visualState: SecurityAlertVisualState.reducedMotion,
      model: _model(),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      visualState: SecurityAlertVisualState.largeText,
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
      testWidgets('F-044 ${candidate.id} $viewportId candidate', (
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
              child: SecurityAlertView(
                model: candidate.model,
                forcedVisualState: candidate.visualState,
                onBack: () {},
                onHelp: () {},
                onRetry: () {},
                onReviewAcknowledgement: () {},
                onCancelAcknowledgement: () {},
                onAcknowledge: () {},
                onSignIn: () {},
                onOpenDevice: (_) {},
                onOpenDeviceList: () {},
                onCompleted: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(SecurityAlertView),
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
            'F-044__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _alertId = '44000000-0000-4000-8000-000000000044';
const String _deviceId = '70000000-0000-4000-8000-000000000042';

final SecurityAlertSnapshot _snapshot = SecurityAlertSnapshot(
  alertId: _alertId,
  version: 4,
  deviceId: _deviceId,
  devicePlatform: SecurityAlertDevicePlatform.android,
  occurredAtUtc: DateTime.utc(2026, 7, 28, 9, 42),
  observedAtUtc: DateTime.utc(2026, 7, 28, 9, 45),
  access: SecurityAlertAccess.manage,
);

final DateTime _seenAtUtc = DateTime.utc(2026, 7, 28, 9, 46);
final SecurityAlertSnapshot _seenSnapshot = _snapshot.markSeen(
  nextVersion: 5,
  seenAtUtc: _seenAtUtc,
);
final SecurityAlertSnapshot _readOnlySnapshot = SecurityAlertSnapshot(
  alertId: _alertId,
  version: 4,
  deviceId: _deviceId,
  devicePlatform: SecurityAlertDevicePlatform.android,
  occurredAtUtc: DateTime.utc(2026, 7, 28, 9, 42),
  observedAtUtc: DateTime.utc(2026, 7, 28, 9, 45),
  access: SecurityAlertAccess.readOnly,
);
final SecurityAlertAcknowledgementReceipt _receipt =
    SecurityAlertAcknowledgementReceipt(
      alertId: _alertId,
      version: 5,
      seenAtUtc: _seenAtUtc,
    );

SecurityAlertModel _model({
  bool clearSnapshot = false,
  SecurityAlertSnapshot? snapshot,
  ApScreenState<SecurityAlertSnapshot>? screenState,
  SecurityAlertStep step = SecurityAlertStep.overview,
  SecurityAlertAcknowledgementReceipt? receipt,
  SecurityAlertFailureReason? failureReason,
}) {
  final SecurityAlertSnapshot effectiveSnapshot = snapshot ?? _snapshot;
  return SecurityAlertModel(
    context: const SecurityAlertContext(alertId: _alertId),
    screenState:
        screenState ??
        ApScreenContent<SecurityAlertSnapshot>(effectiveSnapshot),
    lastKnown: clearSnapshot ? null : effectiveSnapshot,
    step: step,
    operation: SecurityAlertOperation.none,
    receipt: receipt,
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
    required this.visualState,
    required this.model,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final SecurityAlertVisualState visualState;
  final SecurityAlertModel model;
  final double textScale;
  final bool reducedMotion;
}
