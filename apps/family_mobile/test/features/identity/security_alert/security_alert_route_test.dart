import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/data/device_access_detail_gateways.dart';
import 'package:family_mobile/features/identity/device_access_detail/presentation/device_access_detail_screen.dart';
import 'package:family_mobile/features/identity/security_alert/application/security_alert_controller.dart';
import 'package:family_mobile/features/identity/security_alert/data/security_alert_gateways.dart';
import 'package:family_mobile/features/identity/security_alert/presentation/security_alert_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('development entry opens F-044 then its bound F-042 device', (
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
          securityAlertGatewayProvider.overrideWithValue(
            const SyntheticSecurityAlertGateway(latency: Duration.zero),
          ),
          deviceAccessDetailGatewayProvider.overrideWithValue(
            const SyntheticDeviceAccessDetailGateway(latency: Duration.zero),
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
    expect(find.text('Thử cảnh báo bảo mật'), findsOneWidget);
    await tester.ensureVisible(find.text('Thử cảnh báo bảo mật'));
    await tester.tap(find.text('Thử cảnh báo bảo mật'));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityAlertScreen), findsOneWidget);
    expect(find.text('Hoạt động cần bạn xem'), findsOneWidget);
    await tester.ensureVisible(find.text('Xem thiết bị'));
    await tester.tap(find.text('Xem thiết bị'));
    await tester.pumpAndSettle();

    expect(find.byType(DeviceAccessDetailScreen), findsOneWidget);
    final DeviceAccessDetailScreen detail = tester
        .widget<DeviceAccessDetailScreen>(
          find.byType(DeviceAccessDetailScreen),
        );
    expect(
      detail.routeContext.targetId,
      '70000000-0000-4000-8000-000000000042',
    );
  });

  testWidgets('production router does not register unresolved F-044 entry', (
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

    router.go(ApRoutePaths.securityAlertDevelopment);
    await tester.pump();

    expect(find.byType(SecurityAlertScreen), findsNothing);
  });
}
