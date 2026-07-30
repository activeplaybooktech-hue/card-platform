import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/family_member_directory/application/family_member_directory_controller.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/features/household/family_member_directory/presentation/family_member_directory_screen.dart';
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

  final FamilyMemberDirectorySnapshot snapshot = _snapshot();
  final FamilyMemberDirectorySnapshot emptySnapshot = _snapshot(
    pendingInvitations: const <PendingFamilyInvitationSummary>[],
  );
  final FamilyMemberDirectorySnapshot selfOnly = _snapshot(
    members: const <FamilyMemberSummary>[_currentMember],
    pendingInvitations: const <PendingFamilyInvitationSummary>[],
    canInvite: false,
    selfOnly: true,
  );
  final List<_GoldenState> states = <_GoldenState>[
    _GoldenState(
      id: 'DEFAULT',
      model: _model(snapshot: snapshot),
    ),
    _GoldenState(
      id: 'LOADING',
      model: _model(
        snapshot: snapshot,
        screenState: const ApScreenLoading<FamilyMemberDirectorySnapshot>(),
        clearLastKnown: true,
      ),
    ),
    _GoldenState(
      id: 'EMPTY',
      model: _model(snapshot: emptySnapshot),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        snapshot: snapshot,
        returnState: FamilyMemberDirectoryReturnState.invitationCreated,
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        snapshot: snapshot,
        failureReason: FamilyMemberDirectoryFailureReason.timeout,
        screenState:
            const ApScreenRecoverableError<FamilyMemberDirectorySnapshot>(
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
        snapshot: snapshot,
        failureReason: FamilyMemberDirectoryFailureReason.incompleteProjection,
        screenState: const ApScreenBlockingError<FamilyMemberDirectorySnapshot>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        clearLastKnown: true,
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        snapshot: snapshot,
        failureReason: FamilyMemberDirectoryFailureReason.offline,
        screenState: ApScreenOfflineWithCache<FamilyMemberDirectorySnapshot>(
          snapshot,
        ),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        snapshot: snapshot,
        failureReason: FamilyMemberDirectoryFailureReason.accessDenied,
        screenState:
            const ApScreenPermissionDenied<FamilyMemberDirectorySnapshot>(),
        clearLastKnown: true,
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        snapshot: snapshot,
        failureReason: FamilyMemberDirectoryFailureReason.sessionExpired,
        screenState:
            const ApScreenSessionExpired<FamilyMemberDirectorySnapshot>(),
        clearLastKnown: true,
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      model: _model(
        snapshot: selfOnly,
        screenState: ApScreenReadOnly<FamilyMemberDirectorySnapshot>(selfOnly),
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
      testWidgets('F-037 ${candidate.id} $viewportId candidate', (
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
              child: FamilyMemberDirectoryView(
                model: candidate.model,
                onBack: () {},
                onHelp: () {},
                onPrimary: () {},
                onSecondary: () {},
                onMemberSelected: (_) {},
                onInvitationSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pump();
        for (var frame = 0; frame < 5; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        await expectLater(
          find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-037__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _familyId = '70000000-0000-4000-8000-000000000037';
const String _accountId = '72000000-0000-4000-8000-000000000037';
const FamilyMemberDirectoryContext _context = FamilyMemberDirectoryContext(
  familyId: _familyId,
  currentAccountId: _accountId,
);
const FamilyMemberSummary _currentMember = FamilyMemberSummary(
  memberId: '71000000-0000-4000-8000-000000000037',
  accountId: _accountId,
  role: FamilyMemberRole.accountOwner,
  version: 2,
  authorizationVersion: 2,
  isCurrentAccount: true,
  displayName: 'Bạn',
);

FamilyMemberDirectoryModel _model({
  required FamilyMemberDirectorySnapshot snapshot,
  ApScreenState<FamilyMemberDirectorySnapshot>? screenState,
  FamilyMemberDirectoryReturnState returnState =
      FamilyMemberDirectoryReturnState.standard,
  FamilyMemberDirectoryFailureReason? failureReason,
  bool clearLastKnown = false,
}) => FamilyMemberDirectoryModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<FamilyMemberDirectorySnapshot>(snapshot),
  lastKnown: clearLastKnown ? null : snapshot,
  returnState: returnState,
  failureReason: failureReason,
);

FamilyMemberDirectorySnapshot _snapshot({
  List<FamilyMemberSummary>? members,
  List<PendingFamilyInvitationSummary>? pendingInvitations,
  bool canInvite = true,
  bool selfOnly = false,
}) => FamilyMemberDirectorySnapshot(
  familyId: _familyId,
  members:
      members ??
      const <FamilyMemberSummary>[
        _currentMember,
        FamilyMemberSummary(
          memberId: '71000000-0000-4000-8000-000000000038',
          accountId: '72000000-0000-4000-8000-000000000038',
          role: FamilyMemberRole.familyAdmin,
          version: 1,
          authorizationVersion: 1,
          isCurrentAccount: false,
          displayName: 'Mai An',
        ),
      ],
  pendingInvitations:
      pendingInvitations ??
      <PendingFamilyInvitationSummary>[
        PendingFamilyInvitationSummary(
          inviteId: '74000000-0000-4000-8000-000000000037',
          maskedRecipient: 'min***@example.test',
          role: FamilyMemberRole.caregiver,
          expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
          version: 1,
        ),
      ],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
  canInvite: canInvite,
  selfOnly: selfOnly,
  completeness: FamilyMemberDirectoryCompleteness.complete,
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
  final FamilyMemberDirectoryModel model;
  final double textScale;
  final bool reducedMotion;
}
