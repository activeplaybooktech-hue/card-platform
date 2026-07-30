import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/child_profile_creation/application/child_profile_creation_controller.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:family_mobile/features/household/child_profile_creation/presentation/child_profile_creation_screen.dart';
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
    _GoldenState(id: 'DEFAULT', model: _emptyModel),
    _GoldenState(
      id: 'LOADING',
      model: _model(
        screenState: const ApScreenLoading<ChildProfileCreationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        step: ChildProfileCreationStep.success,
        screenState: const ApScreenContent<ChildProfileCreationReceipt>(
          _receipt,
        ),
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: ChildProfileCreationModel(
        context: _context,
        draft: const ChildProfileDraft(nickname: 'Mây'),
        step: ChildProfileCreationStep.edit,
        failureReason: ChildProfileCreationFailureReason.minimumData,
        fieldIssues: const <ChildProfileFieldIssue>{
          ChildProfileFieldIssue.ageRequired,
          ChildProfileFieldIssue.languageRequired,
        },
        screenState:
            const ApScreenRecoverableError<ChildProfileCreationReceipt>(
              ApFailure(code: ApErrorCode.validation, message: 'synthetic'),
            ),
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      model: _model(
        failureReason: ChildProfileCreationFailureReason.auditFailed,
        screenState: const ApScreenBlockingError<ChildProfileCreationReceipt>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        failureReason: ChildProfileCreationFailureReason.offline,
        screenState:
            const ApScreenOfflineWithoutCache<ChildProfileCreationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        failureReason: ChildProfileCreationFailureReason.accessDenied,
        screenState:
            const ApScreenPermissionDenied<ChildProfileCreationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        failureReason: ChildProfileCreationFailureReason.sessionExpired,
        screenState:
            const ApScreenSessionExpired<ChildProfileCreationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(step: ChildProfileCreationStep.confirmation),
    ),
    _GoldenState(id: 'REDUCED_MOTION', model: _emptyModel, reducedMotion: true),
    _GoldenState(id: 'LARGE_TEXT', model: _emptyModel, textScale: 2),
  ];

  for (final _GoldenState candidate in states) {
    for (final Size viewport in <Size>[
      ...ApGoldenViewports.mobile,
      ApGoldenViewports.tablet,
    ]) {
      final String viewportId =
          '${viewport.width.toInt()}x${viewport.height.toInt()}';
      testWidgets('F-010 ${candidate.id} $viewportId candidate', (
        WidgetTester tester,
      ) async {
        final TextEditingController controller = TextEditingController(
          text: candidate.model.draft.nickname,
        );
        addTearDown(controller.dispose);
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
              child: ChildProfileCreationView(
                model: candidate.model,
                nicknameController: controller,
                onBack: () {},
                onHelp: () {},
                onNicknameChanged: (_) {},
                onAgeChanged: (_) {},
                onLanguageChanged: (_) {},
                onPrimary: () {},
                onSecondary: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        for (var frame = 0; frame < 25; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        await expectLater(
          find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-010__${candidate.id}__${viewportId}__v2.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const ChildProfileCreationContext _context = ChildProfileCreationContext(
  familyId: '70000000-0000-4000-8000-000000000010',
);

const ChildProfileCreationReceipt _receipt = ChildProfileCreationReceipt(
  childProfileId: '71000000-0000-4000-8000-000000000010',
  familyId: '70000000-0000-4000-8000-000000000010',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  version: 1,
);

const ChildProfileCreationModel _emptyModel = ChildProfileCreationModel(
  context: _context,
  draft: ChildProfileDraft(),
  step: ChildProfileCreationStep.edit,
  screenState: ApScreenInitial<ChildProfileCreationReceipt>(),
);

ChildProfileCreationModel _model({
  ChildProfileCreationStep step = ChildProfileCreationStep.edit,
  ApScreenState<ChildProfileCreationReceipt> screenState =
      const ApScreenInitial<ChildProfileCreationReceipt>(),
  ChildProfileCreationFailureReason? failureReason,
}) => ChildProfileCreationModel(
  context: _context,
  draft: const ChildProfileDraft(
    nickname: 'Mây',
    ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
    languageMode: ChildLanguageMode.vietnamese,
  ),
  step: step,
  screenState: screenState,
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
  final ChildProfileCreationModel model;
  final double textScale;
  final bool reducedMotion;
}
