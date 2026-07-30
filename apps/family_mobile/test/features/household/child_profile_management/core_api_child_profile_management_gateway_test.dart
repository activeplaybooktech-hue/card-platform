import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/household/child_profile_management/data/child_profile_management_gateways.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads through the released nested GET route', () async {
    final _StubApiClient client = _StubApiClient(200, _activeBody);
    final CoreApiChildProfileManagementGateway gateway =
        CoreApiChildProfileManagementGateway(client: client);

    final ChildProfileLoadResult result = await gateway.load(_loadRequest);

    expect(result, isA<ChildProfileLoadSucceeded>());
    expect(client.request?.method, ApHttpMethod.get);
    expect(
      client.request?.path,
      '/v1/families/70000000-0000-4000-8000-000000000054/'
      'child-profiles/71000000-0000-4000-8000-000000000054',
    );
    expect(client.request?.idempotencyKey, isNull);
    expect(
      client.request?.correlationId.value,
      _loadRequest.correlationId.value,
    );
  });

  test('updates only the released allowlist with command metadata', () async {
    final _StubApiClient client = _StubApiClient(200, <String, Object?>{
      ..._activeBody,
      'nickname': null,
      'language_mode': 'BRIDGE_VI_EN',
      'version': 4,
    });
    final CoreApiChildProfileManagementGateway gateway =
        CoreApiChildProfileManagementGateway(client: client);

    final ChildProfileMutationResult result = await gateway.update(
      _updateRequest,
    );

    expect(result, isA<ChildProfileMutationSucceeded>());
    expect(client.request?.method, ApHttpMethod.patch);
    expect(client.request?.body, const <String, Object?>{
      'nickname': null,
      'age_band': '36_47_MONTHS',
      'language_mode': 'BRIDGE_VI_EN',
      'expected_version': 3,
    });
    expect(
      client.request?.idempotencyKey?.value,
      _updateRequest.idempotencyKey.value,
    );
  });

  test(
    'archives through the versioned POST and requires archived response',
    () async {
      final _StubApiClient client = _StubApiClient(200, _archivedBody);
      final CoreApiChildProfileManagementGateway gateway =
          CoreApiChildProfileManagementGateway(client: client);

      final ChildProfileMutationResult result = await gateway.archive(
        _archiveRequest,
      );

      expect(result, isA<ChildProfileMutationSucceeded>());
      expect(client.request?.method, ApHttpMethod.post);
      expect(
        client.request?.path,
        endsWith(
          '/child-profiles/71000000-0000-4000-8000-000000000054/archive',
        ),
      );
      expect(client.request?.body, const <String, Object?>{
        'expected_version': 3,
      });

      final _StubApiClient invalid = _StubApiClient(200, _activeBody);
      final ChildProfileMutationFailed failed =
          await CoreApiChildProfileManagementGateway(
                client: invalid,
              ).archive(_archiveRequest)
              as ChildProfileMutationFailed;
      expect(
        failed.reason,
        ChildProfileManagementFailureReason.malformedProjection,
      );
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      401,
      null,
      ChildProfileManagementFailureReason.sessionExpired,
    ),
    const _FailureCase(
      403,
      'FAMILY_ACCESS_DENIED',
      ChildProfileManagementFailureReason.accessDenied,
    ),
    const _FailureCase(
      403,
      'AUTH_RECENT_LOGIN_REQUIRED',
      ChildProfileManagementFailureReason.recentAuthenticationRequired,
    ),
    const _FailureCase(
      409,
      'STALE_RESOURCE_VERSION',
      ChildProfileManagementFailureReason.staleVersion,
    ),
    const _FailureCase(
      409,
      'IDEMPOTENCY_KEY_REUSED',
      ChildProfileManagementFailureReason.idempotencyConflict,
    ),
    const _FailureCase(
      422,
      'CHILD_PROFILE_MINIMUM_DATA',
      ChildProfileManagementFailureReason.minimumData,
    ),
    const _FailureCase(
      500,
      'AUDIT_WRITE_FAILED',
      ChildProfileManagementFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code ?? candidate.statusCode}', () async {
      final CoreApiChildProfileManagementGateway gateway =
          CoreApiChildProfileManagementGateway(
            client: _StubApiClient(candidate.statusCode, <String, Object?>{
              if (candidate.code case final String value) 'code': value,
            }),
          );

      final ChildProfileMutationFailed result =
          await gateway.archive(_archiveRequest) as ChildProfileMutationFailed;

      expect(result.reason, candidate.reason);
    });
  }

  test('rejects invalid IDs and mismatched projections before trust', () async {
    final _StubApiClient invalidContextClient = _StubApiClient(
      200,
      _activeBody,
    );
    final ChildProfileLoadFailed invalidContext =
        await CoreApiChildProfileManagementGateway(
              client: invalidContextClient,
            ).load(
              const ChildProfileLoadRequest(
                familyId: 'not-a-family',
                childProfileId: 'not-a-child',
                correlationId: _correlationId,
              ),
            )
            as ChildProfileLoadFailed;
    expect(
      invalidContext.reason,
      ChildProfileManagementFailureReason.malformedProjection,
    );
    expect(invalidContextClient.request, isNull);

    final ChildProfileLoadFailed mismatched =
        await CoreApiChildProfileManagementGateway(
              client: _StubApiClient(200, <String, Object?>{
                ..._activeBody,
                'family_id': '70000000-0000-4000-8000-000000000099',
              }),
            ).load(_loadRequest)
            as ChildProfileLoadFailed;
    expect(
      mismatched.reason,
      ChildProfileManagementFailureReason.malformedProjection,
    );
  });

  test('preserves unknown-outcome metadata for safe command retry', () async {
    final CoreApiChildProfileManagementGateway gateway =
        CoreApiChildProfileManagementGateway(
          client: _FailingApiClient(
            const ApFailure(
              code: ApErrorCode.timeout,
              message: 'timeout',
              retryable: true,
            ),
          ),
        );

    final ChildProfileMutationFailed result =
        await gateway.update(_updateRequest) as ChildProfileMutationFailed;

    expect(result.reason, ChildProfileManagementFailureReason.timeout);
    expect(result.failure.retryable, isTrue);
    expect(
      result.failure.correlationId?.value,
      _updateRequest.correlationId.value,
    );
  });
}

