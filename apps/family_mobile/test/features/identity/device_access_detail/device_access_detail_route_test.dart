import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/data/device_access_detail_gateways.dart';
import 'package:family_mobile/features/identity/device_access_detail/presentation/device_access_detail_screen.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/data/device_list_gateways.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('F-041 selection opens F-042 with deterministic safe data', (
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

    router.go(ApRoutePaths.deviceListDevelopment);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.ensureVisible(find.text('Máy tính gia đình'));
    await tester.tap(find.text('Máy tính gia đình'));
    await tester.pump();
    final Finder openDetails = find
        .byWidgetPredicate(
          (Widget widget) =>
              widget is ApPrimaryButton &&
              widget.label == 'Kiểm tra thiết bị này',
        )
        .last;
    tester.widget<ApPrimaryButton>(openDetails).onPressed?.call();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(DeviceAccessDetailScreen), findsOneWidget);
    expect(find.text('Chi tiết thiết bị'), findsOneWidget);
    expect(find.text('Máy tính gia đình'), findsWidgets);
  });

  testWidgets('production router does not register unresolved F-042 entry', (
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

    router.go(ApRoutePaths.deviceAccessDetailDevelopment);
    await tester.pump();

    expect(find.byType(DeviceAccessDetailScreen), findsNothing);
  });
}
