import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/household/family_member_detail/data/family_member_detail_gateways.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'load composes target detail and permission from member projection',
    () async {
      final _QueueApiClient client = _QueueApiClient(<_Response>[
        const _Response(200, <Object?>[_actorBody, _targetBody]),
      ]);
      final FamilyMemberDetailLoadSucceeded result =
          await CoreApiFamilyMemberDetailGateway(client: client).load(
                const FamilyMemberDetailLoadRequest(
                  context: _context,
                  correlationId: _correlationId,
                ),
              )
              as FamilyMemberDetailLoadSucceeded;

      expect(result.snapshot.role, FamilyMemberRole.caregiver);
      expect(result.snapshot.canManage, isTrue);
      expect(result.snapshot.childProfileIds, hasLength(1));
      expect(client.requests.single.path, '/v1/families/$_familyId/members');
    },
  );

  test('co-admin can manage caregiver but not another co-admin', () async {
    final _QueueApiClient client = _QueueApiClient(<_Response>[
      _Response(200, <Object?>[
        <String, Object?>{..._actorBody, 'role': 'FAMILY_ADMIN'},
        _targetBody,
      ]),
      _Response(200, <Object?>[
        <String, Object?>{..._actorBody, 'role': 'FAMILY_ADMIN'},
        <String, Object?>{..._targetBody, 'role': 'FAMILY_ADMIN'},
      ]),
    ]);
    final CoreApiFamilyMemberDetailGateway gateway =
        CoreApiFamilyMemberDetailGateway(client: client);

    final FamilyMemberDetailLoadSucceeded caregiver =
        await gateway.load(
              const FamilyMemberDetailLoadRequest(
                context: _context,
                correlationId: _correlationId,
              ),
            )
            as FamilyMemberDetailLoadSucceeded;
    final FamilyMemberDetailLoadSucceeded admin =
        await gateway.load(
              const FamilyMemberDetailLoadRequest(
                context: _context,
                correlationId: _correlationId,
              ),
            )
            as FamilyMemberDetailLoadSucceeded;

    expect(caregiver.snapshot.canManage, isTrue);
    expect(admin.snapshot.canManage, isFalse);
  });

  test('update keeps child scope and sends version guard', () async {
    final _QueueApiClient client = _QueueApiClient(<_Response>[
      _Response(200, <String, Object?>{
        ..._targetBody,
        'role': 'FAMILY_ADMIN',
        'version': 4,
        'authorization_version': 4,
      }),
    ]);
    final FamilyMemberDetailUpdateResult result =
        await CoreApiFamilyMemberDetailGateway(client: client).update(
          const FamilyMemberDetailUpdateRequest(
            context: _context,
            expectedVersion: 3,
            role: FamilyMemberRole.familyAdmin,
            childProfileIds: <String>[_childId],
            correlationId: _correlationId,
            idempotencyKey: _idempotencyKey,
          ),
        );

    expect(result, isA<FamilyMemberDetailUpdateSucceeded>());
    expect(client.requests.single.method, ApHttpMethod.patch);
    expect(client.requests.single.body, <String, Object?>{
      'expected_version': 3,
      'role': 'FAMILY_ADMIN',
      'child_profile_ids': <String>[_childId],
    });
  });

  test('revoke sends authorization version and canonical reason', () async {
    final _QueueApiClient client = _QueueApiClient(<_Response>[
      const _Response(200, <String, Object?>{
        'resource_id': _memberId,
        'version': 4,
        'authorization_version': 4,
      }),
    ]);
    final FamilyMemberDetailRevokeResult result =
        await CoreApiFamilyMemberDetailGateway(client: client).revoke(
          const FamilyMemberDetailRevokeRequest(
            context: _context,
            expectedAuthorizationVersion: 3,
            correlationId: _correlationId,
            idempotencyKey: _idempotencyKey,
          ),
        );

    expect(result, isA<FamilyMemberDetailRevokeSucceeded>());
    expect(client.requests.single.path, endsWith('/$_memberId/revoke'));
    expect(client.requests.single.body, <String, Object?>{
      'expected_authorization_version': 3,
      'reason_code': 'MEMBERSHIP_REVOKED',
    });
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      403,
      'AUTH_RECENT_LOGIN_REQUIRED',
      FamilyMemberDetailFailureReason.recentAuthenticationRequired,
    ),
    const _FailureCase(
      409,
      'STALE_RESOURCE_VERSION',
      FamilyMemberDetailFailureReason.staleVersion,
    ),
    const _FailureCase(
      409,
      'FAMILY_LAST_OWNER_REQUIRED',
      FamilyMemberDetailFailureReason.lastOwnerRequired,
    ),
    const _FailureCase(
      503,
      'AUDIT_WRITE_FAILED',
      FamilyMemberDetailFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code}', () async {
      final FamilyMemberDetailUpdateFailed result =
          await CoreApiFamilyMemberDetailGateway(
                client: _QueueApiClient(<_Response>[
                  _Response(candidate.status, <String, Object?>{
                    'code': candidate.code,
                  }),
                ]),
              ).update(
                const FamilyMemberDetailUpdateRequest(
                  context: _context,
                  expectedVersion: 3,
                  role: FamilyMemberRole.familyAdmin,
                  childProfileIds: <String>[_childId],
                  correlationId: _correlationId,
                  idempotencyKey: _idempotencyKey,
                ),
              )
              as FamilyMemberDetailUpdateFailed;
      expect(result.reason, candidate.reason);
    });
  }
}

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _memberId = '72000000-0000-4000-8000-000000000038';
const String _currentAccountId = '73000000-0000-4000-8000-000000000037';
const String _childId = '71000000-0000-4000-8000-000000000040';
const FamilyMemberDetailContext _context = FamilyMemberDetailContext(
  familyId: _familyId,
  memberId: _memberId,
  currentAccountId: _currentAccountId,
);
const ApCorrelationId _correlationId = ApCorrelationId(
  '75000000-0000-4000-8000-000000000039',
);
const ApIdempotencyKey _idempotencyKey = ApIdempotencyKey(
  'family-member-detail-command-0039',
);
const Map<String, Object?> _actorBody = <String, Object?>{
  'member_id': '72000000-0000-4000-8000-000000000037',
  'family_id': _familyId,
  'account_id': _currentAccountId,
  'role': 'ACCOUNT_OWNER',
  'status': 'ACTIVE',
  'child_profile_ids': <String>[],
  'version': 2,
  'authorization_version': 2,
};
const Map<String, Object?> _targetBody = <String, Object?>{
  'member_id': _memberId,
  'family_id': _familyId,
  'account_id': '73000000-0000-4000-8000-000000000038',
  'role': 'CAREGIVER',
  'status': 'ACTIVE',
  'child_profile_ids': <String>[_childId],
  'version': 3,
  'authorization_version': 3,
};

final class _QueueApiClient implements ApApiClient {
  _QueueApiClient(this.responses);

  final List<_Response> responses;
  final List<ApApiRequest> requests = <ApApiRequest>[];

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    requests.add(request);
    final _Response response = responses.removeAt(0);
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(
        statusCode: response.statusCode,
        body: response.body as T,
      ),
    );
  }
}

final class _Response {
  const _Response(this.statusCode, this.body);

  final int statusCode;
  final Object? body;
}

final class _FailureCase {
  const _FailureCase(this.status, this.code, this.reason);

  final int status;
  final String code;
  final FamilyMemberDetailFailureReason reason;
}
