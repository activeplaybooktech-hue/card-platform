import 'package:ap_design_system/ap_design_system.dart';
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
        home: const ApScaffold(
          title: 'Synthetic fixture',
          body: ApPrimaryButton(label: 'Tiếp tục', loading: true),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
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
}
