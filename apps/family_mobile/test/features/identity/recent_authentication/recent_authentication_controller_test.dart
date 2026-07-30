import 'dart:async';

import 'package:ap_auth/ap_auth.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening and confirmation are local and create no intent', () {
    final _RecordingIntentGateway intentGateway = _RecordingIntentGateway();
    final ProviderContainer container = _container(
      intentGateway: intentGateway,
    );
    addTearDown(container.dispose);
    final RecentAuthenticationController controller = container.read(
      recentAuthenticationControllerProvider.notifier,
    )..begin(_request());

    expect(
      container.read(recentAuthenticationControllerProvider).screenState,
      isA<ApScreenInitial<RecentAuthenticationContent>>(),
    );
    controller.showConfirmation();

    expect(
      container.read(recentAuthenticationControllerProvider).screenState,
      isA<ApScreenContent<RecentAuthenticationContent>>(),
    );
    expect(intentGateway.requests, isEmpty);
  });

  test('fails closed for a missing or oversized return intent', () {
    final ProviderContainer container = _container();
    addTearDown(container.dispose);
    final RecentAuthenticationController controller = container.read(
      recentAuthenticationControllerProvider.notifier,
    );

    controller.begin(
      const RecentAuthenticationRequest(
        purpose: RecentAuthenticationPurpose.sessionRevoke,
        returnIntent: ' ',
      ),
    );
    expect(
      container.read(recentAuthenticationControllerProvider).screenState,
      isA<ApScreenBlockingError<RecentAuthenticationContent>>(),
    );

    controller.begin(
      RecentAuthenticationRequest(
        purpose: RecentAuthenticationPurpose.sessionRevoke,
        returnIntent: List<String>.filled(501, 'a').join(),
      ),
    );
    expect(
      container.read(recentAuthenticationControllerProvider).failureReason,
      RecentAuthenticationFailureReason.invalidIntent,
    );
  });

  test(
    'creates a purpose-bound intent and verifies passkey through existing seams',
    () async {
      final _RecordingIntentGateway intentGateway = _RecordingIntentGateway();
      final _RecordingPasskeyPort passkeyPort = _RecordingPasskeyPort(
        const ApPasskeyCeremonyCompleted(ApPasskeyProof('proof-test')),
      );
      final _RecordingVerificationGateway verificationGateway =
          _RecordingVerificationGateway();
      final ProviderContainer container = _container(
        intentGateway: intentGateway,
        passkeyPort: passkeyPort,
        verificationGateway: verificationGateway,
      );
      addTearDown(container.dispose);
      final RecentAuthenticationController controller = container.read(
        recentAuthenticationControllerProvider.notifier,
      )..begin(_request());

      final RecentAuthenticationReceipt? receipt = await controller
          .verifyWithPasskey();

      expect(receipt, isNotNull);
      final RecentAuthenticationIntentRequest request =
          intentGateway.requests.single;
      expect(
        request.request.purpose,
        RecentAuthenticationPurpose.sessionRevoke,
      );
      expect(request.request.returnIntent, 'parent/security/sessions');
      expect(request.correlationId.value, 'correlation-test');
      expect(request.idempotencyKey.value, 'idempotency-test');
      expect(passkeyPort.challengeIds, <String>['intent-test']);
      final AdultAuthChallengeVerification verification =
          verificationGateway.verifications.single;
      expect(verification.challenge.purpose, AdultAuthPurpose.stepUp);
      expect(verification.challenge.method, AdultAuthMethod.passkey);
      expect(receipt!.intent.intentId, 'intent-test');
      expect(
        container.read(recentAuthenticationControllerProvider).screenState,
        isA<ApScreenContent<RecentAuthenticationContent>>(),
      );
    },
  );

  test(
    'email alternative creates intent then accepts a numeric code',
    () async {
      final _RecordingIntentGateway intentGateway = _RecordingIntentGateway();
      final _RecordingEmailGateway emailGateway = _RecordingEmailGateway();
      final ProviderContainer container = _container(
        intentGateway: intentGateway,
        emailGateway: emailGateway,
      );
      addTearDown(container.dispose);
      final RecentAuthenticationController controller = container.read(
        recentAuthenticationControllerProvider.notifier,
      )..begin(_request());

      expect(await controller.requestEmailCode(), isTrue);
      expect(
        container.read(recentAuthenticationControllerProvider).screenState,
        isA<ApScreenContent<RecentAuthenticationContent>>(),
      );
      final RecentAuthenticationReceipt? receipt = await controller
          .verifyEmailCode(' 123456 ');

      expect(receipt, isNotNull);
      expect(emailGateway.requests.single.code, '123456');
      expect(
        emailGateway.requests.single.challenge.purpose,
        AdultAuthPurpose.stepUp,
      );
      expect(
        emailGateway.requests.single.challenge.method,
        AdultAuthMethod.emailOtp,
      );
    },
  );

  test('email code validation never calls the verification gateway', () async {
    final _RecordingEmailGateway emailGateway = _RecordingEmailGateway();
    final ProviderContainer container = _container(emailGateway: emailGateway);
    addTearDown(container.dispose);
    final RecentAuthenticationController controller = container.read(
      recentAuthenticationControllerProvider.notifier,
    )..begin(_request());
    await controller.requestEmailCode();

    expect(await controller.verifyEmailCode(''), isNull);
    expect(
      container.read(recentAuthenticationControllerProvider).codeIssue,
      RecentAuthenticationCodeIssue.required,
    );
    expect(await controller.verifyEmailCode('12AB'), isNull);
    expect(
      container.read(recentAuthenticationControllerProvider).codeIssue,
      RecentAuthenticationCodeIssue.digitsOnly,
    );
    expect(emailGateway.requests, isEmpty);
  });

  test('rejects an intent whose purpose does not match the caller', () async {
    final ProviderContainer container = _container(
      intentGateway: _RecordingIntentGateway(
        result: ApSuccess<RecentAuthenticationIntent>(
          _intent(purpose: RecentAuthenticationPurpose.deviceRevoke),
        ),
      ),
    );
    addTearDown(container.dispose);
    final RecentAuthenticationController controller = container.read(
      recentAuthenticationControllerProvider.notifier,
    )..begin(_request());

    expect(await controller.verifyWithPasskey(), isNull);
    expect(
      container.read(recentAuthenticationControllerProvider).failureReason,
      RecentAuthenticationFailureReason.invalidIntent,
    );
    expect(
      container.read(recentAuthenticationControllerProvider).screenState,
      isA<ApScreenBlockingError<RecentAuthenticationContent>>(),
    );
  });

  for (final _IntentFailureCase candidate in <_IntentFailureCase>[
    const _IntentFailureCase(
      name: 'offline',
      failure: ApFailure(code: ApErrorCode.offline, message: 'synthetic'),
      expected: ApScreenOfflineWithoutCache<RecentAuthenticationContent>,
    ),
    const _IntentFailureCase(
      name: 'expired sign-in',
      failure: ApFailure(code: ApErrorCode.authorization, message: 'synthetic'),
      expected: ApScreenSessionExpired<RecentAuthenticationContent>,
    ),
    const _IntentFailureCase(
      name: 'unavailable production adapter',
      failure: ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      expected: ApScreenBlockingError<RecentAuthenticationContent>,
    ),
    const _IntentFailureCase(
      name: 'retryable timeout',
      failure: ApFailure(
        code: ApErrorCode.timeout,
        message: 'synthetic',
        retryable: true,
      ),
      expected: ApScreenRecoverableError<RecentAuthenticationContent>,
    ),
  ]) {
    test('maps ${candidate.name} to one exhaustive state', () async {
      final ProviderContainer container = _container(
        intentGateway: _RecordingIntentGateway(
          result: ApFailed<RecentAuthenticationIntent>(candidate.failure),
        ),
      );
      addTearDown(container.dispose);
      final RecentAuthenticationController controller = container.read(
        recentAuthenticationControllerProvider.notifier,
      )..begin(_request());

      await controller.verifyWithPasskey();

      expect(
        container
            .read(recentAuthenticationControllerProvider)
            .screenState
            .runtimeType,
        candidate.expected,
      );
    });
  }

  test('passkey permission denial offers a safe alternative state', () async {
    final ProviderContainer container = _container(
      passkeyPort: _RecordingPasskeyPort(
        const ApPasskeyCeremonyPermissionDenied(),
      ),
    );
    addTearDown(container.dispose);
    final RecentAuthenticationController controller = container.read(
      recentAuthenticationControllerProvider.notifier,
    )..begin(_request());

    await controller.verifyWithPasskey();

    expect(
      container.read(recentAuthenticationControllerProvider).screenState,
      isA<ApScreenPermissionDenied<RecentAuthenticationContent>>(),
    );
  });

  test(
    'verification authorization failure requires signing in again',
    () async {
      final ProviderContainer container = _container(
        verificationGateway: _RecordingVerificationGateway(
          result: const ApFailed<AdultAuthSessionResult>(
            ApFailure(code: ApErrorCode.authorization, message: 'synthetic'),
          ),
        ),
      );
      addTearDown(container.dispose);
      final RecentAuthenticationController controller = container.read(
        recentAuthenticationControllerProvider.notifier,
      )..begin(_request());

      await controller.verifyWithPasskey();

      expect(
        container.read(recentAuthenticationControllerProvider).screenState,
        isA<ApScreenSessionExpired<RecentAuthenticationContent>>(),
      );
    },
  );

  test(
    'an invalid email code remains recoverable without side effect',
    () async {
      final ProviderContainer container = _container(
        emailGateway: _RecordingEmailGateway(
          result: const EmailOtpGatewayFailed(
            reason: EmailOtpVerificationFailureReason.invalidCode,
            failure: ApFailure(
              code: ApErrorCode.validation,
              message: 'synthetic',
              retryable: true,
            ),
          ),
        ),
      );
      addTearDown(container.dispose);
      final RecentAuthenticationController controller = container.read(
        recentAuthenticationControllerProvider.notifier,
      )..begin(_request());
      await controller.requestEmailCode();

      await controller.verifyEmailCode('123456');

      expect(
        container.read(recentAuthenticationControllerProvider).screenState,
        isA<ApScreenRecoverableError<RecentAuthenticationContent>>(),
      );
    },
  );

  test(
    'a stale asynchronous intent result cannot replace a newer entry',
    () async {
      final Completer<ApResult<RecentAuthenticationIntent>> pending =
          Completer<ApResult<RecentAuthenticationIntent>>();
      final ProviderContainer container = _container(
        intentGateway: _RecordingIntentGateway(pendingResult: pending.future),
      );
      addTearDown(container.dispose);
      final RecentAuthenticationController controller = container.read(
        recentAuthenticationControllerProvider.notifier,
      )..begin(_request());

      final Future<RecentAuthenticationReceipt?> operation = controller
          .verifyWithPasskey();
      controller.begin(
        const RecentAuthenticationRequest(
          purpose: RecentAuthenticationPurpose.deviceRevoke,
          returnIntent: 'parent/security/devices',
        ),
      );
      pending.complete(ApSuccess<RecentAuthenticationIntent>(_intent()));
      await operation;

      expect(
        container.read(recentAuthenticationControllerProvider).request?.purpose,
        RecentAuthenticationPurpose.deviceRevoke,
      );
      expect(
        container.read(recentAuthenticationControllerProvider).screenState,
        isA<ApScreenInitial<RecentAuthenticationContent>>(),
      );
    },
  );
}

