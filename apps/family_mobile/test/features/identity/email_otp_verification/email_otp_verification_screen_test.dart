import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:family_mobile/features/identity/email_otp_verification/presentation/email_otp_verification_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'matches the approved default copy and keeps one primary action',
    (WidgetTester tester) async {
      var verifyCount = 0;
      var changeEmailCount = 0;
      final TextEditingController controller = TextEditingController();
      addTearDown(controller.dispose);
      await _pump(
        tester,
        codeController: controller,
        onPrimary: () => verifyCount += 1,
        onChangeEmail: () => changeEmailCount += 1,
      );

      expect(find.text('XÁC MINH EMAIL'), findsOneWidget);
      expect(find.text('Nhập mã trong email'), findsOneWidget);
      expect(find.text('Mã xác minh đã được gửi tới'), findsOneWidget);
      expect(find.text('ad***@example.test'), findsOneWidget);
      expect(find.text('Mã chỉ dùng một lần.'), findsOneWidget);
      expect(find.text('Gửi lại sau 01:48'), findsOneWidget);
      expect(find.byType(ApTrustVerificationHeader), findsOneWidget);
      expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);

      final Finder verifyAction = find.widgetWithText(FilledButton, 'Xác minh');
      expect(tester.widget<FilledButton>(verifyAction).onPressed, isNull);
      await tester.enterText(find.byType(TextField), '246810');
      await tester.pump();
      expect(tester.widget<FilledButton>(verifyAction).onPressed, isNotNull);
      await tester.tap(verifyAction);
      expect(verifyCount, 1);
      await tester.tap(find.text('Đổi email'));
      expect(changeEmailCount, 1);
    },
  );

  testWidgets('validation copy is specific and never fixes a code length', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      codeController: controller,
      model: _model(
        const ApScreenInitial<EmailOtpVerificationContent>(),
        fieldIssue: EmailOtpFieldIssue.required,
      ),
    );

    expect(find.text('Hãy nhập mã xác minh trong email.'), findsOneWidget);
    final ApOtpField field = tester.widget<ApOtpField>(find.byType(ApOtpField));
    expect(field.length, isNull);
  });

  testWidgets('status states explain impact and expose safe recovery', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      const _StateCopyCase(
        state: ApScreenLoading<EmailOtpVerificationContent>(),
        title: 'Đang xác minh mã',
        impact: 'Không đóng ứng dụng trong lúc xử lý.',
      ),
      const _StateCopyCase(
        state: ApScreenRecoverableError<EmailOtpVerificationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        title: 'Mã chưa hợp lệ',
        impact: 'Lần thử này chưa đăng nhập bạn vào ứng dụng.',
      ),
      const _StateCopyCase(
        state: ApScreenBlockingError<EmailOtpVerificationContent>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        title: 'Tạm thời chưa thể tiếp tục',
        impact: 'Bạn chưa được đăng nhập',
      ),
      const _StateCopyCase(
        state: ApScreenOfflineWithoutCache<EmailOtpVerificationContent>(),
        title: 'Cần kết nối mạng',
        impact: 'Mã chưa được xác minh trên thiết bị này.',
      ),
    ]) {
      await _pump(tester, model: _model(candidate.state));
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.text(candidate.impact), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('success waits for an explicit Continue action', (
    WidgetTester tester,
  ) async {
    var continueCount = 0;
    await _pump(
      tester,
      model: _model(
        const ApScreenContent<EmailOtpVerificationContent>(
          EmailOtpVerificationSucceeded(
            AdultAuthSessionResult(
              accountId: 'account-test',
              sessionId: 'session-test',
              authorizationVersion: 1,
            ),
          ),
        ),
      ),
      onPrimary: () => continueCount += 1,
    );

    expect(find.text('Email đã được xác minh'), findsOneWidget);
    expect(find.text('Mã cũ không thể được dùng lại.'), findsOneWidget);
    expect(continueCount, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
    expect(continueCount, 1);
  });

  testWidgets('resend remains disabled until the server time is reached', (
    WidgetTester tester,
  ) async {
    var resendCount = 0;
    await _pump(
      tester,
      resendRemaining: const Duration(minutes: 1, seconds: 48),
      onResend: () => resendCount += 1,
    );
    final Finder waiting = find.widgetWithText(TextButton, 'Gửi lại sau 01:48');
    expect(tester.widget<TextButton>(waiting).onPressed, isNull);

    await _pump(
      tester,
      resendRemaining: Duration.zero,
      onResend: () => resendCount += 1,
    );
    await tester.tap(find.text('Gửi lại mã'));
    expect(resendCount, 1);
  });

  testWidgets('the viewport owns one continuous background on tablet', (
    WidgetTester tester,
  ) async {
    await _pump(tester, surfaceSize: const Size(1024, 1366));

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
      await _pump(tester, surfaceSize: Size(width, 960));

      expect(find.text('Nhập mã trong email'), findsOneWidget);
      expect(find.text('Xác minh'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wide short windows keep semantic order and actions reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, surfaceSize: const Size(1024, 700));

    expect(
      tester.getTopLeft(find.byType(ApTrustVerificationHeader)).dy,
      lessThan(tester.getTopLeft(find.text('XÁC MINH EMAIL')).dy),
    );
    expect(find.text('Gửi lại sau 01:48'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text keeps the form and actions reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, textScale: 2, surfaceSize: const Size(320, 800));

    await tester.scrollUntilVisible(
      find.text('Gửi lại sau 01:48'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('không bị cắt'), findsOneWidget);
    expect(find.text('Xác minh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion preserves meaning and zeroes transitions', (
    WidgetTester tester,
  ) async {
    await _pump(tester, disableAnimations: true);

    expect(find.textContaining('đã được giảm'), findsOneWidget);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every((AnimatedSwitcher item) => item.duration == Duration.zero),
      isTrue,
    );
  });

  testWidgets('visible copy excludes internal vocabulary', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final Iterable<String> visibleCopy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final RegExp prohibited = RegExp(
      r'\b(otp|session|backend|frontend|api|payload|telemetry|'
      r'fallback|challenge|factor|registry|policy|scope|role)\b',
      caseSensitive: false,
    );

    expect(visibleCopy.where(prohibited.hasMatch), isEmpty);
  });

  test('masks the local part without exposing an invalid identifier', () {
    expect(maskAdultEmail('adult@example.test'), 'ad***@example.test');
    expect(maskAdultEmail('a@example.test'), 'a***@example.test');
    expect(maskAdultEmail('invalid'), '***');
  });
}

Future<void> _pump(
  WidgetTester tester, {
  EmailOtpVerificationModel? model,
  TextEditingController? codeController,
  Duration resendRemaining = const Duration(minutes: 1, seconds: 48),
  VoidCallback? onPrimary,
  VoidCallback? onResend,
  VoidCallback? onChangeEmail,
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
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
      home: EmailOtpVerificationView(
        model:
            model ??
            _model(const ApScreenInitial<EmailOtpVerificationContent>()),
        codeController: codeController ?? TextEditingController(),
        resendRemaining: resendRemaining,
        onBack: () {},
        onHelp: () {},
        onChangeEmail: onChangeEmail ?? () {},
        onCodeChanged: (_) {},
        onPrimary: onPrimary ?? () {},
        onResend: onResend ?? () {},
        onCancel: () {},
      ),
    ),
  );
  await tester.pump();
}

EmailOtpVerificationModel _model(
  ApScreenState<EmailOtpVerificationContent> state, {
  EmailOtpFieldIssue? fieldIssue,
}) => EmailOtpVerificationModel(
  challenge: _challenge(),
  email: 'adult@example.test',
  screenState: state,
  fieldIssue: fieldIssue,
);

AdultAuthChallengeAcknowledgement _challenge() =>
    AdultAuthChallengeAcknowledgement(
      challengeId: 'challenge-test',
      expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
      purpose: AdultAuthPurpose.login,
      method: AdultAuthMethod.emailOtp,
    );

final class _StateCopyCase {
  const _StateCopyCase({
    required this.state,
    required this.title,
    required this.impact,
  });

  final ApScreenState<EmailOtpVerificationContent> state;
  final String title;
  final String impact;
}
