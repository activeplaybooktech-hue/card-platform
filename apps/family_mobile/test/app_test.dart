import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('foundation shell explains its synthetic boundary in Vietnamese', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: FamilyMobileApp()));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Bản minh hoạ này không kết nối tài khoản, máy ảnh hoặc dữ liệu thật.',
      ),
      findsOneWidget,
    );
    expect(find.text('Khu vực phụ huynh'), findsOneWidget);
    expect(find.text('Khu vực vui chơi'), findsOneWidget);
  });

  testWidgets('dynamic demonstration reaches the parent handoff', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: FamilyMobileApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khu vực vui chơi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bắt đầu khoảnh khắc minh hoạ'));
    await tester.pumpAndSettle();

    expect(find.text('Đã đến điểm dừng'), findsOneWidget);
    expect(find.text('Tiếp tục cùng phụ huynh'), findsOneWidget);
  });

  testWidgets(
    'development gallery renders supplied logos only through ApLogo',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: FamilyMobileApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem thư viện thành phần'));
      await tester.pumpAndSettle();

      expect(find.byType(ApLogo), findsNWidgets(3));
      expect(find.bySemanticsLabel('Active Playbook'), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('production composition omits development navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FamilyMobileApp(includeDevelopmentRoutes: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Xem thư viện thành phần'), findsNothing);
    expect(find.text('Xem các cách ứng dụng phản hồi'), findsNothing);
    expect(find.text('Xem mẫu chữ tiếng Việt'), findsNothing);
    expect(find.text('Xem chuyển động minh hoạ'), findsNothing);
  });
}
