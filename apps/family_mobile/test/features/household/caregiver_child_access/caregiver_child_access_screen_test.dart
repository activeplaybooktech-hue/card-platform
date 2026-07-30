import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/caregiver_child_access/application/caregiver_child_access_controller.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:family_mobile/features/household/caregiver_child_access/presentation/caregiver_child_access_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default renders explicit profile choices and trust copy', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, model: _model());

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Mai An được xem hồ sơ nào?'), findsOneWidget);
    expect(find.text('Mai An'), findsOneWidget);
    expect(find.text('Bé Mây'), findsOneWidget);
    expect(find.text('Bé Nắng'), findsOneWidget);
    expect(find.text('Bé Sóc'), findsOneWidget);
    expect(find.text('Đang chọn 1 trong 3 hồ sơ'), findsWidgets);
    expect(find.text('Lưu thay đổi'), findsOneWidget);

    final List<CheckboxListTile> choices = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .toList(growable: false);
    expect(choices, hasLength(3));
    expect(choices.map((CheckboxListTile item) => item.value), <bool>[
      true,
      false,
      false,
    ]);
  });

  testWidgets('a profile row exposes a full touch target and callback', (
    WidgetTester tester,
  ) async {
    String? selectedChild;
    await _pumpView(
      tester,
      model: _model(),
      onChildChanged: (String childId) => selectedChild = childId,
    );

    await tester.tap(find.text('Bé Nắng'));
    await tester.pump();

    expect(selectedChild, _childNang);
    expect(
      tester.getSize(find.byType(CheckboxListTile).at(1)).height,
      greaterThanOrEqualTo(ApComponentTokens.buttonMinHeight),
    );
  });

  testWidgets('confirmation explains added and unchanged access before write', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(
        step: CaregiverChildAccessStep.confirmation,
        selectedChildProfileIds: const <String>{_childMay, _childNang},
      ),
    );

    expect(find.text('Kiểm tra thay đổi cho Mai An'), findsOneWidget);
    expect(find.text('Sẽ được chia sẻ'), findsOneWidget);
    expect(find.text('Vẫn được chia sẻ'), findsOneWidget);
    expect(find.text('Bé Nắng'), findsOneWidget);
    expect(find.text('Xác nhận và lưu'), findsOneWidget);
    expect(find.text('Chỉnh lại'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
  });

  testWidgets('success states that the committed access is active', (
    WidgetTester tester,
  ) async {
    final CaregiverChildAccessSnapshot saved = _snapshot(
      selectedChildProfileIds: const <String>{_childMay, _childNang},
      memberVersion: 4,
    );
    await _pumpView(
      tester,
      model: _model(
        snapshot: saved,
        step: CaregiverChildAccessStep.success,
        selectedChildProfileIds: saved.selectedChildProfileIds,
      ),
    );

    expect(find.text('Hồ sơ được xem đã được cập nhật'), findsOneWidget);
    expect(find.text('Mai An hiện được xem 2 hồ sơ.'), findsOneWidget);
    expect(find.text('Xong'), findsOneWidget);
  });

  testWidgets('empty preserves the caregiver and offers profile creation', (
    WidgetTester tester,
  ) async {
    final CaregiverChildAccessSnapshot empty = _snapshot(
      childOptions: const <CaregiverChildOption>[],
      selectedChildProfileIds: const <String>{},
    );
    await _pumpView(
      tester,
      model: _model(
        snapshot: empty,
        screenState: const ApScreenEmpty<CaregiverChildAccessSnapshot>(),
        selectedChildProfileIds: const <String>{},
      ),
    );

    expect(find.text('Mai An'), findsOneWidget);
    expect(find.text('Tạo hồ sơ trước khi chia sẻ'), findsWidgets);
    expect(find.text('Tạo hồ sơ cho bé'), findsOneWidget);
  });

  testWidgets('protected states never expose caregiver or child data', (
    WidgetTester tester,
  ) async {
    for (final ApScreenState<CaregiverChildAccessSnapshot> state
        in <ApScreenState<CaregiverChildAccessSnapshot>>[
          const ApScreenPermissionDenied<CaregiverChildAccessSnapshot>(),
          const ApScreenSessionExpired<CaregiverChildAccessSnapshot>(),
          const ApScreenBlockingError<CaregiverChildAccessSnapshot>(
            ApFailure(
              code: ApErrorCode.unavailable,
              message: 'synthetic-block',
            ),
          ),
        ]) {
      await _pumpView(tester, model: _model(screenState: state));

      expect(find.text('Mai An'), findsNothing);
      expect(find.text('Bé Mây'), findsNothing);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('offline and read-only keep cached choices disabled', (
    WidgetTester tester,
  ) async {
    for (final CaregiverChildAccessModel model in <CaregiverChildAccessModel>[
      _model(
        screenState: ApScreenOfflineWithCache<CaregiverChildAccessSnapshot>(
          _snapshot(),
        ),
        failureReason: CaregiverChildAccessFailureReason.offline,
      ),
      _model(
        snapshot: _snapshot(canManage: false),
        screenState: ApScreenReadOnly<CaregiverChildAccessSnapshot>(
          _snapshot(canManage: false),
        ),
      ),
    ]) {
      await _pumpView(tester, model: model, onChildChanged: null);

      expect(find.text('Bé Mây'), findsOneWidget);
      expect(
        tester
            .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
            .every((CheckboxListTile tile) => tile.onChanged == null),
        isTrue,
      );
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
        model: _model(),
        surfaceSize: Size(width, width >= 840 ? 1000 : 932),
      );

      expect(find.text('Mai An được xem hồ sơ nào?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet shell paints one full-viewport background', (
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

  testWidgets('large text keeps choices and primary action reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(),
      surfaceSize: const Size(320, 800),
      textScale: 2,
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Lưu thay đổi'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Bé Nắng'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion removes state-transition duration', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, model: _model(), disableAnimations: true);

    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .every((AnimatedSwitcher item) => item.duration == Duration.zero),
      isTrue,
    );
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

const String _familyId = '70000000-0000-4000-8000-000000000040';
const String _memberId = '72000000-0000-4000-8000-000000000040';
const String _childMay = '71000000-0000-4000-8000-000000000040';
const String _childNang = '71000000-0000-4000-8000-000000000041';
const String _childSoc = '71000000-0000-4000-8000-000000000042';

const CaregiverChildAccessContext _context = CaregiverChildAccessContext(
  familyId: _familyId,
  memberId: _memberId,
);

CaregiverChildAccessModel _model({
  CaregiverChildAccessSnapshot? snapshot,
  ApScreenState<CaregiverChildAccessSnapshot>? screenState,
  CaregiverChildAccessStep step = CaregiverChildAccessStep.edit,
  Set<String>? selectedChildProfileIds,
  CaregiverChildAccessFailureReason? failureReason,
}) {
  final CaregiverChildAccessSnapshot value = snapshot ?? _snapshot();
  return CaregiverChildAccessModel(
    context: _context,
    screenState:
        screenState ?? ApScreenContent<CaregiverChildAccessSnapshot>(value),
    step: step,
    snapshot: value,
    selectedChildProfileIds:
        selectedChildProfileIds ?? value.selectedChildProfileIds,
    failureReason: failureReason,
  );
}

CaregiverChildAccessSnapshot _snapshot({
  List<CaregiverChildOption>? childOptions,
  Set<String> selectedChildProfileIds = const <String>{_childMay},
  int memberVersion = 3,
  bool canManage = true,
}) => CaregiverChildAccessSnapshot(
  familyId: _familyId,
  memberId: _memberId,
  caregiverDisplayName: 'Mai An',
  memberVersion: memberVersion,
  authorizationVersion: memberVersion,
  childOptions:
      childOptions ??
      const <CaregiverChildOption>[
        CaregiverChildOption(
          childProfileId: _childMay,
          nickname: 'Bé Mây',
          ageBand: CaregiverChildAgeBand.thirtySixToFortySevenMonths,
          languageMode: CaregiverChildLanguageMode.vietnamese,
          version: 2,
        ),
        CaregiverChildOption(
          childProfileId: _childNang,
          nickname: 'Bé Nắng',
          ageBand: CaregiverChildAgeBand.fortyEightToFiftyNineMonths,
          languageMode: CaregiverChildLanguageMode.vietnamese,
          version: 1,
        ),
        CaregiverChildOption(
          childProfileId: _childSoc,
          nickname: 'Bé Sóc',
          ageBand: CaregiverChildAgeBand.twentyFourToThirtyFiveMonths,
          languageMode: CaregiverChildLanguageMode.vietnamese,
          version: 1,
        ),
      ],
  selectedChildProfileIds: selectedChildProfileIds,
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
  canManage: canManage,
  completeness: CaregiverChildAccessCompleteness.complete,
);

Future<void> _pumpView(
  WidgetTester tester, {
  required CaregiverChildAccessModel model,
  Size surfaceSize = const Size(390, 844),
  double textScale = 1,
  bool disableAnimations = false,
  VoidCallback? onPrimary,
  ValueChanged<String>? onChildChanged = _ignoreChild,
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
      home: CaregiverChildAccessView(
        model: model,
        onBack: () {},
        onHelp: () {},
        onPrimary: onPrimary ?? () {},
        onSecondary: () {},
        onChildChanged: onChildChanged,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void _ignoreChild(String childId) {}
