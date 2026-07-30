import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/family_member_directory/data/family_member_directory_gateways.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const FamilyMemberDirectoryRequest request = FamilyMemberDirectoryRequest(
    familyId: _familyId,
    currentAccountId: _accountId,
    correlationId: ApCorrelationId(_correlationId),
  );

  test(
    'adapter reads the released directory path with complete projection',
    () async {
      final _StubApiClient client = _StubApiClient.response(
        statusCode: 200,
        body: _directoryBody,
      );

      final FamilyMemberDirectoryGatewayResult result =
          await CoreApiFamilyMemberDirectoryGateway(
            client: client,
            clock: _clock,
          ).load(request);

      expect(result, isA<FamilyMemberDirectoryGatewaySucceeded>());
      expect(client.request?.method, ApHttpMethod.get);
      expect(client.request?.path, '/v1/families/$_familyId/directory');
      expect(client.request?.correlationId.value, _correlationId);
      expect(client.request?.idempotencyKey, isNull);
      expect(client.request?.body, isNull);

      final FamilyMemberDirectorySnapshot snapshot =
          (result as FamilyMemberDirectoryGatewaySucceeded).snapshot;
      expect(snapshot.familyId, _familyId);
      expect(snapshot.members, hasLength(2));
      expect(snapshot.members.first.isCurrentAccount, isTrue);
      expect(snapshot.members.last.role, FamilyMemberRole.familyAdmin);
      expect(snapshot.pendingInvitations, hasLength(1));
      expect(snapshot.completeness, FamilyMemberDirectoryCompleteness.complete);
      expect(snapshot.canInvite, isTrue);
      expect(snapshot.updatedAtUtc, _updatedAt);
    },
  );

  for (final _ResponseFailureCase candidate in <_ResponseFailureCase>[
    const _ResponseFailureCase(
      401,
      FamilyMemberDirectoryFailureReason.sessionExpired,
    ),
    const _ResponseFailureCase(
      403,
      FamilyMemberDirectoryFailureReason.accessDenied,
    ),
    const _ResponseFailureCase(408, FamilyMemberDirectoryFailureReason.timeout),
    const _ResponseFailureCase(
      503,
      FamilyMemberDirectoryFailureReason.unavailable,
    ),
  ]) {
    test('maps HTTP ${candidate.statusCode} safely', () async {
      final FamilyMemberDirectoryGatewayFailed result =
          await CoreApiFamilyMemberDirectoryGateway(
                client: _StubApiClient.response(
                  statusCode: candidate.statusCode,
                  body: const <String, Object?>{
                    'code': 'SYNTHETIC_TEST_FAILURE',
                  },
                ),
              ).load(request)
              as FamilyMemberDirectoryGatewayFailed;

      expect(result.reason, candidate.reason);
      expect(result.failure.correlationId?.value, _correlationId);
    });
  }

  for (final Object? body in <Object?>[
    const <Object?>[],
    const <String, Object?>{},
    <String, Object?>{..._directoryBody, 'family_id': _otherFamilyId},
    <String, Object?>{
      ..._directoryBody,
      'members': <Object?>[
        <String, Object?>{..._memberBody.first, 'status': 'REVOKED'},
      ],
    },
    <String, Object?>{
      ..._directoryBody,
      'members': <Object?>[_memberBody.first, _memberBody.first],
    },
  ]) {
    test('malformed projection fails closed', () async {
      final FamilyMemberDirectoryGatewayFailed result =
          await CoreApiFamilyMemberDirectoryGateway(
                client: _StubApiClient.response(statusCode: 200, body: body),
              ).load(request)
              as FamilyMemberDirectoryGatewayFailed;

      expect(
        result.reason,
        FamilyMemberDirectoryFailureReason.malformedProjection,
      );
      expect(result.failure.correlationId?.value, _correlationId);
    });
  }

  test('transport offline failure preserves correlation', () async {
    final FamilyMemberDirectoryGatewayFailed result =
        await CoreApiFamilyMemberDirectoryGateway(
              client: _StubApiClient.failure(
                const ApFailure(
                  code: ApErrorCode.offline,
                  message: 'synthetic-offline',
                  retryable: true,
                ),
              ),
            ).load(request)
            as FamilyMemberDirectoryGatewayFailed;

    expect(result.reason, FamilyMemberDirectoryFailureReason.offline);
    expect(result.failure.correlationId?.value, _correlationId);
  });

  test('runtime composition attaches bearer and correlation headers', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(
        statusCode: 200,
        body:
            '{"family_id":"$_familyId","can_invite":true,'
            '"members":[{"member_id":"71000000-0000-4000-8000-000000000037",'
            '"family_id":"70000000-0000-4000-8000-000000000037",'
            '"account_id":"72000000-0000-4000-8000-000000000037",'
            '"display_name":"Bạn","role":"ACCOUNT_OWNER","status":"ACTIVE",'
            '"child_profile_ids":[],"version":2,"authorization_version":2}],'
            '"pending_invitations":[]}',
      ),
    );
    final RuntimeConfiguredFamilyMemberDirectoryGateway gateway =
        RuntimeConfiguredFamilyMemberDirectoryGateway(
          configLoader: const _FixedConfigLoader(),
          tokenProvider: const _FixedTokenProvider(
            ApBearerToken('opaque-session-token'),
          ),
          transportFactory: () => transport,
        );

    expect(
      await gateway.load(request),
      isA<FamilyMemberDirectoryGatewaySucceeded>(),
    );
    expect(
      transport.request?.uri,
      Uri.parse('https://api.example.test/v1/families/$_familyId/directory'),
    );
    expect(
      transport.request?.headers['authorization'],
      'Bearer opaque-session-token',
    );
    expect(transport.request?.headers['x-correlation-id'], _correlationId);
    expect(transport.request?.headers, isNot(contains('idempotency-key')));
  });
}

