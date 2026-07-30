import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults to login and maps the Passkey command contract', () async {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);

    final AdultAuthChallengeAcknowledgement? result = await container
        .read(adultAuthEntryControllerProvider.notifier)
        .submit(email: '  Adult@Example.com ', method: AdultAuthMethod.passkey);

    expect(result, isNotNull);
    expect(gateway.requests, hasLength(1));
    final AdultAuthChallengeRequest request = gateway.requests.single;
    expect(request.email, 'adult@example.com');
    expect(request.purpose, AdultAuthPurpose.login);
    expect(request.purposeValue, 'LOGIN');
    expect(request.method, AdultAuthMethod.passkey);
    expect(request.methodValue, 'PASSKEY');
    expect(request.correlationId.value, 'correlation-test');
    expect(request.idempotencyKey.value, 'idempotency-test');
    expect(
      container.read(adultAuthEntryControllerProvider).screenState,
      isA<ApScreenContent<AdultAuthChallengeAcknowledgement>>(),
    );
  });

  test('keeps registration in-place and maps the email-code command', () async {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AdultAuthEntryController controller = container.read(
      adultAuthEntryControllerProvider.notifier,
    );

    controller.selectPurpose(AdultAuthPurpose.register);
    await controller.submit(
      email: 'adult@example.com',
      method: AdultAuthMethod.emailOtp,
    );

    final AdultAuthChallengeRequest request = gateway.requests.single;
    expect(request.purposeValue, 'REGISTER');
    expect(request.methodValue, 'EMAIL_OTP');
    expect(
      container.read(adultAuthEntryControllerProvider).purpose,
      AdultAuthPurpose.register,
    );
  });

  test(
    'rejects missing or malformed email before any command is sent',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final AdultAuthEntryController controller = container.read(
        adultAuthEntryControllerProvider.notifier,
      );

      await controller.submit(email: ' ', method: AdultAuthMethod.passkey);
      expect(
        container.read(adultAuthEntryControllerProvider).emailIssue,
        AdultEmailIssue.required,
      );
      await controller.submit(
        email: 'not-an-email',
        method: AdultAuthMethod.emailOtp,
      );

      expect(gateway.requests, isEmpty);
      expect(
        container.read(adultAuthEntryControllerProvider).emailIssue,
        AdultEmailIssue.invalid,
      );
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      name: 'offline',
      failure: ApFailure(code: ApErrorCode.offline, message: 'synthetic'),
      expected: ApScreenOfflineWithoutCache<AdultAuthChallengeAcknowledgement>,
    ),
    const _FailureCase(
      name: 'retryable timeout',
      failure: ApFailure(
        code: ApErrorCode.timeout,
        message: 'synthetic',
        retryable: true,
      ),
      expected: ApScreenRecoverableError<AdultAuthChallengeAcknowledgement>,
    ),
    const _FailureCase(
      name: 'unavailable production adapter',
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<AdultAuthChallengeAcknowledgement>,
    ),
  ]) {
    test('maps ${candidate.name} without exposing provider details', () async {
      final _RecordingGateway gateway = _RecordingGateway(
        failure: candidate.failure,
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);

      await container
          .read(adultAuthEntryControllerProvider.notifier)
          .submit(email: 'adult@example.com', method: AdultAuthMethod.passkey);

      expect(
        container
            .read(adultAuthEntryControllerProvider)
            .screenState
            .runtimeType,
        candidate.expected,
      );
    });
  }
}

ProviderContainer _container(_RecordingGateway gateway) => ProviderContainer(
  overrides: [
    adultAuthChallengeGatewayProvider.overrideWithValue(gateway),
    adultAuthCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
  ],
);

final class _RecordingGateway implements AdultAuthChallengeGateway {
  _RecordingGateway({this.failure});

  final ApFailure? failure;
  final List<AdultAuthChallengeRequest> requests =
      <AdultAuthChallengeRequest>[];

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async {
    requests.add(request);
    if (failure case final ApFailure value) {
      return ApFailed<AdultAuthChallengeAcknowledgement>(value);
    }
    return ApSuccess<AdultAuthChallengeAcknowledgement>(
      AdultAuthChallengeAcknowledgement(
        challengeId: 'challenge-test',
        expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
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

final class _FailureCase {
  const _FailureCase({
    required this.name,
    required this.failure,
    required this.expected,
  });

  final String name;
  final ApFailure failure;
  final Type expected;
}
