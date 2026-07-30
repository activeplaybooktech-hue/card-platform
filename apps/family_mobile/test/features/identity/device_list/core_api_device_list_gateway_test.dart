import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/device_list/data/device_list_gateways.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const DeviceListRequest request = DeviceListRequest(
    context: DeviceListContext(currentDeviceId: _currentDeviceId),
    correlationId: ApCorrelationId(_correlationId),
  );

  test(
    'adapter reads the released device path with correlation only',
    () async {
      final _StubApiClient client = _StubApiClient.response(
        statusCode: 200,
        body: _deviceBody,
      );

      final DeviceListGatewayResult result = await CoreApiDeviceListGateway(
        client: client,
        clock: _clock,
      ).load(request);

      expect(result, isA<DeviceListGatewaySucceeded>());
      expect(client.request?.method, ApHttpMethod.get);
      expect(client.request?.path, '/v1/me/devices');
      expect(client.request?.correlationId.value, _correlationId);
      expect(client.request?.idempotencyKey, isNull);
      expect(client.request?.body, isNull);

      final DeviceListSnapshot snapshot =
          (result as DeviceListGatewaySucceeded).snapshot;
      expect(snapshot.devices, hasLength(3));
      expect(snapshot.devices.first.deviceId, _currentDeviceId);
      expect(snapshot.devices.first.isCurrentDevice, isTrue);
      expect(snapshot.devices.last.trustState, AdultDeviceTrustState.revoked);
      expect(snapshot.updatedAtUtc, _updatedAt);
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(401, DeviceListFailureReason.sessionExpired),
    const _FailureCase(403, DeviceListFailureReason.accessDenied),
    const _FailureCase(408, DeviceListFailureReason.timeout),
    const _FailureCase(503, DeviceListFailureReason.unavailable),
  ]) {
    test('maps HTTP ${candidate.statusCode} safely', () async {
      final DeviceListGatewayFailed result =
          await CoreApiDeviceListGateway(
                client: _StubApiClient.response(
                  statusCode: candidate.statusCode,
                  body: const <String, Object?>{
                    'code': 'SYNTHETIC_TEST_FAILURE',
                  },
                ),
              ).load(request)
              as DeviceListGatewayFailed;

      expect(result.reason, candidate.reason);
      expect(result.failure.correlationId?.value, _correlationId);
    });
  }

  for (final Object? body in <Object?>[
    const <String, Object?>{},
    <Object?>[
      <String, Object?>{..._deviceBody.first, 'platform': 'WINDOWS'},
    ],
    <Object?>[
      <String, Object?>{..._deviceBody.first, 'ip_address': '192.0.2.10'},
    ],
    <Object?>[
      <String, Object?>{..._deviceBody.first, 'last_seen_at': 'not-a-date'},
    ],
    <Object?>[_deviceBody.first, _deviceBody.first],
  ]) {
    test('malformed or widened projection fails closed', () async {
      final DeviceListGatewayFailed result =
          await CoreApiDeviceListGateway(
                client: _StubApiClient.response(statusCode: 200, body: body),
              ).load(request)
              as DeviceListGatewayFailed;

      expect(result.reason, DeviceListFailureReason.malformedProjection);
      expect(result.failure.correlationId?.value, _correlationId);
    });
  }

  test('empty released projection remains a valid empty result', () async {
    final DeviceListGatewaySucceeded result =
        await CoreApiDeviceListGateway(
              client: _StubApiClient.response(
                statusCode: 200,
                body: const <Object?>[],
              ),
              clock: _clock,
            ).load(request)
            as DeviceListGatewaySucceeded;

    expect(result.snapshot.devices, isEmpty);
  });

  test('transport offline failure preserves correlation', () async {
    final DeviceListGatewayFailed result =
        await CoreApiDeviceListGateway(
              client: _StubApiClient.failure(
                const ApFailure(
                  code: ApErrorCode.offline,
                  message: 'synthetic-offline',
                  retryable: true,
                ),
              ),
            ).load(request)
            as DeviceListGatewayFailed;

    expect(result.reason, DeviceListFailureReason.offline);
    expect(result.failure.correlationId?.value, _correlationId);
  });

  test('runtime composition attaches bearer and correlation headers', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(
        statusCode: 200,
        body:
            '[{"device_id":"$_currentDeviceId","display_name":"Test phone",'
            '"platform":"ANDROID","app_version":"1.1.0",'
            '"trust_state":"TRUSTED","last_seen_at":"2027-07-20T01:42:00Z",'
            '"version":2,"authorization_version":2}]',
      ),
    );
    final RuntimeConfiguredDeviceListGateway gateway =
        RuntimeConfiguredDeviceListGateway(
          configLoader: const _FixedConfigLoader(),
          tokenProvider: const _FixedTokenProvider(
            ApBearerToken('opaque-session-token'),
          ),
          transportFactory: () => transport,
        );

    expect(await gateway.load(request), isA<DeviceListGatewaySucceeded>());
    expect(
      transport.request?.uri,
      Uri.parse('https://api.example.test/v1/me/devices'),
    );
    expect(
      transport.request?.headers['authorization'],
      'Bearer opaque-session-token',
    );
    expect(transport.request?.headers['x-correlation-id'], _correlationId);
    expect(transport.request?.headers, isNot(contains('idempotency-key')));
  });
}

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _correlationId = '73000000-0000-4000-8000-000000000041';
final DateTime _updatedAt = DateTime.utc(2027, 7, 20, 1, 42);

