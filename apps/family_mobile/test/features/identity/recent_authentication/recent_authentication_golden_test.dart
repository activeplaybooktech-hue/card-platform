import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:family_mobile/features/identity/recent_authentication/presentation/recent_authentication_screen.dart';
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
      model: _model(const ApScreenInitial<RecentAuthenticationContent>()),
    ),
    _GoldenState(
      id: 'LOADING',
      model: _model(const ApScreenLoading<RecentAuthenticationContent>()),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        ApScreenContent<RecentAuthenticationContent>(
          RecentAuthenticationSucceeded(_receipt()),
        ),
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        const ApScreenRecoverableError<RecentAuthenticationContent>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      model: _model(
        const ApScreenBlockingError<RecentAuthenticationContent>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        const ApScreenOfflineWithoutCache<RecentAuthenticationContent>(),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_REQUIRED',
      model: _model(
        const ApScreenPermissionRequired<RecentAuthenticationContent>(),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        const ApScreenPermissionDenied<RecentAuthenticationContent>(),
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        const ApScreenSessionExpired<RecentAuthenticationContent>(),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(
        const ApScreenContent<RecentAuthenticationContent>(
          RecentAuthenticationConfirmation(),
        ),
      ),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      model: _model(const ApScreenInitial<RecentAuthenticationContent>()),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      model: _model(const ApScreenInitial<RecentAuthenticationContent>()),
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
      testWidgets('F-053 ${candidate.id} $viewportId candidate', (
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
              child: RecentAuthenticationView(
                model: candidate.model,
                codeController: TextEditingController(),
                onBack: () {},
                onHelp: () {},
                onPrimary: () {},
                onSecondary: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        for (var frame = 0; frame < 5; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        await expectLater(
          find.byType(RecentAuthenticationView),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-053__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

RecentAuthenticationModel _model(
  ApScreenState<RecentAuthenticationContent> state,
) => RecentAuthenticationModel(
  request: _request(),
  intent: _intent(),
  screenState: state,
);

RecentAuthenticationRequest _request() => const RecentAuthenticationRequest(
  purpose: RecentAuthenticationPurpose.sessionRevoke,
  returnIntent: 'parent/security/sessions',
);

RecentAuthenticationIntent _intent() => RecentAuthenticationIntent(
  intentId: 'intent-golden',
  purpose: RecentAuthenticationPurpose.sessionRevoke,
  expiresAtUtc: DateTime.utc(2030),
  methods: const <AdultAuthMethod>{
    AdultAuthMethod.passkey,
    AdultAuthMethod.emailOtp,
  },
);

RecentAuthenticationReceipt _receipt() => RecentAuthenticationReceipt(
  request: _request(),
  intent: _intent(),
  verificationResult: const AdultAuthSessionResult(
    accountId: 'account-golden',
    sessionId: 'session-golden',
    authorizationVersion: 2,
  ),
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
    throw StateError('The configured Material Icons font file does not exist.');
  }

  final FontLoader brandFontLoader = FontLoader(ApTypography.resolvedFamily)
    ..addFont(rootBundle.load(_goldenFontAsset));
  final FontLoader materialIconsLoader = FontLoader('MaterialIcons')
    ..addFont(_readFont(materialIcons));
  await Future.wait(<Future<void>>[
    brandFontLoader.load(),
    materialIconsLoader.load(),
  ]);
}

Future<ByteData> _readFont(File file) async {
  final Uint8List bytes = await file.readAsBytes();
  return ByteData.sublistView(bytes);
}

final class _GoldenState {
  const _GoldenState({
    required this.id,
    required this.model,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final RecentAuthenticationModel model;
  final double textScale;
  final bool reducedMotion;
}
