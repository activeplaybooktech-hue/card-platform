import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/identity/app_settings/application/app_settings_controller.dart';
import 'package:family_mobile/features/identity/app_settings/data/app_settings_gateways.dart';
import 'package:family_mobile/features/identity/app_settings/presentation/app_settings_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('development entry opens the F-051 fixture', (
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
          appSettingsGatewayProvider.overrideWithValue(
            SyntheticAppSettingsGateway(latency: Duration.zero),
          ),
          deviceNotificationPermissionGatewayProvider.overrideWithValue(
            const SyntheticDeviceNotificationPermissionGateway(),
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

    router.go(ApRoutePaths.parent);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Xem tùy chỉnh ứng dụng'));
    await tester.tap(find.text('Xem tùy chỉnh ứng dụng'));
    await tester.pumpAndSettle();

    expect(find.byType(AppSettingsScreen), findsOneWidget);
    expect(find.text('Ứng dụng phù hợp hơn với bạn'), findsOneWidget);
  });

  testWidgets('production router does not register unresolved F-051 entry', (
    WidgetTester tester,
  ) async {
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

    router.go(ApRoutePaths.appSettingsDevelopment);
    await tester.pump();

    expect(find.byType(AppSettingsScreen), findsNothing);
  });
}
