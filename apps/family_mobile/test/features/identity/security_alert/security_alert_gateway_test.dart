import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/identity/security_alert/data/security_alert_gateways.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unconfigured production gateway fails closed', () async {
    const UnavailableSecurityAlertGateway gateway =
        UnavailableSecurityAlertGateway();

    final SecurityAlertLoadResult load = await gateway.load(
      const SecurityAlertLoadRequest(
        context: SecurityAlertContext(alertId: _alertId),
        correlationId: ApCorrelationId('correlation-load'),
      ),
    );
    final AcknowledgeSecurityAlertResult acknowledge = await gateway
        .acknowledge(
          const AcknowledgeSecurityAlertRequest(
            alertId: _alertId,
            expectedVersion: 4,
            correlationId: ApCorrelationId('correlation-command'),
            idempotencyKey: ApIdempotencyKey('idempotency-command'),
          ),
        );

    expect(load, isA<SecurityAlertLoadFailed>());
    expect(
      (load as SecurityAlertLoadFailed).reason,
      SecurityAlertFailureReason.contractUnavailable,
    );
    expect(acknowledge, isA<AcknowledgeSecurityAlertFailed>());
    expect(
      (acknowledge as AcknowledgeSecurityAlertFailed).reason,
      SecurityAlertFailureReason.contractUnavailable,
    );
  });

  test('Core API adapter loads the released in-app alert projection', () async {
    final _StubApiClient client = _StubApiClient(
      const ApApiResponse<Object?>(statusCode: 200, body: _unreadAlert),
    );

    final SecurityAlertLoadResult result =
        await CoreApiSecurityAlertGateway(client: client).load(
          const SecurityAlertLoadRequest(
            context: SecurityAlertContext(alertId: _alertId),
            correlationId: ApCorrelationId('correlation-load'),
          ),
        );

    expect(result, isA<SecurityAlertLoadSucceeded>());
    final SecurityAlertSnapshot snapshot =
        (result as SecurityAlertLoadSucceeded).snapshot!;
    expect(snapshot.devicePlatform, SecurityAlertDevicePlatform.android);
    expect(snapshot.seenAtUtc, isNull);
    expect(client.request?.method, ApHttpMethod.get);
    expect(client.request?.path, '/v1/me/security-alerts/$_alertId');
  });

  test('Core API adapter acknowledges without resolving the alert', () async {
    final _StubApiClient client = _StubApiClient(
      const ApApiResponse<Object?>(statusCode: 200, body: _acknowledgedAlert),
    );

    final AcknowledgeSecurityAlertResult result =
        await CoreApiSecurityAlertGateway(client: client).acknowledge(
          const AcknowledgeSecurityAlertRequest(
            alertId: _alertId,
            expectedVersion: 4,
            correlationId: ApCorrelationId('correlation-command'),
            idempotencyKey: ApIdempotencyKey('idempotency-command'),
          ),
        );

    expect(result, isA<AcknowledgeSecurityAlertSucceeded>());
    expect(client.request?.method, ApHttpMethod.post);
    expect(
      client.request?.path,
      '/v1/me/security-alerts/$_alertId/acknowledge',
    );
    expect(client.request?.body, const <String, Object?>{
      'expected_version': 4,
    });
    expect(client.request?.idempotencyKey?.value, 'idempotency-command');
  });

  test(
    'development fixture is deterministic and validates route binding',
    () async {
      const SyntheticSecurityAlertGateway gateway =
          SyntheticSecurityAlertGateway(latency: Duration.zero);

      final SecurityAlertLoadResult valid = await gateway.load(
        const SecurityAlertLoadRequest(
          context: SecurityAlertContext(alertId: _alertId),
          correlationId: ApCorrelationId('correlation-valid'),
        ),
      );
      final SecurityAlertLoadResult invalid = await gateway.load(
        const SecurityAlertLoadRequest(
          context: SecurityAlertContext(alertId: 'not-an-opaque-reference'),
          correlationId: ApCorrelationId('correlation-invalid'),
        ),
      );

      expect(valid, isA<SecurityAlertLoadSucceeded>());
      expect(
        (valid as SecurityAlertLoadSucceeded).snapshot?.deviceId,
        '70000000-0000-4000-8000-000000000042',
      );
      expect(invalid, isA<SecurityAlertLoadFailed>());
      expect(
        (invalid as SecurityAlertLoadFailed).reason,
        SecurityAlertFailureReason.invalidContext,
      );
    },
  );
}

const String _alertId = '44000000-0000-4000-8000-000000000044';
const String _deviceId = '70000000-0000-4000-8000-000000000042';
const Map<String, Object?> _unreadAlert = <String, Object?>{
  'alert_id': _alertId,
  'alert_type': 'NEW_DEVICE',
  'channel': 'IN_APP',
  'status': 'UNREAD',
  'device_id': _deviceId,
  'device_platform': 'ANDROID',
  'occurred_at': '2026-07-28T09:42:00.000Z',
  'observed_at': '2026-07-28T09:45:00.000Z',
  'seen_at': null,
  'version': 4,
  'access': 'MANAGE',
};

const Map<String, Object?> _acknowledgedAlert = <String, Object?>{
  'alert_id': _alertId,
  'alert_type': 'NEW_DEVICE',
  'channel': 'IN_APP',
  'status': 'ACKNOWLEDGED',
  'device_id': _deviceId,
  'device_platform': 'ANDROID',
  'occurred_at': '2026-07-28T09:42:00.000Z',
  'observed_at': '2026-07-28T09:45:00.000Z',
  'seen_at': '2026-07-28T09:46:00.000Z',
  'version': 5,
  'access': 'MANAGE',
};

final class _StubApiClient implements ApApiClient {
  _StubApiClient(this.response);

  final ApApiResponse<Object?> response;
  ApApiRequest? request;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    this.request = request;
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(
        statusCode: response.statusCode,
        body: response.body as T,
      ),
    );
  }
}
