import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:test/test.dart';

void main() {
  test('redacts secret-like telemetry keys', () {
    expect(
      redactTelemetryAttributes(<String, Object?>{
        'token': 'must-not-leak',
        'state': 'synthetic',
      }),
      <String, Object?>{'token': '[REDACTED]', 'state': 'synthetic'},
    );
  });

  test('redacts nested sensitive values', () {
    expect(
      const PrivacyRedactor().redact(<String, Object?>{
        'nested': <String, Object?>{'paymentPayload': 'must-not-leak'},
      }),
      <String, Object?>{
        'nested': <String, Object?>{'paymentPayload': '[REDACTED]'},
      },
    );
  });
}
