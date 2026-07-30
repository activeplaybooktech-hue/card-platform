import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects autoplay', () {
    const ApMotionSpec spec = ApMotionSpec(
      id: 'synthetic-motion',
      purpose: ApMotionPurpose.press,
      renderer: ApMotionRenderer.native,
      duration: Duration(milliseconds: 110),
      autoplay: true,
    );

    expect(
      const ApMotionPolicy().validate(spec),
      isA<ApFailed<ApMotionSpec>>(),
    );
  });

  test('signature motion resolves an explicit reduced-motion fallback', () {
    const ApMotionSpec spec = ApMotionSpec(
      id: 'card-portal-placeholder',
      purpose: ApMotionPurpose.cardPortal,
      renderer: ApMotionRenderer.native,
      duration: Duration(milliseconds: 750),
      reducedMotionFallbackId: 'card-portal-static',
    );

    final ApMotionSpec resolved = const ReducedMotionResolver(
      reduceMotion: true,
    ).resolve(spec);

    expect(resolved.id, 'card-portal-static');
    expect(resolved.duration, Duration.zero);
    expect(resolved.loop, isFalse);
  });

  test('uninstalled renderers fail closed', () {
    final MotionRouter router = MotionRouter(nativePlayer: MockMotionPlayer());
    expect(
      () => router.resolve(ApMotionRenderer.rive),
      throwsA(isA<UnsupportedError>()),
    );
  });

  test('rejects loops outside the bounded loading exception', () {
    const ApMotionSpec spec = ApMotionSpec(
      id: 'synthetic-motion',
      purpose: ApMotionPurpose.objectAlive,
      renderer: ApMotionRenderer.native,
      duration: Duration(milliseconds: 200),
      loop: true,
      reducedMotionFallbackId: 'synthetic-static',
    );

    expect(
      const ApMotionPolicy().validate(spec),
      isA<ApFailed<ApMotionSpec>>(),
    );
  });

  test('rejects a loop count above one', () {
    const ApMotionSpec spec = ApMotionSpec(
      id: 'synthetic-loading',
      purpose: ApMotionPurpose.loading,
      renderer: ApMotionRenderer.native,
      duration: Duration(milliseconds: 200),
      loop: true,
      maxLoopCount: 2,
    );

    expect(
      const ApMotionPolicy().validate(spec),
      isA<ApFailed<ApMotionSpec>>(),
    );
  });

  testWidgets('motion asset selects static content for reduced motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: ApMotionAsset(
            semanticLabel: 'Minh hoạ',
            animated: Text('Chuyển động'),
            reduced: Text('Hình tĩnh'),
          ),
        ),
      ),
    );

    expect(find.text('Hình tĩnh'), findsOneWidget);
    expect(find.text('Chuyển động'), findsNothing);
  });

  testWidgets('motion transform interpolates to the requested position', (
    WidgetTester tester,
  ) async {
    Offset offset = Offset.zero;
    late StateSetter update;
    const Key targetKey = ValueKey<String>('motion-target');

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              update = setState;
              return ApMotionTransform(
                offset: offset,
                turns: 0,
                duration: const Duration(milliseconds: 200),
                child: const SizedBox(key: targetKey, width: 40, height: 40),
              );
            },
          ),
        ),
      ),
    );
    final double start = tester.getTopLeft(find.byKey(targetKey)).dx;

    update(() => offset = const Offset(0.5, 0));
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(targetKey)).dx, start);

    await tester.pump(const Duration(milliseconds: 100));
    final double middle = tester.getTopLeft(find.byKey(targetKey)).dx;
    expect(middle, greaterThan(start));
    expect(middle, lessThan(start + 20));

    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(targetKey)).dx,
      closeTo(start + 20, 0.1),
    );
  });

  testWidgets('motion transform resolves immediately for reduced motion', (
    WidgetTester tester,
  ) async {
    Offset offset = Offset.zero;
    late StateSetter update;
    const Key targetKey = ValueKey<String>('reduced-motion-target');

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                update = setState;
                return ApMotionTransform(
                  offset: offset,
                  turns: 0.125,
                  duration: const Duration(milliseconds: 200),
                  child: const SizedBox(key: targetKey, width: 40, height: 40),
                );
              },
            ),
          ),
        ),
      ),
    );
    final double start = tester.getTopLeft(find.byKey(targetKey)).dx;

    update(() => offset = const Offset(0.5, 0));
    await tester.pump();

    expect(
      tester.getTopLeft(find.byKey(targetKey)).dx,
      closeTo(start + 20, 0.1),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });
}
