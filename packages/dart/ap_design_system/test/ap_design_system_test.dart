import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mobile typography uses the approved system fallback', () {
    expect(ApTypography.canonicalFamily, 'Be Vietnam Pro Variable');
    expect(ApTypography.family, isNull);
  });

  testWidgets('primary action exposes disabled loading semantics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        home: const ApPageScaffold(
          body: ApPrimaryButton(
            label: 'Tiếp tục',
            loading: true,
            loadingSemanticLabel: 'Đang hoàn tất',
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    expect(find.bySemanticsLabel('Đang hoàn tất'), findsOneWidget);
  });

  testWidgets('large text theme scales body text', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(largeText: true),
        home: const Text('SYNTHETIC_NON_PRODUCTION'),
      ),
    );

    final BuildContext context = tester.element(
      find.text('SYNTHETIC_NON_PRODUCTION'),
    );
    expect(Theme.of(context).textTheme.bodyMedium!.fontSize, greaterThan(16));
  });

  testWidgets('every action variant exposes its caller-provided label', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        home: const ApSafeScrollView(
          child: Column(
            children: <Widget>[
              ApPrimaryButton(label: 'Tiếp tục'),
              ApSecondaryButton(label: 'Để sau'),
              ApTertiaryButton(label: 'Tìm hiểu thêm'),
              ApDestructiveButton(label: 'Xoá bản minh hoạ'),
              ApIconButton(icon: Icons.close, semanticLabel: 'Đóng'),
              ApBackButton(semanticLabel: 'Quay lại'),
              ApCloseButton(semanticLabel: 'Đóng cửa sổ'),
              ApScanButton(label: 'Mở máy ảnh'),
              ApActionButton(label: 'Lưu thay đổi', state: ApActionIdle()),
            ],
          ),
        ),
      ),
    );

    for (final String label in <String>[
      'Tiếp tục',
      'Để sau',
      'Tìm hiểu thêm',
      'Xoá bản minh hoạ',
      'Mở máy ảnh',
      'Lưu thay đổi',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    for (final String label in <String>['Đóng', 'Quay lại', 'Đóng cửa sổ']) {
      expect(find.byTooltip(label), findsOneWidget);
    }
  });

  testWidgets('input and feedback families preserve accessible copy', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        home: const Scaffold(
          body: ApSafeScrollView(
            child: Column(
              children: <Widget>[
                ApTextField(label: 'Tên hiển thị'),
                ApOtpField(label: 'Mã xác nhận', length: 6),
                ApSearchField(
                  label: 'Tìm nội dung',
                  iconSemanticLabel: 'Biểu tượng tìm kiếm',
                ),
                ApSelectField(
                  label: 'Ngôn ngữ',
                  items: <String, String>{'vi': 'Tiếng Việt'},
                ),
                ApCheckbox(label: 'Tôi đã đọc', value: false),
                ApSwitch(label: 'Giảm chuyển động', value: true),
                ApRadioGroup<String>(
                  label: 'Cách hiển thị',
                  options: <ApRadioOption<String>>[
                    ApRadioOption<String>(value: 'gentle', label: 'Nhẹ nhàng'),
                  ],
                  value: 'gentle',
                ),
                ApFormSection(
                  title: 'Thông tin',
                  children: <Widget>[Text('Nội dung minh hoạ')],
                ),
                ApInlineFieldError(message: 'Hãy kiểm tra lại'),
                ApInlineMessage(
                  message: 'Thông tin chung',
                  semanticLabel: 'Thông tin chung',
                ),
                ApTrustNotice(
                  message: 'Dữ liệu chưa bị thay đổi',
                  semanticLabel: 'Thông tin quan trọng',
                ),
                ApPrivacyNotice(
                  message: 'Máy ảnh không lưu khung hình',
                  semanticLabel: 'Thông tin riêng tư',
                ),
                ApStatusBanner(message: 'Đã lưu', semanticLabel: 'Đã lưu'),
                ApOfflineBanner(
                  message: 'Không có kết nối mạng',
                  semanticLabel: 'Không có kết nối mạng',
                ),
                ApProgressBar(semanticLabel: 'Đã hoàn thành một nửa'),
                ApCircularProgress(semanticLabel: 'Đang tải nội dung'),
                ApSkeletonBlock(
                  semanticLabel: 'Đang chuẩn bị nội dung',
                  height: ApComponentTokens.progressSize,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    for (final String label in <String>[
      'Biểu tượng tìm kiếm',
      'Cách hiển thị',
      'Thông tin chung',
      'Thông tin quan trọng',
      'Thông tin riêng tư',
      'Đã lưu',
      'Không có kết nối mạng',
      'Đã hoàn thành một nửa',
      'Đang tải nội dung',
      'Đang chuẩn bị nội dung',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('layout, headers, and shells retain accessible titles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        home: const ApParentShell(
          title: 'Khu vực phụ huynh',
          body: ApSafeScrollView(
            child: Column(
              children: <Widget>[
                ApSection(title: 'Lựa chọn', child: Text('Nội dung')),
                ApCard(child: Text('Thẻ minh hoạ')),
                ApDialog(
                  title: 'Xác nhận',
                  description: 'Hãy kiểm tra trước khi tiếp tục.',
                  actions: <Widget>[],
                ),
                ApBottomSheet(
                  title: 'Thông tin bổ sung',
                  child: Text('Chi tiết'),
                ),
                ApBottomActionArea(child: Text('Hành động cuối trang')),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Khu vực phụ huynh'), findsOneWidget);
    expect(find.text('Lựa chọn'), findsOneWidget);
    expect(find.text('Xác nhận'), findsOneWidget);
    expect(find.text('Thông tin bổ sung'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('snackbar announces caller-provided copy', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () => ApSnackbar.show(context, message: 'Đã lưu'),
              child: const Text('Mở thông báo'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở thông báo'));
    await tester.pump();

    expect(find.bySemanticsLabel('Đã lưu'), findsOneWidget);
  });

  testWidgets('explicit header variants expose titles and controls', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: <Widget>[
              const SizedBox(
                height: ApComponentTokens.buttonMinHeight,
                child: ApBrandHeader(title: 'Active Playbook'),
              ),
              const SizedBox(
                height: ApComponentTokens.buttonMinHeight,
                child: ApParentAppBar(title: 'Khu vực phụ huynh'),
              ),
              SizedBox(
                height: ApComponentTokens.buttonMinHeight,
                child: ApPlayHeader(
                  title: 'Khoảnh khắc khám phá',
                  backLabel: 'Quay lại',
                ),
              ),
              SizedBox(
                height: ApComponentTokens.buttonMinHeight,
                child: ApScanOverlayHeader(
                  title: 'Quét thẻ',
                  closeLabel: 'Đóng máy ảnh',
                ),
              ),
              SizedBox(
                height: ApComponentTokens.buttonMinHeight,
                child: ApModalHeader(
                  title: 'Thông tin',
                  closeLabel: 'Đóng cửa sổ',
                ),
              ),
              const SizedBox(
                height: ApComponentTokens.buttonMinHeight,
                child: ApTrustCenterHeader(title: 'Quyền riêng tư'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Active Playbook'), findsOneWidget);
    expect(find.text('Khu vực phụ huynh'), findsOneWidget);
    expect(find.text('Khoảnh khắc khám phá'), findsOneWidget);
    expect(find.text('Quét thẻ'), findsOneWidget);
    expect(find.text('Thông tin'), findsOneWidget);
    expect(find.text('Quyền riêng tư'), findsOneWidget);
    expect(find.byTooltip('Quay lại'), findsOneWidget);
    expect(find.byTooltip('Đóng máy ảnh'), findsOneWidget);
    expect(find.byTooltip('Đóng cửa sổ'), findsOneWidget);
  });
}