const String _familyId = '70000000-0000-4000-8000-000000000037';
const String _otherFamilyId = '70000000-0000-4000-8000-000000000099';
const String _accountId = '72000000-0000-4000-8000-000000000037';
const String _correlationId = '73000000-0000-4000-8000-000000000037';
final DateTime _updatedAt = DateTime.utc(2027, 7, 20, 10, 30);

DateTime _clock() => _updatedAt;

const List<Map<String, Object?>> _memberBody = <Map<String, Object?>>[
  <String, Object?>{
    'member_id': '71000000-0000-4000-8000-000000000037',
    'family_id': _familyId,
    'account_id': _accountId,
    'display_name': 'Bạn',
    'role': 'ACCOUNT_OWNER',
    'status': 'ACTIVE',
    'child_profile_ids': <String>[],
    'version': 2,
    'authorization_version': 2,
  },
  <String, Object?>{
    'member_id': '71000000-0000-4000-8000-000000000038',
    'family_id': _familyId,
    'account_id': '72000000-0000-4000-8000-000000000038',
    'display_name': 'Mai An',
    'role': 'FAMILY_ADMIN',
    'status': 'ACTIVE',
    'child_profile_ids': <String>[],
    'version': 1,
    'authorization_version': 1,
  },
];
const Map<String, Object?> _directoryBody = <String, Object?>{
  'family_id': _familyId,
  'members': _memberBody,
  'pending_invitations': <Map<String, Object?>>[
    <String, Object?>{
      'invite_id': '74000000-0000-4000-8000-000000000037',
      'family_id': _familyId,
      'requested_role': 'CAREGIVER',
      'child_profile_ids': <String>[],
      'state': 'PENDING',
      'expires_at': '2027-07-20T13:00:00.000Z',
      'version': 1,
      'masked_recipient': 'min***@example.test',
    },
  ],
  'can_invite': true,
};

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

final class _ResponseFailureCase {
  const _ResponseFailureCase(this.statusCode, this.reason);

  final int statusCode;
  final FamilyMemberDirectoryFailureReason reason;
}
