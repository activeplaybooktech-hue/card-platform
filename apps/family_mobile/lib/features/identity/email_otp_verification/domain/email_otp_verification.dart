import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';

enum EmailOtpFieldIssue { required, digitsOnly }

enum EmailOtpVerificationFailureReason {
  invalidCode,
  expired,
  replayed,
  rateLimited,
  accountSuspended,
  auditUnavailable,
  providerUnavailable,
  unknown,
}

sealed class EmailOtpVerificationContent {
  const EmailOtpVerificationContent();
}

final class EmailOtpVerificationSucceeded extends EmailOtpVerificationContent {
  const EmailOtpVerificationSucceeded(this.session);

  final AdultAuthSessionResult session;
}

final class EmailOtpVerificationRequest {
  const EmailOtpVerificationRequest({
    required this.challenge,
    required this.code,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final AdultAuthChallengeAcknowledgement challenge;

  /// Sensitive one-time proof. Adapters must never persist, log or add it to
  /// telemetry, crash reports, idempotency fingerprints or breadcrumbs.
  final String code;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

sealed class EmailOtpGatewayResult {
  const EmailOtpGatewayResult();
}

final class EmailOtpGatewaySucceeded extends EmailOtpGatewayResult {
  const EmailOtpGatewaySucceeded(this.session);

  final AdultAuthSessionResult session;
}

final class EmailOtpGatewayFailed extends EmailOtpGatewayResult {
  const EmailOtpGatewayFailed({required this.reason, required this.failure});

  final EmailOtpVerificationFailureReason reason;
  final ApFailure failure;
}

abstract interface class EmailOtpVerificationGateway {
  Future<EmailOtpGatewayResult> verify(EmailOtpVerificationRequest request);
}
