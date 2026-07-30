import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('verifies through the Core API seam with command metadata', () async {
    final _RecordingVerificationGateway verificationGateway =
        _RecordingVerificationGateway();
    final _RecordingBreadcrumbs breadcrumbs = _RecordingBreadcrumbs();
    final ProviderContainer container = _container(
      verificationGateway: verificationGateway,
      breadcrumbs: breadcrumbs,
    );
    addTearDown(container.dispose);
    final EmailOtpVerificationController controller = container.read(
      emailOtpVerificationControllerProvider.notifier,
    );

    controller.begin(challenge: _challenge(), email: ' Adult@Example.Test ');
    final AdultAuthSessionResult? session = await controller.verify('246810');

    expect(session, isNotNull);
    final EmailOtpVerificationRequest request =
        verificationGateway.requests.single;
    expect(request.challenge.challengeId, 'challenge-test');
    expect(request.code, '246810');
    expect(request.correlationId.value, 'correlation-test');
    expect(request.idempotencyKey.value, 'idempotency-test');
    expect(
      container.read(emailOtpVerificationControllerProvider).screenState,
      isA<ApScreenContent<EmailOtpVerificationContent>>(),
    );
    expect(
      container.read(emailOtpVerificationControllerProvider).email,
      'adult@example.test',
    );
    expect(breadcrumbs.operations, <String>[
      'identity_email_code_started',
      'identity_email_code_completed',
    ]);
    expect(
      breadcrumbs.metadata.expand((Map<String, Object?> item) => item.values),
      isNot(contains('246810')),
    );
    expect(
      breadcrumbs.metadata.expand((Map<String, Object?> item) => item.values),
      isNot(contains('adult@example.test')),
    );
  });

  test(
    'validates a non-empty numeric code without fixing its length',
    () async {
      final _RecordingVerificationGateway verificationGateway =
          _RecordingVerificationGateway();
      final ProviderContainer container = _container(
        verificationGateway: verificationGateway,
      );
      addTearDown(container.dispose);
      final EmailOtpVerificationController controller = container.read(
        emailOtpVerificationControllerProvider.notifier,
      )..begin(challenge: _challenge(), email: 'adult@example.test');

      await controller.verify('');
      expect(
        container.read(emailOtpVerificationControllerProvider).fieldIssue,
        EmailOtpFieldIssue.required,
      );
      await controller.verify('12a');
      expect(
        container.read(emailOtpVerificationControllerProvider).fieldIssue,
        EmailOtpFieldIssue.digitsOnly,
      );
      await controller.verify('7');

      expect(verificationGateway.requests.single.code, '7');
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      name: 'invalid code',
      reason: EmailOtpVerificationFailureReason.invalidCode,
      failure: ApFailure(
        code: ApErrorCode.validation,
        message: 'synthetic',
        retryable: true,
      ),
      expected: ApScreenRecoverableError<EmailOtpVerificationContent>,
    ),
    const _FailureCase(
      name: 'expired code',
      reason: EmailOtpVerificationFailureReason.expired,
      failure: ApFailure(
        code: ApErrorCode.validation,
        message: 'synthetic',
        retryable: true,
      ),
      expected: ApScreenRecoverableError<EmailOtpVerificationContent>,
    ),
    const _FailureCase(
      name: 'replayed code',
      reason: EmailOtpVerificationFailureReason.replayed,
      failure: ApFailure(code: ApErrorCode.conflict, message: 'synthetic'),
      expected: ApScreenRecoverableError<EmailOtpVerificationContent>,
    ),
    const _FailureCase(
      name: 'rate limited',
      reason: EmailOtpVerificationFailureReason.rateLimited,
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<EmailOtpVerificationContent>,
    ),
    const _FailureCase(
      name: 'provider unavailable',
      reason: EmailOtpVerificationFailureReason.providerUnavailable,
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<EmailOtpVerificationContent>,
    ),
    const _FailureCase(
      name: 'offline',
      reason: EmailOtpVerificationFailureReason.unknown,
      failure: ApFailure(code: ApErrorCode.offline, message: 'synthetic'),
      expected: ApScreenOfflineWithoutCache<EmailOtpVerificationContent>,
    ),
  ]) {
    test('maps ${candidate.name} to an exhaustive screen state', () async {
      final ProviderContainer container = _container(
        verificationGateway: _RecordingVerificationGateway(
          result: EmailOtpGatewayFailed(
            reason: candidate.reason,
            failure: candidate.failure,
          ),
        ),
      );
      addTearDown(container.dispose);
      final EmailOtpVerificationController controller = container.read(
        emailOtpVerificationControllerProvider.notifier,
      )..begin(challenge: _challenge(), email: 'adult@example.test');

      await controller.verify('246810');

      expect(
        container
            .read(emailOtpVerificationControllerProvider)
            .screenState
            .runtimeType,
        candidate.expected,
      );
      expect(
        container.read(emailOtpVerificationControllerProvider).failureReason,
        candidate.reason,
      );
    });
  }

  test('rejects a passkey acknowledgement at the F-005 boundary', () {
    final ProviderContainer container = _container(
      verificationGateway: _RecordingVerificationGateway(),
    );
    addTearDown(container.dispose);

    container
        .read(emailOtpVerificationControllerProvider.notifier)
        .begin(
          challenge: _challenge(method: AdultAuthMethod.passkey),
          email: 'adult@example.test',
        );

    expect(
      container.read(emailOtpVerificationControllerProvider).screenState,
      isA<ApScreenBlockingError<EmailOtpVerificationContent>>(),
    );
  });

  test(
    'resend waits for server expiry and requests a fresh challenge',
    () async {
      final _RecordingChallengeGateway challengeGateway =
          _RecordingChallengeGateway();
      final ProviderContainer container = _container(
        verificationGateway: _RecordingVerificationGateway(),
        challengeGateway: challengeGateway,
      );
      addTearDown(container.dispose);
      final EmailOtpVerificationController controller = container.read(
        emailOtpVerificationControllerProvider.notifier,
      )..begin(challenge: _challenge(), email: 'adult@example.test');

      expect(
        await controller.resend(nowUtc: DateTime.utc(2026, 7, 27, 12, 8)),
        isFalse,
      );
      expect(challengeGateway.requests, isEmpty);

      expect(
        await controller.resend(nowUtc: DateTime.utc(2026, 7, 27, 12, 10)),
        isTrue,
      );
      final AdultAuthChallengeRequest request =
          challengeGateway.requests.single;
      expect(request.email, 'adult@example.test');
      expect(request.method, AdultAuthMethod.emailOtp);
      expect(request.correlationId.value, 'correlation-test');
      expect(request.idempotencyKey.value, 'idempotency-test');
      expect(
        container
            .read(emailOtpVerificationControllerProvider)
            .challenge
            ?.challengeId,
        'challenge-next',
      );
    },
  );

  test('cancel ignores a stale in-flight response', () async {
    final Completer<EmailOtpGatewayResult> completer =
        Completer<EmailOtpGatewayResult>();
    final ProviderContainer container = _container(
      verificationGateway: _RecordingVerificationGateway(
        pendingResult: completer,
      ),
    );
    addTearDown(container.dispose);
    final EmailOtpVerificationController controller = container.read(
      emailOtpVerificationControllerProvider.notifier,
    )..begin(challenge: _challenge(), email: 'adult@example.test');

    final Future<AdultAuthSessionResult?> verification = controller.verify(
      '246810',
    );
    controller.cancel();
    completer.complete(
      const EmailOtpGatewaySucceeded(
        AdultAuthSessionResult(
          accountId: 'stale-account',
          sessionId: 'stale-session',
          authorizationVersion: 1,
        ),
      ),
    );
    await verification;

    expect(
      container.read(emailOtpVerificationControllerProvider).screenState,
      isA<ApScreenInitial<EmailOtpVerificationContent>>(),
    );
  });
}

