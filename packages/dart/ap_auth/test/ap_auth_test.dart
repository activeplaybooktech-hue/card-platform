import 'package:ap_auth/ap_auth.dart';
import 'package:test/test.dart';

void main() {
  test('passkey proof is redacted when converted to text', () {
    const ApPasskeyProof proof = ApPasskeyProof('do-not-log-this-proof');

    expect(proof.value, 'do-not-log-this-proof');
    expect(proof.toString(), '[REDACTED]');
  });
}
