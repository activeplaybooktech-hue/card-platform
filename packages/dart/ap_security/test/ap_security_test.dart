import 'package:ap_security/ap_security.dart';
import 'package:test/test.dart';

void main() {
  test('integrity hint alone does not hard block', () {
    expect(
      const SecureOperationPolicy().evaluate(
        integrity: AppIntegritySignal.compromisedHint,
        serverAllowsOperation: true,
      ),
      AppIntegrityDecision.allowWithReducedTrust,
    );
  });
}
