import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/family_member_detail/application/family_member_detail_controller.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_detail/presentation/family_member_detail_screen.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default state shows current role and child-scope count', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model());

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Quyền của Mai An'), findsOneWidget);
    expect(find.text('Người chăm sóc'), findsWidgets);
    expect(find.text('Đồng quản lý'), findsOneWidget);
    expect(find.text('1 hồ sơ đã được chia sẻ'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsOneWidget);
  });

  testWidgets('confirmation compares before and after', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _model(
        step: FamilyMemberDetailStep.confirmation,
        selectedRole: FamilyMemberRole.familyAdmin,
        operation: FamilyMemberDetailOperation.update,
      ),
    );

    expect(find.text('Xác nhận thay đổi quyền?'), findsOneWidget);
    expect(find.text('Trước'), findsOneWidget);
    expect(find.text('Sau'), findsOneWidget);
    expect(find.text('Xác nhận thay đổi'), findsOneWidget);
  });

  testWidgets('revoke uses a destructive confirmation with preservation copy', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _model(
        step: FamilyMemberDetailStep.destructiveConfirmation,
        operation: FamilyMemberDetailOperation.revoke,
      ),
    );

    expect(find.text('Ngừng quyền của thành viên?'), findsOneWidget);
    expect(find.text('Dữ liệu gia đình vẫn được giữ nguyên'), findsOneWidget);
    expect(find.text('Ngừng quyền truy cập'), findsOneWidget);
    expect(find.text('Giữ nguyên quyền'), findsOneWidget);
  });

  testWidgets('read-only state removes write and revoke controls', (
    WidgetTester tester,
  ) async {
    const FamilyMemberDetailSnapshot readOnly = FamilyMemberDetailSnapshot(
      familyId: _familyId,
      memberId: _memberId,
      accountId: '73000000-0000-4000-8000-000000000038',
      role: FamilyMemberRole.caregiver,
      childProfileIds: <String>[_childId],
      version: 3,
      authorizationVersion: 3,
      canManage: false,
      isCurrentAccount: false,
      displayName: 'Mai An',
    );
    await _pump(
      tester,
      _model(
        snapshot: readOnly,
        selectedRole: FamilyMemberRole.caregiver,
        screenState: const ApScreenReadOnly<FamilyMemberDetailSnapshot>(
          readOnly,
        ),
      ),
    );

    expect(find.text('Bạn chỉ có thể xem thông tin này'), findsOneWidget);
    expect(find.text('Ngừng quyền truy cập'), findsNothing);
    expect(find.text('Lưu thay đổi'), findsNothing);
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
        size: Size(width, width < 600 ? 950 : 1200),
      );
      expect(find.text('Quyền của Mai An'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet background covers the full viewport', (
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

  testWidgets('large text keeps revoke and primary controls reachable', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _model(), size: const Size(320, 720), textScale: 2);
    await tester.scrollUntilVisible(
      find.text('Ngừng quyền truy cập'),
      140,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Lưu thay đổi'), findsOneWidget);
    expect(find.text('Ngừng quyền truy cập'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _memberId = '72000000-0000-4000-8000-000000000038';
const String _childId = '71000000-0000-4000-8000-000000000040';
const FamilyMemberDetailContext _context = FamilyMemberDetailContext(
  familyId: _familyId,
  memberId: _memberId,
  currentAccountId: '73000000-0000-4000-8000-000000000037',
);
const FamilyMemberDetailSnapshot _snapshot = FamilyMemberDetailSnapshot(
  familyId: _familyId,
  memberId: _memberId,
  accountId: '73000000-0000-4000-8000-000000000038',
  role: FamilyMemberRole.caregiver,
  childProfileIds: <String>[_childId],
  version: 3,
  authorizationVersion: 3,
  canManage: true,
  isCurrentAccount: false,
  displayName: 'Mai An',
);

FamilyMemberDetailModel _model({
  FamilyMemberDetailSnapshot snapshot = _snapshot,
  ApScreenState<FamilyMemberDetailSnapshot>? screenState,
  FamilyMemberDetailStep step = FamilyMemberDetailStep.edit,
  FamilyMemberRole selectedRole = FamilyMemberRole.caregiver,
  FamilyMemberDetailOperation? operation,
  FamilyMemberDetailFailureReason? failureReason,
}) => FamilyMemberDetailModel(
  context: _context,
  screenState:
      screenState ?? ApScreenContent<FamilyMemberDetailSnapshot>(snapshot),
  step: step,
  snapshot: snapshot,
  selectedRole: selectedRole,
  operation: operation,
  failureReason: failureReason,
);

Future<void> _pump(
  WidgetTester tester,
  FamilyMemberDetailModel model, {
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
      home: FamilyMemberDetailView(
        model: model,
        onBack: () {},
        onHelp: () {},
        onRoleChanged: (_) {},
        onChildScope: () {},
        onRevoke: () {},
        onPrimary: () {},
        onSecondary: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
