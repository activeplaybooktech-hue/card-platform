import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/authentication_methods/application/authentication_methods_controller.dart';
import 'package:family_mobile/features/identity/authentication_methods/data/authentication_methods_gateways.dart';
import 'package:family_mobile/features/identity/authentication_methods/presentation/authentication_methods_screen.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/data/recent_authentication_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:family_mobile/features/identity/recent_authentication/presentation/recent_authentication_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('development route opens F-043 and resumes after F-053', (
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
          authenticationMethodsGatewayProvider.overrideWithValue(
            const SyntheticAuthenticationMethodsGateway(latency: Duration.zero),
          ),
          recentAuthenticationIntentGatewayProvider.overrideWithValue(
            const SyntheticRecentAuthenticationIntentGateway(
              latency: Duration.zero,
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
      ),
    );

    router.go(ApRoutePaths.parent);
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra cách đăng nhập'), findsOneWidget);
    final ApSecondaryButton openButton = tester.widget<ApSecondaryButton>(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is ApSecondaryButton &&
            widget.label == 'Kiểm tra cách đăng nhập',
      ),
    );
    openButton.onPressed?.call();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.byType(AuthenticationMethodsScreen), findsOneWidget);
    expect(find.text('Cách đăng nhập của bạn'), findsOneWidget);

    tester
        .widget<AuthenticationMethodsScreen>(
          find.byType(AuthenticationMethodsScreen),
        )
        .onRecentAuthentication
        ?.call();
    await tester.pumpAndSettle();

    final RecentAuthenticationScreen recentScreen = tester
        .widget<RecentAuthenticationScreen>(
          find.byType(RecentAuthenticationScreen),
        );
    expect(
      recentScreen.routeContext.request.purpose,
      RecentAuthenticationPurpose.factorChange,
    );
    expect(
      recentScreen.routeContext.request.returnIntent,
      'dev/authentication-methods',
    );

    recentScreen.onCompleted(
      RecentAuthenticationReceipt(
        request: recentScreen.routeContext.request,
        intent: RecentAuthenticationIntent(
          intentId: _stepUpIntentId,
          purpose: RecentAuthenticationPurpose.factorChange,
          expiresAtUtc: DateTime.utc(2030),
          methods: const <AdultAuthMethod>{AdultAuthMethod.passkey},
        ),
        verificationResult: const AdultAuthSessionResult(
          accountId: '10000000-0000-4000-8000-000000000043',
          sessionId: '30000000-0000-4000-8000-000000000043',
          authorizationVersion: 5,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    final AuthenticationMethodsScreen resumed = tester
        .widget<AuthenticationMethodsScreen>(
          find.byType(AuthenticationMethodsScreen),
        );
    expect(resumed.routeContext.resumeEnrollment, isTrue);
    expect(resumed.routeContext.stepUpIntentId, _stepUpIntentId);
    expect(find.text('Thiết bị cần bạn xác nhận'), findsOneWidget);
  });

  testWidgets('production router does not register unresolved F-043 entry', (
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

    router.go(ApRoutePaths.authenticationMethodsDevelopment);
    await tester.pump();

    expect(find.byType(AuthenticationMethodsScreen), findsNothing);
  });
}

const String _stepUpIntentId = '20000000-0000-4000-8000-000000000053';
