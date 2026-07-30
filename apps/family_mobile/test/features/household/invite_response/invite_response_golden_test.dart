import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/invite_response/application/invite_response_controller.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:family_mobile/features/household/invite_response/presentation/invite_response_screen.dart';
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
        screenState: const ApScreenLoading<InviteResponseSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SUCCESS',
      model: _model(
        step: InviteResponseStep.success,
        receipt: const InviteResponseReceipt(
          inviteId: _inviteId,
          familyId: _familyId,
          decision: InviteResponseDecision.accept,
          version: 2,
          authorizationVersion: 1,
        ),
      ),
    ),
    _GoldenState(
      id: 'ERROR_RECOVERABLE',
      model: _model(
        failureReason: InviteResponseFailureReason.timeout,
        screenState: const ApScreenRecoverableError<InviteResponseSnapshot>(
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
        clearSnapshot: true,
        failureReason: InviteResponseFailureReason.memberLimit,
        screenState: const ApScreenBlockingError<InviteResponseSnapshot>(
          ApFailure(code: ApErrorCode.conflict, message: 'synthetic'),
        ),
      ),
    ),
    _GoldenState(
      id: 'OFFLINE',
      model: _model(
        failureReason: InviteResponseFailureReason.offline,
        screenState: ApScreenOfflineWithCache<InviteResponseSnapshot>(
          _snapshot,
        ),
      ),
    ),
    _GoldenState(
      id: 'PERMISSION_DENIED',
      model: _model(
        clearSnapshot: true,
        failureReason: InviteResponseFailureReason.accessDenied,
        screenState: const ApScreenPermissionDenied<InviteResponseSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'SESSION_EXPIRED',
      model: _model(
        clearSnapshot: true,
        failureReason: InviteResponseFailureReason.sessionExpired,
        screenState: const ApScreenSessionExpired<InviteResponseSnapshot>(),
      ),
    ),
    _GoldenState(
      id: 'READ_ONLY',
      model: _model(
        screenState: ApScreenReadOnly<InviteResponseSnapshot>(_snapshot),
      ),
    ),
    _GoldenState(
      id: 'CONFIRMATION',
      model: _model(
        step: InviteResponseStep.confirmation,
        decision: InviteResponseDecision.accept,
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
      testWidgets('F-009 ${candidate.id} $viewportId candidate', (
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
              child: InviteResponseView(
                model: candidate.model,
                onBack: () {},
                onHelp: () {},
                onPrimary: () {},
                onSecondary: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(InviteResponseView),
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
            'F-009__${candidate.id}__${viewportId}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

const String _inviteId = '74000000-0000-4000-8000-000000000009';
const String _familyId = '76000000-0000-4000-8000-000000000009';
const InviteResponseContext _context = InviteResponseContext(
  inviteId: _inviteId,
  inviteProof: 'purpose-bound-proof-000000000000000009',
);
final InviteResponseSnapshot _snapshot = InviteResponseSnapshot(
  inviteId: _inviteId,
  familyId: _familyId,
  role: FamilyInviteRole.caregiver,
  childProfileIds: const <String>['71000000-0000-4000-8000-000000000040'],
  state: InviteResponseState.pending,
  expiresAtUtc: DateTime.utc(2027, 7, 20, 20),
  version: 1,
);

InviteResponseModel _model({
  ApScreenState<InviteResponseSnapshot>? screenState,
  InviteResponseStep step = InviteResponseStep.review,
  bool clearSnapshot = false,
  InviteResponseDecision? decision,
  InviteResponseReceipt? receipt,
  InviteResponseFailureReason? failureReason,
}) => InviteResponseModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<InviteResponseSnapshot>(_snapshot),
  step: step,
  snapshot: clearSnapshot ? null : _snapshot,
  decision: decision,
  receipt: receipt,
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
  final InviteResponseModel model;
  final double textScale;
  final bool reducedMotion;
}
