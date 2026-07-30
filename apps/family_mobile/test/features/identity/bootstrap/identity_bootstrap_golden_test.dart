import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/bootstrap/application/identity_bootstrap_controller.dart';
import 'package:family_mobile/features/identity/bootstrap/presentation/identity_bootstrap_screen.dart';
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
    const _GoldenState(
      id: 'DEFAULT',
      state: ApScreenInitial<IdentityBootstrapReady>(),
    ),
    const _GoldenState(
      id: 'LOADING',
      state: ApScreenLoading<IdentityBootstrapReady>(),
    ),
    const _GoldenState(
      id: 'SUCCESS',
      state: ApScreenContent<IdentityBootstrapReady>(
        IdentityBootstrapReady(
          destination: IdentityBootstrapDestination.publicEntry,
          completed: true,
        ),
      ),
    ),
    const _GoldenState(
      id: 'ERROR_RECOVERABLE',
      state: ApScreenRecoverableError<IdentityBootstrapReady>(
        ApFailure(code: ApErrorCode.timeout, message: 'synthetic'),
      ),
    ),
    const _GoldenState(
      id: 'ERROR_BLOCKING',
      state: ApScreenBlockingError<IdentityBootstrapReady>(
        ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      ),
    ),
    const _GoldenState(
      id: 'OFFLINE',
      state: ApScreenOfflineWithoutCache<IdentityBootstrapReady>(),
    ),
    const _GoldenState(
      id: 'SESSION_EXPIRED',
      state: ApScreenSessionExpired<IdentityBootstrapReady>(),
    ),
    const _GoldenState(
      id: 'READ_ONLY',
      state: ApScreenReadOnly<IdentityBootstrapReady>(
        IdentityBootstrapReady(
          destination: IdentityBootstrapDestination.publicEntry,
          completed: false,
        ),
      ),
    ),
    const _GoldenState(
      id: 'REDUCED_MOTION',
      state: ApScreenInitial<IdentityBootstrapReady>(),
      reducedMotion: true,
    ),
    const _GoldenState(
      id: 'LARGE_TEXT',
      state: ApScreenInitial<IdentityBootstrapReady>(),
      textScale: 2,
    ),
  ];

  testWidgets(
    'loads the approved brand asset before review captures',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: Image.asset(
              'design/brand/active-playbook-lockup-vertical.png',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    },
    skip: !_goldenReviewEnabled,
  );

  for (final _GoldenState candidate in states) {
    for (final Size viewport in <Size>[
      ...ApGoldenViewports.mobile,
      ApGoldenViewports.tablet,
    ]) {
      final String viewportId =
          '${viewport.width.toInt()}x${viewport.height.toInt()}';
      testWidgets('F-001 ${candidate.id} $viewportId candidate', (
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
              child: IdentityBootstrapView(
                state: candidate.state,
                onContinue: (_) {},
                onUseOffline: () {},
                onSafeExit: () {},
                onRetry: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        for (var frame = 0; frame < 5; frame += 1) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        await expectLater(
          find.byType(IdentityBootstrapView),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-001__${candidate.id}__${viewportId}__v4.png',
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
    required this.state,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final ApScreenState<IdentityBootstrapReady> state;
  final double textScale;
  final bool reducedMotion;
}
