import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/identity/account_recovery/data/account_recovery_gateways.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class AccountRecoveryModel {
  const AccountRecoveryModel({
    required this.screenState,
    this.subject = '',
    this.failureReason,
    this.lastOperation = AccountRecoveryOperation.none,
    this.verificationReceipt,
  });

  factory AccountRecoveryModel.initial({required String subject}) =>
      AccountRecoveryModel(
        subject: subject,
        screenState: const ApScreenInitial<AccountRecoveryContent>(),
      );

  final String subject;
  final ApScreenState<AccountRecoveryContent> screenState;
  final AccountRecoveryFailureReason? failureReason;
  final AccountRecoveryOperation lastOperation;
  final AccountRecoveryVerificationReceipt? verificationReceipt;

  AccountRecoveryModel copyWith({
    String? subject,
    ApScreenState<AccountRecoveryContent>? screenState,
    AccountRecoveryFailureReason? failureReason,
    bool clearFailureReason = false,
    AccountRecoveryOperation? lastOperation,
    AccountRecoveryVerificationReceipt? verificationReceipt,
    bool clearVerificationReceipt = false,
  }) => AccountRecoveryModel(
    subject: subject ?? this.subject,
    screenState: screenState ?? this.screenState,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
    lastOperation: lastOperation ?? this.lastOperation,
    verificationReceipt: clearVerificationReceipt
        ? null
        : verificationReceipt ?? this.verificationReceipt,
  );
}

final Provider<AccountRecoveryCompletionGateway>
accountRecoveryCompletionGatewayProvider =
    Provider<AccountRecoveryCompletionGateway>(
      (Ref ref) => const UnavailableAccountRecoveryCompletionGateway(),
    );

final Provider<BreadcrumbRecorder> accountRecoveryTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<AccountRecoveryController, AccountRecoveryModel>
accountRecoveryControllerProvider =
    NotifierProvider<AccountRecoveryController, AccountRecoveryModel>(
      AccountRecoveryController.new,
    );

final class AccountRecoveryController extends Notifier<AccountRecoveryModel> {
  var _operationVersion = 0;

  @override
  AccountRecoveryModel build() => AccountRecoveryModel.initial(subject: '');

  void begin({required String subject}) {
    _operationVersion += 1;
    state = AccountRecoveryModel.initial(subject: subject.trim().toLowerCase());
  }

  void showConfirmation() {
    state = state.copyWith(
      screenState: const ApScreenContent<AccountRecoveryContent>(
        AccountRecoveryConfirmation(),
      ),
      lastOperation: AccountRecoveryOperation.none,
      clearFailureReason: true,
    );
  }

  Future<AccountRecoveryActionResult?> requestPrimaryChallenge() =>
      _requestChallenge(
        method: AdultAuthMethod.passkey,
        operation: AccountRecoveryOperation.requestPasskey,
      );

  Future<AccountRecoveryActionResult?> requestEmailCodeChallenge() =>
      _requestChallenge(
        method: AdultAuthMethod.emailOtp,
        operation: AccountRecoveryOperation.requestEmailCode,
      );

