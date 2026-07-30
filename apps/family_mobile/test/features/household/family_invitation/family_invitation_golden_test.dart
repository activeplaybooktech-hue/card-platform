import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/family_invitation/application/family_invitation_controller.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/family_invitation/presentation/family_invitation_screen.dart';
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
        step: FamilyInvitationStep.confirmation,
        screenState: const ApScreenLoading<FamilyInvitationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        step: FamilyInvitationStep.confirmation,
        screenState: ApScreenContent<FamilyInvitationReceipt>(_receipt()),
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        step: FamilyInvitationStep.confirmation,
        failureReason: FamilyInvitationFailureReason.timeout,
        screenState: const ApScreenRecoverableError<FamilyInvitationReceipt>(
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
        step: FamilyInvitationStep.confirmation,
        failureReason: FamilyInvitationFailureReason.memberLimit,
        screenState: const ApScreenBlockingError<FamilyInvitationReceipt>(
          ApFailure(code: ApErrorCode.conflict, message: 'synthetic'),
        ),
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        step: FamilyInvitationStep.confirmation,
        failureReason: FamilyInvitationFailureReason.offline,
        screenState:
            const ApScreenOfflineWithoutCache<FamilyInvitationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        failureReason: FamilyInvitationFailureReason.accessDenied,
        screenState: const ApScreenPermissionDenied<FamilyInvitationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        failureReason: FamilyInvitationFailureReason.sessionExpired,
        screenState: const ApScreenSessionExpired<FamilyInvitationReceipt>(),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(step: FamilyInvitationStep.confirmation),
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
      testWidgets('F-038 ${candidate.id} $viewportId candidate', (
        WidgetTester tester,
      ) async {
        await tester.binding.setSurfaceSize(viewport);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final TextEditingController recipientController = TextEditingController(
          text: candidate.model.draft?.recipient,
        );
        addTearDown(recipientController.dispose);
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
              child: FamilyInvitationView(
                model: candidate.model,
                recipientController: recipientController,
                onBack: () {},
                onHelp: () {},
                onRecipientChanged: (_) {},
                onRoleChanged: (_) {},
                onChildChanged: (_) {},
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
          find.byType(FamilyInvitationView),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-038__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _childId = '71000000-0000-4000-8000-000000000038';

FamilyInvitationModel _model({
  FamilyInvitationStep step = FamilyInvitationStep.edit,
  ApScreenState<FamilyInvitationReceipt> screenState =
      const ApScreenInitial<FamilyInvitationReceipt>(),
  FamilyInvitationFailureReason? failureReason,
}) => FamilyInvitationModel(
  context: FamilyInvitationContext(
    familyId: _familyId,
    initialRecipient: 'minh@example.test',
    initialRole: FamilyInviteRole.caregiver,
    childOptions: const <FamilyInviteChildOption>[
      FamilyInviteChildOption(id: _childId, label: 'Bé Mây'),
    ],
    initialChildProfileIds: const <String>{_childId},
    expiresInHours: 24,
    previewExpiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  ),
  draft: FamilyInvitationDraft(
    recipient: 'minh@example.test',
    role: FamilyInviteRole.caregiver,
    childProfileIds: const <String>{_childId},
    expiresInHours: 24,
    previewExpiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  ),
  step: step,
  screenState: screenState,
  failureReason: failureReason,
);

FamilyInvitationReceipt _receipt() => FamilyInvitationReceipt(
  inviteId: '70000000-0000-4000-8000-000000000039',
  familyId: _familyId,
  role: FamilyInviteRole.caregiver,
  childProfileIds: const <String>[_childId],
  expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  version: 1,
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
  final FamilyInvitationModel model;
  final double textScale;
  final bool reducedMotion;
}
