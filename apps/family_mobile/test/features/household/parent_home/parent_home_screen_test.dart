import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:family_mobile/features/household/parent_home/presentation/parent_home_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default keeps the child profile as the single primary action', (
    WidgetTester tester,
  ) async {
    var childOpens = 0;
    await _pumpView(
      tester,
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
      onOpenChildProfile: (_, _) => childOpens += 1,
    );

    expect(find.byType(ApParentHomeHeader), findsOneWidget);
    expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    expect(find.text('Bé Mây'), findsOneWidget);
    expect(find.text('48–59 tháng · Tiếng Việt'), findsOneWidget);
    expect(find.text('Bạn muốn quản lý gì?'), findsOneWidget);
    expect(find.text('Gia đình'), findsOneWidget);
    expect(find.text('Thiết bị và đăng nhập'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Xem hồ sơ của bé'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Xem hồ sơ của bé'));
    expect(childOpens, 1);
  });

  testWidgets('protected states never expose household or child data', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<ParentHomeSnapshot> state
        in <ApScreenState<ParentHomeSnapshot>>[
          const ApScreenPermissionDenied<ParentHomeSnapshot>(),
          const ApScreenSessionExpired<ParentHomeSnapshot>(),
          const ApScreenBlockingError<ParentHomeSnapshot>(
            ApFailure(
              code: ApErrorCode.unavailable,
              message: 'synthetic-block',
            ),
          ),
        ]) {
      await _pumpView(tester, state: state);

      expect(find.text('Bé Mây'), findsNothing);
      expect(find.text('Nhà Mây'), findsNothing);
      expect(tester.takeException(), isNull);
    }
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
    testWidgets('reflows at ${width.toInt()} logical pixels', (
      WidgetTester tester,
    ) async {
      await _pumpView(
        tester,
        state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
        surfaceSize: Size(width, width >= 840 ? 1000 : 932),
      );

      expect(find.text('Bé Mây'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet background owns the complete viewport', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
      surfaceSize: const Size(1024, 1366),
    );

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-parent-home-background')),
      ),
      const Size(1024, 1366),
    );
    expect(
      MediaQuery.sizeOf(tester.element(find.byType(ParentHomeView))),
      const Size(1024, 1366),
    );
    expect(
      tester
          .getSize(
            find.byKey(const ValueKey<String>('ap-parent-home-content-rail')),
          )
          .width,
      lessThan(1024),
    );
  });

  testWidgets('large text keeps management reachable without overflow', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
      surfaceSize: const Size(320, 800),
      textScale: 2,
    );
    await tester.scrollUntilVisible(
      find.text('Cài đặt'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Cài đặt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps meaning and actions unchanged', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
      disableAnimations: true,
    );

    expect(find.text('Bé Mây'), findsOneWidget);
    expect(find.text('Xem hồ sơ của bé'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('visible copy excludes internal implementation vocabulary', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      state: ApScreenContent<ParentHomeSnapshot>(_snapshot),
    );
    final RegExp prohibited = RegExp(
      r'\b(section|state|actor|fixture|token|backend|frontend|api|payload|'
      r'telemetry|session|recovery|fallback|challenge|factor|registry|'
      r'policy|scope|role)\b',
      caseSensitive: false,
    );
    final Iterable<String> visibleCopy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);

    expect(visibleCopy.where(prohibited.hasMatch), isEmpty);
  });
}

Future<void> _pumpView(
  WidgetTester tester, {
  required ApScreenState<ParentHomeSnapshot> state,
  Size surfaceSize = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
  ParentHomeChildAction? onOpenChildProfile,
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
          size: surfaceSize,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: child!,
      ),
      home: ParentHomeView(
        state: state,
        onHelp: () {},
        onCreateHousehold: () {},
        onCreateChildProfile: (_) {},
        onOpenChildProfile: onOpenChildProfile ?? (_, _) {},
        onOpenFamily: (_) {},
        onOpenSecurity: (_) {},
        onOpenSettings: (_) {},
        onSignIn: () {},
        onRetry: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(ApMotionTokens.component);
}

final ParentHomeSnapshot _snapshot = ParentHomeSnapshot(
  accountId: '73000000-0000-4000-8000-000000000037',
  familyId: '71000000-0000-4000-8000-000000000037',
  familyDisplayName: 'Nhà Mây',
  role: ParentHomeRole.accountOwner,
  memberCount: 2,
  pendingInvitationCount: 1,
  children: const <ParentHomeChildSummary>[
    ParentHomeChildSummary(
      childProfileId: '76000000-0000-4000-8000-000000000010',
      nickname: 'Bé Mây',
      ageBand: ChildAgeBand.fortyEightToFiftyNineMonths,
      languageMode: ChildLanguageMode.vietnamese,
      version: 1,
    ),
  ],
  canInvite: true,
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
);
