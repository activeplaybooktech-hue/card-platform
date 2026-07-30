import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/identity/shared_device_mode/data/shared_device_mode_gateways.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Core API adapter loads the exact family and device projection',
    () async {
      final _StubApiClient client = _StubApiClient(
        const ApApiResponse<Object?>(statusCode: 200, body: _adultReadyBody),
      );

      final SharedDeviceModeLoadResult result =
          await CoreApiSharedDeviceModeGateway(client: client).load(
            const SharedDeviceModeLoadRequest(
              context: syntheticSharedDeviceModeContext,
              correlationId: ApCorrelationId('correlation-load'),
            ),
          );

      expect(result, isA<SharedDeviceModeLoadSucceeded>());
      final SharedDeviceModeSnapshot? snapshot =
          (result as SharedDeviceModeLoadSucceeded).snapshot;
      expect(snapshot?.state, SharedDeviceModeState.adultReady);
      expect(snapshot?.access, SharedDeviceModeAccess.configure);
      expect(snapshot?.parentInactivitySeconds, 300);
      expect(
        client.request?.path,
        '/v1/families/40000000-0000-4000-8000-000000000055/'
        'shared-device-mode?device_id=70000000-0000-4000-8000-000000000055',
      );
    },
  );

  test('missing mode is represented as an empty projection', () async {
    final _StubApiClient client = _StubApiClient(
      const ApApiResponse<Object?>(
        statusCode: 404,
        body: <String, Object?>{'code': 'RESOURCE_NOT_FOUND'},
      ),
    );

    final SharedDeviceModeLoadResult result =
        await CoreApiSharedDeviceModeGateway(client: client).load(
          const SharedDeviceModeLoadRequest(
            context: syntheticSharedDeviceModeContext,
            correlationId: ApCorrelationId('correlation-empty'),
          ),
        );

    expect(result, isA<SharedDeviceModeLoadSucceeded>());
    expect((result as SharedDeviceModeLoadSucceeded).snapshot, isNull);
  });

  test(
    'disable sends version and one-time recent authentication reference',
    () async {
      final _StubApiClient client = _StubApiClient(
        const ApApiResponse<Object?>(statusCode: 200, body: _disabledBody),
      );
      const SharedDeviceModeContext context = SharedDeviceModeContext(
        familyId: '40000000-0000-4000-8000-000000000055',
        deviceId: '70000000-0000-4000-8000-000000000055',
        stepUpIntentId: '90000000-0000-4000-8000-000000000055',
      );

      final SharedDeviceModeCommandResult result =
          await CoreApiSharedDeviceModeGateway(client: client).submit(
            const SharedDeviceModeCommandRequest(
              context: context,
              transition: SharedDeviceModeTransition.disable,
              expectedVersion: 3,
              correlationId: ApCorrelationId('correlation-disable'),
              idempotencyKey: ApIdempotencyKey('idempotency-disable'),
            ),
          );

      expect(result, isA<SharedDeviceModeCommandSucceeded>());
      expect(
        client.request?.path,
        '/v1/families/40000000-0000-4000-8000-000000000055/'
        'shared-device-mode/disable',
      );
      expect(client.request?.idempotencyKey?.value, 'idempotency-disable');
      expect(client.request?.body, const <String, Object?>{
        'device_id': '70000000-0000-4000-8000-000000000055',
        'expected_version': 3,
        'step_up_intent_id': '90000000-0000-4000-8000-000000000055',
      });
    },
  );

  test(
    'adapter rejects unsafe duration and malformed offline artifact',
    () async {
      final _StubApiClient client = _StubApiClient(
        ApApiResponse<Object?>(
          statusCode: 200,
          body: <String, Object?>{
            ..._adultReadyBody,
            'parent_inactivity_seconds': 600,
            'offline_authorization': <String, Object?>{
              'token': 'too-short',
              'expires_at': 'not-a-time',
            },
          },
        ),
      );

      final SharedDeviceModeLoadResult result =
          await CoreApiSharedDeviceModeGateway(client: client).load(
            const SharedDeviceModeLoadRequest(
              context: syntheticSharedDeviceModeContext,
              correlationId: ApCorrelationId('correlation-malformed'),
            ),
          );

      expect(result, isA<SharedDeviceModeLoadFailed>());
      expect(
        (result as SharedDeviceModeLoadFailed).reason,
        SharedDeviceModeFailureReason.malformedProjection,
      );
    },
  );
}

const Map<String, Object?> _adultReadyBody = <String, Object?>{
  'mode_id': '80000000-0000-4000-8000-000000000055',
  'family_id': '40000000-0000-4000-8000-000000000055',
  'device_id': '70000000-0000-4000-8000-000000000055',
  'state': 'ADULT_READY',
  'parent_mode_expires_at': null,
  'parent_inactivity_seconds': 300,
  'access': 'CONFIGURE',
  'version': 3,
  'authorization_version': 7,
  'offline_authorization': null,
};

const Map<String, Object?> _disabledBody = <String, Object?>{
  'mode_id': '80000000-0000-4000-8000-000000000055',
  'family_id': '40000000-0000-4000-8000-000000000055',
  'device_id': '70000000-0000-4000-8000-000000000055',
  'state': 'DISABLED',
  'parent_mode_expires_at': null,
  'parent_inactivity_seconds': 300,
  'access': 'CONFIGURE',
  'version': 4,
  'authorization_version': 8,
  'offline_authorization': null,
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
