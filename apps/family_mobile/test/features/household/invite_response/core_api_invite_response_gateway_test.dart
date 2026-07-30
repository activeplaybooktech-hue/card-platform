import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/household/invite_response/data/invite_response_gateways.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const InviteResponseContext context = InviteResponseContext(
    inviteId: '74000000-0000-4000-8000-000000000009',
    inviteProof: 'purpose-bound-proof-000000000000000009',
  );
  const ApCorrelationId correlationId = ApCorrelationId(
    '75000000-0000-4000-8000-000000000009',
  );

  test('preview keeps the proof in a header and out of the URL', () async {
    final _StubApiClient client = _StubApiClient(200, _inviteBody);
    final InviteResponseLoadResult result =
        await CoreApiInviteResponseGateway(client: client).load(
          const InviteResponseLoadRequest(
            context: context,
            correlationId: correlationId,
          ),
        );

    expect(result, isA<InviteResponseLoadSucceeded>());
    expect(
      client.request?.path,
      '/v1/family-invites/74000000-0000-4000-8000-000000000009',
    );
    expect(client.request?.path, isNot(contains(context.inviteProof)));
    expect(client.request?.headers['X-Invite-Proof'], context.inviteProof);
  });

  test(
    'accept sends exact command metadata and validates membership',
    () async {
      final _StubApiClient client = _StubApiClient(200, _memberBody);
      final InviteResponseCommandResult result =
          await CoreApiInviteResponseGateway(client: client).respond(
            const InviteResponseCommandRequest(
              context: context,
              expectedFamilyId: _familyId,
              decision: InviteResponseDecision.accept,
              correlationId: correlationId,
              idempotencyKey: ApIdempotencyKey('invite-response-command-0009'),
            ),
          );

      expect(result, isA<InviteResponseCommandSucceeded>());
      expect(client.request?.method, ApHttpMethod.post);
      expect(client.request?.path, endsWith('/accept'));
      expect(client.request?.headers['X-Invite-Proof'], context.inviteProof);
      expect(
        client.request?.idempotencyKey?.value,
        'invite-response-command-0009',
      );
    },
  );

  test('decline accepts only a terminal declined receipt', () async {
    final _StubApiClient client = _StubApiClient(200, <String, Object?>{
      ..._inviteBody,
      'state': 'DECLINED',
      'version': 2,
    });
    final InviteResponseCommandResult result =
        await CoreApiInviteResponseGateway(client: client).respond(
          const InviteResponseCommandRequest(
            context: context,
            expectedFamilyId: _familyId,
            decision: InviteResponseDecision.decline,
            correlationId: correlationId,
            idempotencyKey: ApIdempotencyKey('invite-response-command-0009'),
          ),
        );

    expect(result, isA<InviteResponseCommandSucceeded>());
    expect(client.request?.path, endsWith('/decline'));
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      410,
      'FAMILY_INVITE_EXPIRED',
      InviteResponseFailureReason.expired,
    ),
    const _FailureCase(
      410,
      'FAMILY_INVITE_REVOKED',
      InviteResponseFailureReason.revoked,
    ),
    const _FailureCase(
      409,
      'FAMILY_INVITE_ALREADY_USED',
      InviteResponseFailureReason.alreadyUsed,
    ),
    const _FailureCase(
      409,
      'FAMILY_MEMBER_LIMIT',
      InviteResponseFailureReason.memberLimit,
    ),
    const _FailureCase(
      503,
      'AUDIT_WRITE_FAILED',
      InviteResponseFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code}', () async {
      final InviteResponseCommandFailed result =
          await CoreApiInviteResponseGateway(
                client: _StubApiClient(candidate.status, <String, Object?>{
                  'code': candidate.code,
                }),
              ).respond(
                const InviteResponseCommandRequest(
                  context: context,
                  expectedFamilyId: _familyId,
                  decision: InviteResponseDecision.accept,
                  correlationId: correlationId,
                  idempotencyKey: ApIdempotencyKey(
                    'invite-response-command-0009',
                  ),
                ),
              )
              as InviteResponseCommandFailed;
      expect(result.reason, candidate.reason);
    });
  }

  test('unexpected fields fail closed', () async {
    final InviteResponseLoadFailed result =
        await CoreApiInviteResponseGateway(
              client: _StubApiClient(200, <String, Object?>{
                ..._inviteBody,
                'recipient': 'must-not-be-projected@example.test',
              }),
            ).load(
              const InviteResponseLoadRequest(
                context: context,
                correlationId: correlationId,
              ),
            )
            as InviteResponseLoadFailed;

    expect(result.reason, InviteResponseFailureReason.malformedProjection);
  });
}

const String _familyId = '76000000-0000-4000-8000-000000000009';

const Map<String, Object?> _inviteBody = <String, Object?>{
  'invite_id': '74000000-0000-4000-8000-000000000009',
  'family_id': _familyId,
  'requested_role': 'CAREGIVER',
  'child_profile_ids': <String>['71000000-0000-4000-8000-000000000040'],
  'state': 'PENDING',
  'expires_at': '2027-07-20T20:00:00Z',
  'version': 1,
};

const Map<String, Object?> _memberBody = <String, Object?>{
  'member_id': '72000000-0000-4000-8000-000000000009',
  'family_id': _familyId,
  'account_id': '73000000-0000-4000-8000-000000000009',
  'role': 'CAREGIVER',
  'status': 'ACTIVE',
  'child_profile_ids': <String>['71000000-0000-4000-8000-000000000040'],
  'version': 1,
  'authorization_version': 1,
};

final class _StubApiClient implements ApApiClient {
  _StubApiClient(this.statusCode, this.body);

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

final class _FailureCase {
  const _FailureCase(this.status, this.code, this.reason);

  final int status;
  final String code;
  final InviteResponseFailureReason reason;
}
