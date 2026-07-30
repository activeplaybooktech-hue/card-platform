import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';
import 'package:family_mobile/features/identity/passkey_verification/presentation/passkey_verification_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'matches the approved default flow and keeps one primary action',
    (WidgetTester tester) async {
      var primaryCount = 0;
      var alternativeCount = 0;
      await _pump(
        tester,
        onPrimary: () => primaryCount += 1,
        onSecondary: () => alternativeCount += 1,
      );

      expect(find.text('XÁC MINH TRÊN THIẾT BỊ'), findsOneWidget);
      expect(find.text('Tiếp tục bằng khóa truy cập'), findsNWidgets(2));
      expect(
        find.text(
          'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn mà không cần '
          'nhập mật khẩu. Bạn luôn có thể hủy.',
        ),
        findsOneWidget,
      );
      expect(find.text('Chạm Tiếp tục'), findsOneWidget);
      expect(find.text('Làm theo hướng dẫn của thiết bị'), findsOneWidget);
      expect(find.byType(ApTrustVerificationHeader), findsOneWidget);
      expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.widgetWithText(FilledButton, 'Tiếp tục bằng khóa truy cập'),
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(
        find.widgetWithText(FilledButton, 'Tiếp tục bằng khóa truy cập'),
      );
      await tester.scrollUntilVisible(
        find.text('Dùng cách khác'),
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Dùng cách khác'));
      expect(primaryCount, 1);
      expect(alternativeCount, 1);
    },
  );

  testWidgets('status states explain impact and expose safe recovery', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      const _StateCopyCase(
        state: ApScreenLoading<PasskeyVerificationContent>(),
        title: 'Đang mở hướng dẫn trên thiết bị',
        impact: 'Bạn có thể hủy ngay trên hướng dẫn của thiết bị.',
      ),
      const _StateCopyCase(
        state: ApScreenRecoverableError<PasskeyVerificationContent>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        title: 'Chưa thể xác minh',
        impact: 'Chưa có thay đổi nào được thực hiện',
      ),
      const _StateCopyCase(
        state: ApScreenBlockingError<PasskeyVerificationContent>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        title: 'Khóa truy cập chưa dùng được',
        impact: 'Không có thay đổi nào được thực hiện.',
      ),
      const _StateCopyCase(
        state: ApScreenOfflineWithoutCache<PasskeyVerificationContent>(),
        title: 'Cần kết nối mạng',
        impact: 'Chưa có yêu cầu nào được gửi',
      ),
      const _StateCopyCase(
        state: ApScreenPermissionDenied<PasskeyVerificationContent>(),
        title: 'Thiết bị chưa cho phép tiếp tục',
        impact: 'Không có thay đổi nào được thực hiện',
      ),
      const _StateCopyCase(
        state: ApScreenSessionExpired<PasskeyVerificationContent>(),
        title: 'Bạn cần đăng nhập lại',
        impact: 'Thao tác trước đó chưa được ghi nhận.',
      ),
    ]) {
      await _pump(tester, model: _model(candidate.state));
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.text(candidate.impact), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('permission and confirmation variants preserve user control', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      model: _model(
        const ApScreenPermissionRequired<PasskeyVerificationContent>(),
      ),
    );
    expect(find.text('Thiết bị cần bạn xác nhận'), findsOneWidget);
    expect(find.text('Mở bước xác minh'), findsOneWidget);
    expect(find.text('Để sau'), findsOneWidget);

    await _pump(
      tester,
      model: _model(
        const ApScreenContent<PasskeyVerificationContent>(
          PasskeyVerificationConfirmation(),
        ),
      ),
    );
    expect(find.text('Kiểm tra trước khi tiếp tục'), findsOneWidget);
    expect(find.text('Xác nhận và tiếp tục'), findsOneWidget);
    expect(find.text('Chưa lưu thay đổi'), findsOneWidget);
  });

  testWidgets(
    'success waits for the user instead of navigating automatically',
    (WidgetTester tester) async {
      var continueCount = 0;
      await _pump(
        tester,
        model: _model(
          const ApScreenContent<PasskeyVerificationContent>(
            PasskeyVerificationSucceeded(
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

      expect(find.text('Bạn đã xác minh xong'), findsOneWidget);
      expect(continueCount, 0);
      await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
      expect(continueCount, 1);
    },
  );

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
    expect(
      tester.getCenter(find.byType(ApTrustVerificationHeader)).dy,
      lessThan(tester.getCenter(find.text('XÁC MINH TRÊN THIẾT BỊ')).dy),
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

      expect(find.text('Tiếp tục bằng khóa truy cập'), findsNWidgets(2));
      expect(find.text('Dùng cách khác'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a wide short window keeps reading order and actions reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, surfaceSize: const Size(1024, 700));

    expect(
      tester.getTopLeft(find.byType(ApTrustVerificationHeader)).dy,
      lessThan(tester.getTopLeft(find.text('XÁC MINH TRÊN THIẾT BỊ')).dy),
    );
    expect(find.text('Dùng cách khác'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text keeps guidance and both actions reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, textScale: 2, surfaceSize: const Size(320, 800));

    await tester.scrollUntilVisible(
      find.text('Dùng cách khác'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Làm theo hướng dẫn của thiết bị'), findsOneWidget);
    expect(find.text('Dùng cách khác'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reduced motion preserves meaning and resolves transitions to zero',
    (WidgetTester tester) async {
      await _pump(tester, disableAnimations: true);

      expect(find.textContaining('đã được giảm'), findsOneWidget);
      expect(
        tester
            .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
            .every((AnimatedSwitcher item) => item.duration == Duration.zero),
        isTrue,
      );
      expect(
        tester
            .widgetList<AnimatedSlide>(find.byType(AnimatedSlide))
            .every((AnimatedSlide item) => item.duration == Duration.zero),
        isTrue,
      );
    },
  );

  testWidgets('interactive controls meet the preferred touch target', (
    WidgetTester tester,
  ) async {
    await _pump(tester);

    expect(
      tester.getSize(find.byTooltip('Quay lại')).height,
      greaterThanOrEqualTo(ApComponentTokens.buttonMinHeight),
    );
    expect(
      tester
          .getSize(
            find.widgetWithText(FilledButton, 'Tiếp tục bằng khóa truy cập'),
          )
          .height,
      greaterThanOrEqualTo(54),
    );
  });

  testWidgets('visible and accessibility copy excludes internal vocabulary', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final Iterable<String> visibleCopy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final RegExp prohibited = RegExp(
      r'\b(session|backend|frontend|api|payload|telemetry|'
      r'fallback|challenge|factor|registry|policy|scope|role)\b',
      caseSensitive: false,
    );

    expect(visibleCopy.where(prohibited.hasMatch), isEmpty);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  PasskeyVerificationModel? model,
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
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
      home: PasskeyVerificationView(
        model:
            model ??
            _model(const ApScreenInitial<PasskeyVerificationContent>()),
        onBack: () {},
        onHelp: () {},
        onPrimary: onPrimary ?? () {},
        onSecondary: onSecondary ?? () {},
      ),
    ),
  );
  await tester.pump();
}

PasskeyVerificationModel _model(
  ApScreenState<PasskeyVerificationContent> state,
) => PasskeyVerificationModel(challenge: _challenge(), screenState: state);

AdultAuthChallengeAcknowledgement _challenge() =>
    AdultAuthChallengeAcknowledgement(
      challengeId: 'challenge-test',
      expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
      purpose: AdultAuthPurpose.login,
      method: AdultAuthMethod.passkey,
    );

final class _StateCopyCase {
  const _StateCopyCase({
    required this.state,
    required this.title,
    required this.impact,
  });

  final ApScreenState<PasskeyVerificationContent> state;
  final String title;
  final String impact;
}
