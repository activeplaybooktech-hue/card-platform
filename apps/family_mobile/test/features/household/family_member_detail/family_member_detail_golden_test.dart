import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/family_member_detail/application/family_member_detail_controller.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_detail/presentation/family_member_detail_screen.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const bool _goldenReviewEnabled = bool.fromEnvironment('AP_GOLDEN_REVIEW');
const String _materialIconsPath = String.fromEnvironment(
  'AP_GOLDEN_MATERIAL_ICONS_PATH',
);
const String _fontAsset =
    'packages/ap_design_system/assets/fonts/BeVietnamPro[wght].ttf';

void main() {
  setUpAll(_loadFonts);
  final List<_GoldenState> states = <_GoldenState>[
    _GoldenState(id: 'DEFAULT', model: _model()),
    _GoldenState(
      id: 'LOADING',
      model: _model(
        clearSnapshot: true,
        screenState: const ApScreenLoading<FamilyMemberDetailSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        step: FamilyMemberDetailStep.success,
        operation: FamilyMemberDetailOperation.update,
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        failureReason: FamilyMemberDetailFailureReason.staleVersion,
        screenState: const ApScreenRecoverableError<FamilyMemberDetailSnapshot>(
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
        failureReason: FamilyMemberDetailFailureReason.auditFailed,
        screenState: const ApScreenBlockingError<FamilyMemberDetailSnapshot>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        failureReason: FamilyMemberDetailFailureReason.offline,
        screenState: const ApScreenOfflineWithCache<FamilyMemberDetailSnapshot>(
          _snapshot,
        ),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_REQUIRED',
      model: _model(
        failureReason:
            FamilyMemberDetailFailureReason.recentAuthenticationRequired,
        screenState: const ApScreenSessionExpired<FamilyMemberDetailSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        clearSnapshot: true,
        failureReason: FamilyMemberDetailFailureReason.accessDenied,
        screenState:
            const ApScreenPermissionDenied<FamilyMemberDetailSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        clearSnapshot: true,
        failureReason: FamilyMemberDetailFailureReason.sessionExpired,
        screenState: const ApScreenSessionExpired<FamilyMemberDetailSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      model: _model(
        snapshot: _readOnlySnapshot,
        screenState: const ApScreenReadOnly<FamilyMemberDetailSnapshot>(
          _readOnlySnapshot,
        ),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(
        step: FamilyMemberDetailStep.confirmation,
        selectedRole: FamilyMemberRole.familyAdmin,
        operation: FamilyMemberDetailOperation.update,
      ),
    ),
    _GoldenState(
      id: 'DESTRUCTIVE_CONFIRMATION',
      model: _model(
        step: FamilyMemberDetailStep.destructiveConfirmation,
        operation: FamilyMemberDetailOperation.revoke,
      ),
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
      testWidgets('F-039 ${candidate.id} $viewportId candidate', (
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
              child: FamilyMemberDetailView(
                model: candidate.model,
                onBack: () {},
                onHelp: () {},
                onRoleChanged: (_) {},
                onChildScope: () {},
                onRevoke: () {},
                onPrimary:
                    candidate.model.step == FamilyMemberDetailStep.edit &&
                        candidate.model.screenState
                            is ApScreenContent<FamilyMemberDetailSnapshot> &&
                        !candidate.model.hasRoleChange
                    ? null
                    : () {},
                onSecondary: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(FamilyMemberDetailView),
        );
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('design/brand/active-playbook-mark.png'),
            imageContext,
          ),
        );
        for (var frame = 0; frame < 25; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await expectLater(
          find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-039__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _memberId = '72000000-0000-4000-8000-000000000038';
const String _childId = '71000000-0000-4000-8000-000000000040';
const FamilyMemberDetailContext _context = FamilyMemberDetailContext(
  familyId: _familyId,
  memberId: _memberId,
  currentAccountId: '73000000-0000-4000-8000-000000000037',
);
const FamilyMemberDetailSnapshot _snapshot = FamilyMemberDetailSnapshot(
  familyId: _familyId,
  memberId: _memberId,
  accountId: '73000000-0000-4000-8000-000000000038',
  role: FamilyMemberRole.caregiver,
  childProfileIds: <String>[_childId],
  version: 3,
  authorizationVersion: 3,
  canManage: true,
  isCurrentAccount: false,
  displayName: 'Mai An',
);
const FamilyMemberDetailSnapshot _readOnlySnapshot = FamilyMemberDetailSnapshot(
  familyId: _familyId,
  memberId: _memberId,
  accountId: '73000000-0000-4000-8000-000000000038',
  role: FamilyMemberRole.caregiver,
  childProfileIds: <String>[_childId],
  version: 3,
  authorizationVersion: 3,
  canManage: false,
  isCurrentAccount: false,
  displayName: 'Mai An',
);

FamilyMemberDetailModel _model({
  FamilyMemberDetailSnapshot snapshot = _snapshot,
  bool clearSnapshot = false,
  ApScreenState<FamilyMemberDetailSnapshot>? screenState,
  FamilyMemberDetailStep step = FamilyMemberDetailStep.edit,
  FamilyMemberRole selectedRole = FamilyMemberRole.caregiver,
  FamilyMemberDetailOperation? operation,
  FamilyMemberDetailFailureReason? failureReason,
}) => FamilyMemberDetailModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<FamilyMemberDetailSnapshot>(snapshot),
  step: step,
  snapshot: clearSnapshot ? null : snapshot,
  selectedRole: selectedRole,
  operation: operation,
  failureReason: failureReason,
);

Future<void> _loadFonts() async {
  if (!_goldenReviewEnabled) {
    return;
  }
  if (_materialIconsPath.isEmpty) {
    throw StateError('Golden review requires the Material Icons font path.');
  }
  final File materialIcons = File(_materialIconsPath);
  if (!materialIcons.existsSync()) {
    throw StateError('The configured Material Icons font does not exist.');
  }
  final FontLoader brand = FontLoader(ApTypography.resolvedFamily)
    ..addFont(rootBundle.load(_fontAsset));
  final FontLoader icons = FontLoader('MaterialIcons')
    ..addFont(_readFont(materialIcons));
  await Future.wait(<Future<void>>[brand.load(), icons.load()]);
}

Future<ByteData> _readFont(File file) async =>
    ByteData.sublistView(await file.readAsBytes());

final class _GoldenState {
  const _GoldenState({
    required this.id,
    required this.model,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final FamilyMemberDetailModel model;
  final double textScale;
  final bool reducedMotion;
}
