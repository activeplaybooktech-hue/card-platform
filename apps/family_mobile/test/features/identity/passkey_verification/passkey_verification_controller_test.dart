import 'package:ap_auth/ap_auth.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'opens the platform seam then verifies once through the Core API seam',
    () async {
      final _RecordingPasskeyPort credentialPort = _RecordingPasskeyPort(
        const ApPasskeyCeremonyCompleted(ApPasskeyProof('synthetic-proof')),
      );
      final _RecordingVerificationGateway verificationGateway =
          _RecordingVerificationGateway();
      final _RecordingBreadcrumbs breadcrumbs = _RecordingBreadcrumbs();
      final ProviderContainer container = _container(
        credentialPort: credentialPort,
        verificationGateway: verificationGateway,
        breadcrumbs: breadcrumbs,
      );
      addTearDown(container.dispose);
      final PasskeyVerificationController controller = container.read(
        passkeyVerificationControllerProvider.notifier,
      );

      controller.begin(_challenge());
      final AdultAuthSessionResult? result = await controller.verify();

      expect(result, isNotNull);
      expect(credentialPort.challengeIds, <String>['challenge-test']);
      expect(credentialPort.intents, <ApPasskeyIntent>[
        ApPasskeyIntent.authenticate,
      ]);
      final AdultAuthChallengeVerification verification =
          verificationGateway.verifications.single;
      expect(verification.correlationId.value, 'correlation-test');
      expect(verification.idempotencyKey.value, 'idempotency-test');
      expect(verification.proof.toString(), '[REDACTED]');
      expect(
        container.read(passkeyVerificationControllerProvider).screenState,
        isA<ApScreenContent<PasskeyVerificationContent>>(),
      );
      expect(breadcrumbs.operations, <String>[
        'identity_passkey_started',
        'identity_passkey_completed',
      ]);
    },
  );

  test(
    'registration requests credential creation without provider coupling',
    () async {
      final _RecordingPasskeyPort credentialPort = _RecordingPasskeyPort(
        const ApPasskeyCeremonyCompleted(ApPasskeyProof('synthetic-proof')),
      );
      final ProviderContainer container = _container(
        credentialPort: credentialPort,
        verificationGateway: _RecordingVerificationGateway(),
      );
      addTearDown(container.dispose);
      final PasskeyVerificationController controller = container.read(
        passkeyVerificationControllerProvider.notifier,
      );

      controller.begin(_challenge(purpose: AdultAuthPurpose.register));
      await controller.verify();

      expect(credentialPort.intents.single, ApPasskeyIntent.createCredential);
    },
  );

  for (final _CeremonyCase candidate in <_CeremonyCase>[
    const _CeremonyCase(
      name: 'cancelled',
      outcome: ApPasskeyCeremonyCancelled(),
      expected: ApScreenRecoverableError<PasskeyVerificationContent>,
    ),
    const _CeremonyCase(
      name: 'not supported',
      outcome: ApPasskeyCeremonyNotSupported(),
      expected: ApScreenBlockingError<PasskeyVerificationContent>,
    ),
    const _CeremonyCase(
      name: 'permission denied',
      outcome: ApPasskeyCeremonyPermissionDenied(),
      expected: ApScreenPermissionDenied<PasskeyVerificationContent>,
    ),
  ]) {
    test(
      'maps ${candidate.name} without sending a verification proof',
      () async {
        final _RecordingVerificationGateway verificationGateway =
            _RecordingVerificationGateway();
        final ProviderContainer container = _container(
          credentialPort: _RecordingPasskeyPort(candidate.outcome),
          verificationGateway: verificationGateway,
        );
        addTearDown(container.dispose);
        final PasskeyVerificationController controller = container.read(
          passkeyVerificationControllerProvider.notifier,
        );

        controller.begin(_challenge());
        await controller.verify();

        expect(verificationGateway.verifications, isEmpty);
        expect(
          container
              .read(passkeyVerificationControllerProvider)
              .screenState
              .runtimeType,
          candidate.expected,
        );
      },
    );
  }

  for (final _VerificationFailureCase candidate in <_VerificationFailureCase>[
    const _VerificationFailureCase(
      name: 'offline',
      failure: ApFailure(code: ApErrorCode.offline, message: 'synthetic'),
      expected: ApScreenOfflineWithoutCache<PasskeyVerificationContent>,
    ),
    const _VerificationFailureCase(
      name: 'expired request',
      failure: ApFailure(code: ApErrorCode.authorization, message: 'synthetic'),
      expected: ApScreenSessionExpired<PasskeyVerificationContent>,
    ),
    const _VerificationFailureCase(
      name: 'unavailable production adapter',
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<PasskeyVerificationContent>,
    ),
  ]) {
    test('maps ${candidate.name} to an exhaustive screen state', () async {
      final ProviderContainer container = _container(
        credentialPort: _RecordingPasskeyPort(
          const ApPasskeyCeremonyCompleted(ApPasskeyProof('synthetic-proof')),
        ),
        verificationGateway: _RecordingVerificationGateway(
          failure: candidate.failure,
        ),
      );
      addTearDown(container.dispose);
      final PasskeyVerificationController controller = container.read(
        passkeyVerificationControllerProvider.notifier,
      );

      controller.begin(_challenge());
      await controller.verify();

      expect(
        container
            .read(passkeyVerificationControllerProvider)
            .screenState
            .runtimeType,
        candidate.expected,
      );
    });
  }

  test('rejects an email-code acknowledgement at the F-004 boundary', () {
    final ProviderContainer container = _container(
      credentialPort: _RecordingPasskeyPort(
        const ApPasskeyCeremonyNotSupported(),
      ),
      verificationGateway: _RecordingVerificationGateway(),
    );
    addTearDown(container.dispose);

    container
        .read(passkeyVerificationControllerProvider.notifier)
        .begin(_challenge(method: AdultAuthMethod.emailOtp));

    expect(
      container.read(passkeyVerificationControllerProvider).screenState,
      isA<ApScreenBlockingError<PasskeyVerificationContent>>(),
    );
  });
}

