import 'package:ap_auth/ap_auth.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/passkey_verification/data/passkey_verification_gateways.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class PasskeyVerificationModel {
  const PasskeyVerificationModel({required this.screenState, this.challenge});

  factory PasskeyVerificationModel.unavailable() =>
      const PasskeyVerificationModel(
        screenState: ApScreenBlockingError<PasskeyVerificationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'passkey-challenge-missing',
          ),
        ),
      );

  factory PasskeyVerificationModel.initial(
    AdultAuthChallengeAcknowledgement challenge,
  ) => PasskeyVerificationModel(
    challenge: challenge,
    screenState: const ApScreenInitial<PasskeyVerificationContent>(),
  );

  final AdultAuthChallengeAcknowledgement? challenge;
  final ApScreenState<PasskeyVerificationContent> screenState;

  PasskeyVerificationModel copyWith({
    AdultAuthChallengeAcknowledgement? challenge,
    ApScreenState<PasskeyVerificationContent>? screenState,
  }) => PasskeyVerificationModel(
    challenge: challenge ?? this.challenge,
    screenState: screenState ?? this.screenState,
  );
}

final Provider<PasskeyCredentialPort> passkeyCredentialGatewayProvider =
    Provider<PasskeyCredentialPort>(
      (Ref ref) => const UnavailablePasskeyCredentialGateway(),
    );

final Provider<AdultAuthVerificationGateway>
adultAuthVerificationGatewayProvider = Provider<AdultAuthVerificationGateway>(
  (Ref ref) => const UnavailableAdultAuthVerificationGateway(),
);

final Provider<BreadcrumbRecorder> passkeyVerificationTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<PasskeyVerificationController, PasskeyVerificationModel>
passkeyVerificationControllerProvider =
    NotifierProvider<PasskeyVerificationController, PasskeyVerificationModel>(
      PasskeyVerificationController.new,
    );

