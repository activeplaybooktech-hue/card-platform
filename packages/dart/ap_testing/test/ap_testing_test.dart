import 'package:ap_testing/ap_testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fixture factory marks every record synthetic', () {
    expect(
      const FixtureFactory().record(id: 'fixture-1')['fixtureMarker'],
      syntheticFixtureMarker,
    );
  });
}