ProviderContainer _container({
  required PasskeyCredentialPort credentialPort,
  required AdultAuthVerificationGateway verificationGateway,
  BreadcrumbRecorder breadcrumbs = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    passkeyCredentialGatewayProvider.overrideWithValue(credentialPort),
    adultAuthVerificationGatewayProvider.overrideWithValue(verificationGateway),
    adultAuthCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    passkeyVerificationTelemetryProvider.overrideWithValue(breadcrumbs),
  ],
);

AdultAuthChallengeAcknowledgement _challenge({
  AdultAuthPurpose purpose = AdultAuthPurpose.login,
  AdultAuthMethod method = AdultAuthMethod.passkey,
}) => AdultAuthChallengeAcknowledgement(
  challengeId: 'challenge-test',
  expiresAtUtc: DateTime.utc(2026, 7, 27, 12, 10),
  purpose: purpose,
  method: method,
);

final class _RecordingPasskeyPort implements PasskeyCredentialPort {
  _RecordingPasskeyPort(this.outcome);

  final ApPasskeyCeremonyResult outcome;
  final List<String> challengeIds = <String>[];
  final List<ApPasskeyIntent> intents = <ApPasskeyIntent>[];

  @override
  Future<ApPasskeyCeremonyResult> request({
    required String challengeId,
    required ApPasskeyIntent intent,
  }) async {
    challengeIds.add(challengeId);
    intents.add(intent);
    return outcome;
  }
}

final class _RecordingVerificationGateway
    implements AdultAuthVerificationGateway {
  _RecordingVerificationGateway({this.failure});

  final ApFailure? failure;
  final List<AdultAuthChallengeVerification> verifications =
      <AdultAuthChallengeVerification>[];

  @override
  Future<ApResult<AdultAuthSessionResult>> verify(
    AdultAuthChallengeVerification verification,
  ) async {
    verifications.add(verification);
    if (failure case final ApFailure value) {
      return ApFailed<AdultAuthSessionResult>(value);
    }
    return const ApSuccess<AdultAuthSessionResult>(
      AdultAuthSessionResult(
        accountId: 'account-test',
        sessionId: 'session-test',
        authorizationVersion: 1,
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

  @override
  void record(String operation, Map<String, Object?> metadata) {
    operations.add(operation);
    expect(
      metadata.keys,
      everyElement(isIn(<String>['purpose', 'method', 'outcome', 'reason'])),
    );
  }
}

final class _CeremonyCase {
  const _CeremonyCase({
    required this.name,
    required this.outcome,
    required this.expected,
  });

  final String name;
  final ApPasskeyCeremonyResult outcome;
  final Type expected;
}

final class _VerificationFailureCase {
  const _VerificationFailureCase({
    required this.name,
    required this.failure,
    required this.expected,
  });

  final String name;
  final ApFailure failure;
  final Type expected;
}
