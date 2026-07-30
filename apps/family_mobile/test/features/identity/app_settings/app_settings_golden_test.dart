import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/app_settings/presentation/app_settings_screen.dart';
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
      visualState: AppSettingsVisualState.defaultView,
    ),
    const _GoldenState(
      id: 'LOADING',
      visualState: AppSettingsVisualState.loading,
    ),
    const _GoldenState(
      id: 'SUCCESS',
      visualState: AppSettingsVisualState.success,
    ),
    const _GoldenState(
      id: 'ERROR_RECOVERABLE',
      visualState: AppSettingsVisualState.recoverable,
    ),
    const _GoldenState(
      id: 'ERROR_BLOCKING',
      visualState: AppSettingsVisualState.blocking,
    ),
    const _GoldenState(
      id: 'OFFLINE',
      visualState: AppSettingsVisualState.offline,
    ),
    const _GoldenState(
      id: 'PERMISSION_REQUIRED',
      visualState: AppSettingsVisualState.permissionRequired,
    ),
    const _GoldenState(
      id: 'PERMISSION_DENIED',
      visualState: AppSettingsVisualState.permissionDenied,
    ),
    const _GoldenState(
      id: 'SESSION_EXPIRED',
      visualState: AppSettingsVisualState.sessionExpired,
    ),
    const _GoldenState(
      id: 'READ_ONLY',
      visualState: AppSettingsVisualState.readOnly,
    ),
    const _GoldenState(
      id: 'CONFIRMATION',
      visualState: AppSettingsVisualState.confirmation,
    ),
    const _GoldenState(
      id: 'REDUCED_MOTION',
      visualState: AppSettingsVisualState.reducedMotion,
      reducedMotion: true,
    ),
    const _GoldenState(
      id: 'LARGE_TEXT',
      visualState: AppSettingsVisualState.largeText,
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
      testWidgets('F-051 ${candidate.id} $viewportId candidate', (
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
              child: AppSettingsView(
                model: appSettingsPresentationModel(candidate.visualState),
                forcedVisualState: candidate.visualState,
                onBack: () {},
                onHelp: () {},
                onSignIn: () {},
                onOpenDeviceSettings: () {},
                onCompleted: () {},
                onRetry: () {},
                onTextSizeChanged: (_) {},
                onReduceMotionChanged: (_) {},
                onCaptionsChanged: (_) {},
                onLanguageChanged: (_) {},
                onDataSaverChanged: (_) {},
                onDeviceNotificationsChanged: (_) {},
                onRestoreDefaults: () {},
                onReviewSave: () {},
                onCancelReview: () {},
                onRequestNotificationPermission: () {},
                onSave: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(AppSettingsView),
        );
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('design/brand/active-playbook-mark.png'),
            imageContext,
          ),
        );
        await tester.pump(ApMotionTokens.page);
        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .pixels,
          0,
        );

        await expectLater(
          find.byKey(const ValueKey<String>('ap-trust-identity-background')),
          matchesGoldenFile(
            '../../../goldens/pending/identity_household/'
            'F-051__${candidate.id}__${viewportId}__v1.png',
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
    throw StateError('Material Icons font was not found.');
  }
  final FontLoader beVietnamPro = FontLoader(ApTypography.resolvedFamily)
    ..addFont(rootBundle.load(_goldenFontAsset));
  final FontLoader material = FontLoader('MaterialIcons')
    ..addFont(materialIcons.readAsBytes().then(ByteData.sublistView));
  await Future.wait(<Future<void>>[beVietnamPro.load(), material.load()]);
}

final class _GoldenState {
  const _GoldenState({
    required this.id,
    required this.visualState,
    this.textScale = 1,
    this.reducedMotion = false,
  });

  final String id;
  final AppSettingsVisualState visualState;
  final double textScale;
  final bool reducedMotion;
}
