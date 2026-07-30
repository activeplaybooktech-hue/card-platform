import 'dart:io';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final class _BrandAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final Uint8List bytes = await File(
      '../../../design/brand/active-playbook-mark.png',
    ).readAsBytes();
    return ByteData.sublistView(bytes);
  }
}

void main() {
  test('mobile typography resolves the approved package font', () {
    expect(ApTypography.canonicalFamily, 'Be Vietnam Pro Variable');
    expect(ApTypography.family, ApTypography.canonicalFamily);
    expect(
      ApTypography.resolvedFamily,
      'packages/ap_design_system/Be Vietnam Pro Variable',
    );
    expect(
      ApTypography.theme(Colors.black).bodyMedium!.fontFamily,
      ApTypography.resolvedFamily,
    );
    expect(
      ApTypography.theme(Colors.black).bodySmall!.fontFamily,
      ApTypography.resolvedFamily,
    );
    expect(
      ApTypography.theme(Colors.black).titleLarge!.fontFamily,
      ApTypography.resolvedFamily,
    );
  });

  test('adaptive layout switches only at approved window-width boundaries', () {
    expect(
      ApAdaptiveLayout.fromWidth(599).widthClass,
      ApWindowWidthClass.compact,
    );
    expect(
      ApAdaptiveLayout.fromWidth(600).widthClass,
      ApWindowWidthClass.medium,
    );
    expect(
      ApAdaptiveLayout.fromWidth(839).horizontalPadding,
      ApLayoutTokens.mediumHorizontalPadding,
    );
    expect(
      ApAdaptiveLayout.fromWidth(840).widthClass,
      ApWindowWidthClass.expanded,
    );
    expect(
      ApAdaptiveLayout.fromWidth(1200).widthClass,
      ApWindowWidthClass.large,
    );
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
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.bySemanticsLabel('Đang hoàn tất'), findsOneWidget);
  });

  testWidgets('trust launch primitives share width, actions, and live status', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 768));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        home: ApTrustLaunchShell(
          child: Column(
            children: <Widget>[
              const ApTrustLaunchHeader(
                brandLabel: 'ACTIVE PLAYBOOK',
                statusLabel: 'Khởi động an toàn',
              ),
              const ApTrustStatusCard(
                title: 'Sẵn sàng',
                detail: 'Chưa có thay đổi nào',
                tone: ApTrustStatusTone.success,
                semanticLabel: 'Sẵn sàng. Chưa có thay đổi nào',
              ),
              ApTrustLaunchActions(
                primaryLabel: 'Tiếp tục',
                secondaryLabel: 'Để sau',
                onPrimary: () {},
                onSecondary: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-trust-launch-background')),
      ),
      const Size(1024, 768),
    );
    expect(
      tester.getSize(find.byType(ApTrustLaunchHeader)).width,
      closeTo(928, 0.01),
    );
    expect(
      tester.getTopRight(find.byType(ApTrustLaunchHeader)).dx -
          tester.getTopRight(find.text('Khởi động an toàn')).dx,
      closeTo(0, 0.01),
    );
    expect(find.byType(FilledButton), findsOneWidget);
    expect(
      find.bySemanticsLabel('Sẵn sàng. Chưa có thay đổi nào'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('trust identity shell owns the full resizable viewport', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 768));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        home: ApTrustIdentityShell(
          child: Column(
            children: <Widget>[
              const SizedBox(height: ApComponentTokens.buttonMinHeight),
              const ApTrustIdentityCopy(
                overline: 'DÀNH CHO NGƯỜI LỚN',
                title: 'Chào mừng bạn',
                message: 'Đăng nhập để tiếp tục.',
              ),
              const ApTrustIdentityFormSurface(child: Text('Biểu mẫu')),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-trust-identity-background')),
      ),
      const Size(1024, 768),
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
    expect(tester.takeException(), isNull);
  });

  testWidgets('verification header centers the supplied mark and keeps help', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 240));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _BrandAssetBundle(),
        child: MaterialApp(
          theme: ApTheme.light(),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(ApSpacing.mobileMargin),
              child: ApTrustVerificationHeader(
                backSemanticLabel: 'Quay lại',
                logoSemanticLabel: 'Active Playbook',
                helpLabel: 'Trợ giúp',
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byTooltip('Quay lại'), findsOneWidget);
    expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);
    expect(find.bySemanticsLabel('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings header keeps adaptive brand and help semantics', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 260));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _BrandAssetBundle(),
        child: MaterialApp(
          theme: ApTheme.light(),
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(ApSpacing.mobileMargin),
              child: ApTrustSettingsHeader(
                backSemanticLabel: 'Quay lại tài khoản',
                logoSemanticLabel: 'Active Playbook',
                helpLabel: 'Trợ giúp',
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.bySemanticsLabel('Active Playbook')).dy,
      greaterThan(tester.getTopLeft(find.bySemanticsLabel('Trợ giúp')).dy),
    );
    expect(find.byTooltip('Quay lại tài khoản'), findsOneWidget);
    expect(find.bySemanticsLabel('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verification header reflows at large text on compact widths', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 260));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _BrandAssetBundle(),
        child: MaterialApp(
          theme: ApTheme.light(),
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(ApSpacing.mobileMargin),
              child: ApTrustVerificationHeader(
                backSemanticLabel: 'Quay lại',
                logoSemanticLabel: 'Active Playbook',
                helpLabel: 'Trợ giúp',
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.bySemanticsLabel('Active Playbook')).dy,
      greaterThan(tester.getTopLeft(find.bySemanticsLabel('Trợ giúp')).dy),
    );
    expect(find.byTooltip('Quay lại'), findsOneWidget);
    expect(find.bySemanticsLabel('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('household header uses the mark and reflows at large text', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 260));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _BrandAssetBundle(),
        child: MaterialApp(
          theme: ApTheme.light(),
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(ApSpacing.mobileMargin),
              child: ApTrustHouseholdHeader(
                backSemanticLabel: 'Quay lại phần giải thích dữ liệu',
                logoSemanticLabel: 'Active Playbook',
                helpLabel: 'Trợ giúp',
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.bySemanticsLabel('Active Playbook')).dy,
      greaterThan(tester.getTopLeft(find.bySemanticsLabel('Trợ giúp')).dy),
    );
    expect(find.byTooltip('Quay lại phần giải thích dữ liệu'), findsOneWidget);
    expect(find.bySemanticsLabel('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('data header uses the lockup and reflows at large text', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 260));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _BrandAssetBundle(),
        child: MaterialApp(
          theme: ApTheme.light(),
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(ApSpacing.mobileMargin),
              child: ApTrustDataHeader(
                backSemanticLabel: 'Quay lại',
                logoSemanticLabel: 'Active Playbook',
                helpLabel: 'Trợ giúp',
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.bySemanticsLabel('Active Playbook')).dy,
      greaterThan(tester.getTopLeft(find.bySemanticsLabel('Trợ giúp')).dy),
    );
    expect(find.byTooltip('Quay lại'), findsOneWidget);
    expect(find.bySemanticsLabel('Trợ giúp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'primary action keeps decorative trailing icon out of semantics',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ApTheme.light(),
          home: const Scaffold(
            body: ApPrimaryButton(
              label: 'Tiếp tục',
              trailingIcon: Icons.arrow_forward_rounded,
            ),
          ),
        ),
      );

      expect(find.byType(Icon), findsOneWidget);
      expect(find.bySemanticsLabel('Tiếp tục'), findsOneWidget);
    },
  );

  testWidgets('trust launch header reflows instead of truncating large text', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 240));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(ApSpacing.mobileMargin),
            child: ApTrustLaunchHeader(
              brandLabel: 'ACTIVE PLAYBOOK',
              statusLabel: 'Khởi động an toàn',
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Khởi động an toàn')).dy,
      greaterThan(tester.getTopLeft(find.text('ACTIVE PLAYBOOK')).dy),
    );
    expect(tester.takeException(), isNull);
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
                ApSwitch(
                  label: 'Giảm chuyển động',
                  description: 'Giữ nguyên nội dung và thao tác',
                  value: true,
                ),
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
    expect(find.text('Giữ nguyên nội dung và thao tác'), findsOneWidget);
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

  testWidgets(
    'select and radio controls expose validation and adaptive tiles',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ApTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: Column(
                children: <Widget>[
                  const ApSelectField(
                    label: 'Nhóm tuổi',
                    hintText: 'Chọn nhóm tuổi',
                    items: <String, String>{'36_47': '36–47 tháng'},
                    helperText: 'Không cần ngày sinh chính xác.',
                    errorText: 'Hãy chọn nhóm tuổi.',
                  ),
                  ApRadioGroup<String>(
                    label: 'Ngôn ngữ',
                    value: null,
                    columns: 3,
                    options: const <ApRadioOption<String>>[
                      ApRadioOption<String>(value: 'vi', label: 'Tiếng Việt'),
                      ApRadioOption<String>(value: 'mix', label: 'Việt + Anh'),
                      ApRadioOption<String>(value: 'en', label: 'Tiếng Anh'),
                    ],
                    errorText: 'Hãy chọn ngôn ngữ.',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hãy chọn nhóm tuổi.'), findsOneWidget);
      expect(find.text('Hãy chọn ngôn ngữ.'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Parent Home shell owns the viewport and header reflows', (
    WidgetTester tester,
  ) async {
    const Size viewport = Size(320, 800);
    await tester.binding.setSurfaceSize(viewport);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ApTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: viewport,
            textScaler: const TextScaler.linear(2),
          ),
          child: child!,
        ),
        home: ApParentHomeShell(
          child: Column(
            children: <Widget>[
              ApParentHomeHeader(
                logoSemanticLabel: 'Active Playbook',
                helpLabel: 'Trợ giúp',
                onHelp: () {},
              ),
              const Text('Không gian gia đình'),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      tester.getSize(
        find.byKey(const ValueKey<String>('ap-parent-home-background')),
      ),
      viewport,
    );
    expect(find.bySemanticsLabel('Active Playbook'), findsOneWidget);
    expect(find.text('Trợ giúp'), findsOneWidget);
    expect(find.text('Không gian gia đình'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
