import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/family_invitation/data/family_invitation_gateways.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const FamilyInvitationRequest request = FamilyInvitationRequest(
    familyId: '70000000-0000-4000-8000-000000000038',
    recipient: 'minh@example.test',
    role: FamilyInviteRole.caregiver,
    childProfileIds: <String>['71000000-0000-4000-8000-000000000038'],
    expiresInHours: 24,
    stepUpIntentId: '72000000-0000-4000-8000-000000000038',
    correlationId: ApCorrelationId('73000000-0000-4000-8000-000000000038'),
    idempotencyKey: ApIdempotencyKey('family-invite-idempotency'),
  );

  test(
    'adapter sends the released command path, headers, and payload',
    () async {
      final _StubApiClient client = _StubApiClient.response(
        statusCode: 201,
        body: _successBody,
      );

      final FamilyInvitationGatewayResult result =
          await CoreApiFamilyInvitationGateway(client: client).create(request);

      expect(result, isA<FamilyInvitationGatewaySucceeded>());
      expect(client.request?.method, ApHttpMethod.post);
      expect(
        client.request?.path,
        '/v1/families/70000000-0000-4000-8000-000000000038/invites',
      );
      expect(client.request?.correlationId.value, request.correlationId.value);
      expect(
        client.request?.idempotencyKey?.value,
        request.idempotencyKey.value,
      );
      expect(client.request?.body, const <String, Object?>{
        'recipient': 'minh@example.test',
        'requested_role': 'CAREGIVER',
        'child_profile_ids': <String>['71000000-0000-4000-8000-000000000038'],
        'expires_in_hours': 24,
        'step_up_intent_id': '72000000-0000-4000-8000-000000000038',
      });
    },
  );

  test('adapter omits an absent step-up intent', () async {
    final _StubApiClient client = _StubApiClient.response(
      statusCode: 201,
      body: _successBody,
    );
    await CoreApiFamilyInvitationGateway(client: client).create(
      const FamilyInvitationRequest(
        familyId: '70000000-0000-4000-8000-000000000038',
        recipient: 'minh@example.test',
        role: FamilyInviteRole.caregiver,
        childProfileIds: <String>[],
        expiresInHours: 24,
        correlationId: ApCorrelationId('73000000-0000-4000-8000-000000000038'),
        idempotencyKey: ApIdempotencyKey('family-invite-idempotency'),
      ),
    );

    expect(client.request?.body, isNot(contains('step_up_intent_id')));
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(401, null, FamilyInvitationFailureReason.sessionExpired),
    const _FailureCase(
      403,
      'AUTH_RECENT_LOGIN_REQUIRED',
      FamilyInvitationFailureReason.recentAuthenticationRequired,
    ),
    const _FailureCase(
      403,
      'FAMILY_ACCESS_DENIED',
      FamilyInvitationFailureReason.accessDenied,
    ),
    const _FailureCase(
      409,
      'FAMILY_MEMBER_LIMIT',
      FamilyInvitationFailureReason.memberLimit,
    ),
    const _FailureCase(
      422,
      'FAMILY_CHILD_SCOPE_INVALID',
      FamilyInvitationFailureReason.childScopeInvalid,
    ),
    const _FailureCase(
      409,
      'IDEMPOTENCY_KEY_REUSED',
      FamilyInvitationFailureReason.idempotencyConflict,
    ),
    const _FailureCase(
      500,
      'AUDIT_WRITE_FAILED',
      FamilyInvitationFailureReason.auditFailed,
    ),
    const _FailureCase(429, null, FamilyInvitationFailureReason.rateLimited),
  ]) {
    test('maps ${candidate.code ?? candidate.statusCode}', () async {
      final FamilyInvitationGatewayFailed result =
          await CoreApiFamilyInvitationGateway(
                client: _StubApiClient.response(
                  statusCode: candidate.statusCode,
                  body: <String, Object?>{
                    if (candidate.code case final String code) 'code': code,
                  },
                ),
              ).create(request)
              as FamilyInvitationGatewayFailed;

      expect(result.reason, candidate.reason);
    });
  }

  test('malformed 201 response fails closed', () async {
    final FamilyInvitationGatewayFailed result =
        await CoreApiFamilyInvitationGateway(
              client: _StubApiClient.response(
                statusCode: 201,
                body: const <String, Object?>{
                  'invite_id': 'not-a-uuid',
                  'state': 'PENDING',
                },
              ),
            ).create(request)
            as FamilyInvitationGatewayFailed;

    expect(result.reason, FamilyInvitationFailureReason.unknown);
    expect(result.failure.retryable, isTrue);
  });

  test('runtime composition attaches bearer and command headers', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(
        statusCode: 201,
        body:
            '{"invite_id":"70000000-0000-4000-8000-000000000039",'
            '"family_id":"70000000-0000-4000-8000-000000000038",'
            '"requested_role":"CAREGIVER","state":"PENDING",'
            '"child_profile_ids":["71000000-0000-4000-8000-000000000038"],'
            '"expires_at":"2027-07-20T13:00:00Z","version":1}',
      ),
    );
    final RuntimeConfiguredFamilyInvitationGateway gateway =
        RuntimeConfiguredFamilyInvitationGateway(
          configLoader: const _FixedConfigLoader(),
          tokenProvider: const _FixedTokenProvider(
            ApBearerToken('opaque-session-token'),
          ),
          transportFactory: () => transport,
        );

    expect(
      await gateway.create(request),
      isA<FamilyInvitationGatewaySucceeded>(),
    );
    expect(
      transport.request?.uri,
      Uri.parse(
        'https://api.example.test/v1/families/'
        '70000000-0000-4000-8000-000000000038/invites',
      ),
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
}

const Map<String, Object?> _successBody = <String, Object?>{
  'invite_id': '70000000-0000-4000-8000-000000000039',
  'family_id': '70000000-0000-4000-8000-000000000038',
  'requested_role': 'CAREGIVER',
  'state': 'PENDING',
  'child_profile_ids': <String>['71000000-0000-4000-8000-000000000038'],
  'expires_at': '2027-07-20T13:00:00Z',
  'version': 1,
};

final class _StubApiClient implements ApApiClient {
  _StubApiClient.response({required this.statusCode, required this.body});

  final int statusCode;
  final Object? body;
  ApApiRequest? request;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    this.request = request;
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
  final FamilyInvitationFailureReason reason;
}
