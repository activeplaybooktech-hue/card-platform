import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/household_creation/application/household_creation_controller.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:family_mobile/features/household/household_creation/presentation/household_creation_screen.dart';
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
    _GoldenState(id: 'DEFAULT', model: HouseholdCreationModel.initial()),
    const _GoldenState(
      id: 'LOADING',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        screenState: ApScreenLoading<HouseholdCreationReceipt>(),
      ),
    ),
    const _GoldenState(
      id: 'SUCCESS',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        screenState: ApScreenContent<HouseholdCreationReceipt>(
          HouseholdCreationReceipt(
            familyId: '70000000-0000-4000-8000-000000000008',
          ),
        ),
      ),
    ),
    const _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        failureReason: HouseholdCreationFailureReason.timeout,
        screenState: ApScreenRecoverableError<HouseholdCreationReceipt>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
      ),
    ),
    const _GoldenState(
      id: 'ERROR_BLOCKING',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        failureReason: HouseholdCreationFailureReason.auditFailed,
        screenState: ApScreenBlockingError<HouseholdCreationReceipt>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
      ),
    ),
    const _GoldenState(
      id: 'OFFLINE',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        failureReason: HouseholdCreationFailureReason.offline,
        screenState: ApScreenOfflineWithoutCache<HouseholdCreationReceipt>(),
      ),
    ),
    const _GoldenState(
      id: 'PERMISSION_DENIED',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        failureReason: HouseholdCreationFailureReason.accessDenied,
        screenState: ApScreenPermissionDenied<HouseholdCreationReceipt>(),
      ),
    ),
    const _GoldenState(
      id: 'SESSION_EXPIRED',
      model: HouseholdCreationModel(
        draft: HouseholdCreationDraft(),
        failureReason: HouseholdCreationFailureReason.sessionExpired,
        screenState: ApScreenSessionExpired<HouseholdCreationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      model: HouseholdCreationModel.initial(),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      model: HouseholdCreationModel.initial(),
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
      testWidgets('F-008 ${candidate.id} $viewportId candidate', (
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
              child: HouseholdCreationView(
                model: candidate.model,
                onBack: () {},
                onHelp: () {},
                onNameChanged: (_) {},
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
          find.byType(HouseholdCreationView),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-008__${candidate.id}__${viewportId}__v1.png',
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
  final HouseholdCreationModel model;
  final double textScale;
  final bool reducedMotion;
}
