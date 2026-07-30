import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/family_invitation/application/family_invitation_controller.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/family_invitation/presentation/family_invitation_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default state exposes a side-effect-free review step', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, model: _model());

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Mời một người lớn'), findsOneWidget);
    expect(find.text('Email người nhận'), findsOneWidget);
    expect(find.text('Người chăm sóc'), findsWidgets);
    expect(find.text('Bé Mây'), findsOneWidget);
    expect(find.text('Xem lại lời mời'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('confirmation masks recipient and requires explicit create', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(step: FamilyInvitationStep.confirmation),
    );

    expect(find.text('Mọi thông tin đã đúng chưa?'), findsOneWidget);
    expect(find.text('min***@example.test'), findsOneWidget);
    expect(find.text('minh@example.test'), findsNothing);
    expect(find.text('Xác nhận và tạo'), findsOneWidget);
    expect(find.text('Chỉnh sửa'), findsOneWidget);
  });

  testWidgets('success never claims that delivery was confirmed', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(
        step: FamilyInvitationStep.confirmation,
        screenState: ApScreenContent<FamilyInvitationReceipt>(_receipt()),
      ),
    );

    expect(find.text('Đang chờ người nhận trả lời'), findsOneWidget);
    expect(find.textContaining('việc chuyển lời mời'), findsWidgets);
    expect(find.textContaining('đã gửi email'), findsNothing);
    expect(find.text('Về danh sách thành viên'), findsOneWidget);
  });

  for (final double width in <double>[
    320,
    360,
    390,
    430,
    600,
    840,
    1024,
    1200,
  ]) {
    testWidgets('reflows at ${width.toInt()} logical pixels', (
      WidgetTester tester,
    ) async {
      await _pumpView(tester, model: _model(), surfaceSize: Size(width, 1000));

      expect(find.text('Mời một người lớn'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet uses one full-viewport background', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(),
      surfaceSize: const Size(1024, 1366),
    );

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
  });

  testWidgets('large text keeps the form and primary action reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(),
      textScale: 2,
      surfaceSize: const Size(320, 800),
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Xem lại lời mời'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Email người nhận'), findsOneWidget);
    expect(find.text('Xem lại lời mời'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('denied and expired states hide recipient data', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<FamilyInvitationReceipt> state
        in <ApScreenState<FamilyInvitationReceipt>>[
          const ApScreenPermissionDenied<FamilyInvitationReceipt>(),
          const ApScreenSessionExpired<FamilyInvitationReceipt>(),
        ]) {
      await _pumpView(tester, model: _model(screenState: state));

      expect(find.text('minh@example.test'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('visible copy excludes internal implementation vocabulary', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, model: _model());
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

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _childId = '71000000-0000-4000-8000-000000000038';

FamilyInvitationModel _model({
  FamilyInvitationStep step = FamilyInvitationStep.edit,
  ApScreenState<FamilyInvitationReceipt> screenState =
      const ApScreenInitial<FamilyInvitationReceipt>(),
}) => FamilyInvitationModel(
  context: FamilyInvitationContext(
    familyId: _familyId,
    initialRecipient: 'minh@example.test',
    initialRole: FamilyInviteRole.caregiver,
    childOptions: const <FamilyInviteChildOption>[
      FamilyInviteChildOption(id: _childId, label: 'Bé Mây'),
    ],
    initialChildProfileIds: const <String>{_childId},
    expiresInHours: 24,
    previewExpiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  ),
  draft: FamilyInvitationDraft(
    recipient: 'minh@example.test',
    role: FamilyInviteRole.caregiver,
    childProfileIds: const <String>{_childId},
    expiresInHours: 24,
    previewExpiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  ),
  step: step,
  screenState: screenState,
);

FamilyInvitationReceipt _receipt() => FamilyInvitationReceipt(
  inviteId: '70000000-0000-4000-8000-000000000039',
  familyId: _familyId,
  role: FamilyInviteRole.caregiver,
  childProfileIds: const <String>[_childId],
  expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  version: 1,
);

Future<void> _pumpView(
  WidgetTester tester, {
  required FamilyInvitationModel model,
  Size surfaceSize = const Size(390, 844),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final TextEditingController recipientController = TextEditingController(
    text: model.draft?.recipient,
  );
  addTearDown(recipientController.dispose);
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
      home: FamilyInvitationView(
        model: model,
        recipientController: recipientController,
        onBack: () {},
        onHelp: () {},
        onRecipientChanged: (_) {},
        onRoleChanged: (_) {},
        onChildChanged: (_) {},
        onPrimary: () {},
        onSecondary: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
