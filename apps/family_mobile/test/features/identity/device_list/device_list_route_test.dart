import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/data/device_list_gateways.dart';
import 'package:family_mobile/features/identity/device_list/presentation/device_list_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('development route opens F-041 with deterministic data', (
    WidgetTester tester,
  ) async {
    final GoRouter router = createFamilyRouter(
      guards: const AllowFoundationRouteGuards(),
      includeDevelopmentRoutes: true,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceListGatewayProvider.overrideWithValue(
            const SyntheticDeviceListGateway(latency: Duration.zero),
          ),
        ],
        child: MaterialApp.router(
          theme: ApTheme.light(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

    router.go(ApRoutePaths.deviceListDevelopment);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.byType(DeviceListScreen), findsOneWidget);
    expect(find.text('Điện thoại của An'), findsOneWidget);
  });

  testWidgets(
    'production router does not register the unresolved F-041 entry',
    (WidgetTester tester) async {
      final GoRouter router = createFamilyRouter(
        guards: const AllowFoundationRouteGuards(),
        includeDevelopmentRoutes: false,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            theme: ApTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );

      router.go(ApRoutePaths.deviceListDevelopment);
      await tester.pump();

      expect(find.byType(DeviceListScreen), findsNothing);
    },
  );
}
