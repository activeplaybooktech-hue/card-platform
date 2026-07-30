import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/run_family_mobile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the development flavor composes synthetic providers', () {
    expect(usesSyntheticMobileProviders(ApFlavor.dev), isTrue);
    expect(usesSyntheticMobileProviders(ApFlavor.staging), isFalse);
    expect(usesSyntheticMobileProviders(ApFlavor.prod), isFalse);
  });
}
