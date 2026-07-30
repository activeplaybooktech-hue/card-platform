import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/identity/account_recovery/application/account_recovery_controller.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening and confirmation remain local and cause no side effect', () {
    final _RecordingChallengeGateway challengeGateway =
        _RecordingChallengeGateway();
    final _RecordingCompletionGateway completionGateway =
        _RecordingCompletionGateway();
    final ProviderContainer container = _container(
      challengeGateway: challengeGateway,
      completionGateway: completionGateway,
    );
    addTearDown(container.dispose);
    final AccountRecoveryController controller = container.read(
      accountRecoveryControllerProvider.notifier,
    );

    controller.begin(subject: ' Adult@Example.Test ');
    expect(
      container.read(accountRecoveryControllerProvider).screenState,
      isA<ApScreenInitial<AccountRecoveryContent>>(),
    );
    controller.showConfirmation();

    final AccountRecoveryModel model = container.read(
      accountRecoveryControllerProvider,
    );
    expect(model.subject, 'adult@example.test');
    expect(model.screenState, isA<ApScreenContent<AccountRecoveryContent>>());
    expect(challengeGateway.requests, isEmpty);
    expect(completionGateway.requests, isEmpty);
  });

  test(
    'requests a purpose-bound passkey challenge with command metadata',
    () async {
      final _RecordingChallengeGateway challengeGateway =
          _RecordingChallengeGateway();
      final _RecordingBreadcrumbs breadcrumbs = _RecordingBreadcrumbs();
      final ProviderContainer container = _container(
        challengeGateway: challengeGateway,
        completionGateway: _RecordingCompletionGateway(),
        breadcrumbs: breadcrumbs,
      );
      addTearDown(container.dispose);
      final AccountRecoveryController controller = container.read(
        accountRecoveryControllerProvider.notifier,
      )..begin(subject: ' Adult@Example.Test ');

      final AccountRecoveryActionResult? result = await controller
          .requestPrimaryChallenge();

      expect(result, isA<AccountRecoveryChallengeReady>());
      final AdultAuthChallengeRequest request =
          challengeGateway.requests.single;
      expect(request.email, 'adult@example.test');
      expect(request.purpose, AdultAuthPurpose.recovery);
      expect(request.method, AdultAuthMethod.passkey);
      expect(request.correlationId.value, 'correlation-test');
      expect(request.idempotencyKey.value, 'idempotency-test');
      expect(
        breadcrumbs.metadata.expand((Map<String, Object?> item) => item.values),
        isNot(contains('adult@example.test')),
      );
      expect(
        breadcrumbs.metadata.expand((Map<String, Object?> item) => item.values),
        isNot(contains('challenge-test')),
      );
    },
  );

  test(
    'requests email code only through the explicit alternative path',
    () async {
      final _RecordingChallengeGateway challengeGateway =
          _RecordingChallengeGateway();
      final ProviderContainer container = _container(
        challengeGateway: challengeGateway,
        completionGateway: _RecordingCompletionGateway(),
      );
      addTearDown(container.dispose);
      final AccountRecoveryController controller = container.read(
        accountRecoveryControllerProvider.notifier,
      )..begin(subject: 'adult@example.test');

      final AccountRecoveryActionResult? result = await controller
          .requestEmailCodeChallenge();

      expect(result, isA<AccountRecoveryChallengeReady>());
      expect(challengeGateway.requests.single.method, AdultAuthMethod.emailOtp);
      expect(
        challengeGateway.requests.single.purpose,
        AdultAuthPurpose.recovery,
      );
    },
  );

  test('fails closed when the recovery subject is unavailable', () async {
    final _RecordingChallengeGateway challengeGateway =
        _RecordingChallengeGateway();
    final ProviderContainer container = _container(
      challengeGateway: challengeGateway,
      completionGateway: _RecordingCompletionGateway(),
    );
    addTearDown(container.dispose);

    final AccountRecoveryActionResult? result = await container
        .read(accountRecoveryControllerProvider.notifier)
        .requestPrimaryChallenge();

    expect(result, isNull);
    expect(challengeGateway.requests, isEmpty);
    expect(
      container.read(accountRecoveryControllerProvider).screenState,
      isA<ApScreenReadOnly<AccountRecoveryContent>>(),
    );
  });

  test(
    'rejects a mismatched purpose or method at the recovery boundary',
    () async {
      final _RecordingChallengeGateway challengeGateway =
          _RecordingChallengeGateway(
            result: ApSuccess<AdultAuthChallengeAcknowledgement>(
              AdultAuthChallengeAcknowledgement(
                challengeId: 'challenge-test',
                expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
                purpose: AdultAuthPurpose.login,
                method: AdultAuthMethod.passkey,
              ),
            ),
          );
      final ProviderContainer container = _container(
        challengeGateway: challengeGateway,
        completionGateway: _RecordingCompletionGateway(),
      );
      addTearDown(container.dispose);
      final AccountRecoveryController controller = container.read(
        accountRecoveryControllerProvider.notifier,
      )..begin(subject: 'adult@example.test');

      expect(await controller.requestPrimaryChallenge(), isNull);
      expect(
        container.read(accountRecoveryControllerProvider).screenState,
        isA<ApScreenRecoverableError<AccountRecoveryContent>>(),
      );
      expect(
        container.read(accountRecoveryControllerProvider).failureReason,
        AccountRecoveryFailureReason.invalidVerification,
      );
    },
  );

  test('completes recovery with version guard and opaque references', () async {
    final _RecordingCompletionGateway completionGateway =
        _RecordingCompletionGateway();
    final _RecordingBreadcrumbs breadcrumbs = _RecordingBreadcrumbs();
    final ProviderContainer container = _container(
      challengeGateway: _RecordingChallengeGateway(),
      completionGateway: completionGateway,
      breadcrumbs: breadcrumbs,
    );
    addTearDown(container.dispose);

    final AccountRecoveryActionResult? result = await container
        .read(accountRecoveryControllerProvider.notifier)
        .complete(_receipt());

    expect(result, isA<AccountRecoveryCompleted>());
    final AccountRecoveryCompletionRequest request =
        completionGateway.requests.single;
    expect(request.recoveryId, 'recovery-test');
    expect(request.verificationReference, 'recovery-test');
    expect(request.expectedVersion, 7);
    expect(request.correlationId.value, 'correlation-test');
    expect(request.idempotencyKey.value, 'idempotency-test');
    expect(
      container.read(accountRecoveryControllerProvider).screenState,
      isA<ApScreenContent<AccountRecoveryContent>>(),
    );
    expect(
      breadcrumbs.metadata.expand((Map<String, Object?> item) => item.values),
      isNot(contains('recovery-test')),
    );
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      name: 'version conflict',
      reason: AccountRecoveryFailureReason.conflict,
      failure: ApFailure(
        code: ApErrorCode.conflict,
        message: 'synthetic',
        retryable: true,
      ),
      expected: ApScreenRecoverableError<AccountRecoveryContent>,
    ),
    const _FailureCase(
      name: 'recent authentication required',
      reason: AccountRecoveryFailureReason.recentAuthenticationRequired,
      failure: ApFailure(code: ApErrorCode.authorization, message: 'synthetic'),
      expected: ApScreenBlockingError<AccountRecoveryContent>,
    ),
    const _FailureCase(
      name: 'rate limit',
      reason: AccountRecoveryFailureReason.rateLimited,
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<AccountRecoveryContent>,
    ),
    const _FailureCase(
      name: 'audit unavailable',
      reason: AccountRecoveryFailureReason.auditUnavailable,
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<AccountRecoveryContent>,
    ),
    const _FailureCase(
      name: 'offline',
      reason: AccountRecoveryFailureReason.unknown,
      failure: ApFailure(code: ApErrorCode.offline, message: 'synthetic'),
      expected: ApScreenOfflineWithoutCache<AccountRecoveryContent>,
    ),
  ]) {
    test('maps ${candidate.name} to an exhaustive screen state', () async {
      final ProviderContainer container = _container(
        challengeGateway: _RecordingChallengeGateway(),
        completionGateway: _RecordingCompletionGateway(
          result: AccountRecoveryGatewayFailed(
            reason: candidate.reason,
            failure: candidate.failure,
          ),
        ),
      );
      addTearDown(container.dispose);

      await container
          .read(accountRecoveryControllerProvider.notifier)
          .complete(_receipt());

      final AccountRecoveryModel model = container.read(
        accountRecoveryControllerProvider,
      );
      expect(model.screenState.runtimeType, candidate.expected);
      expect(model.failureReason, candidate.reason);
    });
  }

  test('retry repeats the last safe operation', () async {
    final _RecordingChallengeGateway challengeGateway =
        _RecordingChallengeGateway(
          result: const ApFailed<AdultAuthChallengeAcknowledgement>(
            ApFailure(
              code: ApErrorCode.timeout,
              message: 'synthetic',
              retryable: true,
            ),
          ),
        );
    final ProviderContainer container = _container(
      challengeGateway: challengeGateway,
      completionGateway: _RecordingCompletionGateway(),
    );
    addTearDown(container.dispose);
    final AccountRecoveryController controller = container.read(
      accountRecoveryControllerProvider.notifier,
    )..begin(subject: 'adult@example.test');

    await controller.requestPrimaryChallenge();
    await controller.retry();

    expect(challengeGateway.requests, hasLength(2));
    expect(
      challengeGateway.requests.every(
        (AdultAuthChallengeRequest request) =>
            request.method == AdultAuthMethod.passkey,
      ),
      isTrue,
    );
  });

  test('cancel ignores a stale in-flight completion', () async {
    final Completer<AccountRecoveryGatewayResult> pending =
        Completer<AccountRecoveryGatewayResult>();
    final ProviderContainer container = _container(
      challengeGateway: _RecordingChallengeGateway(),
      completionGateway: _RecordingCompletionGateway(pendingResult: pending),
    );
    addTearDown(container.dispose);
    final AccountRecoveryController controller = container.read(
      accountRecoveryControllerProvider.notifier,
    );

    final Future<AccountRecoveryActionResult?> completion = controller.complete(
      _receipt(),
    );
    controller.cancel();
    pending.complete(
      const AccountRecoveryGatewaySucceeded(
        AdultAuthSessionResult(
          accountId: 'stale-account',
          sessionId: 'stale-session',
          authorizationVersion: 8,
        ),
      ),
    );
    await completion;

    expect(
      container.read(accountRecoveryControllerProvider).screenState,
      isA<ApScreenInitial<AccountRecoveryContent>>(),
    );
  });
}

