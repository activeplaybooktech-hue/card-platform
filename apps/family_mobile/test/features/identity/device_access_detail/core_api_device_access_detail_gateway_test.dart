import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/identity/device_access_detail/data/device_access_detail_gateways.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'loads device detail from the released device and sign-in projections',
    () async {
      final _QueueApiClient client =
          _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
            const ApSuccess<ApApiResponse<Object?>>(
              ApApiResponse<Object?>(statusCode: 200, body: _sessionBody),
            ),
          ]);
      final CoreApiDeviceAccessDetailGateway gateway =
          CoreApiDeviceAccessDetailGateway(
            client: client,
            deviceListGateway: _FixedDeviceListGateway(_deviceSnapshot),
            clock: () => _updatedAt,
          );

      final DeviceAccessDetailLoadResult result = await gateway.load(
        const DeviceAccessDetailLoadRequest(
          context: _deviceContext,
          correlationId: ApCorrelationId(_correlationId),
        ),
      );

      expect(result, isA<DeviceAccessDetailLoadSucceeded>());
      expect(client.requests.single.method, ApHttpMethod.get);
      expect(client.requests.single.path, '/v1/me/sessions');
      expect(client.requests.single.idempotencyKey, isNull);
      final DeviceAccessDetailSnapshot snapshot =
          (result as DeviceAccessDetailLoadSucceeded).snapshot;
      expect(snapshot.device?.deviceId, _otherDeviceId);
      expect(snapshot.linkedSessions, hasLength(1));
      expect(snapshot.authorizationVersion, 4);
      expect(snapshot.updatedAtUtc, _updatedAt);
    },
  );

  test('loads a sign-in target and links its safe device projection', () async {
    final CoreApiDeviceAccessDetailGateway gateway =
        CoreApiDeviceAccessDetailGateway(
          client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
            const ApSuccess<ApApiResponse<Object?>>(
              ApApiResponse<Object?>(statusCode: 200, body: _sessionBody),
            ),
          ]),
          deviceListGateway: _FixedDeviceListGateway(_deviceSnapshot),
        );

    final DeviceAccessDetailLoadSucceeded result =
        await gateway.load(
              const DeviceAccessDetailLoadRequest(
                context: _sessionContext,
                correlationId: ApCorrelationId(_correlationId),
              ),
            )
            as DeviceAccessDetailLoadSucceeded;

    expect(result.snapshot.session?.sessionId, _otherSessionId);
    expect(result.snapshot.device?.deviceId, _otherDeviceId);
    expect(result.snapshot.isCurrentTarget, isFalse);
  });

  test('widened sign-in projection fails closed', () async {
    final Object body = <Object?>[
      <String, Object?>{..._sessionBody.first, 'ip_address': '192.0.2.10'},
    ];
    final DeviceAccessDetailLoadFailed result =
        await CoreApiDeviceAccessDetailGateway(
              client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
                ApSuccess<ApApiResponse<Object?>>(
                  ApApiResponse<Object?>(statusCode: 200, body: body),
                ),
              ]),
              deviceListGateway: _FixedDeviceListGateway(_deviceSnapshot),
            ).load(
              const DeviceAccessDetailLoadRequest(
                context: _deviceContext,
                correlationId: ApCorrelationId(_correlationId),
              ),
            )
            as DeviceAccessDetailLoadFailed;

    expect(result.reason, DeviceAccessDetailFailureReason.malformedProjection);
  });

  for (final DeviceAccessDetailContext context in <DeviceAccessDetailContext>[
    _deviceContext,
    _sessionContext,
  ]) {
    test(
      'revoke ${context.targetKind.name} sends the exact command contract',
      () async {
        final _QueueApiClient client = _QueueApiClient(
          <ApResult<ApApiResponse<Object?>>>[
            ApSuccess<ApApiResponse<Object?>>(
              ApApiResponse<Object?>(
                statusCode: 200,
                body: <String, Object?>{
                  'resource_id': context.targetId,
                  'version': 8,
                  'authorization_version': 5,
                },
              ),
            ),
          ],
        );
        final DeviceAccessRevokeResult result =
            await CoreApiDeviceAccessDetailGateway(
              client: client,
              deviceListGateway: _FixedDeviceListGateway(_deviceSnapshot),
            ).revoke(
              DeviceAccessRevokeRequest(
                context: context,
                expectedAuthorizationVersion: 4,
                reasonCode: 'USER_REQUEST',
                correlationId: const ApCorrelationId(_correlationId),
                idempotencyKey: const ApIdempotencyKey(_idempotencyKey),
              ),
            );

        expect(result, isA<DeviceAccessRevokeSucceeded>());
        final ApApiRequest request = client.requests.single;
        expect(request.method, ApHttpMethod.post);
        expect(
          request.path,
          context.targetKind == DeviceAccessTargetKind.device
              ? '/v1/me/devices/${context.targetId}/revoke'
              : '/v1/me/sessions/${context.targetId}/revoke',
        );
        expect(request.correlationId.value, _correlationId);
        expect(request.idempotencyKey?.value, _idempotencyKey);
        expect(request.body, <String, Object?>{
          'expected_authorization_version': 4,
          'reason_code': 'USER_REQUEST',
        });
      },
    );
  }

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      403,
      'AUTH_RECENT_LOGIN_REQUIRED',
      DeviceAccessDetailFailureReason.recentAuthenticationRequired,
    ),
    const _FailureCase(
      409,
      'DEVICE_ALREADY_REVOKED',
      DeviceAccessDetailFailureReason.alreadyRevoked,
    ),
    const _FailureCase(
      409,
      'STALE_RESOURCE_VERSION',
      DeviceAccessDetailFailureReason.staleVersion,
    ),
    const _FailureCase(
      409,
      'IDEMPOTENCY_KEY_REUSED',
      DeviceAccessDetailFailureReason.idempotencyConflict,
    ),
    const _FailureCase(
      503,
      'AUDIT_WRITE_FAILED',
      DeviceAccessDetailFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code} without exposing response details', () async {
      final DeviceAccessRevokeFailed result =
          await CoreApiDeviceAccessDetailGateway(
                client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
                  ApSuccess<ApApiResponse<Object?>>(
                    ApApiResponse<Object?>(
                      statusCode: candidate.status,
                      body: <String, Object?>{
                        'code': candidate.code,
                        'details': <String, Object?>{
                          'ip_address': '192.0.2.10',
                        },
                      },
                    ),
                  ),
                ]),
                deviceListGateway: _FixedDeviceListGateway(_deviceSnapshot),
              ).revoke(
                const DeviceAccessRevokeRequest(
                  context: _deviceContext,
                  expectedAuthorizationVersion: 4,
                  reasonCode: 'USER_REQUEST',
                  correlationId: ApCorrelationId(_correlationId),
                  idempotencyKey: ApIdempotencyKey(_idempotencyKey),
                ),
              )
              as DeviceAccessRevokeFailed;

      expect(result.reason, candidate.reason);
      expect(result.failure.message, candidate.code);
      expect(result.failure.message, isNot(contains('192.0.2.10')));
    });
  }

  test('invalid success projection is rejected', () async {
    final DeviceAccessRevokeFailed result =
        await CoreApiDeviceAccessDetailGateway(
              client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
                const ApSuccess<ApApiResponse<Object?>>(
                  ApApiResponse<Object?>(
                    statusCode: 200,
                    body: <String, Object?>{
                      'resource_id': _otherDeviceId,
                      'version': 8,
                      'authorization_version': 4,
                      'unexpected': true,
                    },
                  ),
                ),
              ]),
              deviceListGateway: _FixedDeviceListGateway(_deviceSnapshot),
            ).revoke(
              const DeviceAccessRevokeRequest(
                context: _deviceContext,
                expectedAuthorizationVersion: 4,
                reasonCode: 'USER_REQUEST',
                correlationId: ApCorrelationId(_correlationId),
                idempotencyKey: ApIdempotencyKey(_idempotencyKey),
              ),
            )
            as DeviceAccessRevokeFailed;

    expect(result.reason, DeviceAccessDetailFailureReason.malformedProjection);
  });
}

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _otherDeviceId = '70000000-0000-4000-8000-000000000042';
const String _currentSessionId = '72000000-0000-4000-8000-000000000041';
const String _otherSessionId = '72000000-0000-4000-8000-000000000042';
const String _correlationId = '73000000-0000-4000-8000-000000000042';
const String _idempotencyKey = 'mobile-test-f042-command';