DateTime _clock() => _updatedAt;

const List<Map<String, Object?>> _deviceBody = <Map<String, Object?>>[
  <String, Object?>{
    'device_id': '70000000-0000-4000-8000-000000000042',
    'display_name': 'Other browser',
    'platform': 'WEB',
    'app_version': '1.1.0',
    'trust_state': 'UNTRUSTED',
    'last_seen_at': '2027-07-19T14:15:00Z',
    'version': 1,
    'authorization_version': 1,
  },
  <String, Object?>{
    'device_id': _currentDeviceId,
    'display_name': 'Current phone',
    'platform': 'ANDROID',
    'app_version': '1.1.0',
    'trust_state': 'TRUSTED',
    'last_seen_at': '2027-07-20T01:42:00Z',
    'version': 2,
    'authorization_version': 2,
  },
  <String, Object?>{
    'device_id': '70000000-0000-4000-8000-000000000043',
    'display_name': 'Old tablet',
    'platform': 'IOS',
    'app_version': '1.0.0',
    'trust_state': 'REVOKED',
    'last_seen_at': null,
    'version': 3,
    'authorization_version': 3,
  },
];

final class _StubApiClient implements ApApiClient {
  _StubApiClient.response({required this.statusCode, required this.body})
    : failure = null;

  _StubApiClient.failure(this.failure) : statusCode = null, body = null;

  final int? statusCode;
  final Object? body;
  final ApFailure? failure;
  ApApiRequest? request;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    this.request = request;
    if (failure case final ApFailure value) {
      return ApFailed<ApApiResponse<T>>(value);
    }
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(statusCode: statusCode!, body: body as T),
    );
  }
}

final class _FixedConfigLoader implements ApRuntimeConfigLoader {
  const _FixedConfigLoader();

  @override
  Future<ApRuntimeConfig> load() async => ApRuntimeConfig(
    environment: ApEnvironment.prod,
    flavor: ApFlavor.prod,
    endpoint: ApEndpointConfig(
      apiBaseUrl: Uri.parse('https://api.example.test'),
    ),
    buildInfo: const ApBuildInfo(
      version: '1.0.0',
      buildNumber: '1',
      commit: 'test',
    ),
    featureFlagNamespace: 'active-playbook.test',
    observabilityEnvironment: 'test',
    allowMockProviders: false,
    minimumVersionSource: 'test',
  );
}

final class _FixedTokenProvider implements ApBearerTokenProvider {
  const _FixedTokenProvider(this.token);

  final ApBearerToken token;

  @override
  Future<ApBearerToken?> currentToken() async => token;
}

final class _RecordingTransport implements ApRawHttpTransport {
  _RecordingTransport(this.response);

  final ApRawHttpResponse response;
  ApRawHttpRequest? request;

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async {
    this.request = request;
    return response;
  }
}

final class _FailureCase {
  const _FailureCase(this.statusCode, this.reason);

  final int statusCode;
  final DeviceListFailureReason reason;
}
