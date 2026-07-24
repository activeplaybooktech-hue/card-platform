import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:test/test.dart';

void main() {
  test('semantic versions are not compared lexically', () {
    expect(
      AppVersion.parse('1.10.0').compareTo(AppVersion.parse('1.2.0')),
      greaterThan(0),
    );
  });

  test('unknown flag uses safe default', () {
    const FeatureFlagEvaluator evaluator = FeatureFlagEvaluator(
      FeatureFlagSnapshot(<String, Object?>{}),
    );
    expect(evaluator.value(FeatureFlagSafeDefaults.disableScanner), isTrue);
  });
}