ProviderContainer _container({
  required EmailOtpVerificationGateway verificationGateway,
  AdultAuthChallengeGateway? challengeGateway,
  BreadcrumbRecorder breadcrumbs = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    emailOtpVerificationGatewayProvider.overrideWithValue(verificationGateway),
    adultAuthChallengeGatewayProvider.overrideWithValue(
      challengeGateway ?? _RecordingChallengeGateway(),
    ),
    adultAuthCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    emailOtpVerificationTelemetryProvider.overrideWithValue(breadcrumbs),
  ],
);

AdultAuthChallengeAcknowledgement _challenge({
  AdultAuthMethod method = AdultAuthMethod.emailOtp,
}) => AdultAuthChallengeAcknowledgement(
  challengeId: 'challenge-test',
  expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
  purpose: AdultAuthPurpose.login,
  method: method,
);

final class _RecordingVerificationGateway
    implements EmailOtpVerificationGateway {
  _RecordingVerificationGateway({this.result, this.pendingResult});

  final EmailOtpGatewayResult? result;
  final Completer<EmailOtpGatewayResult>? pendingResult;
  final List<EmailOtpVerificationRequest> requests =
      <EmailOtpVerificationRequest>[];

  @override
  Future<EmailOtpGatewayResult> verify(
    EmailOtpVerificationRequest request,
  ) async {
    requests.add(request);
    if (pendingResult case final Completer<EmailOtpGatewayResult> pending) {
      return pending.future;
    }
    return result ??
        const EmailOtpGatewaySucceeded(
          AdultAuthSessionResult(
            accountId: 'account-test',
            sessionId: 'session-test',
            authorizationVersion: 1,
          ),
        );
  }
}

final class _RecordingChallengeGateway implements AdultAuthChallengeGateway {
  final List<AdultAuthChallengeRequest> requests =
      <AdultAuthChallengeRequest>[];

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async {
    requests.add(request);
    return ApSuccess<AdultAuthChallengeAcknowledgement>(
      AdultAuthChallengeAcknowledgement(
        challengeId: 'challenge-next',
        expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 20),
        purpose: request.purpose,
        method: request.method,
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
  final EmailOtpVerificationFailureReason reason;
  final ApFailure failure;
  final Type expected;
}
