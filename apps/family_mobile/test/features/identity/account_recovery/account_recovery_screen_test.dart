import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/account_recovery/application/account_recovery_controller.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/account_recovery/presentation/account_recovery_screen.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('matches the F-006 opening copy and keeps one primary action', (
    WidgetTester tester,
  ) async {
    var primaryCount = 0;
    var backCount = 0;
    await _pumpView(
      tester,
      onPrimary: () => primaryCount += 1,
      onSecondary: () => backCount += 1,
    );

    expect(find.text('LẤY LẠI QUYỀN TRUY CẬP'), findsOneWidget);
    expect(find.text('Cùng tìm cách để bạn quay lại'), findsOneWidget);
    expect(find.text('Bạn luôn kiểm soát'), findsOneWidget);
    expect(find.byType(ApTrustRecoveryHeader), findsOneWidget);
    expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Bắt đầu'));
    expect(primaryCount, 1);
    await tester.scrollUntilVisible(
      find.text('Quay lại đăng nhập').last,
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Quay lại đăng nhập').last);
    expect(backCount, 1);
  });

  testWidgets('first action only opens confirmation before any command', (
    WidgetTester tester,
  ) async {
    final _RecordingChallengeGateway gateway = _RecordingChallengeGateway();
    var challengeReadyCount = 0;
    await _pumpScreen(
      tester,
      challengeGateway: gateway,
      onChallengeReady: (_) => challengeReadyCount += 1,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Bắt đầu'));
    await tester.pump();
    expect(find.text('Bạn muốn tiếp tục tìm cách quay lại?'), findsOneWidget);
    expect(gateway.requests, isEmpty);

    final Finder confirmationAction = find.widgetWithText(
      FilledButton,
      'Tiếp tục',
    );
    await tester.ensureVisible(confirmationAction);
    await tester.tap(confirmationAction);
    await tester.pumpAndSettle();
    expect(gateway.requests, hasLength(1));
    expect(gateway.requests.single.purpose, AdultAuthPurpose.recovery);
    expect(gateway.requests.single.method, AdultAuthMethod.passkey);
    expect(challengeReadyCount, 1);
  });

  testWidgets('missing subject stops safely in read-only state', (
    WidgetTester tester,
  ) async {
    final _RecordingChallengeGateway gateway = _RecordingChallengeGateway();
    await _pumpScreen(tester, subject: '', challengeGateway: gateway);

    await tester.tap(find.widgetWithText(FilledButton, 'Bắt đầu'));
    await tester.pump();
    final Finder confirmationAction = find.widgetWithText(
      FilledButton,
      'Tiếp tục',
    );
    await tester.ensureVisible(confirmationAction);
    await tester.tap(confirmationAction);
    await tester.pumpAndSettle();

    expect(find.text('Hiện bạn chưa thể bắt đầu'), findsOneWidget);
    expect(find.text('Thông tin vẫn được giữ nguyên'), findsOneWidget);
    expect(gateway.requests, isEmpty);
  });

  testWidgets('all status states explain impact and offer a safe next step', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      const _StateCopyCase(
        state: ApScreenLoading<AccountRecoveryContent>(),
        title: 'Đang chuẩn bị bước tiếp theo',
        impact: 'Chưa có thay đổi',
      ),
      const _StateCopyCase(
        state: ApScreenContent<AccountRecoveryContent>(
          AccountRecoveryConfirmation(),
        ),
        title: 'Bạn muốn tiếp tục tìm cách quay lại?',
        impact: 'Bạn vẫn có thể quay lại',
      ),
      const _StateCopyCase(
        state: ApScreenRecoverableError<AccountRecoveryContent>(
          ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
        title: 'Chưa thể kiểm tra xong',
        impact: 'Lần thử vừa rồi chưa làm thay đổi thông tin tài khoản.',
      ),
      const _StateCopyCase(
        state: ApScreenBlockingError<AccountRecoveryContent>(
          ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
        ),
        title: 'Tạm thời chưa thể tiếp tục',
        impact: 'Không có thay đổi nào được thực hiện.',
      ),
      const _StateCopyCase(
        state: ApScreenOfflineWithoutCache<AccountRecoveryContent>(),
        title: 'Cần kết nối mạng để tiếp tục',
        impact: 'Tài khoản vẫn được giữ nguyên',
      ),
      const _StateCopyCase(
        state: ApScreenReadOnly<AccountRecoveryContent>(),
        title: 'Hiện bạn chưa thể bắt đầu',
        impact: 'Không có thao tác thay đổi nào đang được thực hiện.',
      ),
    ]) {
      await _pumpView(tester, model: _model(candidate.state));
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.textContaining(candidate.impact), findsWidgets);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('success waits for an explicit Continue action', (
    WidgetTester tester,
  ) async {
    var continueCount = 0;
    await _pumpView(
      tester,
      model: _model(
        const ApScreenContent<AccountRecoveryContent>(
          AccountRecoverySucceeded(
            AdultAuthSessionResult(
              accountId: 'account-test',
              sessionId: 'session-test',
              authorizationVersion: 8,
            ),
          ),
        ),
      ),
      onPrimary: () => continueCount += 1,
    );

    expect(find.text('Bạn đã có thể quay lại'), findsOneWidget);
    expect(find.text('Quyền truy cập đã sẵn sàng'), findsOneWidget);
    expect(continueCount, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
    expect(continueCount, 1);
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

      expect(find.text('Cùng tìm cách để bạn quay lại'), findsOneWidget);
      expect(find.text('Bắt đầu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wide short windows keep semantic order and actions reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, surfaceSize: const Size(1024, 700));

    expect(
      tester.getTopLeft(find.byType(ApTrustRecoveryHeader)).dy,
      lessThan(tester.getTopLeft(find.text('LẤY LẠI QUYỀN TRUY CẬP')).dy),
    );
    expect(find.text('Bắt đầu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text reflows the header and keeps actions reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, textScale: 2, surfaceSize: const Size(320, 800));

    await tester.scrollUntilVisible(
      find.text('Bắt đầu'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Chưa có thay đổi nào khi bạn mới bắt đầu.'),
      findsWidgets,
    );
    expect(find.text('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion preserves meaning and zeroes transitions', (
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

  testWidgets('header and primary action meet the minimum touch target', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    for (final Finder finder in <Finder>[
      find.byType(IconButton).first,
      find.byType(IconButton).last,
      find.widgetWithText(FilledButton, 'Bắt đầu'),
    ]) {
      final Size size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('visible copy excludes internal vocabulary', (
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
  });
}

Future<void> _pumpView(
  WidgetTester tester, {
  AccountRecoveryModel? model,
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
      home: AccountRecoveryView(
        model: model ?? _model(const ApScreenInitial<AccountRecoveryContent>()),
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
  String subject = 'adult@example.test',
  required AdultAuthChallengeGateway challengeGateway,
  ValueChanged<AdultAuthChallengeAcknowledgement>? onChallengeReady,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adultAuthChallengeGatewayProvider.overrideWithValue(challengeGateway),
        adultAuthCommandMetadataFactoryProvider.overrideWithValue(
          const _FixedMetadataFactory(),
        ),
      ],
      child: MaterialApp(
        theme: ApTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AccountRecoveryScreen(
          subject: subject,
          onBack: () {},
          onHelp: () {},
          onChallengeReady: onChallengeReady ?? (_) {},
          onCompleted: (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
}

AccountRecoveryModel _model(ApScreenState<AccountRecoveryContent> state) =>
    AccountRecoveryModel(subject: 'adult@example.test', screenState: state);

final class _RecordingChallengeGateway implements AdultAuthChallengeGateway {
  final List<AdultAuthChallengeRequest> requests =
      <AdultAuthChallengeRequest>[];

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async {
    requests.add(request);
    return ApSuccess<AdultAuthChallengeAcknowledgement>(
      AdultAuthChallengeAcknowledgement(
        challengeId: 'challenge-test',
        expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
        purpose: request.purpose,
        method: request.method,
      ),
    );
  }
}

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

  final ApScreenState<AccountRecoveryContent> state;
  final String title;
  final String impact;
}
