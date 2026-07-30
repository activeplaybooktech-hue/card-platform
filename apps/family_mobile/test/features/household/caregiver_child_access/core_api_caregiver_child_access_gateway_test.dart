import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/caregiver_child_access/data/caregiver_child_access_gateways.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const CaregiverChildAccessUpdateRequest request =
      CaregiverChildAccessUpdateRequest(
        familyId: _familyId,
        memberId: _memberId,
        expectedVersion: 3,
        childProfileIds: <String>[_childMay, _childNang],
        stepUpIntentId: _stepUpId,
        correlationId: ApCorrelationId(_correlationId),
        idempotencyKey: ApIdempotencyKey('caregiver-scope-idempotency'),
      );

  test(
    'production load combines directory and active child projections',
    () async {
      final _StubApiClient client =
          _StubApiClient.sequence(const <ApApiResponse<Object?>>[
            ApApiResponse<Object?>(statusCode: 200, body: _directoryBody),
            ApApiResponse<Object?>(statusCode: 200, body: _childrenBody),
          ]);

      final CaregiverChildAccessLoadSucceeded result =
          await CoreApiCaregiverChildAccessGateway(client: client).load(
                const CaregiverChildAccessLoadRequest(
                  familyId: _familyId,
                  memberId: _memberId,
                  correlationId: ApCorrelationId(_correlationId),
                ),
              )
              as CaregiverChildAccessLoadSucceeded;

      expect(result.snapshot.childOptions, hasLength(2));
      expect(result.snapshot.childOptions.first.nickname, isNull);
      expect(result.snapshot.selectedChildProfileIds, {_childMay, _childNang});
      expect(
        result.snapshot.completeness,
        CaregiverChildAccessCompleteness.complete,
      );
      expect(client.requests.map((ApApiRequest item) => item.path), <String>[
        '/v1/families/$_familyId/directory',
        '/v1/families/$_familyId/child-profiles',
      ]);
    },
  );

  test('adapter sends the released member update contract exactly', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 200,
      body: _successBody,
    );

    final CaregiverChildAccessUpdateResult result =
        await CoreApiCaregiverChildAccessGateway(
          client: client,
        ).update(request);

    expect(result, isA<CaregiverChildAccessUpdateSucceeded>());
    expect(client.request?.method, ApHttpMethod.patch);
    expect(client.request?.path, '/v1/families/$_familyId/members/$_memberId');
    expect(client.request?.correlationId.value, _correlationId);
    expect(
      client.request?.idempotencyKey?.value,
      'caregiver-scope-idempotency',
    );
    expect(client.request?.body, const <String, Object?>{
      'expected_version': 3,
      'role': 'CAREGIVER',
      'child_profile_ids': <String>[_childMay, _childNang],
      'step_up_intent_id': _stepUpId,
    });
  });

  test(
    'adapter omits absent step-up and accepts an empty explicit scope',
    () async {
      final _StubApiClient client = _StubApiClient.response(
        statusCode: 200,
        body: <String, Object?>{
          ..._successBody,
          'child_profile_ids': <String>[],
        },
      );

      await CoreApiCaregiverChildAccessGateway(client: client).update(
        const CaregiverChildAccessUpdateRequest(
          familyId: _familyId,
          memberId: _memberId,
          expectedVersion: 3,
          childProfileIds: <String>[],
          correlationId: ApCorrelationId(_correlationId),
          idempotencyKey: ApIdempotencyKey('empty-scope-key'),
        ),
      );

      expect(client.request?.body, isNot(contains('step_up_intent_id')));
      expect(
        (client.request?.body as Map<String, Object?>?)?['child_profile_ids'],
        isEmpty,
      );
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      401,
      null,
      CaregiverChildAccessFailureReason.sessionExpired,
    ),
    const _FailureCase(
      403,
      'AUTH_RECENT_LOGIN_REQUIRED',
      CaregiverChildAccessFailureReason.recentAuthenticationRequired,
    ),
    const _FailureCase(
      403,
      'FAMILY_ACCESS_DENIED',
      CaregiverChildAccessFailureReason.accessDenied,
    ),
    const _FailureCase(
      409,
      'STALE_RESOURCE_VERSION',
      CaregiverChildAccessFailureReason.staleVersion,
    ),
    const _FailureCase(
      422,
      'FAMILY_CHILD_SCOPE_INVALID',
      CaregiverChildAccessFailureReason.childScopeInvalid,
    ),
    const _FailureCase(
      409,
      'IDEMPOTENCY_KEY_REUSED',
      CaregiverChildAccessFailureReason.idempotencyConflict,
    ),
    const _FailureCase(
      503,
      'AUDIT_WRITE_FAILED',
      CaregiverChildAccessFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code ?? candidate.statusCode}', () async {
      final CaregiverChildAccessUpdateFailed result =
          await CoreApiCaregiverChildAccessGateway(
                client: _StubApiClient.response(
                  statusCode: candidate.statusCode,
                  body: <String, Object?>{
                    if (candidate.code case final String code) 'code': code,
                  },
                ),
              ).update(request)
              as CaregiverChildAccessUpdateFailed;

      expect(result.reason, candidate.reason);
    });
  }

  test('malformed success or widened scope fails closed', () async {
    final CaregiverChildAccessUpdateFailed result =
        await CoreApiCaregiverChildAccessGateway(
              client: _StubApiClient.response(
                statusCode: 200,
                body: <String, Object?>{
                  ..._successBody,
                  'child_profile_ids': <String>[
                    _childMay,
                    _childNang,
                    _childSoc,
                  ],
                },
              ),
            ).update(request)
            as CaregiverChildAccessUpdateFailed;

    expect(
      result.reason,
      CaregiverChildAccessFailureReason.malformedProjection,
    );
  });

  test('runtime composition attaches bearer and command headers', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(
        statusCode: 200,
        body:
            '{"member_id":"$_memberId","family_id":"$_familyId",'
            '"account_id":"72000000-0000-4000-8000-000000000099",'
            '"role":"CAREGIVER","status":"ACTIVE",'
            '"child_profile_ids":["$_childMay","$_childNang"],'
            '"version":4,"authorization_version":4}',
      ),
    );
    final RuntimeConfiguredCaregiverChildAccessGateway gateway =
        RuntimeConfiguredCaregiverChildAccessGateway(
          configLoader: const _FixedConfigLoader(),
          tokenProvider: const _FixedTokenProvider(
            ApBearerToken('opaque-session-token'),
          ),
          transportFactory: () => transport,
        );

    expect(
      await gateway.update(request),
      isA<CaregiverChildAccessUpdateSucceeded>(),
    );
    expect(
      transport.request?.uri,
      Uri.parse(
        'https://api.example.test/v1/families/'
        '$_familyId/members/$_memberId',
      ),
    );
    expect(
      transport.request?.headers['authorization'],
      'Bearer opaque-session-token',
    );
    expect(transport.request?.headers['x-correlation-id'], _correlationId);
    expect(
      transport.request?.headers['idempotency-key'],
      'caregiver-scope-idempotency',
    );
  });
}