ProviderContainer _container({
  RecentAuthenticationIntentGateway? intentGateway,
  PasskeyCredentialPort? passkeyPort,
  AdultAuthVerificationGateway? verificationGateway,
  EmailOtpVerificationGateway? emailGateway,
}) => ProviderContainer(
  overrides: [
    recentAuthenticationIntentGatewayProvider.overrideWithValue(
      intentGateway ?? _RecordingIntentGateway(),
    ),
    passkeyCredentialGatewayProvider.overrideWithValue(
      passkeyPort ??
          _RecordingPasskeyPort(
            const ApPasskeyCeremonyCompleted(ApPasskeyProof('proof-test')),
          ),
    ),
    adultAuthVerificationGatewayProvider.overrideWithValue(
      verificationGateway ?? _RecordingVerificationGateway(),
    ),
    emailOtpVerificationGatewayProvider.overrideWithValue(
      emailGateway ?? _RecordingEmailGateway(),
    ),
    adultAuthCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
  ],
);

RecentAuthenticationRequest _request() => const RecentAuthenticationRequest(
  purpose: RecentAuthenticationPurpose.sessionRevoke,
  returnIntent: 'parent/security/sessions',
);

RecentAuthenticationIntent _intent({
  RecentAuthenticationPurpose purpose =
      RecentAuthenticationPurpose.sessionRevoke,
}) => RecentAuthenticationIntent(
  intentId: 'intent-test',
  purpose: purpose,
  expiresAtUtc: DateTime.utc(2030),
  methods: const <AdultAuthMethod>{
    AdultAuthMethod.passkey,
    AdultAuthMethod.emailOtp,
  },
);

