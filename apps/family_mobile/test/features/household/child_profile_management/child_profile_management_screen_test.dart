import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/child_profile_management/application/child_profile_management_controller.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/child_profile_management/presentation/child_profile_management_screen.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default reuses the minimal child fields and trust shell', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Xem và sửa hồ sơ của bé'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    expect(find.text('Không cần ngày sinh chính xác.'), findsOneWidget);
    expect(find.text('Lưu trữ hồ sơ'), findsOneWidget);
  });

  testWidgets('archive has a destructive confirmation before one command', (
    WidgetTester tester,
  ) async {
    final _CountingGateway gateway = _CountingGateway();
    var completed = 0;
    await _pumpScreen(
      tester,
      gateway: gateway,
      onCompleted: (_) => completed += 1,
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, 'Lưu trữ hồ sơ');
    expect(find.text('Lưu trữ hồ sơ này?'), findsOneWidget);
    expect(gateway.archiveCount, 0);
    expect(
      find.textContaining('Đây không phải là xóa vĩnh viễn'),
      findsWidgets,
    );

    await _tapVisible(tester, 'Xác nhận lưu trữ');
    await tester.pumpAndSettle();
    expect(gateway.archiveCount, 1);
    expect(find.text('Hồ sơ đã ngừng được sử dụng'), findsOneWidget);
    expect(find.textContaining('khả năng khôi phục'), findsOneWidget);

    await _tapVisible(tester, 'Về không gian gia đình');
    expect(completed, 1);
  });

  testWidgets('archived projection is read-only without restore or delete', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, model: _model(snapshot: _archivedSnapshot));

    expect(find.text('Hồ sơ này chỉ có thể xem'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Lưu trữ hồ sơ'), findsNothing);
    expect(find.textContaining('Chức năng khôi phục chưa có'), findsOneWidget);
    expect(find.textContaining('xóa vĩnh viễn'), findsWidgets);
  });

  testWidgets('all applicable states explain effect and next step', (
    WidgetTester tester,
  ) async {
    for (final _StateCase candidate in <_StateCase>[
      _StateCase(_model(), 'Xem và sửa hồ sơ của bé', 'Xem lại thay đổi'),
      _StateCase(
        _model(screenState: const ApScreenLoading<ChildProfileSnapshot>()),
        'Đang tải thông tin mới nhất',
        'Chưa thể chỉnh sửa',
      ),
      _StateCase(
        _model(step: ChildProfileManagementStep.updateSuccess),
        'Hồ sơ đã được cập nhật',
        'Tiếp tục quản lý',
      ),
      _StateCase(
        _model(
          failureReason: ChildProfileManagementFailureReason.timeout,
          screenState: const ApScreenRecoverableError<ChildProfileSnapshot>(
            ApFailure(
              code: ApErrorCode.timeout,
              message: 'synthetic',
              retryable: true,
            ),
          ),
        ),
        'Chưa thể xác nhận thay đổi',
        'Thử lại',
      ),
      _StateCase(
        _model(
          failureReason: ChildProfileManagementFailureReason.auditFailed,
          screenState: const ApScreenBlockingError<ChildProfileSnapshot>(
            ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
          ),
          clearSnapshot: true,
        ),
        'Chưa thể mở hồ sơ lúc này',
        'Về không gian gia đình',
      ),
      _StateCase(
        _model(
          failureReason: ChildProfileManagementFailureReason.offline,
          screenState: const ApScreenOfflineWithCache<ChildProfileSnapshot>(
            _activeSnapshot,
          ),
        ),
        'Kết nối lại để tiếp tục',
        'Thử kết nối lại',
      ),
      _StateCase(
        _model(
          failureReason: ChildProfileManagementFailureReason.accessDenied,
          screenState: const ApScreenPermissionDenied<ChildProfileSnapshot>(),
          clearSnapshot: true,
        ),
        'Bạn chưa thể quản lý hồ sơ này',
        'Về không gian gia đình',
      ),
      _StateCase(
        _model(
          failureReason: ChildProfileManagementFailureReason.sessionExpired,
          screenState: const ApScreenSessionExpired<ChildProfileSnapshot>(),
          clearSnapshot: true,
        ),
        'Lần đăng nhập đã hết hạn',
        'Đăng nhập lại',
      ),
      _StateCase(
        _model(snapshot: _archivedSnapshot),
        'Hồ sơ này chỉ có thể xem',
        'Về không gian gia đình',
      ),
      _StateCase(
        _model(step: ChildProfileManagementStep.updateConfirmation),
        'Những thay đổi này đã đúng chưa?',
        'Lưu thay đổi',
      ),
      _StateCase(
        _model(step: ChildProfileManagementStep.archiveConfirmation),
        'Lưu trữ hồ sơ này?',
        'Xác nhận lưu trữ',
      ),
      _StateCase(
        _model(
          snapshot: _archivedSnapshot,
          step: ChildProfileManagementStep.archiveSuccess,
        ),
        'Hồ sơ đã ngừng được sử dụng',
        'Về không gian gia đình',
      ),
    ]) {
      await _pumpView(tester, model: candidate.model);
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.text(candidate.action), findsOneWidget);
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
    testWidgets('reflows without overflow at ${width.toInt()} pixels', (
      WidgetTester tester,
    ) async {
      await _pumpView(tester, surfaceSize: Size(width, 960));
      await tester.scrollUntilVisible(
        find.text('Lưu trữ hồ sơ'),
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Xem và sửa hồ sơ của bé'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tablet background fills the viewport with constrained rail', (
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
      lessThanOrEqualTo(ApLayoutTokens.trustContentMaxWidth),
    );
  });

  testWidgets('large text and keyboard keep every action reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, textScale: 2, surfaceSize: const Size(320, 800));
    await tester.ensureVisible(find.byType(TextField));
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Lưu trữ hồ sơ'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    final List<Rect> choices = <String>[
      'Tiếng Việt',
      'Việt + Anh',
      'Tiếng Anh',
    ].map((String value) => tester.getRect(find.text(value))).toList();
    expect(choices[0].top, lessThan(choices[1].top));
    expect(choices[1].top, lessThan(choices[2].top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion preserves content and zeroes transitions', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, disableAnimations: true);

    expect(find.text('Đã giảm chuyển động không cần thiết'), findsOneWidget);
    expect(
      tester
          .widgetList<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
          .any((AnimatedSwitcher item) => item.duration == Duration.zero),
      isTrue,
    );
  });

  testWidgets('user-facing copy excludes internal implementation terms', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);
    final RegExp prohibited = RegExp(
      r'\b(section|state|actor|fixture|token|backend|frontend|api|payload|'
      r'telemetry|session|recovery|fallback|challenge|factor|registry|'
      r'policy|scope|role|OD-036|OD-041)\b',
      caseSensitive: false,
    );
    final Iterable<String> visible = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final Iterable<String> semantics = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((Semantics widget) => widget.properties.label ?? '')
        .where((String value) => value.isNotEmpty);

    expect(visible.where(prohibited.hasMatch), isEmpty);
    expect(semantics.where(prohibited.hasMatch), isEmpty);
  });
}

