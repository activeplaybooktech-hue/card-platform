import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/adult_entry/presentation/adult_auth_entry_screen.dart';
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
    _GoldenState(id: 'DEFAULT', model: AdultAuthEntryModel.initial()),
    const _GoldenState(
      id: 'LOADING',
      model: AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState: ApScreenLoading<AdultAuthChallengeAcknowledgement>(),
        lastEmail: 'adult@example.com',
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState: ApScreenContent<AdultAuthChallengeAcknowledgement>(
          AdultAuthChallengeAcknowledgement(
            challengeId: 'challenge-golden',
            expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
            purpose: AdultAuthPurpose.login,
            method: AdultAuthMethod.passkey,
          ),
        ),
        lastEmail: 'adult@example.com',
      ),
    ),
    const _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState:
            ApScreenRecoverableError<AdultAuthChallengeAcknowledgement>(
              ApFailure(
                code: ApErrorCode.timeout,
                message: 'synthetic',
                retryable: true,
              ),
            ),
        lastEmail: 'adult@example.com',
      ),
    ),
    const _GoldenState(
      id: 'ERROR_BLOCKING',
      model: AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState: ApScreenBlockingError<AdultAuthChallengeAcknowledgement>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
      ),
    ),
    const _GoldenState(
      id: 'OFFLINE',
      model: AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState:
            ApScreenOfflineWithoutCache<AdultAuthChallengeAcknowledgement>(),
        lastEmail: 'adult@example.com',
      ),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      model: AdultAuthEntryModel.initial(),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      model: AdultAuthEntryModel.initial(),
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
      testWidgets('F-003 ${candidate.id} $viewportId candidate', (
        WidgetTester tester,
      ) async {
        await tester.binding.setSurfaceSize(viewport);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final TextEditingController emailController = TextEditingController(
          text: 'adult@example.com',
        );
        addTearDown(emailController.dispose);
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
              child: AdultAuthEntryView(
                model: candidate.model,
                emailController: emailController,
                onBack: () {},
                onHelp: () {},
                onPurposeChanged: (_) {},
                onSubmit: (_) {},
                onRetry: () {},
                onReset: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        for (var frame = 0; frame < 5; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        await expectLater(
          find.byType(AdultAuthEntryView),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-003__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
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
  final AdultAuthEntryModel model;
  final double textScale;
  final bool reducedMotion;
}