  Future<AccountRecoveryActionResult?> complete(
    AccountRecoveryVerificationReceipt receipt,
  ) async {
    if (receipt.challenge.purpose != AdultAuthPurpose.recovery ||
        receipt.challenge.challengeId.isEmpty ||
        receipt.verificationResult.authorizationVersion < 1) {
      return _fail(
        reason: AccountRecoveryFailureReason.invalidVerification,
        failure: const ApFailure(
          code: ApErrorCode.validation,
          message: 'account-recovery-verification-invalid',
          retryable: true,
        ),
      );
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      subject: receipt.subject.trim().toLowerCase(),
      screenState: const ApScreenLoading<AccountRecoveryContent>(),
      lastOperation: AccountRecoveryOperation.complete,
      verificationReceipt: receipt,
      clearFailureReason: true,
    );
    _record('identity_account_recovery_completion_started', const {
      'purpose': 'RECOVERY',
    });

    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final AccountRecoveryGatewayResult result = await ref
        .read(accountRecoveryCompletionGatewayProvider)
        .complete(
          AccountRecoveryCompletionRequest(
            recoveryId: receipt.challenge.challengeId,
            verificationReference: receipt.challenge.challengeId,
            expectedVersion: receipt.verificationResult.authorizationVersion,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return null;
    }

    return switch (result) {
      AccountRecoveryGatewaySucceeded(
        session: final AdultAuthSessionResult session,
      ) =>
        _complete(session),
      AccountRecoveryGatewayFailed(
        reason: final AccountRecoveryFailureReason reason,
        failure: final ApFailure failure,
      ) =>
        _fail(reason: reason, failure: failure),
    };
  }

  Future<AccountRecoveryActionResult?> retry() => switch (state.lastOperation) {
    AccountRecoveryOperation.requestPasskey => requestPrimaryChallenge(),
    AccountRecoveryOperation.requestEmailCode => requestEmailCodeChallenge(),
    AccountRecoveryOperation.complete when state.verificationReceipt != null =>
      complete(state.verificationReceipt!),
    AccountRecoveryOperation.none ||
    AccountRecoveryOperation.complete => requestPrimaryChallenge(),
  };

  void cancel() {
    _operationVersion += 1;
    state = AccountRecoveryModel.initial(subject: state.subject);
    _record('identity_account_recovery_cancelled', const {
      'outcome': 'cancelled',
    });
  }

  Future<AccountRecoveryActionResult?> _requestChallenge({
    required AdultAuthMethod method,
    required AccountRecoveryOperation operation,
  }) async {
    if (state.subject.isEmpty) {
      state = state.copyWith(
        screenState: const ApScreenReadOnly<AccountRecoveryContent>(),
        lastOperation: operation,
      );
      _record('identity_account_recovery_missing_subject', const {
        'outcome': 'safe_stop',
      });
      return null;
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      screenState: const ApScreenLoading<AccountRecoveryContent>(),
      lastOperation: operation,
      clearFailureReason: true,
    );
    _record('identity_account_recovery_challenge_started', <String, Object?>{
      'purpose': 'RECOVERY',
      'method': method == AdultAuthMethod.passkey ? 'PASSKEY' : 'EMAIL_OTP',
    });

    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final ApResult<AdultAuthChallengeAcknowledgement> result = await ref
        .read(adultAuthChallengeGatewayProvider)
        .request(
          AdultAuthChallengeRequest(
            email: state.subject,
            purpose: AdultAuthPurpose.recovery,
            method: method,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return null;
    }

    return switch (result) {
      ApSuccess<AdultAuthChallengeAcknowledgement>(
        value: final AdultAuthChallengeAcknowledgement challenge,
      ) =>
        _challengeReady(challenge),
      ApFailed<AdultAuthChallengeAcknowledgement>(
        failure: final ApFailure failure,
      ) =>
        _failChallenge(failure),
    };
  }

  AccountRecoveryActionResult? _challengeReady(
    AdultAuthChallengeAcknowledgement challenge,
  ) {
    final AdultAuthMethod expectedMethod =
        state.lastOperation == AccountRecoveryOperation.requestEmailCode
        ? AdultAuthMethod.emailOtp
        : AdultAuthMethod.passkey;
    if (challenge.purpose != AdultAuthPurpose.recovery ||
        challenge.method != expectedMethod) {
      return _fail(
        reason: AccountRecoveryFailureReason.invalidVerification,
        failure: const ApFailure(
          code: ApErrorCode.validation,
          message: 'account-recovery-challenge-invalid',
        ),
      );
    }
    state = state.copyWith(
      screenState: const ApScreenContent<AccountRecoveryContent>(
        AccountRecoveryConfirmation(),
      ),
    );
    _record('identity_account_recovery_challenge_ready', <String, Object?>{
      'outcome': 'accepted',
      'method': challenge.methodValue,
    });
    return AccountRecoveryChallengeReady(challenge);
  }

  AccountRecoveryActionResult? _failChallenge(ApFailure failure) {
    final AccountRecoveryFailureReason reason = switch (failure.code) {
      ApErrorCode.authorization =>
        AccountRecoveryFailureReason.accountSuspended,
      ApErrorCode.conflict => AccountRecoveryFailureReason.conflict,
      ApErrorCode.unavailable =>
        AccountRecoveryFailureReason.providerUnavailable,
      ApErrorCode.offline ||
      ApErrorCode.timeout ||
      ApErrorCode.validation ||
      ApErrorCode.unknown => AccountRecoveryFailureReason.unknown,
    };
    return _fail(reason: reason, failure: failure);
  }

  AccountRecoveryActionResult _complete(AdultAuthSessionResult session) {
    state = state.copyWith(
      screenState: ApScreenContent<AccountRecoveryContent>(
        AccountRecoverySucceeded(session),
      ),
      clearFailureReason: true,
    );
    _record('identity_account_recovery_completed', const {
      'outcome': 'success',
    });
    return AccountRecoveryCompleted(session);
  }

  AccountRecoveryActionResult? _fail({
    required AccountRecoveryFailureReason reason,
    required ApFailure failure,
  }) {
    final ApScreenState<AccountRecoveryContent> nextState =
        failure.code == ApErrorCode.offline
        ? const ApScreenOfflineWithoutCache<AccountRecoveryContent>()
        : switch (reason) {
            AccountRecoveryFailureReason.invalidVerification ||
            AccountRecoveryFailureReason.conflict =>
              ApScreenRecoverableError<AccountRecoveryContent>(failure),
            AccountRecoveryFailureReason.recentAuthenticationRequired ||
            AccountRecoveryFailureReason.rateLimited ||
            AccountRecoveryFailureReason.accountSuspended ||
            AccountRecoveryFailureReason.auditUnavailable ||
            AccountRecoveryFailureReason.providerUnavailable =>
              ApScreenBlockingError<AccountRecoveryContent>(failure),
            AccountRecoveryFailureReason.unknown when failure.retryable =>
              ApScreenRecoverableError<AccountRecoveryContent>(failure),
            AccountRecoveryFailureReason.unknown =>
              ApScreenBlockingError<AccountRecoveryContent>(failure),
          };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    _record('identity_account_recovery_failed', <String, Object?>{
      'outcome': 'failure',
      'reason': reason.name,
    });
    return null;
  }

  void _record(String operation, Map<String, Object?> metadata) {
    ref.read(accountRecoveryTelemetryProvider).record(operation, metadata);
  }
}
