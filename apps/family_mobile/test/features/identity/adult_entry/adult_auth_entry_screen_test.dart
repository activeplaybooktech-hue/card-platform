import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/adult_entry/presentation/adult_auth_entry_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'presents Passkey first and keeps registration in the same view',
    (WidgetTester tester) async {
      AdultAuthPurpose? selectedPurpose;
      AdultAuthMethod? selectedMethod;
      await _pump(
        tester,
        onPurposeChanged: (AdultAuthPurpose value) => selectedPurpose = value,
        onSubmit: (AdultAuthMethod value) => selectedMethod = value,
      );

      expect(find.text('Chào mừng bạn'), findsOneWidget);
      expect(find.text('Tiếp tục bằng khóa truy cập'), findsOneWidget);
      expect(find.text('Dùng mã gửi qua email'), findsOneWidget);
      expect(
        find.text(
          'Khóa truy cập giúp thiết bị xác minh bạn mà không cần mật khẩu.',
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Quay lại'), findsOneWidget);
      expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);

      await tester.tap(find.text('Chưa có tài khoản? Tạo tài khoản'));
      expect(selectedPurpose, AdultAuthPurpose.register);
      await tester.tap(find.text('Tiếp tục bằng khóa truy cập'));
      expect(selectedMethod, AdultAuthMethod.passkey);
    },
  );

  testWidgets('shows local validation clearly without changing the flow', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      model: const AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState: ApScreenInitial<AdultAuthChallengeAcknowledgement>(),
        emailIssue: AdultEmailIssue.required,
      ),
    );

    expect(find.text('Hãy nhập email của bạn.'), findsOneWidget);
    expect(find.text('Tiếp tục bằng khóa truy cập'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline state explains impact and retries the same step', (
    WidgetTester tester,
  ) async {
    var retryCount = 0;
    await _pump(
      tester,
      model: const AdultAuthEntryModel(
        purpose: AdultAuthPurpose.login,
        screenState:
            ApScreenOfflineWithoutCache<AdultAuthChallengeAcknowledgement>(),
      ),
      onRetry: () => retryCount += 1,
    );

    expect(find.text('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('Chưa có yêu cầu nào được gửi.'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retryCount, 1);
  });

  testWidgets('uses a full-window background and adaptive content rail', (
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
      tester.getCenter(find.byType(ApTrustIdentityHeader)).dy,
      lessThan(tester.getCenter(find.text('Chào mừng bạn')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  for (final double width in <double>[599, 600, 839, 840, 1199, 1200]) {
    testWidgets('reflows without overflow at the $width boundary', (
      WidgetTester tester,
    ) async {
      await _pump(tester, surfaceSize: Size(width, 960));

      expect(find.text('Chào mừng bạn'), findsOneWidget);
      expect(find.text('Tiếp tục bằng khóa truy cập'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('large text keeps both verification choices reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, textScale: 2);

    await tester.scrollUntilVisible(
      find.text('Dùng mã gửi qua email').first,
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tiếp tục bằng khóa truy cập'), findsOneWidget);
    expect(find.text('Dùng mã gửi qua email'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion preserves meaning and removes transitions', (
    WidgetTester tester,
  ) async {
    await _pump(tester, disableAnimations: true);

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
    expect(find.text('Tiếp tục bằng khóa truy cập'), findsOneWidget);
  });

  testWidgets('visible copy excludes internal implementation vocabulary', (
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
  AdultAuthEntryModel? model,
  ValueChanged<AdultAuthPurpose>? onPurposeChanged,
  ValueChanged<AdultAuthMethod>? onSubmit,
  VoidCallback? onRetry,
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final TextEditingController emailController = TextEditingController(
    text: 'adult@example.com',
  );
  addTearDown(emailController.dispose);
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
      home: AdultAuthEntryView(
        model: model ?? AdultAuthEntryModel.initial(),
        emailController: emailController,
        onBack: () {},
        onHelp: () {},
        onPurposeChanged: onPurposeChanged ?? (_) {},
        onSubmit: onSubmit ?? (_) {},
        onRetry: onRetry ?? () {},
        onReset: () {},
      ),
    ),
  );
  await tester.pump();
}
