import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:test/test.dart';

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

    expect(
      const ReducedMotionResolver(reduceMotion: true).resolveAssetId(spec),
      'card-portal-static',
    );
  });

  test('uninstalled renderers fail closed', () {
    final MotionRouter router = MotionRouter(nativePlayer: MockMotionPlayer());
    expect(
      () => router.resolve(ApMotionRenderer.rive),
      throwsA(isA<UnsupportedError>()),
    );
  });
}
