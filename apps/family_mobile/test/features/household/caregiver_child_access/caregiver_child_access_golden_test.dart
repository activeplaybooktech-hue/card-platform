import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/caregiver_child_access/application/caregiver_child_access_controller.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:family_mobile/features/household/caregiver_child_access/presentation/caregiver_child_access_screen.dart';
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

  final CaregiverChildAccessSnapshot snapshot = _snapshot();
  final CaregiverChildAccessSnapshot changed = _snapshot(
    selectedChildProfileIds: const <String>{_childMay, _childNang},
    memberVersion: 4,
  );
  final CaregiverChildAccessSnapshot empty = _snapshot(
    childOptions: const <CaregiverChildOption>[],
    selectedChildProfileIds: const <String>{},
  );
  final CaregiverChildAccessSnapshot readOnly = _snapshot(canManage: false);
  final List<_GoldenState> states = <_GoldenState>[
    _GoldenState(
      id: 'DEFAULT',
      model: _model(snapshot: snapshot),
    ),
    _GoldenState(
      id: 'LOADING',
      model: _model(
        snapshot: snapshot,
        screenState: const ApScreenLoading<CaregiverChildAccessSnapshot>(),
        clearSnapshot: true,
      ),
    ),
    _GoldenState(
      id: 'EMPTY',
      model: _model(
        snapshot: empty,
        screenState: const ApScreenEmpty<CaregiverChildAccessSnapshot>(),
        selectedChildProfileIds: const <String>{},
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        snapshot: changed,
        step: CaregiverChildAccessStep.success,
        selectedChildProfileIds: changed.selectedChildProfileIds,
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        snapshot: snapshot,
        screenState:
            const ApScreenRecoverableError<CaregiverChildAccessSnapshot>(
              ApFailure(
                code: ApErrorCode.timeout,
                message: 'synthetic',
                retryable: true,
              ),
            ),
        failureReason: CaregiverChildAccessFailureReason.timeout,
      ),
    ),
    _GoldenState(
      id: 'ERROR_BLOCKING',
      model: _model(
        snapshot: snapshot,
        screenState: const ApScreenBlockingError<CaregiverChildAccessSnapshot>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        failureReason: CaregiverChildAccessFailureReason.incompleteProjection,
        clearSnapshot: true,
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        snapshot: snapshot,
        screenState: ApScreenOfflineWithCache<CaregiverChildAccessSnapshot>(
          snapshot,
        ),
        failureReason: CaregiverChildAccessFailureReason.offline,
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        snapshot: snapshot,
        screenState:
            const ApScreenPermissionDenied<CaregiverChildAccessSnapshot>(),
        failureReason: CaregiverChildAccessFailureReason.accessDenied,
        clearSnapshot: true,
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        snapshot: snapshot,
        screenState:
            const ApScreenSessionExpired<CaregiverChildAccessSnapshot>(),
        failureReason:
            CaregiverChildAccessFailureReason.recentAuthenticationRequired,
        clearSnapshot: true,
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      model: _model(
        snapshot: readOnly,
        screenState: ApScreenReadOnly<CaregiverChildAccessSnapshot>(readOnly),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(
        snapshot: snapshot,
        step: CaregiverChildAccessStep.confirmation,
        selectedChildProfileIds: const <String>{_childMay, _childNang},
      ),
    ),
    _GoldenState(
      id: 'REDUCED_MOTION',
      model: _model(snapshot: snapshot),
      reducedMotion: true,
    ),
    _GoldenState(
      id: 'LARGE_TEXT',
      model: _model(snapshot: snapshot),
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
      testWidgets('F-040 ${candidate.id} $viewportId candidate', (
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
              child: CaregiverChildAccessView(
                model: candidate.model,
                onBack: () {},
                onHelp: () {},
                onPrimary: () {},
                onSecondary: () {},
                onChildChanged: (_) {},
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
            'F-040__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _familyId = '70000000-0000-4000-8000-000000000040';
const String _memberId = '72000000-0000-4000-8000-000000000040';
const String _childMay = '71000000-0000-4000-8000-000000000040';
const String _childNang = '71000000-0000-4000-8000-000000000041';
const String _childSoc = '71000000-0000-4000-8000-000000000042';

const CaregiverChildAccessContext _context = CaregiverChildAccessContext(
  familyId: _familyId,
  memberId: _memberId,
);

CaregiverChildAccessModel _model({
  required CaregiverChildAccessSnapshot snapshot,
  ApScreenState<CaregiverChildAccessSnapshot>? screenState,
  CaregiverChildAccessStep step = CaregiverChildAccessStep.edit,
  Set<String>? selectedChildProfileIds,
  CaregiverChildAccessFailureReason? failureReason,
  bool clearSnapshot = false,
}) => CaregiverChildAccessModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<CaregiverChildAccessSnapshot>(snapshot),
  step: step,
  snapshot: clearSnapshot ? null : snapshot,
  selectedChildProfileIds:
      selectedChildProfileIds ?? snapshot.selectedChildProfileIds,
  failureReason: failureReason,
);

CaregiverChildAccessSnapshot _snapshot({
  List<CaregiverChildOption>? childOptions,
  Set<String> selectedChildProfileIds = const <String>{_childMay},
  int memberVersion = 3,
  bool canManage = true,
}) => CaregiverChildAccessSnapshot(
  familyId: _familyId,
  memberId: _memberId,
  caregiverDisplayName: 'Mai An',
  memberVersion: memberVersion,
  authorizationVersion: memberVersion,
  childOptions:
      childOptions ??
      const <CaregiverChildOption>[
        CaregiverChildOption(
          childProfileId: _childMay,
          nickname: 'Bé Mây',
          ageBand: CaregiverChildAgeBand.thirtySixToFortySevenMonths,
          languageMode: CaregiverChildLanguageMode.vietnamese,
          version: 2,
        ),
        CaregiverChildOption(
          childProfileId: _childNang,
          nickname: 'Bé Nắng',
          ageBand: CaregiverChildAgeBand.fortyEightToFiftyNineMonths,
          languageMode: CaregiverChildLanguageMode.vietnamese,
          version: 1,
        ),
        CaregiverChildOption(
          childProfileId: _childSoc,
          nickname: 'Bé Sóc',
          ageBand: CaregiverChildAgeBand.twentyFourToThirtyFiveMonths,
          languageMode: CaregiverChildLanguageMode.vietnamese,
          version: 1,
        ),
      ],
  selectedChildProfileIds: selectedChildProfileIds,
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
  canManage: canManage,
  completeness: CaregiverChildAccessCompleteness.complete,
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
  final CaregiverChildAccessModel model;
  final double textScale;
  final bool reducedMotion;
}