const String _familyId = '70000000-0000-4000-8000-000000000040';
const String _memberId = '72000000-0000-4000-8000-000000000040';
const String _childMay = '71000000-0000-4000-8000-000000000040';
const String _childNang = '71000000-0000-4000-8000-000000000041';
const String _childSoc = '71000000-0000-4000-8000-000000000042';
const String _stepUpId = '73000000-0000-4000-8000-000000000040';
const String _correlationId = '74000000-0000-4000-8000-000000000040';

const Map<String, Object?> _successBody = <String, Object?>{
  'member_id': _memberId,
  'family_id': _familyId,
  'account_id': '72000000-0000-4000-8000-000000000099',
  'role': 'CAREGIVER',
  'status': 'ACTIVE',
  'child_profile_ids': <String>[_childMay, _childNang],
  'version': 4,
  'authorization_version': 4,
};
const Map<String, Object?> _directoryBody = <String, Object?>{
  'family_id': _familyId,
  'members': <Map<String, Object?>>[
    <String, Object?>{..._successBody, 'display_name': 'Mai An'},
  ],
  'pending_invitations': <Object?>[],
  'can_invite': true,
};
const List<Map<String, Object?>> _childrenBody = <Map<String, Object?>>[
  <String, Object?>{
    'child_profile_id': _childMay,
    'family_id': _familyId,
    'nickname': null,
    'age_band': '24_35_MONTHS',
    'language_mode': 'VI',
    'status': 'ACTIVE',
    'version': 2,
  },
  <String, Object?>{
    'child_profile_id': _childNang,
    'family_id': _familyId,
    'nickname': 'Bé Nắng',
    'age_band': '36_47_MONTHS',
    'language_mode': 'BRIDGE_VI_EN',
    'status': 'ACTIVE',
    'version': 1,
  },
];

final class _StubApiClient implements ApApiClient {
  _StubApiClient.response({required this.statusCode, required this.body})
    : responses = null;

  _StubApiClient.sequence(this.responses) : statusCode = 0, body = null;

  final int statusCode;
  final Object? body;
  final List<ApApiResponse<Object?>>? responses;
  final List<ApApiRequest> requests = <ApApiRequest>[];
  var _responseIndex = 0;
  ApApiRequest? request;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    this.request = request;
    requests.add(request);
    final List<ApApiResponse<Object?>>? queued = responses;
    if (queued != null) {
      final ApApiResponse<Object?> response = queued[_responseIndex];
      _responseIndex += 1;
      return ApSuccess<ApApiResponse<T>>(
        ApApiResponse<T>(
          statusCode: response.statusCode,
          body: response.body as T,
        ),
      );
    }
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(statusCode: statusCode, body: body as T),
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
  const _FailureCase(this.statusCode, this.code, this.reason);

  final int statusCode;
  final String? code;
  final CaregiverChildAccessFailureReason reason;
}
