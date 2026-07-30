import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/identity/authentication_methods/data/authentication_methods_gateways.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'loads account and factor-change permission from released paths',
    () async {
      final _QueueApiClient client =
          _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
            const ApSuccess<ApApiResponse<Object?>>(
              ApApiResponse<Object?>(statusCode: 200, body: _adultBody),
            ),
            const ApSuccess<ApApiResponse<Object?>>(
              ApApiResponse<Object?>(statusCode: 200, body: _permissionBody),
            ),
          ]);
      final CoreApiAuthenticationMethodsGateway gateway =
          CoreApiAuthenticationMethodsGateway(
            client: client,
            clock: () => _updatedAt,
          );

      final AuthenticationMethodsLoadResult result = await gateway.load(
        const AuthenticationMethodsLoadRequest(
          correlationId: ApCorrelationId(_correlationId),
        ),
      );

      expect(result, isA<AuthenticationMethodsLoadSucceeded>());
      expect(client.requests, hasLength(2));
      expect(client.requests[0].path, '/v1/me');
      expect(client.requests[1].path, '/v1/me/permissions');
      expect(
        client.requests.map((ApApiRequest request) => request.method),
        everyElement(ApHttpMethod.get),
      );
      expect(
        client.requests.map(
          (ApApiRequest request) => request.correlationId.value,
        ),
        everyElement(_correlationId),
      );
      final AuthenticationMethodsSnapshot snapshot =
          (result as AuthenticationMethodsLoadSucceeded).snapshot;
      expect(snapshot.accountId, _accountId);
      expect(snapshot.accountVersion, 7);
      expect(snapshot.authorizationVersion, 4);
      expect(
        snapshot.permission,
        FactorChangePermission.recentAuthenticationRequired,
      );
      expect(snapshot.policyVersion, 'IH-SEC-1.0.0');
      expect(snapshot.updatedAtUtc, _updatedAt);
    },
  );

  for (final _PermissionCase candidate in <_PermissionCase>[
    const _PermissionCase('ALLOW', null, FactorChangePermission.allowed),
    const _PermissionCase(
      'DENY',
      'RECENT_AUTH_REQUIRED',
      FactorChangePermission.recentAuthenticationRequired,
    ),
    const _PermissionCase('DENY', null, FactorChangePermission.denied),
    const _PermissionCase('LIMITED', null, FactorChangePermission.denied),
  ]) {
    test(
      'maps ${candidate.decision}/${candidate.guard} without widening access',
      () async {
        final Map<String, Object?> permissionBody = <String, Object?>{
          'policy_version': 'IH-SEC-1.0.0',
          'permissions': <Object?>[
            <String, Object?>{
              'command_id': 'IH_IDENTITY_FACTOR_CHANGE',
              'decision': candidate.decision,
              'guard': candidate.guard,
            },
          ],
        };
        final AuthenticationMethodsLoadSucceeded result =
            await CoreApiAuthenticationMethodsGateway(
                  client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
                    const ApSuccess<ApApiResponse<Object?>>(
                      ApApiResponse<Object?>(statusCode: 200, body: _adultBody),
                    ),
                    ApSuccess<ApApiResponse<Object?>>(
                      ApApiResponse<Object?>(
                        statusCode: 200,
                        body: permissionBody,
                      ),
                    ),
                  ]),
                ).load(
                  const AuthenticationMethodsLoadRequest(
                    correlationId: ApCorrelationId(_correlationId),
                  ),
                )
                as AuthenticationMethodsLoadSucceeded;

        expect(result.snapshot.permission, candidate.permission);
      },
    );
  }

  test('widened account or permission projections fail closed', () async {
    for (final List<Object?> responses in <List<Object?>>[
      <Object?>[
        <String, Object?>{..._adultBody, 'email': 'adult@example.test'},
        _permissionBody,
      ],
      <Object?>[
        <String, Object?>{..._adultBody, 'locale': 42},
        _permissionBody,
      ],
      <Object?>[
        _adultBody,
        <String, Object?>{
          ..._permissionBody,
          'authentication_factors': <Object?>[],
        },
      ],
    ]) {
      final AuthenticationMethodsLoadFailed result =
          await CoreApiAuthenticationMethodsGateway(
                client: _QueueApiClient(
                  responses
                      .map(
                        (Object? body) => ApSuccess<ApApiResponse<Object?>>(
                          ApApiResponse<Object?>(statusCode: 200, body: body),
                        ),
                      )
                      .toList(growable: false),
                ),
              ).load(
                const AuthenticationMethodsLoadRequest(
                  correlationId: ApCorrelationId(_correlationId),
                ),
              )
              as AuthenticationMethodsLoadFailed;

      expect(
        result.reason,
        AuthenticationMethodsFailureReason.malformedProjection,
      );
    }
  });

  test('add passkey sends exact command headers and body', () async {
    final _QueueApiClient client = _QueueApiClient(
      <ApResult<ApApiResponse<Object?>>>[
        const ApSuccess<ApApiResponse<Object?>>(
          ApApiResponse<Object?>(
            statusCode: 201,
            body: <String, Object?>{
              'resource_id': _accountId,
              'version': 8,
              'authorization_version': 5,
            },
          ),
        ),
      ],
    );

    final AddAuthenticationFactorResult result =
        await CoreApiAuthenticationMethodsGateway(client: client).addFactor(
          const AddAuthenticationFactorRequest(
            factorType: AuthenticationFactorType.passkey,
            expectedAccountId: _accountId,
            expectedVersion: 7,
            stepUpIntentId: _stepUpIntentId,
            correlationId: ApCorrelationId(_correlationId),
            idempotencyKey: ApIdempotencyKey(_idempotencyKey),
          ),
        );

    expect(result, isA<AddAuthenticationFactorSucceeded>());
    final ApApiRequest request = client.requests.single;
    expect(request.method, ApHttpMethod.post);
    expect(request.path, '/v1/me/authentication-factors');
    expect(request.correlationId.value, _correlationId);
    expect(request.idempotencyKey?.value, _idempotencyKey);
    expect(request.body, <String, Object?>{
      'expected_version': 7,
      'factor_type': 'PASSKEY',
      'step_up_intent_id': _stepUpIntentId,
    });
    final AuthenticationFactorChangeReceipt receipt =
        (result as AddAuthenticationFactorSucceeded).receipt;
    expect(receipt.resourceId, _accountId);
    expect(receipt.version, 8);
    expect(receipt.authorizationVersion, 5);
  });

  test('invalid or widened success receipt is rejected', () async {
    for (final Object? body in <Object?>[
      const <String, Object?>{
        'resource_id': _accountId,
        'version': 7,
        'authorization_version': 5,
      },
      const <String, Object?>{
        'resource_id': _accountId,
        'version': 8,
        'authorization_version': 5,
        'provider_token': 'must-not-be-accepted',
      },
    ]) {
      final AddAuthenticationFactorFailed result =
          await CoreApiAuthenticationMethodsGateway(
                client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
                  ApSuccess<ApApiResponse<Object?>>(
                    ApApiResponse<Object?>(statusCode: 201, body: body),
                  ),
                ]),
              ).addFactor(
                const AddAuthenticationFactorRequest(
                  factorType: AuthenticationFactorType.passkey,
                  expectedAccountId: _accountId,
                  expectedVersion: 7,
                  stepUpIntentId: _stepUpIntentId,
                  correlationId: ApCorrelationId(_correlationId),
                  idempotencyKey: ApIdempotencyKey(_idempotencyKey),
                ),
              )
              as AddAuthenticationFactorFailed;

      expect(
        result.reason,
        AuthenticationMethodsFailureReason.malformedProjection,
      );
    }
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      403,
      'AUTH_RECENT_LOGIN_REQUIRED',
      AuthenticationMethodsFailureReason.recentAuthenticationRequired,
    ),
    const _FailureCase(
      409,
      'STALE_RESOURCE_VERSION',
      AuthenticationMethodsFailureReason.staleVersion,
    ),
    const _FailureCase(
      409,
      'IDEMPOTENCY_KEY_REUSED',
      AuthenticationMethodsFailureReason.idempotencyConflict,
    ),
    const _FailureCase(
      429,
      'RATE_LIMITED',
      AuthenticationMethodsFailureReason.rateLimited,
    ),
    const _FailureCase(
      503,
      'AUDIT_WRITE_FAILED',
      AuthenticationMethodsFailureReason.auditFailed,
    ),
  ]) {
    test('maps ${candidate.code} without exposing response details', () async {
      final AddAuthenticationFactorFailed result =
          await CoreApiAuthenticationMethodsGateway(
                client: _QueueApiClient(<ApResult<ApApiResponse<Object?>>>[
                  ApSuccess<ApApiResponse<Object?>>(
                    ApApiResponse<Object?>(
                      statusCode: candidate.status,
                      body: <String, Object?>{
                        'code': candidate.code,
                        'details': <String, Object?>{
                          'credential': 'must-not-be-exposed',
                        },
                      },
                    ),
                  ),
                ]),
              ).addFactor(
                const AddAuthenticationFactorRequest(
                  factorType: AuthenticationFactorType.passkey,
                  expectedAccountId: _accountId,
                  expectedVersion: 7,
                  stepUpIntentId: _stepUpIntentId,
                  correlationId: ApCorrelationId(_correlationId),
                  idempotencyKey: ApIdempotencyKey(_idempotencyKey),
                ),
              )
              as AddAuthenticationFactorFailed;

      expect(result.reason, candidate.reason);
      expect(result.failure.message, candidate.code);
      expect(result.failure.message, isNot(contains('must-not-be-exposed')));
    });
  }
}

