import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/household/parent_home/data/parent_home_gateways.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('composes the approved Parent Home projections', () async {
    final _QueueApiClient client = _QueueApiClient(<Object?>[
      _adult,
      <Object?>[_family],
      _directory,
      <Object?>[_child],
    ]);
    final CoreApiParentHomeGateway gateway = CoreApiParentHomeGateway(
      client: client,
      clock: () => DateTime.utc(2027, 7, 20, 10, 30),
    );

    final ParentHomeGatewayResult result = await gateway.load(_request);

    expect(result, isA<ParentHomeGatewaySucceeded>());
    final ParentHomeSnapshot snapshot =
        (result as ParentHomeGatewaySucceeded).snapshot;
    expect(snapshot.accountId, _accountId);
    expect(snapshot.familyId, _familyId);
    expect(snapshot.memberCount, 2);
    expect(snapshot.pendingInvitationCount, 1);
    expect(snapshot.featuredChild?.nickname, 'Bé Mây');
    expect(
      client.requests.map((ApApiRequest request) => request.path),
      <String>[
        '/v1/me',
        '/v1/me/families',
        '/v1/families/$_familyId/directory',
        '/v1/families/$_familyId/child-profiles',
      ],
    );
    expect(
      client.requests.every(
        (ApApiRequest request) =>
            request.correlationId == _request.correlationId,
      ),
      isTrue,
    );
  });

  test(
    'multiple households fail closed without an explicit selection',
    () async {
      final _QueueApiClient client = _QueueApiClient(<Object?>[
        _adult,
        <Object?>[
          _family,
          <String, Object?>{
            ..._family,
            'family_id': '71000000-0000-4000-8000-000000000038',
          },
        ],
      ]);

      final ParentHomeGatewayResult result = await CoreApiParentHomeGateway(
        client: client,
      ).load(_request);

      expect(result, isA<ParentHomeGatewayFailed>());
      expect(
        (result as ParentHomeGatewayFailed).reason,
        ParentHomeFailureReason.familySelectionRequired,
      );
      expect(client.requests, hasLength(2));
    },
  );

  test('offline is mapped without exposing a partial projection', () async {
    final ParentHomeGatewayResult result = await CoreApiParentHomeGateway(
      client: _FailingApiClient(),
    ).load(_request);

    expect(result, isA<ParentHomeGatewayFailed>());
    expect(
      (result as ParentHomeGatewayFailed).reason,
      ParentHomeFailureReason.offline,
    );
  });
}

const String _accountId = '73000000-0000-4000-8000-000000000037';
const String _familyId = '71000000-0000-4000-8000-000000000037';
const ParentHomeRequest _request = ParentHomeRequest(
  correlationId: ApCorrelationId('75000000-0000-4000-8000-000000000037'),
);
const Map<String, Object?> _adult = <String, Object?>{
  'account_id': _accountId,
  'display_name': 'Bạn',
  'locale': 'vi',
  'status': 'ACTIVE',
  'authorization_version': 2,
  'version': 2,
};
const Map<String, Object?> _family = <String, Object?>{
  'family_id': _familyId,
  'display_name': 'Nhà Mây',
  'role': 'ACCOUNT_OWNER',
  'version': 2,
  'authorization_version': 2,
};
const Map<String, Object?> _directory = <String, Object?>{
  'family_id': _familyId,
  'members': <Object?>[
    <String, Object?>{'member_id': 'member-1'},
    <String, Object?>{'member_id': 'member-2'},
  ],
  'pending_invitations': <Object?>[
    <String, Object?>{'invite_id': 'invite-1'},
  ],
  'can_invite': true,
};
const Map<String, Object?> _child = <String, Object?>{
  'child_profile_id': '76000000-0000-4000-8000-000000000010',
  'family_id': _familyId,
  'nickname': 'Bé Mây',
  'age_band': '48_59_MONTHS',
  'language_mode': 'VI',
  'status': 'ACTIVE',
  'version': 1,
};

final class _QueueApiClient implements ApApiClient {
  _QueueApiClient(this.bodies);

  final List<Object?> bodies;
  final List<ApApiRequest> requests = <ApApiRequest>[];
  var _index = 0;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    requests.add(request);
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(statusCode: 200, body: bodies[_index++] as T),
    );
  }
}

final class _FailingApiClient implements ApApiClient {
  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async =>
      ApFailed<ApApiResponse<T>>(
        const ApFailure(
          code: ApErrorCode.offline,
          message: 'synthetic-offline',
          retryable: true,
        ),
      );
}
