import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_testing/ap_testing.dart';
import 'package:family_mobile/features/identity/shared_device_mode/presentation/shared_device_mode_screen.dart';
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

  for (final SharedDeviceModeVisualState visualState
      in SharedDeviceModeVisualState.values) {
    final String stateId = switch (visualState) {
      SharedDeviceModeVisualState.defaultView => 'DEFAULT',
      SharedDeviceModeVisualState.loading => 'LOADING',
      SharedDeviceModeVisualState.empty => 'EMPTY',
      SharedDeviceModeVisualState.success => 'SUCCESS',
      SharedDeviceModeVisualState.recoverable => 'ERROR_RECOVERABLE',
      SharedDeviceModeVisualState.blocking => 'ERROR_BLOCKING',
      SharedDeviceModeVisualState.offline => 'OFFLINE',
      SharedDeviceModeVisualState.permissionRequired => 'PERMISSION_REQUIRED',
      SharedDeviceModeVisualState.permissionDenied => 'PERMISSION_DENIED',
      SharedDeviceModeVisualState.sessionExpired => 'SESSION_EXPIRED',
      SharedDeviceModeVisualState.readOnly => 'READ_ONLY',
      SharedDeviceModeVisualState.confirmation => 'CONFIRMATION',
      SharedDeviceModeVisualState.reducedMotion => 'REDUCED_MOTION',
      SharedDeviceModeVisualState.largeText => 'LARGE_TEXT',
    };
    for (final Size viewport in <Size>[
      ...ApGoldenViewports.mobile,
      ApGoldenViewports.tablet,
    ]) {
      final String viewportId =
          '${viewport.width.toInt()}x${viewport.height.toInt()}';
      testWidgets('F-055 $stateId $viewportId candidate', (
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
              textScale: visualState == SharedDeviceModeVisualState.largeText
                  ? 2
                  : 1,
              reducedMotion:
                  visualState == SharedDeviceModeVisualState.reducedMotion,
              child: SharedDeviceModeView(
                model: sharedDeviceModePresentationModel(visualState),
                forcedVisualState: visualState,
                onBack: () {},
                onHelp: () {},
                onSignIn: () {},
                onRecentAuthentication: () {},
                onRetry: () {},
                onReviewEnable: () {},
                onEnterParent: () {},
                onExitParent: () {},
                onReviewDisable: () {},
                onCancelReview: () {},
                onConfirm: () {},
                onCompleted: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        final BuildContext imageContext = tester.element(
          find.byType(SharedDeviceModeView),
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
            'F-055__${stateId}__${viewportId}__v1.png',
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