final class PasskeyVerificationController
    extends Notifier<PasskeyVerificationModel> {
  var _operationVersion = 0;

  @override
  PasskeyVerificationModel build() => PasskeyVerificationModel.unavailable();

  void begin(AdultAuthChallengeAcknowledgement challenge) {
    _operationVersion += 1;
    state = challenge.method == AdultAuthMethod.passkey
        ? PasskeyVerificationModel.initial(challenge)
        : PasskeyVerificationModel(
            challenge: challenge,
            screenState:
                const ApScreenBlockingError<PasskeyVerificationContent>(
                  ApFailure(
                    code: ApErrorCode.validation,
                    message: 'passkey-method-required',
                  ),
                ),
          );
  }

  void showConfirmation() {
    if (state.challenge == null) {
      return;
    }
    state = state.copyWith(
      screenState: const ApScreenContent<PasskeyVerificationContent>(
        PasskeyVerificationConfirmation(),
      ),
    );
  }

  void showPermissionRequired() {
    if (state.challenge == null) {
      return;
    }
    state = state.copyWith(
      screenState:
          const ApScreenPermissionRequired<PasskeyVerificationContent>(),
    );
  }

  Future<AdultAuthSessionResult?> verify() async {
    final AdultAuthChallengeAcknowledgement? challenge = state.challenge;
    if (challenge == null || challenge.method != AdultAuthMethod.passkey) {
      state = state.copyWith(
        screenState: const ApScreenBlockingError<PasskeyVerificationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'passkey-challenge-missing',
          ),
        ),
      );
      return null;
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      screenState: const ApScreenLoading<PasskeyVerificationContent>(),
    );
    _record('identity_passkey_started', <String, Object?>{
      'purpose': challenge.purposeValue,
      'method': challenge.methodValue,
    });

    final ApPasskeyCeremonyResult ceremony = await ref
        .read(passkeyCredentialGatewayProvider)
        .request(
          challengeId: challenge.challengeId,
          intent: challenge.purpose == AdultAuthPurpose.register
              ? ApPasskeyIntent.createCredential
              : ApPasskeyIntent.authenticate,
        );
    if (operationVersion != _operationVersion) {
      return null;
    }

    return switch (ceremony) {
      ApPasskeyCeremonyCompleted(proof: final ApPasskeyProof proof) =>
        _verifyWithCoreApi(
          challenge: challenge,
          proof: proof,
          operationVersion: operationVersion,
        ),
      ApPasskeyCeremonyCancelled() => _completeCeremonyFailure(
        const ApScreenRecoverableError<PasskeyVerificationContent>(
          ApFailure(
            code: ApErrorCode.unknown,
            message: 'passkey-ceremony-cancelled',
            retryable: true,
          ),
        ),
        reason: 'cancelled',
      ),
      ApPasskeyCeremonyNotSupported() => _completeCeremonyFailure(
        const ApScreenBlockingError<PasskeyVerificationContent>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'passkey-not-supported',
          ),
        ),
        reason: 'not_supported',
      ),
      ApPasskeyCeremonyPermissionDenied() => _completeCeremonyFailure(
        const ApScreenPermissionDenied<PasskeyVerificationContent>(),
        reason: 'permission_denied',
      ),
      ApPasskeyCeremonyFailed(failure: final ApFailure failure) =>
        _completeCeremonyFailure(
          _mapCeremonyFailure(failure),
          reason: failure.code.name,
        ),
    };
  }

  Future<AdultAuthSessionResult?> retry() => verify();

  void cancel() {
    _operationVersion += 1;
    if (state.challenge == null) {
      return;
    }
    state = state.copyWith(
      screenState: const ApScreenRecoverableError<PasskeyVerificationContent>(
        ApFailure(
          code: ApErrorCode.unknown,
          message: 'passkey-verification-cancelled',
          retryable: true,
        ),
      ),
    );
    _record('identity_passkey_cancelled', const <String, Object?>{
      'outcome': 'cancelled',
    });
  }

  void reset() {
    final AdultAuthChallengeAcknowledgement? challenge = state.challenge;
    if (challenge == null) {
      return;
    }
    _operationVersion += 1;
    state = PasskeyVerificationModel.initial(challenge);
  }

  Future<AdultAuthSessionResult?> _verifyWithCoreApi({
    required AdultAuthChallengeAcknowledgement challenge,
    required ApPasskeyProof proof,
    required int operationVersion,
  }) async {
    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final ApResult<AdultAuthSessionResult> result = await ref
        .read(adultAuthVerificationGatewayProvider)
        .verify(
          AdultAuthChallengeVerification(
            challenge: challenge,
            proof: proof,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return null;
    }

    return switch (result) {
      ApSuccess<AdultAuthSessionResult>(
        value: final AdultAuthSessionResult session,
      ) =>
        _complete(session),
      ApFailed<AdultAuthSessionResult>(failure: final ApFailure failure) =>
        _completeVerificationFailure(failure),
    };
  }

  AdultAuthSessionResult _complete(AdultAuthSessionResult session) {
    state = state.copyWith(
      screenState: ApScreenContent<PasskeyVerificationContent>(
        PasskeyVerificationSucceeded(session),
      ),
    );
    _record('identity_passkey_completed', const <String, Object?>{
      'outcome': 'success',
    });
    return session;
  }

  AdultAuthSessionResult? _completeVerificationFailure(ApFailure failure) {
    final ApScreenState<PasskeyVerificationContent> nextState =
        switch (failure.code) {
          ApErrorCode.offline =>
            const ApScreenOfflineWithoutCache<PasskeyVerificationContent>(),
          ApErrorCode.authorization =>
            const ApScreenSessionExpired<PasskeyVerificationContent>(),
          ApErrorCode.unavailable when !failure.retryable =>
            ApScreenBlockingError<PasskeyVerificationContent>(failure),
          ApErrorCode.timeout ||
          ApErrorCode.conflict ||
          ApErrorCode.unavailable ||
          ApErrorCode.validation ||
          ApErrorCode.unknown =>
            ApScreenRecoverableError<PasskeyVerificationContent>(failure),
        };
    state = state.copyWith(screenState: nextState);
    _record('identity_passkey_failed', <String, Object?>{
      'outcome': 'failure',
      'reason': failure.code.name,
    });
    return null;
  }

  AdultAuthSessionResult? _completeCeremonyFailure(
    ApScreenState<PasskeyVerificationContent> nextState, {
    required String reason,
  }) {
    state = state.copyWith(screenState: nextState);
    _record('identity_passkey_failed', <String, Object?>{
      'outcome': 'failure',
      'reason': reason,
    });
    return null;
  }

  ApScreenState<PasskeyVerificationContent> _mapCeremonyFailure(
    ApFailure failure,
  ) => switch (failure.code) {
    ApErrorCode.offline =>
      const ApScreenOfflineWithoutCache<PasskeyVerificationContent>(),
    ApErrorCode.authorization =>
      const ApScreenPermissionDenied<PasskeyVerificationContent>(),
    ApErrorCode.unavailable when !failure.retryable =>
      ApScreenBlockingError<PasskeyVerificationContent>(failure),
    ApErrorCode.timeout ||
    ApErrorCode.unavailable ||
    ApErrorCode.validation ||
    ApErrorCode.conflict ||
    ApErrorCode.unknown => ApScreenRecoverableError<PasskeyVerificationContent>(
      failure,
    ),
  };

  void _record(String operation, Map<String, Object?> metadata) {
    ref.read(passkeyVerificationTelemetryProvider).record(operation, metadata);
  }
}
