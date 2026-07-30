import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/identity/shared_device_mode/application/shared_device_mode_controller.dart';
import 'package:family_mobile/features/identity/shared_device_mode/data/shared_device_mode_gateways.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:family_mobile/features/identity/shared_device_mode/presentation/shared_device_mode_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets(
    'production route requires an explicit family and device context',
    (WidgetTester tester) async {
      final GoRouter router = createFamilyRouter(
        guards: const AllowFoundationRouteGuards(),
        includeDevelopmentRoutes: false,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));

      router.go(
        ApRoutePaths.sharedDeviceMode,
        extra: syntheticSharedDeviceModeContext,
      );
      await tester.pumpAndSettle();

      expect(find.byType(SharedDeviceModeScreen), findsOneWidget);
      expect(
        find.text('Giữ phần dành cho người lớn được bảo vệ'),
        findsOneWidget,
      );

      router.go(ApRoutePaths.sharedDeviceMode);
      await tester.pumpAndSettle();
      expect(find.byType(SharedDeviceModeScreen), findsNothing);
    },
  );

  testWidgets('development entry opens only the deterministic local fixture', (
    WidgetTester tester,
  ) async {
    final GoRouter router = createFamilyRouter(
      guards: const AllowFoundationRouteGuards(),
      includeDevelopmentRoutes: true,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));

    router.go(ApRoutePaths.sharedDeviceModeDevelopment);
    await tester.pumpAndSettle();

    expect(find.byType(SharedDeviceModeScreen), findsOneWidget);
    expect(find.text('Tự khóa sau 5 phút'), findsOneWidget);
  });
}

Widget _app(GoRouter router) => ProviderScope(
  overrides: [
    sharedDeviceModeGatewayProvider.overrideWithValue(
      SyntheticSharedDeviceModeGateway(
        latency: Duration.zero,
        initialSnapshot: syntheticSharedDeviceModeSnapshot,
      ),
    ),
  ],
  child: MaterialApp.router(
    theme: ApTheme.light(),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);
