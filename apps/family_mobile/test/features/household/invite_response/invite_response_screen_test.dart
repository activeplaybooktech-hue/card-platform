import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/invite_response/application/invite_response_controller.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:family_mobile/features/household/invite_response/presentation/invite_response_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default state explains access before any command', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model());

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Bạn được mời tham gia'), findsOneWidget);
    expect(find.text('Người chăm sóc'), findsOneWidget);
    expect(find.text('1 hồ sơ được chia sẻ'), findsOneWidget);
    expect(find.text('Chấp nhận lời mời'), findsOneWidget);
    expect(find.text('Từ chối'), findsOneWidget);
  });

  testWidgets('confirmation keeps a safe return before accept', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _model(
        step: InviteResponseStep.confirmation,
        decision: InviteResponseDecision.accept,
      ),
    );

    expect(find.text('Bạn muốn tham gia gia đình?'), findsOneWidget);
    expect(find.text('Xác nhận tham gia'), findsOneWidget);
    expect(find.text('Xem lại lời mời'), findsOneWidget);
  });

  testWidgets('terminal invitation removes response actions', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _model(screenState: ApScreenReadOnly<InviteResponseSnapshot>(_snapshot)),
    );

    expect(find.text('Lời mời này không thể dùng'), findsOneWidget);
    expect(find.text('Chấp nhận lời mời'), findsNothing);
    expect(find.text('Đóng'), findsOneWidget);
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
      await _pump(
        tester,
        _model(),
        size: Size(width, width < 600 ? 900 : 1100),
      );
      expect(find.text('Bạn được mời tham gia'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet background covers the whole viewport', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model(), size: const Size(1024, 1366));
    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-trust-identity-background')),
      ),
      const Size(1024, 1366),
    );
  });

  testWidgets('large text keeps both decisions reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model(), size: const Size(320, 700), textScale: 2);
    await tester.scrollUntilVisible(
      find.text('Từ chối'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Chấp nhận lời mời'), findsOneWidget);
    expect(find.text('Từ chối'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('secret proof never appears in visible copy', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model());
    final Iterable<String> copy = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text value) => value.data ?? '');
    expect(copy.join(' '), isNot(contains(_context.inviteProof)));
  });
}

const InviteResponseContext _context = InviteResponseContext(
  inviteId: '74000000-0000-4000-8000-000000000009',
  inviteProof: 'purpose-bound-proof-000000000000000009',
);
final InviteResponseSnapshot _snapshot = InviteResponseSnapshot(
  inviteId: '74000000-0000-4000-8000-000000000009',
  familyId: '76000000-0000-4000-8000-000000000009',
  role: FamilyInviteRole.caregiver,
  childProfileIds: <String>['71000000-0000-4000-8000-000000000040'],
  state: InviteResponseState.pending,
  expiresAtUtc: DateTime.utc(2027, 7, 20, 20),
  version: 1,
);
InviteResponseModel _model({
  ApScreenState<InviteResponseSnapshot>? screenState,
  InviteResponseStep step = InviteResponseStep.review,
  InviteResponseDecision? decision,
  InviteResponseReceipt? receipt,
}) => InviteResponseModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<InviteResponseSnapshot>(_snapshot),
  step: step,
  snapshot: _snapshot,
  decision: decision,
  receipt: receipt,
);

Future<void> _pump(
  WidgetTester tester,
  InviteResponseModel model, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: ApTheme.light(),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: InviteResponseView(
        model: model,
        onBack: () {},
        onHelp: () {},
        onPrimary: () {},
        onSecondary: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
