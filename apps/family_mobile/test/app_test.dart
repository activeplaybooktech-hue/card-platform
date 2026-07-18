import 'package:family_mobile/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('foundation shell declares synthetic boundaries', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FamilyMobileApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('SYNTHETIC_NON_PRODUCTION'), findsOneWidget);
    expect(find.text('Parent Mode shell'), findsOneWidget);
    expect(find.text('Child Play shell'), findsOneWidget);
  });
}