const ApCorrelationId _correlationId = ApCorrelationId(
  '10000000-0000-4000-8000-000000000054',
);

const ChildProfileLoadRequest _loadRequest = ChildProfileLoadRequest(
  familyId: '70000000-0000-4000-8000-000000000054',
  childProfileId: '71000000-0000-4000-8000-000000000054',
  correlationId: _correlationId,
);

const ChildProfileUpdateRequest _updateRequest = ChildProfileUpdateRequest(
  familyId: '70000000-0000-4000-8000-000000000054',
  childProfileId: '71000000-0000-4000-8000-000000000054',
  nickname: null,
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.bridgeVietnameseEnglish,
  expectedVersion: 3,
  correlationId: _correlationId,
  idempotencyKey: ApIdempotencyKey('mobile-f054-update'),
);

const ChildProfileArchiveRequest _archiveRequest = ChildProfileArchiveRequest(
  familyId: '70000000-0000-4000-8000-000000000054',
  childProfileId: '71000000-0000-4000-8000-000000000054',
  expectedVersion: 3,
  correlationId: _correlationId,
  idempotencyKey: ApIdempotencyKey('mobile-f054-archive'),
);

const Map<String, Object?> _activeBody = <String, Object?>{
  'child_profile_id': '71000000-0000-4000-8000-000000000054',
  'family_id': '70000000-0000-4000-8000-000000000054',
  'nickname': 'Mây',
  'age_band': '36_47_MONTHS',
  'language_mode': 'VI',
  'status': 'ACTIVE',
  'version': 3,
};

final Map<String, Object?> _archivedBody = <String, Object?>{
  ..._activeBody,
  'status': 'ARCHIVED',
  'version': 4,
};

final class _FailureCase {
  const _FailureCase(this.statusCode, this.code, this.reason);

  final int statusCode;
  final String? code;
  final ChildProfileManagementFailureReason reason;
}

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

final class _FailingApiClient implements ApApiClient {
  const _FailingApiClient(this.failure);

  final ApFailure failure;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async =>
      ApFailed<ApApiResponse<T>>(failure);
}
