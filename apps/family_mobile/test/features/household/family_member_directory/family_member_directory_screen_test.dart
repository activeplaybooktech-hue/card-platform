import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/family_member_directory/application/family_member_directory_controller.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/features/household/family_member_directory/presentation/family_member_directory_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default separates active adults from pending invitations', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, model: _model());

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Ai đang ở trong gia đình?'), findsOneWidget);
    expect(find.text('Đang tham gia'), findsWidgets);
    expect(find.text('Lời mời đang chờ'), findsOneWidget);
    expect(find.text('Mai An'), findsOneWidget);
    expect(find.text('min***@example.test'), findsOneWidget);
    expect(find.textContaining('Chủ gia đình'), findsWidgets);
    expect(find.textContaining('Đồng quản lý'), findsWidgets);
    expect(find.textContaining('Người chăm sóc'), findsWidgets);
    expect(find.text('Mời người lớn'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('empty means only the pending group is empty', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(
        screenState: ApScreenContent<FamilyMemberDirectorySnapshot>(
          _snapshot(
            pendingInvitations: const <PendingFamilyInvitationSummary>[],
          ),
        ),
      ),
    );

    expect(find.text('Mai An'), findsOneWidget);
    expect(find.text('Chưa có lời mời đang chờ'), findsWidgets);
    expect(find.text('Không có ai đang chờ đồng ý tham gia.'), findsOneWidget);
  });

  testWidgets('return from F-038 states that access is still pending', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(
        returnState: FamilyMemberDirectoryReturnState.invitationCreated,
      ),
    );

    expect(find.text('Lời mời đang chờ trả lời'), findsOneWidget);
    expect(
      find.textContaining('Người nhận chưa có quyền trước khi đồng ý'),
      findsOneWidget,
    );
    expect(find.text('Mời người khác'), findsOneWidget);
  });

  testWidgets('read-only exposes only the current adult and no invite action', (
    WidgetTester tester,
  ) async {
    final FamilyMemberDirectorySnapshot selfOnly = _snapshot(
      members: <FamilyMemberSummary>[_currentMember],
      pendingInvitations: const <PendingFamilyInvitationSummary>[],
      canInvite: false,
      selfOnly: true,
    );
    await _pumpView(
      tester,
      model: _model(
        screenState: ApScreenReadOnly<FamilyMemberDirectorySnapshot>(selfOnly),
        lastKnown: selfOnly,
      ),
      onPrimary: null,
      onMemberSelected: null,
      onInvitationSelected: null,
    );

    expect(find.text('Quyền của bạn trong gia đình'), findsOneWidget);
    expect(find.text('Bạn'), findsWidgets);
    expect(find.text('Mai An'), findsNothing);
    expect(find.text('min***@example.test'), findsNothing);
    expect(find.text('Mời người lớn'), findsNothing);
  });

  testWidgets('protected states never expose household projection', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<FamilyMemberDirectorySnapshot> state
        in <ApScreenState<FamilyMemberDirectorySnapshot>>[
          const ApScreenPermissionDenied<FamilyMemberDirectorySnapshot>(),
          const ApScreenSessionExpired<FamilyMemberDirectorySnapshot>(),
          const ApScreenBlockingError<FamilyMemberDirectorySnapshot>(
            ApFailure(
              code: ApErrorCode.unavailable,
              message: 'synthetic-block',
            ),
          ),
        ]) {
      await _pumpView(tester, model: _model(screenState: state));

      expect(find.text('Mai An'), findsNothing);
      expect(find.text('min***@example.test'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('cached offline state disables row detail actions', (
    WidgetTester tester,
  ) async {
    var memberSelections = 0;
    await _pumpView(
      tester,
      model: _model(
        screenState: ApScreenOfflineWithCache<FamilyMemberDirectorySnapshot>(
          _snapshot(),
        ),
        lastKnown: _snapshot(),
        failureReason: FamilyMemberDirectoryFailureReason.offline,
      ),
      onMemberSelected: (_) => memberSelections += 1,
    );

    expect(find.text('Đây là bản đã lưu gần nhất'), findsOneWidget);
    expect(find.text('Mai An'), findsOneWidget);
    expect(find.text('Xem'), findsNothing);
    expect(memberSelections, 0);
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
        model: _model(),
        surfaceSize: Size(width, width >= 840 ? 1000 : 932),
      );

      expect(find.text('Ai đang ở trong gia đình?'), findsOneWidget);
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

  testWidgets('large text keeps list and primary action reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(),
      textScale: 2,
      surfaceSize: const Size(320, 800),
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Mời người lớn'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Mai An'), findsOneWidget);
    expect(find.text('Mời người lớn'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

const String _familyId = '70000000-0000-4000-8000-000000000037';
const String _accountId = '72000000-0000-4000-8000-000000000037';
const FamilyMemberDirectoryContext _context = FamilyMemberDirectoryContext(
  familyId: _familyId,
  currentAccountId: _accountId,
);
const FamilyMemberSummary _currentMember = FamilyMemberSummary(
  memberId: '71000000-0000-4000-8000-000000000037',
  accountId: _accountId,
  role: FamilyMemberRole.accountOwner,
  version: 2,
  authorizationVersion: 2,
  isCurrentAccount: true,
  displayName: 'Bạn',
);

FamilyMemberDirectoryModel _model({
  ApScreenState<FamilyMemberDirectorySnapshot>? screenState,
  FamilyMemberDirectorySnapshot? lastKnown,
  FamilyMemberDirectoryReturnState returnState =
      FamilyMemberDirectoryReturnState.standard,
  FamilyMemberDirectoryFailureReason? failureReason,
}) {
  final FamilyMemberDirectorySnapshot snapshot = _snapshot();
  return FamilyMemberDirectoryModel(
    context: _context,
    screenState:
        screenState ?? ApScreenContent<FamilyMemberDirectorySnapshot>(snapshot),
    lastKnown: lastKnown ?? snapshot,
    returnState: returnState,
    failureReason: failureReason,
  );
}

FamilyMemberDirectorySnapshot _snapshot({
  List<FamilyMemberSummary>? members,
  List<PendingFamilyInvitationSummary>? pendingInvitations,
  bool canInvite = true,
  bool selfOnly = false,
}) => FamilyMemberDirectorySnapshot(
  familyId: _familyId,
  members:
      members ??
      const <FamilyMemberSummary>[
        _currentMember,
        FamilyMemberSummary(
          memberId: '71000000-0000-4000-8000-000000000038',
          accountId: '72000000-0000-4000-8000-000000000038',
          role: FamilyMemberRole.familyAdmin,
          version: 1,
          authorizationVersion: 1,
          isCurrentAccount: false,
          displayName: 'Mai An',
        ),
      ],
  pendingInvitations:
      pendingInvitations ??
      <PendingFamilyInvitationSummary>[
        PendingFamilyInvitationSummary(
          inviteId: '74000000-0000-4000-8000-000000000037',
          maskedRecipient: 'min***@example.test',
          role: FamilyMemberRole.caregiver,
          expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
          version: 1,
        ),
      ],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
  canInvite: canInvite,
  selfOnly: selfOnly,
  completeness: FamilyMemberDirectoryCompleteness.complete,
);

Future<void> _pumpView(
  WidgetTester tester, {
  required FamilyMemberDirectoryModel model,
  Size surfaceSize = const Size(390, 844),
  double textScale = 1,
  VoidCallback? onPrimary,
  ValueChanged<FamilyMemberSummary>? onMemberSelected,
  ValueChanged<PendingFamilyInvitationSummary>? onInvitationSelected,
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
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: FamilyMemberDirectoryView(
        model: model,
        onBack: () {},
        onHelp: () {},
        onPrimary: onPrimary ?? () {},
        onSecondary: () {},
        onMemberSelected: onMemberSelected ?? (_) {},
        onInvitationSelected: onInvitationSelected ?? (_) {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
