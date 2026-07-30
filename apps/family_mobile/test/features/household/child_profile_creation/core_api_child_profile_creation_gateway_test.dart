import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/child_profile_creation/data/child_profile_creation_gateways.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ChildProfileCreationRequest request = ChildProfileCreationRequest(
    familyId: '70000000-0000-4000-8000-000000000010',
    nickname: 'Mây',
    ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
    languageMode: ChildLanguageMode.vietnamese,
    correlationId: ApCorrelationId('10000000-0000-4000-8000-000000000010'),
    idempotencyKey: ApIdempotencyKey('mobile-idem-10'),
  );

  test('uses released nested route and exact minimal allowlist', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 201,
      body: _successBody,
    );
    final CoreApiChildProfileCreationGateway gateway =
        CoreApiChildProfileCreationGateway(client: client);

    final ChildProfileCreationGatewayResult result = await gateway.create(
      request,
    );

    expect(result, isA<ChildProfileCreationGatewaySucceeded>());
    expect(client.request?.method, ApHttpMethod.post);
    expect(
      client.request?.path,
      '/v1/families/70000000-0000-4000-8000-000000000010/child-profiles',
    );
    expect(client.request?.body, const <String, Object?>{
      'nickname': 'Mây',
      'age_band': '36_47_MONTHS',
      'language_mode': 'VI',
    });
    expect(client.request?.correlationId.value, request.correlationId.value);
    expect(client.request?.idempotencyKey?.value, request.idempotencyKey.value);
  });

  test('sends explicit null for the optional nickname', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 201,
      body: <String, Object?>{..._successBody, 'nickname': null},
    );
    final CoreApiChildProfileCreationGateway gateway =
        CoreApiChildProfileCreationGateway(client: client);

    await gateway.create(
      const ChildProfileCreationRequest(
        familyId: '70000000-0000-4000-8000-000000000010',
        nickname: null,
        ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
        languageMode: ChildLanguageMode.vietnamese,
        correlationId: ApCorrelationId('10000000-0000-4000-8000-000000000010'),
        idempotencyKey: ApIdempotencyKey('mobile-idem-10'),
      ),
    );

    expect((client.request?.body as Map<String, Object?>)['nickname'], isNull);
  });

  test('rejects invalid family context before transport', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 201,
      body: _successBody,
    );
    final CoreApiChildProfileCreationGateway gateway =
        CoreApiChildProfileCreationGateway(client: client);

    final ChildProfileCreationGatewayFailed result =
        await gateway.create(
              const ChildProfileCreationRequest(
                familyId: 'not-a-family-id',
                nickname: null,
                ageBand: ChildAgeBand.zeroToFiveMonths,
                languageMode: ChildLanguageMode.vietnamese,
                correlationId: ApCorrelationId(
                  '10000000-0000-4000-8000-000000000010',
                ),
                idempotencyKey: ApIdempotencyKey('mobile-idem-10'),
              ),
            )
            as ChildProfileCreationGatewayFailed;

    expect(result.failure.code, ApErrorCode.validation);
    expect(client.request, isNull);
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      401,
      null,
      ChildProfileCreationFailureReason.sessionExpired,
    ),
    const _FailureCase(
      403,
      'FAMILY_ACCESS_DENIED',
      ChildProfileCreationFailureReason.accessDenied,
    ),
    const _FailureCase(
      422,
      'CHILD_PROFILE_MINIMUM_DATA',
      ChildProfileCreationFailureReason.minimumData,
    ),
    const _FailureCase(
      409,
      'IDEMPOTENCY_KEY_REUSED',
      ChildProfileCreationFailureReason.idempotencyConflict,
    ),
    const _FailureCase(
      500,
      'AUDIT_WRITE_FAILED',
      ChildProfileCreationFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code ?? candidate.statusCode}', () async {
      final CoreApiChildProfileCreationGateway gateway =
          CoreApiChildProfileCreationGateway(
            client: _StubApiClient.response(
              statusCode: candidate.statusCode,
              body: <String, Object?>{
                if (candidate.code case final String value) 'code': value,
              },
            ),
          );

      final ChildProfileCreationGatewayFailed result =
          await gateway.create(request) as ChildProfileCreationGatewayFailed;

      expect(result.reason, candidate.reason);
    });
  }

  test('preserves unknown-outcome retry metadata', () async {
    final CoreApiChildProfileCreationGateway gateway =
        CoreApiChildProfileCreationGateway(
          client: _StubApiClient.failure(
            const ApFailure(
              code: ApErrorCode.timeout,
              message: 'timeout',
              retryable: true,
            ),
          ),
        );

    final ChildProfileCreationGatewayFailed result =
        await gateway.create(request) as ChildProfileCreationGatewayFailed;

    expect(result.reason, ChildProfileCreationFailureReason.timeout);
    expect(result.failure.retryable, isTrue);
    expect(result.failure.correlationId?.value, request.correlationId.value);
  });

  test('fails closed on malformed or mismatched success', () async {
    for (final Object? body in <Object?>[
      const <String, Object?>{'child_profile_id': 'invalid'},
      <String, Object?>{..._successBody, 'family_id': _differentFamilyId},
      <String, Object?>{..._successBody, 'language_mode': 'EN'},
      <String, Object?>{..._successBody, 'status': 'ARCHIVED'},
    ]) {
      final CoreApiChildProfileCreationGateway gateway =
          CoreApiChildProfileCreationGateway(
            client: _StubApiClient.response(statusCode: 201, body: body),
          );
      final ChildProfileCreationGatewayFailed result =
          await gateway.create(request) as ChildProfileCreationGatewayFailed;
      expect(result.reason, ChildProfileCreationFailureReason.unknown);
    }
  });

  test('runtime composition adds bearer and command headers', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(
        statusCode: 201,
        body:
            '{"child_profile_id":"71000000-0000-4000-8000-000000000010",'
            '"family_id":"70000000-0000-4000-8000-000000000010",'
            '"nickname":"Mây","age_band":"36_47_MONTHS",'
            '"language_mode":"VI","status":"ACTIVE","version":1}',
      ),
    );
    final RuntimeConfiguredChildProfileCreationGateway gateway =
        RuntimeConfiguredChildProfileCreationGateway(
          configLoader: const _FixedConfigLoader(),
          tokenProvider: const _FixedTokenProvider(
            ApBearerToken('opaque-session-token'),
          ),
          transportFactory: () => transport,
        );

    expect(
      await gateway.create(request),
      isA<ChildProfileCreationGatewaySucceeded>(),
    );
    expect(
      transport.request?.headers['authorization'],
      'Bearer opaque-session-token',
    );
    expect(
      transport.request?.headers['x-correlation-id'],
      request.correlationId.value,
    );
    expect(
      transport.request?.headers['idempotency-key'],
      request.idempotencyKey.value,
    );
  });

  test('runtime composition fails closed without adult credential', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(statusCode: 201, body: '{}'),
    );
    final RuntimeConfiguredChildProfileCreationGateway gateway =
        RuntimeConfiguredChildProfileCreationGateway(
          configLoader: const _FixedConfigLoader(),
          tokenProvider: const UnavailableApBearerTokenProvider(),
          transportFactory: () => transport,
        );

    final ChildProfileCreationGatewayFailed result =
        await gateway.create(request) as ChildProfileCreationGatewayFailed;

    expect(result.reason, ChildProfileCreationFailureReason.sessionExpired);
    expect(transport.request, isNull);
  });
}

const String _differentFamilyId = '70000000-0000-4000-8000-000000000011';

const Map<String, Object?> _successBody = <String, Object?>{
  'child_profile_id': '71000000-0000-4000-8000-000000000010',
  'family_id': '70000000-0000-4000-8000-000000000010',
  'nickname': 'Mây',
  'age_band': '36_47_MONTHS',
  'language_mode': 'VI',
  'status': 'ACTIVE',
  'version': 1,
};

final class _FailureCase {
  const _FailureCase(this.statusCode, this.code, this.reason);

  final int statusCode;
  final String? code;
  final ChildProfileCreationFailureReason reason;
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
