import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/child_profile_management/application/child_profile_management_controller.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/child_profile_management/presentation/child_profile_management_screen.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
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
        screenState: const ApScreenLoading<ChildProfileSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        snapshot: _archivedSnapshot,
        step: ChildProfileManagementStep.archiveSuccess,
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        failureReason: ChildProfileManagementFailureReason.staleVersion,
        screenState: const ApScreenRecoverableError<ChildProfileSnapshot>(
          ApFailure(
            code: ApErrorCode.conflict,
            message: 'synthetic',
            retryable: true,
          ),
        ),
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      model: _model(
        clearSnapshot: true,
        failureReason: ChildProfileManagementFailureReason.auditFailed,
        screenState: const ApScreenBlockingError<ChildProfileSnapshot>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        failureReason: ChildProfileManagementFailureReason.offline,
        screenState: const ApScreenOfflineWithCache<ChildProfileSnapshot>(
          _activeSnapshot,
        ),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        clearSnapshot: true,
        failureReason: ChildProfileManagementFailureReason.accessDenied,
        screenState: const ApScreenPermissionDenied<ChildProfileSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        clearSnapshot: true,
        failureReason: ChildProfileManagementFailureReason.sessionExpired,
        screenState: const ApScreenSessionExpired<ChildProfileSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      model: _model(snapshot: _archivedSnapshot),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(step: ChildProfileManagementStep.updateConfirmation),
    ),
    _GoldenState(
      id: 'DESTRUCTIVE_CONFIRMATION',
      model: _model(step: ChildProfileManagementStep.archiveConfirmation),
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
      testWidgets('F-054 ${candidate.id} $viewportId candidate', (
        WidgetTester tester,
      ) async {
        final TextEditingController nicknameController = TextEditingController(
          text: candidate.model.draft.nickname,
        );
        addTearDown(nicknameController.dispose);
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
              child: ChildProfileManagementView(
                model: candidate.model,
                nicknameController: nicknameController,
                onBack: () {},
                onHelp: () {},
                onNicknameChanged: (_) {},
                onAgeChanged: (_) {},
                onLanguageChanged: (_) {},
                onArchive: () {},
                onPrimary: () {},
                onSecondary: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(ChildProfileManagementView),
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

        await expectLater(
          find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-054__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const ChildProfileManagementContext _context = ChildProfileManagementContext(
  familyId: '70000000-0000-4000-8000-000000000054',
  childProfileId: '71000000-0000-4000-8000-000000000054',
);

const ChildProfileSnapshot _activeSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  lifecycle: ChildProfileLifecycle.active,
  version: 3,
);

const ChildProfileSnapshot _archivedSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  lifecycle: ChildProfileLifecycle.archived,
  version: 4,
);

ChildProfileManagementModel _model({
  ChildProfileSnapshot snapshot = _activeSnapshot,
  bool clearSnapshot = false,
  ChildProfileManagementStep step = ChildProfileManagementStep.edit,
  ApScreenState<ChildProfileSnapshot>? screenState,
  ChildProfileManagementFailureReason? failureReason,
}) => ChildProfileManagementModel(
  context: _context,
  snapshot: clearSnapshot ? null : snapshot,
  draft: snapshot.draft,
  step: step,
  screenState: screenState ?? ApScreenContent<ChildProfileSnapshot>(snapshot),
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
  final ChildProfileManagementModel model;
  final double textScale;
  final bool reducedMotion;
}