const DeviceAccessDetailContext _deviceContext = DeviceAccessDetailContext(
  targetKind: DeviceAccessTargetKind.device,
  targetId: _otherDeviceId,
  currentDeviceId: _currentDeviceId,
  currentSessionId: _currentSessionId,
);

const DeviceAccessDetailContext _sessionContext = DeviceAccessDetailContext(
  targetKind: DeviceAccessTargetKind.session,
  targetId: _otherSessionId,
  currentDeviceId: _currentDeviceId,
  currentSessionId: _currentSessionId,
);

final DateTime _updatedAt = DateTime.utc(2027, 7, 20, 1, 42);

final DeviceListSnapshot _deviceSnapshot = DeviceListSnapshot(
  devices: <AdultDeviceSummary>[
    AdultDeviceSummary(
      deviceId: _currentDeviceId,
      displayName: 'Điện thoại của An',
      platform: AdultDevicePlatform.android,
      appVersion: '1.1.0',
      trustState: AdultDeviceTrustState.trusted,
      lastSeenAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
      version: 3,
      authorizationVersion: 3,
      isCurrentDevice: true,
    ),
    AdultDeviceSummary(
      deviceId: _otherDeviceId,
      displayName: 'Máy tính gia đình',
      platform: AdultDevicePlatform.web,
      appVersion: '1.1.0',
      trustState: AdultDeviceTrustState.untrusted,
      lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
      version: 4,
      authorizationVersion: 4,
      isCurrentDevice: false,
    ),
  ],
  updatedAtUtc: _updatedAt,
  canManageDevices: true,
);

