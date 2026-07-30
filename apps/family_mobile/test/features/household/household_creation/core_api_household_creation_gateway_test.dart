import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/household_creation/data/household_creation_gateways.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const HouseholdCreationRequest namedRequest = HouseholdCreationRequest(
    displayName: 'Nhà Hoa Nắng',
    correlationId: ApCorrelationId('10000000-0000-4000-8000-000000000008'),
    idempotencyKey: ApIdempotencyKey('mobile-idem-8'),
  );

  test('adapter sends only the released create-family payload', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 201,
      body: const <String, Object?>{
        'family_id': '70000000-0000-4000-8000-000000000008',
      },
    );
    final CoreApiHouseholdCreationGateway gateway =
        CoreApiHouseholdCreationGateway(client: client);

    final HouseholdCreationGatewayResult result = await gateway.create(
      namedRequest,
    );

    expect(result, isA<HouseholdCreationGatewaySucceeded>());
    expect(client.request?.method, ApHttpMethod.post);
    expect(client.request?.path, '/v1/families');
    expect(
      client.request?.correlationId.value,
      namedRequest.correlationId.value,
    );
    expect(
      client.request?.idempotencyKey?.value,
      namedRequest.idempotencyKey.value,
    );
    expect(client.request?.body, const <String, Object?>{
      'display_name': 'Nhà Hoa Nắng',
    });
  });

  test('adapter omits optional display_name instead of sending null', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 201,
      body: const <String, Object?>{
        'family_id': '70000000-0000-4000-8000-000000000008',
      },
    );
    final CoreApiHouseholdCreationGateway gateway =
        CoreApiHouseholdCreationGateway(client: client);

    await gateway.create(
      const HouseholdCreationRequest(
        displayName: null,
        correlationId: ApCorrelationId('10000000-0000-4000-8000-000000000008'),
        idempotencyKey: ApIdempotencyKey('mobile-idem-8'),
      ),
    );

    expect(client.request?.body, isEmpty);
  });

  test(
    'adapter maps authentication and authorization failures exactly',
    () async {
      final CoreApiHouseholdCreationGateway expired =
          CoreApiHouseholdCreationGateway(
            client: _StubApiClient.response(statusCode: 401, body: const {}),
          );
      final CoreApiHouseholdCreationGateway denied =
          CoreApiHouseholdCreationGateway(
            client: _StubApiClient.response(
              statusCode: 403,
              body: const <String, Object?>{'code': 'FAMILY_ACCESS_DENIED'},
            ),
          );

      expect(
        (await expired.create(namedRequest) as HouseholdCreationGatewayFailed)
            .reason,
        HouseholdCreationFailureReason.sessionExpired,
      );
      expect(
        (await denied.create(namedRequest) as HouseholdCreationGatewayFailed)
            .reason,
        HouseholdCreationFailureReason.accessDenied,
      );
    },
  );

  test('adapter maps released conflict and audit error codes', () async {
    Future<HouseholdCreationFailureReason> reasonFor(String code) async {
      final CoreApiHouseholdCreationGateway gateway =
          CoreApiHouseholdCreationGateway(
            client: _StubApiClient.response(
              statusCode: code == 'AUDIT_WRITE_FAILED' ? 500 : 409,
              body: <String, Object?>{'code': code},
            ),
          );
      return (await gateway.create(namedRequest)
              as HouseholdCreationGatewayFailed)
          .reason;
    }

    expect(
      await reasonFor('FAMILY_MEMBER_LIMIT'),
      HouseholdCreationFailureReason.memberLimit,
    );
    expect(
      await reasonFor('IDEMPOTENCY_KEY_REUSED'),
      HouseholdCreationFailureReason.idempotencyConflict,
    );
    expect(
      await reasonFor('AUDIT_WRITE_FAILED'),
      HouseholdCreationFailureReason.auditFailed,
    );
  });

  test('adapter preserves unknown-outcome retry semantics', () async {
    final CoreApiHouseholdCreationGateway gateway =
        CoreApiHouseholdCreationGateway(
          client: _StubApiClient.failure(
            const ApFailure(
              code: ApErrorCode.timeout,
              message: 'timeout',
              retryable: true,
            ),
          ),
        );

    final HouseholdCreationGatewayFailed result =
        await gateway.create(namedRequest) as HouseholdCreationGatewayFailed;

    expect(result.reason, HouseholdCreationFailureReason.timeout);
    expect(result.failure.retryable, isTrue);
    expect(
      result.failure.correlationId?.value,
      namedRequest.correlationId.value,
    );
  });

  test(
    'adapter rejects malformed success payload instead of claiming success',
    () async {
      final CoreApiHouseholdCreationGateway gateway =
          CoreApiHouseholdCreationGateway(
            client: _StubApiClient.response(
              statusCode: 201,
              body: const <String, Object?>{'family_id': 'not-a-uuid'},
            ),
          );

      final HouseholdCreationGatewayFailed result =
          await gateway.create(namedRequest) as HouseholdCreationGatewayFailed;

      expect(result.reason, HouseholdCreationFailureReason.unknown);
      expect(result.failure.retryable, isTrue);
    },
  );

  test(
    'runtime composition applies bearer and command headers end to end',
    () async {
      final _RecordingTransport transport = _RecordingTransport(
        const ApRawHttpResponse(
          statusCode: 201,
          body: '{"family_id":"70000000-0000-4000-8000-000000000008"}',
        ),
      );
      final RuntimeConfiguredHouseholdCreationGateway gateway =
          RuntimeConfiguredHouseholdCreationGateway(
            configLoader: const _FixedConfigLoader(),
            tokenProvider: const _FixedTokenProvider(
              ApBearerToken('opaque-session-token'),
            ),
            transportFactory: () => transport,
          );

      final HouseholdCreationGatewayResult result = await gateway.create(
        namedRequest,
      );

      expect(result, isA<HouseholdCreationGatewaySucceeded>());
      expect(
        transport.request?.uri,
        Uri.parse('https://api.example.test/v1/families'),
      );
      expect(
        transport.request?.headers['authorization'],
        'Bearer opaque-session-token',
      );
      expect(
        transport.request?.headers['x-correlation-id'],
        namedRequest.correlationId.value,
      );
      expect(
        transport.request?.headers['idempotency-key'],
        namedRequest.idempotencyKey.value,
      );
    },
  );

  test(
    'runtime composition does not touch transport without a bearer token',
    () async {
      final _RecordingTransport transport = _RecordingTransport(
        const ApRawHttpResponse(statusCode: 201, body: '{}'),
      );
      final RuntimeConfiguredHouseholdCreationGateway gateway =
          RuntimeConfiguredHouseholdCreationGateway(
            configLoader: const _FixedConfigLoader(),
            tokenProvider: const UnavailableApBearerTokenProvider(),
            transportFactory: () => transport,
          );

      final HouseholdCreationGatewayFailed result =
          await gateway.create(namedRequest) as HouseholdCreationGatewayFailed;

      expect(result.reason, HouseholdCreationFailureReason.sessionExpired);
      expect(transport.request, isNull);
    },
  );
}

final class _StubApiClient implements ApApiClient {
  _StubApiClient.response({required int statusCode, required Object? body})
    : _statusCode = statusCode,
      _body = body,
      _failure = null;

  _StubApiClient.failure(ApFailure failure)
    : _statusCode = null,
      _body = null,
      _failure = failure;

  final int? _statusCode;
  final Object? _body;
  final ApFailure? _failure;
  ApApiRequest? request;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    this.request = request;
    if (_failure case final ApFailure failure) {
      return ApFailed<ApApiResponse<T>>(failure);
    }
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(statusCode: _statusCode!, body: _body as T),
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