const ChildProfileManagementContext _context = ChildProfileManagementContext(
  familyId: '70000000-0000-4000-8000-000000000054',
  childProfileId: '71000000-0000-4000-8000-000000000054',
);

const ChildProfileSnapshot _activeSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  lifecycle: ChildProfileLifecycle.active,
  version: 3,
);

const ChildProfileSnapshot _archivedSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  lifecycle: ChildProfileLifecycle.archived,
  version: 4,
);

ChildProfileManagementModel _model({
  ChildProfileSnapshot snapshot = _activeSnapshot,
  bool clearSnapshot = false,
  ChildProfileManagementStep step = ChildProfileManagementStep.edit,
  ApScreenState<ChildProfileSnapshot>? screenState,
  ChildProfileManagementFailureReason? failureReason,
}) => ChildProfileManagementModel(
  context: _context,
  snapshot: clearSnapshot ? null : snapshot,
  draft: snapshot.draft,
  step: step,
  screenState: screenState ?? ApScreenContent<ChildProfileSnapshot>(snapshot),
  failureReason: failureReason,
);

Future<void> _pumpView(
  WidgetTester tester, {
  ChildProfileManagementModel? model,
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  final ChildProfileManagementModel resolved = model ?? _model();
  final TextEditingController nicknameController = TextEditingController(
    text: resolved.draft.nickname,
  );
  addTearDown(nicknameController.dispose);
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
      home: ChildProfileManagementView(
        model: resolved,
        nicknameController: nicknameController,
        onBack: () {},
        onHelp: () {},
        onNicknameChanged: (_) {},
        onAgeChanged: (_) {},
        onLanguageChanged: (_) {},
        onArchive: () {},
        onPrimary: () {},
        onSecondary: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required ChildProfileManagementGateway gateway,
  ValueChanged<ChildProfileSnapshot>? onCompleted,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        childProfileManagementGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp(
        theme: ApTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChildProfileManagementScreen(
          routeContext: _context,
          onBack: () {},
          onHelp: () {},
          onSignIn: () {},
          onRecentAuthentication: () {},
          onCompleted: onCompleted ?? (_) {},
        ),
      ),
    ),
  );
}

Future<void> _tapVisible(WidgetTester tester, String label) async {
  final Finder finder = find.text(label);
  await tester.scrollUntilVisible(
    finder,
    ApSpacing.groupLarge,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await tester.pump();
}

final class _StateCase {
  const _StateCase(this.model, this.title, this.action);

  final ChildProfileManagementModel model;
  final String title;
  final String action;
}

final class _CountingGateway implements ChildProfileManagementGateway {
  var archiveCount = 0;

  @override
  Future<ChildProfileLoadResult> load(ChildProfileLoadRequest request) async =>
      const ChildProfileLoadSucceeded(_activeSnapshot);

  @override
  Future<ChildProfileMutationResult> update(
    ChildProfileUpdateRequest request,
  ) async => const ChildProfileMutationSucceeded(_activeSnapshot);

  @override
  Future<ChildProfileMutationResult> archive(
    ChildProfileArchiveRequest request,
  ) async {
    archiveCount += 1;
    return const ChildProfileMutationSucceeded(_archivedSnapshot);
  }
}
