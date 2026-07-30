import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:family_mobile/features/household/parent_home/presentation/parent_home_screen.dart';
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

  final List<_ParentHomeGoldenState> states = <_ParentHomeGoldenState>[
    _ParentHomeGoldenState(
      id: 'DEFAULT',
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
    ),
    const _ParentHomeGoldenState(
      id: 'LOADING',
      state: ApScreenLoading<ParentHomeSnapshot>(),
    ),
    const _ParentHomeGoldenState(
      id: 'EMPTY',
      state: ApScreenEmpty<ParentHomeSnapshot>(),
    ),
    const _ParentHomeGoldenState(
      id: 'ERROR_RECOVERABLE',
      state: ApScreenRecoverableError<ParentHomeSnapshot>(
        ApFailure(code: ApErrorCode.timeout, message: 'synthetic'),
      ),
    ),
    const _ParentHomeGoldenState(
      id: 'ERROR_BLOCKING',
      state: ApScreenBlockingError<ParentHomeSnapshot>(
        ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      ),
    ),
    _ParentHomeGoldenState(
      id: 'OFFLINE',
      state: ApScreenOfflineWithCache<ParentHomeSnapshot>(_snapshot),
    ),
    const _ParentHomeGoldenState(
      id: 'PERMISSION_DENIED',
      state: ApScreenPermissionDenied<ParentHomeSnapshot>(),
    ),
    const _ParentHomeGoldenState(
      id: 'SESSION_EXPIRED',
      state: ApScreenSessionExpired<ParentHomeSnapshot>(),
    ),
    _ParentHomeGoldenState(
      id: 'READ_ONLY',
      state: ApScreenReadOnly<ParentHomeSnapshot>(_snapshot),
    ),
    _ParentHomeGoldenState(
      id: 'REDUCED_MOTION',
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
      reducedMotion: true,
    ),
    _ParentHomeGoldenState(
      id: 'LARGE_TEXT',
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
      textScale: 2,
      reducedMotion: true,
    ),
  ];
  final List<Size> viewports = <Size>[
    const Size(390, 844),
    const Size(430, 932),
    const Size(1024, 1366),
    const Size(1440, 900),
  ];

  for (final _ParentHomeGoldenState candidate in states) {
    for (final Size viewport in viewports) {
      testWidgets('Parent Home ${candidate.id} at '
          '${viewport.width.toInt()}x${viewport.height.toInt()}', (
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
            builder: (BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: viewport,
                textScaler: TextScaler.linear(candidate.textScale),
                disableAnimations: candidate.reducedMotion,
              ),
              child: child!,
            ),
            home: ParentHomeView(
              state: candidate.state,
              onHelp: () {},
              onCreateHousehold: () {},
              onCreateChildProfile: (_) {},
              onOpenChildProfile: (_, _) {},
              onOpenFamily: (_) {},
              onOpenSecurity: (_) {},
              onOpenSettings: (_) {},
              onSignIn: () {},
              onRetry: () {},
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
        for (var frame = 0; frame < 5; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        await expectLater(
          find.byType(ParentHomeView),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'SCREEN-IH-PARENT-HOME__${candidate.id}__'
            '${viewport.width.toInt()}x${viewport.height.toInt()}__v1.png',
          ),
        );
      }, skip: !_goldenReviewEnabled);
    }
  }
}

final ParentHomeSnapshot _snapshot = ParentHomeSnapshot(
  accountId: '73000000-0000-4000-8000-000000000037',
  familyId: '71000000-0000-4000-8000-000000000037',
  familyDisplayName: 'Nhà Mây',
  role: ParentHomeRole.accountOwner,
  memberCount: 2,
  pendingInvitationCount: 1,
  children: const <ParentHomeChildSummary>[
    ParentHomeChildSummary(
      childProfileId: '76000000-0000-4000-8000-000000000010',
      nickname: 'Bé Mây',
      ageBand: ChildAgeBand.fortyEightToFiftyNineMonths,
      languageMode: ChildLanguageMode.vietnamese,
      version: 1,
    ),
  ],
  canInvite: true,
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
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

  final FontLoader brand = FontLoader(ApTypography.resolvedFamily)
    ..addFont(rootBundle.load(_goldenFontAsset));
  final FontLoader icons = FontLoader('MaterialIcons')
    ..addFont(_readFont(materialIcons));
  await Future.wait(<Future<void>>[brand.load(), icons.load()]);
}

Future<ByteData> _readFont(File file) async {
  final Uint8List bytes = await file.readAsBytes();
  return ByteData.sublistView(bytes);
}

final class _ParentHomeGoldenState {
  const _ParentHomeGoldenState({
    required this.id,
    required this.state,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final ApScreenState<ParentHomeSnapshot> state;
  final double textScale;
  final bool reducedMotion;
}
