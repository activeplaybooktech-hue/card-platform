import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';

enum AccountRecoveryFailureReason {
  invalidVerification,
  conflict,
  recentAuthenticationRequired,
  rateLimited,
  accountSuspended,
  auditUnavailable,
  providerUnavailable,
  unknown,
}

enum AccountRecoveryOperation {
  none,
  requestPasskey,
  requestEmailCode,
  complete,
}

sealed class AccountRecoveryContent {
  const AccountRecoveryContent();
}

final class AccountRecoveryConfirmation extends AccountRecoveryContent {
  const AccountRecoveryConfirmation();
}

final class AccountRecoverySucceeded extends AccountRecoveryContent {
  const AccountRecoverySucceeded(this.session);

  final AdultAuthSessionResult session;
}

final class AccountRecoveryVerificationReceipt {
  const AccountRecoveryVerificationReceipt({
    required this.subject,
    required this.challenge,
    required this.verificationResult,
  });

  final String subject;
  final AdultAuthChallengeAcknowledgement challenge;
  final AdultAuthSessionResult verificationResult;
}

final class AccountRecoveryRouteContext {
  const AccountRecoveryRouteContext({
    required this.subject,
    this.verificationReceipt,
  });

  final String subject;
  final AccountRecoveryVerificationReceipt? verificationReceipt;
}

final class AccountRecoveryCompletionRequest {
  const AccountRecoveryCompletionRequest({
    required this.recoveryId,
    required this.verificationReference,
    required this.expectedVersion,
    required this.correlationId,
    required this.idempotencyKey,
  });

  /// Opaque, purpose-bound identifiers. Adapters must not persist or add them
  /// to telemetry, crash reports, breadcrumbs or unrestricted logs.
  final String recoveryId;
  final String verificationReference;
  final int expectedVersion;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

sealed class AccountRecoveryGatewayResult {
  const AccountRecoveryGatewayResult();
}

final class AccountRecoveryGatewaySucceeded
    extends AccountRecoveryGatewayResult {
  const AccountRecoveryGatewaySucceeded(this.session);

  final AdultAuthSessionResult session;
}

final class AccountRecoveryGatewayFailed extends AccountRecoveryGatewayResult {
  const AccountRecoveryGatewayFailed({
    required this.reason,
    required this.failure,
  });

  final AccountRecoveryFailureReason reason;
  final ApFailure failure;
}

abstract interface class AccountRecoveryCompletionGateway {
  Future<AccountRecoveryGatewayResult> complete(
    AccountRecoveryCompletionRequest request,
  );
}

sealed class AccountRecoveryActionResult {
  const AccountRecoveryActionResult();
}

final class AccountRecoveryChallengeReady extends AccountRecoveryActionResult {
  const AccountRecoveryChallengeReady(this.challenge);

  final AdultAuthChallengeAcknowledgement challenge;
}

final class AccountRecoveryCompleted extends AccountRecoveryActionResult {
  const AccountRecoveryCompleted(this.session);

  final AdultAuthSessionResult session;
}
