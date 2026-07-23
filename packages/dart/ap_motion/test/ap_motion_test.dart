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
}