final class _RecordingIntentGateway
    implements RecentAuthenticationIntentGateway {
  _RecordingIntentGateway({this.result, this.pendingResult});

  final ApResult<RecentAuthenticationIntent>? result;
  final Future<ApResult<RecentAuthenticationIntent>>? pendingResult;
  final List<RecentAuthenticationIntentRequest> requests =
      <RecentAuthenticationIntentRequest>[];

  @override
  Future<ApResult<RecentAuthenticationIntent>> create(
    RecentAuthenticationIntentRequest request,
  ) async {
    requests.add(request);
    return pendingResult ??
        result ??
        ApSuccess<RecentAuthenticationIntent>(_intent());
  }
}

final class _RecordingPasskeyPort implements PasskeyCredentialPort {
  _RecordingPasskeyPort(this.result);

  final ApPasskeyCeremonyResult result;
  final List<String> challengeIds = <String>[];

  @override
  Future<ApPasskeyCeremonyResult> request({
    required String challengeId,
    required ApPasskeyIntent intent,
  }) async {
    challengeIds.add(challengeId);
    return result;
  }
}

final class _RecordingVerificationGateway
    implements AdultAuthVerificationGateway {
  _RecordingVerificationGateway({this.result});

  final ApResult<AdultAuthSessionResult>? result;
  final List<AdultAuthChallengeVerification> verifications =
      <AdultAuthChallengeVerification>[];

  @override
  Future<ApResult<AdultAuthSessionResult>> verify(
    AdultAuthChallengeVerification verification,
  ) async {
    verifications.add(verification);
    return result ??
        const ApSuccess<AdultAuthSessionResult>(
          AdultAuthSessionResult(
            accountId: 'account-test',
            sessionId: 'session-test',
            authorizationVersion: 2,
          ),
        );
  }
}

final class _RecordingEmailGateway implements EmailOtpVerificationGateway {
  _RecordingEmailGateway({this.result});

  final EmailOtpGatewayResult? result;
  final List<EmailOtpVerificationRequest> requests =
      <EmailOtpVerificationRequest>[];

  @override
  Future<EmailOtpGatewayResult> verify(
    EmailOtpVerificationRequest request,
  ) async {
    requests.add(request);
    return result ??
        const EmailOtpGatewaySucceeded(
          AdultAuthSessionResult(
            accountId: 'account-test',
            sessionId: 'session-test',
            authorizationVersion: 2,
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

final class _IntentFailureCase {
  const _IntentFailureCase({
    required this.name,
    required this.failure,
    required this.expected,
  });

  final String name;
  final ApFailure failure;
  final Type expected;
}