const List<Map<String, Object?>> _sessionBody = <Map<String, Object?>>[
  <String, Object?>{
    'session_id': _currentSessionId,
    'device_id': _currentDeviceId,
    'state': 'ACTIVE',
    'issued_at': '2027-07-18T01:42:00Z',
    'last_seen_at': '2027-07-20T01:42:00Z',
    'expires_at': '2027-08-18T01:42:00Z',
    'authorization_version': 3,
    'version': 3,
  },
  <String, Object?>{
    'session_id': _otherSessionId,
    'device_id': _otherDeviceId,
    'state': 'ACTIVE',
    'issued_at': '2027-07-10T14:15:00Z',
    'last_seen_at': '2027-07-19T14:15:00Z',
    'expires_at': '2027-08-10T14:15:00Z',
    'authorization_version': 4,
    'version': 4,
  },
];

final class _FixedDeviceListGateway implements DeviceListGateway {
  const _FixedDeviceListGateway(this.snapshot);

  final DeviceListSnapshot snapshot;

  @override
  Future<DeviceListGatewayResult> load(DeviceListRequest request) async =>
      DeviceListGatewaySucceeded(snapshot);
}

final class _QueueApiClient implements ApApiClient {
  _QueueApiClient(this.results);

  final List<ApResult<ApApiResponse<Object?>>> results;
  final List<ApApiRequest> requests = <ApApiRequest>[];
  var _index = 0;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    requests.add(request);
    final ApResult<ApApiResponse<Object?>> result = results[_index++];
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) =>
        ApSuccess<ApApiResponse<T>>(
          ApApiResponse<T>(statusCode: value.statusCode, body: value.body as T),
        ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        ApFailed<ApApiResponse<T>>(failure),
    };
  }
}

final class _FailureCase {
  const _FailureCase(this.status, this.code, this.reason);

  final int status;
  final String code;
  final DeviceAccessDetailFailureReason reason;
}