const String _accountId = '10000000-0000-4000-8000-000000000043';
const String _stepUpIntentId = '20000000-0000-4000-8000-000000000053';
const String _correlationId = '30000000-0000-4000-8000-000000000043';
const String _idempotencyKey = 'mobile-test-f043-command';
final DateTime _updatedAt = DateTime.utc(2026, 7, 28, 2, 42);

const Map<String, Object?> _adultBody = <String, Object?>{
  'account_id': _accountId,
  'authorization_version': 4,
  'display_name': 'Người lớn thử nghiệm',
  'locale': 'vi',
  'status': 'ACTIVE',
  'version': 7,
};

const Map<String, Object?> _permissionBody = <String, Object?>{
  'policy_version': 'IH-SEC-1.0.0',
  'permissions': <Object?>[
    <String, Object?>{
      'command_id': 'IH_IDENTITY_FACTOR_CHANGE',
      'decision': 'DENY',
      'guard': 'RECENT_AUTH_REQUIRED',
    },
  ],
};

final class _QueueApiClient implements ApApiClient {
  _QueueApiClient(this.results);

  final List<ApResult<ApApiResponse<Object?>>> results;
  final List<ApApiRequest> requests = <ApApiRequest>[];
  var _index = 0;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    requests.add(request);
    final ApResult<ApApiResponse<Object?>> result = results[_index++];
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) =>
        ApSuccess<ApApiResponse<T>>(
          ApApiResponse<T>(statusCode: value.statusCode, body: value.body as T),
        ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        ApFailed<ApApiResponse<T>>(failure),
    };
  }
}

final class _PermissionCase {
  const _PermissionCase(this.decision, this.guard, this.permission);

  final String decision;
  final String? guard;
  final FactorChangePermission permission;
}

final class _FailureCase {
  const _FailureCase(this.status, this.code, this.reason);

  final int status;
  final String code;
  final AuthenticationMethodsFailureReason reason;
}
