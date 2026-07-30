import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/child_profile_creation/application/child_profile_creation_controller.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:family_mobile/features/household/child_profile_creation/presentation/child_profile_creation_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('default asks only for the released minimum data', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);

    expect(find.byType(ApTrustHouseholdHeader), findsOneWidget);
    expect(find.text('Tạo hồ sơ cho bé'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    expect(find.text('Không bắt buộc'), findsOneWidget);
    expect(find.text('Tiếng Việt'), findsOneWidget);
    expect(find.text('Việt + Anh'), findsOneWidget);
    expect(find.text('Tiếng Anh'), findsOneWidget);
    expect(find.text('Bé không có tài khoản đăng nhập riêng.'), findsOneWidget);
  });

  testWidgets('opening the production-ready screen sends no command', (
    WidgetTester tester,
  ) async {
    final _CountingGateway gateway = _CountingGateway();
    await _pumpScreen(tester, gateway: gateway);

    expect(gateway.count, 0);
    expect(find.text('Hồ sơ đã được tạo'), findsNothing);
  });

  testWidgets('valid choices review before one explicit POST', (
    WidgetTester tester,
  ) async {
    final _CountingGateway gateway = _CountingGateway();
    var completed = 0;
    await _pumpScreen(
      tester,
      gateway: gateway,
      onCompleted: (_) => completed += 1,
    );

    await tester.enterText(find.byType(TextField), 'Mây');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('36–47 tháng').last);
    await tester.pumpAndSettle();
    final Finder vietnameseChoice = find.ancestor(
      of: find.text('Tiếng Việt'),
      matching: find.byType(ChoiceChip),
    );
    await tester.ensureVisible(vietnameseChoice);
    await tester.tap(vietnameseChoice);
    await tester.pump();
    await _tapPrimary(tester, 'Tạo hồ sơ');

    expect(find.text('Thông tin này đã đúng chưa?'), findsOneWidget);
    expect(gateway.count, 0);

    await _tapPrimary(tester, 'Tạo hồ sơ');
    await tester.pumpAndSettle();
    expect(gateway.count, 1);
    expect(find.text('Đã tạo hồ sơ cho Mây'), findsOneWidget);
    expect(completed, 0);

    await _tapPrimary(tester, 'Tiếp tục');
    expect(completed, 1);
  });

  testWidgets('missing required values exposes both inline errors', (
    WidgetTester tester,
  ) async {
    await _pumpView(
      tester,
      model: _model(
        failureReason: ChildProfileCreationFailureReason.minimumData,
        screenState:
            const ApScreenRecoverableError<ChildProfileCreationReceipt>(
              ApFailure(code: ApErrorCode.validation, message: 'synthetic'),
            ),
        fieldIssues: const <ChildProfileFieldIssue>{
          ChildProfileFieldIssue.ageRequired,
          ChildProfileFieldIssue.languageRequired,
        },
      ),
    );

    expect(find.text('Hãy chọn nhóm tuổi để tiếp tục.'), findsOneWidget);
    expect(find.text('Hãy chọn ngôn ngữ để tiếp tục.'), findsOneWidget);
    expect(find.text('Hồ sơ chưa được tạo'), findsOneWidget);
  });

  testWidgets('denied and expired states hide local child fields', (
    WidgetTester tester,
  ) async {
    for (final ChildProfileCreationModel model in <ChildProfileCreationModel>[
      _model(
        failureReason: ChildProfileCreationFailureReason.accessDenied,
        screenState:
            const ApScreenPermissionDenied<ChildProfileCreationReceipt>(),
      ),
      _model(
        failureReason: ChildProfileCreationFailureReason.sessionExpired,
        screenState:
            const ApScreenSessionExpired<ChildProfileCreationReceipt>(),
      ),
    ]) {
      await _pumpView(tester, model: model);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Mây'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('all applicable result states explain the data effect', (
    WidgetTester tester,
  ) async {
    for (final _StateCopyCase candidate in <_StateCopyCase>[
      _StateCopyCase(
        model: _model(),
        title: 'Tạo hồ sơ cho bé',
        effect: 'Chưa có thông tin nào được lưu',
      ),
      _StateCopyCase(
        model: _model(
          screenState: const ApScreenLoading<ChildProfileCreationReceipt>(),
        ),
        title: 'Đang lưu thông tin cho bé',
        effect: 'Hồ sơ chỉ xuất hiện sau khi việc lưu hoàn tất.',
      ),
      _StateCopyCase(
        model: _model(
          step: ChildProfileCreationStep.success,
          screenState: const ApScreenContent<ChildProfileCreationReceipt>(
            _receipt,
          ),
        ),
        title: 'Đã tạo hồ sơ cho Mây',
        effect: 'Không có tài khoản đăng nhập riêng nào được tạo cho bé.',
      ),
      _StateCopyCase(
        model: _model(
          failureReason: ChildProfileCreationFailureReason.timeout,
          screenState:
              const ApScreenRecoverableError<ChildProfileCreationReceipt>(
                ApFailure(
                  code: ApErrorCode.timeout,
                  message: 'synthetic',
                  retryable: true,
                ),
              ),
        ),
        title: 'Chưa thể xác nhận kết quả',
        effect: 'không tạo yêu cầu mới',
      ),
      _StateCopyCase(
        model: _model(
          failureReason: ChildProfileCreationFailureReason.auditFailed,
          screenState: const ApScreenBlockingError<ChildProfileCreationReceipt>(
            ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
          ),
        ),
        title: 'Chưa thể tạo hồ sơ lúc này',
        effect: 'Các hồ sơ hiện có của gia đình vẫn giữ nguyên.',
      ),
      _StateCopyCase(
        model: _model(
          failureReason: ChildProfileCreationFailureReason.offline,
          screenState:
              const ApScreenOfflineWithoutCache<ChildProfileCreationReceipt>(),
        ),
        title: 'Kết nối lại để tạo hồ sơ',
        effect: 'mới chỉ hiển thị trên màn này',
      ),
      _StateCopyCase(
        model: _model(
          failureReason: ChildProfileCreationFailureReason.accessDenied,
          screenState:
              const ApScreenPermissionDenied<ChildProfileCreationReceipt>(),
        ),
        title: 'Bạn chưa thể tạo hồ sơ',
        effect: 'Không có hồ sơ nào được tạo',
      ),
      _StateCopyCase(
        model: _model(
          failureReason: ChildProfileCreationFailureReason.sessionExpired,
          screenState:
              const ApScreenSessionExpired<ChildProfileCreationReceipt>(),
        ),
        title: 'Lần đăng nhập đã hết hạn',
        effect: 'Thông tin vừa nhập chưa được gửi hoặc lưu.',
      ),
      _StateCopyCase(
        model: _model(step: ChildProfileCreationStep.confirmation),
        title: 'Thông tin này đã đúng chưa?',
        effect: 'Chưa có gì được lưu',
      ),
    ]) {
      await _pumpView(tester, model: candidate.model);
      expect(find.text(candidate.title), findsOneWidget);
      expect(find.textContaining(candidate.effect), findsWidgets);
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
        find.text('Bé không có tài khoản đăng nhập riêng.'),
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Tạo hồ sơ cho bé'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('short viewport and keyboard keep the form scrollable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, surfaceSize: const Size(390, 520));
    await tester.ensureVisible(find.byType(TextField));
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Để sau'),
      ApSpacing.groupLarge,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Để sau'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet uses one full background and a constrained rail', (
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

  testWidgets('large text stacks language choices and keeps action reachable', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester, textScale: 2, surfaceSize: const Size(320, 800));
    await tester.scrollUntilVisible(
      find.text('Để sau'),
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

  testWidgets('visible and semantics copy has no internal vocabulary', (
    WidgetTester tester,
  ) async {
    await _pumpView(tester);
    final RegExp prohibited = RegExp(
      r'\b(section|state|actor|fixture|token|backend|frontend|api|payload|'
      r'telemetry|session|recovery|fallback|challenge|factor|registry|'
      r'policy|scope|role)\b',
      caseSensitive: false,
    );
    final Iterable<String> text = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text widget) => widget.data ?? '')
        .where((String value) => value.isNotEmpty);
    final Iterable<String> semantics = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((Semantics widget) => widget.properties.label ?? '')
        .where((String value) => value.isNotEmpty);

    expect(text.where(prohibited.hasMatch), isEmpty);
    expect(semantics.where(prohibited.hasMatch), isEmpty);
  });
}

const ChildProfileCreationContext _context = ChildProfileCreationContext(
  familyId: '70000000-0000-4000-8000-000000000010',
);

const ChildProfileCreationReceipt _receipt = ChildProfileCreationReceipt(
  childProfileId: '71000000-0000-4000-8000-000000000010',
  familyId: '70000000-0000-4000-8000-000000000010',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  version: 1,
);

ChildProfileCreationModel _model({
  ChildProfileCreationStep step = ChildProfileCreationStep.edit,
  ApScreenState<ChildProfileCreationReceipt> screenState =
      const ApScreenInitial<ChildProfileCreationReceipt>(),
  Set<ChildProfileFieldIssue> fieldIssues = const <ChildProfileFieldIssue>{},
  ChildProfileCreationFailureReason? failureReason,
}) => ChildProfileCreationModel(
  context: _context,
  draft: const ChildProfileDraft(
    nickname: 'Mây',
    ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
    languageMode: ChildLanguageMode.vietnamese,
  ),
  step: step,
  screenState: screenState,
  fieldIssues: fieldIssues,
  failureReason: failureReason,
);

Future<void> _pumpView(
  WidgetTester tester, {
  ChildProfileCreationModel? model,
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  final ChildProfileCreationModel resolved = model ?? _emptyModel;
  final TextEditingController controller = TextEditingController(
    text: resolved.draft.nickname,
  );
  addTearDown(controller.dispose);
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
      home: ChildProfileCreationView(
        model: resolved,
        nicknameController: controller,
        onBack: () {},
        onHelp: () {},
        onNicknameChanged: (_) {},
        onAgeChanged: (_) {},
        onLanguageChanged: (_) {},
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
  required ChildProfileCreationGateway gateway,
  ValueChanged<ChildProfileCreationReceipt>? onCompleted,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        childProfileCreationGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp(
        theme: ApTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChildProfileCreationScreen(
          routeContext: _context,
          onBack: () {},
          onHelp: () {},
          onSignIn: () {},
          onCompleted: onCompleted ?? (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _tapPrimary(WidgetTester tester, String label) async {
  final Finder action = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(action.last);
  await tester.tap(action.last);
  await tester.pump();
}

const ChildProfileCreationModel _emptyModel = ChildProfileCreationModel(
  context: _context,
  draft: ChildProfileDraft(),
  step: ChildProfileCreationStep.edit,
  screenState: ApScreenInitial<ChildProfileCreationReceipt>(),
);

final class _CountingGateway implements ChildProfileCreationGateway {
  var count = 0;

  @override
  Future<ChildProfileCreationGatewayResult> create(
    ChildProfileCreationRequest request,
  ) async {
    count += 1;
    return ChildProfileCreationGatewaySucceeded(
      ChildProfileCreationReceipt(
        childProfileId: _receipt.childProfileId,
        familyId: request.familyId,
        nickname: request.nickname,
        ageBand: request.ageBand,
        languageMode: request.languageMode,
        version: 1,
      ),
    );
  }
}

final class _StateCopyCase {
  const _StateCopyCase({
    required this.model,
    required this.title,
    required this.effect,
  });

  final ChildProfileCreationModel model;
  final String title;
  final String effect;
}
