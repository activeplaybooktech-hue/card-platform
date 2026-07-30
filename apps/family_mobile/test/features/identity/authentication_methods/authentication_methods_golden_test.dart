import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/authentication_methods/application/authentication_methods_controller.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:family_mobile/features/identity/authentication_methods/presentation/authentication_methods_screen.dart';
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
      visualState: AuthenticationMethodsVisualState.defaultView,
      model: _model(),
    ),
    _GoldenState(
      id: 'LOADING',
      visualState: AuthenticationMethodsVisualState.loading,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenLoading<AuthenticationMethodsSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'EMPTY',
      visualState: AuthenticationMethodsVisualState.empty,
      model: _model(
        screenState: const ApScreenEmpty<AuthenticationMethodsSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      visualState: AuthenticationMethodsVisualState.success,
      model: _model(step: AuthenticationMethodsStep.success, receipt: _receipt),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      visualState: AuthenticationMethodsVisualState.recoverable,
      model: _model(
        screenState:
            const ApScreenRecoverableError<AuthenticationMethodsSnapshot>(
              ApFailure(
                code: ApErrorCode.timeout,
                message: 'synthetic',
                retryable: true,
              ),
            ),
        failureReason: AuthenticationMethodsFailureReason.timeout,
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      visualState: AuthenticationMethodsVisualState.blocking,
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenBlockingError<AuthenticationMethodsSnapshot>(
          ApFailure(code: ApErrorCode.unknown, message: 'synthetic'),
        ),
        failureReason: AuthenticationMethodsFailureReason.malformedProjection,
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      visualState: AuthenticationMethodsVisualState.offline,
      model: _model(
        screenState: ApScreenOfflineWithCache<AuthenticationMethodsSnapshot>(
          _snapshot,
        ),
        failureReason: AuthenticationMethodsFailureReason.offline,
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_REQUIRED',
      visualState: AuthenticationMethodsVisualState.permissionRequired,
      model: _model(
        screenState:
            const ApScreenPermissionRequired<AuthenticationMethodsSnapshot>(),
        step: AuthenticationMethodsStep.permissionRequired,
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      visualState: AuthenticationMethodsVisualState.permissionDenied,
      model: _model(
        clearSnapshot: true,
        screenState:
            const ApScreenPermissionDenied<AuthenticationMethodsSnapshot>(),
        failureReason: AuthenticationMethodsFailureReason.accessDenied,
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      visualState: AuthenticationMethodsVisualState.sessionExpired,
      model: _model(
        clearSnapshot: true,
        screenState:
            const ApScreenSessionExpired<AuthenticationMethodsSnapshot>(),
        failureReason: AuthenticationMethodsFailureReason.sessionExpired,
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      visualState: AuthenticationMethodsVisualState.readOnly,
      model: _model(
        screenState: ApScreenReadOnly<AuthenticationMethodsSnapshot>(_snapshot),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      visualState: AuthenticationMethodsVisualState.confirmation,
      model: _model(step: AuthenticationMethodsStep.confirmation),
    ),
    _GoldenState(
      id: 'DESTRUCTIVE_CONFIRMATION',
      visualState: AuthenticationMethodsVisualState.destructiveConfirmation,
      model: _model(step: AuthenticationMethodsStep.destructiveConfirmation),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      visualState: AuthenticationMethodsVisualState.reducedMotion,
      model: _model(),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      visualState: AuthenticationMethodsVisualState.largeText,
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
      testWidgets('F-043 ${candidate.id} $viewportId candidate', (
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
              child: AuthenticationMethodsView(
                model: candidate.model,
                forcedVisualState: candidate.visualState,
                onBack: () {},
                onHelp: () {},
                onRetry: () {},
                onReviewAddition: () {},
                onCancel: () {},
                onRecentAuthentication: () {},
                onConfirmAddition: () {},
                onSignIn: () {},
                onCompleted: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(AuthenticationMethodsView),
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
            'F-043__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _accountId = '10000000-0000-4000-8000-000000000043';
const String _stepUpIntentId = '20000000-0000-4000-8000-000000000053';

final AuthenticationMethodsSnapshot _snapshot = AuthenticationMethodsSnapshot(
  accountId: _accountId,
  accountVersion: 7,
  authorizationVersion: 4,
  status: AdultIdentityStatus.active,
  permission: FactorChangePermission.recentAuthenticationRequired,
  policyVersion: 'IH-SEC-1.0.0',
  updatedAtUtc: DateTime.utc(2026, 7, 28, 2, 42),
);

const AuthenticationFactorChangeReceipt _receipt =
    AuthenticationFactorChangeReceipt(
      resourceId: _accountId,
      version: 8,
      authorizationVersion: 5,
      factorType: AuthenticationFactorType.passkey,
    );

AuthenticationMethodsModel _model({
  bool clearSnapshot = false,
  ApScreenState<AuthenticationMethodsSnapshot>? screenState,
  AuthenticationMethodsStep step = AuthenticationMethodsStep.overview,
  AuthenticationFactorChangeReceipt? receipt,
  AuthenticationMethodsFailureReason? failureReason,
}) => AuthenticationMethodsModel(
  context: const AuthenticationMethodsContext(stepUpIntentId: _stepUpIntentId),
  screenState:
      screenState ?? ApScreenContent<AuthenticationMethodsSnapshot>(_snapshot),
  lastKnown: clearSnapshot ? null : _snapshot,
  step: step,
  operation: AuthenticationMethodsOperation.none,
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
  final AuthenticationMethodsVisualState visualState;
  final AuthenticationMethodsModel model;
  final double textScale;
  final bool reducedMotion;
}