ProviderContainer _container({
  required AdultAuthChallengeGateway challengeGateway,
  required AccountRecoveryCompletionGateway completionGateway,
  BreadcrumbRecorder breadcrumbs = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    adultAuthChallengeGatewayProvider.overrideWithValue(challengeGateway),
    accountRecoveryCompletionGatewayProvider.overrideWithValue(
      completionGateway,
    ),
    adultAuthCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    accountRecoveryTelemetryProvider.overrideWithValue(breadcrumbs),
  ],
);

AccountRecoveryVerificationReceipt _receipt() =>
    AccountRecoveryVerificationReceipt(
      subject: 'adult@example.test',
      challenge: AdultAuthChallengeAcknowledgement(
        challengeId: 'recovery-test',
        expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
        purpose: AdultAuthPurpose.recovery,
        method: AdultAuthMethod.passkey,
      ),
      verificationResult: const AdultAuthSessionResult(
        accountId: 'verified-account',
        sessionId: 'verified-session',
        authorizationVersion: 7,
      ),
    );

final class _RecordingChallengeGateway implements AdultAuthChallengeGateway {
  _RecordingChallengeGateway({this.result});

  final ApResult<AdultAuthChallengeAcknowledgement>? result;
  final List<AdultAuthChallengeRequest> requests =
      <AdultAuthChallengeRequest>[];

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async {
    requests.add(request);
    return result ??
        ApSuccess<AdultAuthChallengeAcknowledgement>(
          AdultAuthChallengeAcknowledgement(
            challengeId: 'challenge-test',
            expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
            purpose: request.purpose,
            method: request.method,
          ),
        );
  }
}

