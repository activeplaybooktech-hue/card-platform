import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/data/email_otp_verification_gateways.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/data/passkey_verification_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/data/recent_authentication_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:family_mobile/features/identity/recent_authentication/presentation/recent_authentication_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('F-053 opening explains impact and keeps one primary action', (
    WidgetTester tester,
  ) async {
    var primaryCount = 0;
    var secondaryCount = 0;
    await _pumpView(
      tester,
      onPrimary: () => primaryCount += 1,
      onSecondary: () => secondaryCount += 1,
    );

    expect(find.text('BẢO VỆ THAO TÁC CỦA BẠN'), findsOneWidget);
    expect(find.text('Xác minh lại để tiếp tục'), findsOneWidget);
    expect(find.text('Chưa có thay đổi nào'), findsOneWidget);
    expect(find.byType(ApTrustVerificationHeader), findsOneWidget);
    expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, 'Xác minh bằng khóa truy cập'),
    );
    expect(primaryCount, 1);
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Dùng mã gửi qua email'),
    );
    expect(secondaryCount, 1);
  });

  testWidgets('passkey success waits for explicit Continue', (
    WidgetTester tester,
  ) async {
    var completedCount = 0;
    await _pumpScreen(tester, onCompleted: (_) => completedCount += 1);

    await tester.tap(
      find.widgetWithText(FilledButton, 'Xác minh bằng khóa truy cập'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bạn đã xác minh xong'), findsOneWidget);
    expect(find.text('Chỉ bước xác minh đã hoàn tất'), findsOneWidget);
    expect(completedCount, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
    expect(completedCount, 1);
  });

  testWidgets(
    'email alternative validates code without displaying an address',
    (WidgetTester tester) async {
      await _pumpScreen(tester);

      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Dùng mã gửi qua email'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhập mã xác minh'), findsOneWidget);
      expect(find.textContaining('@'), findsNothing);
      final Finder field = find.byType(TextField);
      await tester.enterText(field, '12AB');
      expect(tester.widget<TextField>(field).controller?.text, '12');
      final Finder verifyAction = find.widgetWithText(
        FilledButton,
        'Xác minh mã',
      );
      await tester.enterText(field, '123456');
      await tester.ensureVisible(verifyAction);
      await tester.pump();
      await tester.tap(verifyAction);
      await tester.pumpAndSettle();
      expect(find.text('Bạn đã xác minh xong'), findsOneWidget);
    },
  );

  testWidgets('all applicable status states explain real impact', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      const _StateCopyCase(
        state: ApScreenLoading<RecentAuthenticationContent>(),
        title: 'Đang kiểm tra an toàn',
        impact: 'Thao tác vẫn đang chờ',
      ),
      const _StateCopyCase(
        state: ApScreenContent<RecentAuthenticationContent>(
          RecentAuthenticationConfirmation(),
        ),
        title: 'Bạn sắp xác minh lại',
        impact: 'Bạn vẫn kiểm soát bước tiếp theo',
      ),
      _StateCopyCase(
        state: ApScreenContent<RecentAuthenticationContent>(
          RecentAuthenticationSucceeded(_receipt()),
        ),
        title: 'Bạn đã xác minh xong',
        impact: 'Chỉ bước xác minh đã hoàn tất',
      ),
      const _StateCopyCase(
        state: ApScreenRecoverableError<RecentAuthenticationContent>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        title: 'Chưa thể xác minh',
        impact: 'Chưa có thay đổi nào',
      ),
      const _StateCopyCase(
        state: ApScreenBlockingError<RecentAuthenticationContent>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        title: 'Tạm thời chưa thể xác minh',
        impact: 'Không có thay đổi nào được thực hiện',
      ),
      const _StateCopyCase(
        state: ApScreenOfflineWithoutCache<RecentAuthenticationContent>(),
        title: 'Cần kết nối mạng để xác minh',
        impact: 'Chưa gửi yêu cầu mới',
      ),
      const _StateCopyCase(
        state: ApScreenPermissionRequired<RecentAuthenticationContent>(),
        title: 'Thiết bị cần bạn xác nhận',
        impact: 'Chỉ bắt đầu khi bạn đồng ý',
      ),
      const _StateCopyCase(
        state: ApScreenPermissionDenied<RecentAuthenticationContent>(),
        title: 'Thiết bị chưa cho phép tiếp tục',
        impact: 'Chưa có thay đổi nào',
      ),
      const _StateCopyCase(
        state: ApScreenSessionExpired<RecentAuthenticationContent>(),
        title: 'Lần đăng nhập đã hết hiệu lực',
        impact: 'Bước cũ sẽ không tiếp tục',
      ),
    ]) {
      await _pumpView(tester, model: _model(candidate.state));
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.textContaining(candidate.impact), findsWidgets);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the viewport owns one continuous background on tablet', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, surfaceSize: const Size(1024, 1366));

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-trust-identity-background')),
      ),
      const Size(1024, 1366),
    );
    expect(
      tester
          .getSize(
            find.byKey(
              const ValueKey<String>('ap-trust-identity-content-rail'),
            ),
          )
          .width,
      lessThan(1024),
    );
    expect(tester.takeException(), isNull);
  });

  for (final double width in <double>[
    320,
    360,
    390,
    430,
    599,
    600,
    839,
    840,
    1024,
    1200,
  ]) {
    testWidgets('reflows without overflow at ${width.toInt()} logical pixels', (
      WidgetTester tester,
    ) async {
      await _pumpView(tester, surfaceSize: Size(width, 960));

      expect(find.text('Xác minh lại để tiếp tục'), findsOneWidget);
      expect(find.text('Xác minh bằng khóa truy cập'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wide short windows keep header and actions reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, surfaceSize: const Size(1024, 700));

    expect(
      tester.getTopLeft(find.byType(ApTrustVerificationHeader)).dy,
      lessThan(tester.getTopLeft(find.text('BẢO VỆ THAO TÁC CỦA BẠN')).dy),
    );
    expect(find.text('Xác minh bằng khóa truy cập'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text reflows header and keeps actions reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, textScale: 2, surfaceSize: const Size(320, 800));

    await tester.scrollUntilVisible(
      find.text('Xác minh bằng khóa truy cập'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('không bị cắt'), findsOneWidget);
    expect(find.text('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps meaning and zeroes transitions', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, disableAnimations: true);

    expect(find.textContaining('chuyển động không cần thiết'), findsOneWidget);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every((AnimatedSwitcher item) => item.duration == Duration.zero),
      isTrue,
    );
  });

  testWidgets('header and actions meet the preferred touch target', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    for (final Finder finder in <Finder>[
      find.byType(IconButton).first,
      find.widgetWithText(FilledButton, 'Xác minh bằng khóa truy cập'),
      find.widgetWithText(OutlinedButton, 'Dùng mã gửi qua email'),
    ]) {
      final Size size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('visible and accessibility copy excludes internal vocabulary', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);
    final Iterable<String> visibleCopy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final RegExp prohibited = RegExp(
      r'\b(session|backend|frontend|api|payload|telemetry|fallback|'
      r'challenge|factor|registry|policy|scope|role|recovery)\b',
      caseSensitive: false,
    );

    expect(visibleCopy.where(prohibited.hasMatch), isEmpty);
    final Iterable<String> accessibilityCopy = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((Semantics widget) => widget.properties.label ?? '')
        .where((String value) => value.isNotEmpty);
    expect(accessibilityCopy.where(prohibited.hasMatch), isEmpty);
  });
}

Future<void> _pumpView(
  WidgetTester tester, {
  RecentAuthenticationModel? model,
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: ApTheme.light(),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: child!,
      ),
      home: RecentAuthenticationView(
        model:
            model ??
            _model(const ApScreenInitial<RecentAuthenticationContent>()),
        codeController: TextEditingController(),
        onBack: () {},
        onHelp: () {},
        onPrimary: onPrimary ?? () {},
        onSecondary: onSecondary ?? () {},
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  ValueChanged<RecentAuthenticationReceipt>? onCompleted,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recentAuthenticationIntentGatewayProvider.overrideWithValue(
          const SyntheticRecentAuthenticationIntentGateway(
            latency: Duration.zero,
          ),
        ),
        passkeyCredentialGatewayProvider.overrideWithValue(
          const SyntheticPasskeyCredentialGateway(latency: Duration.zero),
        ),
        adultAuthVerificationGatewayProvider.overrideWithValue(
          const SyntheticAdultAuthVerificationGateway(latency: Duration.zero),
        ),
        emailOtpVerificationGatewayProvider.overrideWithValue(
          const SyntheticEmailOtpVerificationGateway(latency: Duration.zero),
        ),
        adultAuthCommandMetadataFactoryProvider.overrideWithValue(
          const _FixedMetadataFactory(),
        ),
      ],
      child: MaterialApp(
        theme: ApTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RecentAuthenticationScreen(
          routeContext: const RecentAuthenticationRouteContext(
            request: RecentAuthenticationRequest(
              purpose: RecentAuthenticationPurpose.sessionRevoke,
              returnIntent: 'parent/security/sessions',
            ),
          ),
          onBack: () {},
          onHelp: () {},
          onSessionExpired: () {},
          onCompleted: onCompleted ?? (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
}

RecentAuthenticationModel _model(
  ApScreenState<RecentAuthenticationContent> state,
) => RecentAuthenticationModel(
  request: _request(),
  intent: _intent(),
  screenState: state,
);

RecentAuthenticationRequest _request() => const RecentAuthenticationRequest(
  purpose: RecentAuthenticationPurpose.sessionRevoke,
  returnIntent: 'parent/security/sessions',
);

RecentAuthenticationIntent _intent() => RecentAuthenticationIntent(
  intentId: 'intent-test',
  purpose: RecentAuthenticationPurpose.sessionRevoke,
  expiresAtUtc: DateTime.utc(2030),
  methods: const <AdultAuthMethod>{
    AdultAuthMethod.passkey,
    AdultAuthMethod.emailOtp,
  },
);

RecentAuthenticationReceipt _receipt() => RecentAuthenticationReceipt(
  request: _request(),
  intent: _intent(),
  verificationResult: const AdultAuthSessionResult(
    accountId: 'account-test',
    sessionId: 'session-test',
    authorizationVersion: 2,
  ),
);

final class _FixedMetadataFactory implements AdultAuthCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  AdultAuthCommandMetadata next() => const AdultAuthCommandMetadata(
    correlationId: ApCorrelationId('correlation-test'),
    idempotencyKey: ApIdempotencyKey('idempotency-test'),
  );
}

final class _StateCopyCase {
  const _StateCopyCase({
    required this.state,
    required this.title,
    required this.impact,
  });

  final ApScreenState<RecentAuthenticationContent> state;
  final String title;
  final String impact;
}
