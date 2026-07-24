import 'package:ap_design_system/ap_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ApBreakpointPolicy breakpoints = ApBreakpointPolicy(
    medium: 600,
    expanded: 840,
  );

  test('classifies compact, medium and expanded widths', () {
    expect(breakpoints.classify(390), ApWindowClass.compact);
    expect(breakpoints.classify(600), ApWindowClass.medium);
    expect(breakpoints.classify(1024), ApWindowClass.expanded);
  });

  test('touch target enforces minimum dimensions', () {
    const ApTouchTargetPolicy policy = ApTouchTargetPolicy();
    expect(policy.accepts(const Size(44, 44)), isTrue);
    expect(policy.accepts(const Size(43, 48)), isFalse);
  });

  test('reduced motion resolves to zero duration', () {
    expect(
      const ApReducedMotionPolicy().resolve(
        Duration(milliseconds: 320),
        reduceMotion: true,
      ),
      Duration.zero,
    );
  });

  test('supports required text scales', () {
    const ApTextScalePolicy policy = ApTextScalePolicy();
    for (final double scale in <double>[1, 1.3, 2]) {
      expect(policy.isSupported(scale), isTrue);
    }
  });
}