final class _RecordingCompletionGateway
    implements AccountRecoveryCompletionGateway {
  _RecordingCompletionGateway({this.result, this.pendingResult});

  final AccountRecoveryGatewayResult? result;
  final Completer<AccountRecoveryGatewayResult>? pendingResult;
  final List<AccountRecoveryCompletionRequest> requests =
      <AccountRecoveryCompletionRequest>[];

  @override
  Future<AccountRecoveryGatewayResult> complete(
    AccountRecoveryCompletionRequest request,
  ) async {
    requests.add(request);
    if (pendingResult
        case final Completer<AccountRecoveryGatewayResult> pending) {
      return pending.future;
    }
    return result ??
        const AccountRecoveryGatewaySucceeded(
          AdultAuthSessionResult(
            accountId: 'account-test',
            sessionId: 'session-test',
            authorizationVersion: 8,
          ),
        );
  }
}

final class _FixedMetadataFactory implements AdultAuthCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  AdultAuthCommandMetadata next() => const AdultAuthCommandMetadata(
    correlationId: ApCorrelationId('correlation-test'),
    idempotencyKey: ApIdempotencyKey('idempotency-test'),
  );
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<String> operations = <String>[];
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    operations.add(operation);
    this.metadata.add(metadata);
  }
}

final class _FailureCase {
  const _FailureCase({
    required this.name,
    required this.reason,
    required this.failure,
    required this.expected,
  });

  final String name;
  final AccountRecoveryFailureReason reason;
  final ApFailure failure;
  final Type expected;
}
