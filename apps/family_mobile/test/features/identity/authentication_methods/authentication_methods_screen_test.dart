import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/authentication_methods/application/authentication_methods_controller.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:family_mobile/features/identity/authentication_methods/presentation/authentication_methods_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default view exposes only truthful supported methods', (
    WidgetTester tester,
  ) async {
    await _pump(tester);

    expect(find.text('Cách đăng nhập của bạn'), findsOneWidget);
    expect(find.text('CÁC CÁCH ĐƯỢC HỖ TRỢ'), findsOneWidget);
    expect(find.text('Khóa truy cập'), findsOneWidget);
    expect(find.text('Mã gửi qua email'), findsOneWidget);
    expect(find.text('Có thể thêm'), findsOneWidget);
    expect(find.text('Dự phòng'), findsOneWidget);
    expect(find.textContaining(_accountId), findsNothing);
    expect(find.text('Email đã xác minh'), findsNothing);
    expect(find.text('Mã dự phòng đã tạo'), findsNothing);
    expect(tester.getSize(find.byType(ApTrustSecurityHeader)).height, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirmation and device confirmation remain separate actions', (
    WidgetTester tester,
  ) async {
    var recentAuthenticationRequested = false;
    var additionConfirmed = false;
    await _pump(
      tester,
      visualState: AuthenticationMethodsVisualState.confirmation,
      onRecentAuthentication: () => recentAuthenticationRequested = true,
      onConfirmAddition: () => additionConfirmed = true,
    );

    await tester.ensureVisible(find.text('Xác nhận và tiếp tục'));
    await tester.tap(find.text('Xác nhận và tiếp tục'));
    expect(recentAuthenticationRequested, isTrue);
    expect(additionConfirmed, isFalse);

    await _pump(
      tester,
      visualState: AuthenticationMethodsVisualState.permissionRequired,
      onRecentAuthentication: () => recentAuthenticationRequested = true,
      onConfirmAddition: () => additionConfirmed = true,
    );
    await tester.ensureVisible(find.text('Tiếp tục thêm khóa truy cập'));
    await tester.tap(find.text('Tiếp tục thêm khóa truy cập'));
    expect(additionConfirmed, isTrue);
  });

  testWidgets('protected states hide supported-method information', (
    WidgetTester tester,
  ) async {
    for (final AuthenticationMethodsVisualState state
        in <AuthenticationMethodsVisualState>[
          AuthenticationMethodsVisualState.blocking,
          AuthenticationMethodsVisualState.permissionDenied,
          AuthenticationMethodsVisualState.sessionExpired,
        ]) {
      await _pump(tester, visualState: state);
      expect(find.text('CÁC CÁCH ĐƯỢC HỖ TRỢ'), findsNothing);
      expect(find.text('Có thể thêm'), findsNothing);
      expect(find.textContaining(_accountId), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('read-only and removal states expose no mutating action', (
    WidgetTester tester,
  ) async {
    for (final AuthenticationMethodsVisualState state
        in <AuthenticationMethodsVisualState>[
          AuthenticationMethodsVisualState.readOnly,
          AuthenticationMethodsVisualState.destructiveConfirmation,
        ]) {
      await _pump(tester, visualState: state);
      expect(find.text('Thêm khóa truy cập'), findsNothing);
      expect(find.textContaining('Xác nhận gỡ'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'all 15 states reflow across compact, tablet and desktop widths',
    (WidgetTester tester) async {
      for (final Size size in <Size>[
        const Size(320, 720),
        const Size(360, 800),
        const Size(390, 844),
        const Size(430, 932),
        const Size(599, 900),
        const Size(600, 900),
        const Size(839, 900),
        const Size(840, 900),
        const Size(1024, 900),
        const Size(1200, 900),
      ]) {
        for (final AuthenticationMethodsVisualState state
            in AuthenticationMethodsVisualState.values) {
          await _pump(
            tester,
            visualState: state,
            size: size,
            textScale: state == AuthenticationMethodsVisualState.largeText
                ? 2
                : 1,
            disableAnimations:
                state == AuthenticationMethodsVisualState.reducedMotion,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'viewport=$size state=${state.name}',
          );
          expect(
            tester.getSize(
              find.byKey(
                const ValueKey<String>('ap-trust-identity-background'),
              ),
            ),
            size,
            reason: 'full-window background at $size',
          );
        }
      }
    },
  );

  testWidgets('large text, short height and reduced motion stay operable', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      textScale: 2,
      disableAnimations: true,
    );

    expect(find.byType(Scrollable), findsWidgets);
    await tester.ensureVisible(find.text('Thêm khóa truy cập'));
    expect(find.text('Thêm khóa truy cập'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('user-facing copy excludes internal and secret-bearing labels', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final String visibleText = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .join(' ');

    for (final String forbidden in <String>[
      'F-043',
      'API',
      'payload',
      'telemetry',
      'correlation',
      'authorization_version',
      'step_up_intent_id',
      'factor',
      'session',
      'recovery',
      _accountId,
      _stepUpIntentId,
    ]) {
      expect(visibleText, isNot(contains(forbidden)));
    }
  });
}

Future<void> _pump(
  WidgetTester tester, {
  AuthenticationMethodsVisualState visualState =
      AuthenticationMethodsVisualState.defaultView,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
  VoidCallback? onRecentAuthentication,
  VoidCallback? onConfirmAddition,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: ApTheme.light(),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: AuthenticationMethodsView(
          model: _model(),
          forcedVisualState: visualState,
          onBack: () {},
          onHelp: () {},
          onRetry: () {},
          onReviewAddition: () {},
          onCancel: () {},
          onRecentAuthentication: onRecentAuthentication ?? () {},
          onConfirmAddition: onConfirmAddition ?? () {},
          onSignIn: () {},
          onCompleted: () {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

const String _accountId = '10000000-0000-4000-8000-000000000043';
const String _stepUpIntentId = '20000000-0000-4000-8000-000000000053';

final AuthenticationMethodsSnapshot _snapshot = AuthenticationMethodsSnapshot(
  accountId: _accountId,
  accountVersion: 7,
  authorizationVersion: 4,
  status: AdultIdentityStatus.active,
  permission: FactorChangePermission.recentAuthenticationRequired,
  policyVersion: 'IH-SEC-1.0.0',
  updatedAtUtc: DateTime.utc(2026, 7, 28, 2, 42),
);

AuthenticationMethodsModel _model() => AuthenticationMethodsModel(
  context: const AuthenticationMethodsContext(stepUpIntentId: _stepUpIntentId),
  screenState: ApScreenContent<AuthenticationMethodsSnapshot>(_snapshot),
  lastKnown: _snapshot,
  step: AuthenticationMethodsStep.overview,
  operation: AuthenticationMethodsOperation.none,
);
