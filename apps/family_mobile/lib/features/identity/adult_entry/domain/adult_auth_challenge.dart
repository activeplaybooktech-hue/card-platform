import 'package:ap_foundation/ap_foundation.dart';

enum AdultAuthPurpose { login, register, recovery, stepUp }

enum AdultAuthMethod { passkey, emailOtp }

final class AdultAuthChallengeRequest {
  const AdultAuthChallengeRequest({
    required this.email,
    required this.purpose,
    required this.method,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final String email;
  final AdultAuthPurpose purpose;
  final AdultAuthMethod method;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;

  String get purposeValue => switch (purpose) {
    AdultAuthPurpose.login => 'LOGIN',
    AdultAuthPurpose.register => 'REGISTER',
    AdultAuthPurpose.recovery => 'RECOVERY',
    AdultAuthPurpose.stepUp => 'STEP_UP',
  };

  String get methodValue => switch (method) {
    AdultAuthMethod.passkey => 'PASSKEY',
    AdultAuthMethod.emailOtp => 'EMAIL_OTP',
  };
}

final class AdultAuthChallengeAcknowledgement {
  const AdultAuthChallengeAcknowledgement({
    required this.challengeId,
    required this.expiresAtUtc,
    required this.purpose,
    required this.method,
    this.subject,
  });

  final String challengeId;
  final DateTime expiresAtUtc;
  final AdultAuthPurpose purpose;
  final AdultAuthMethod method;

  /// Normalized in-memory verification subject. Never persist or log it.
  final String? subject;

  String get purposeValue => switch (purpose) {
    AdultAuthPurpose.login => 'LOGIN',
    AdultAuthPurpose.register => 'REGISTER',
    AdultAuthPurpose.recovery => 'RECOVERY',
    AdultAuthPurpose.stepUp => 'STEP_UP',
  };

  String get methodValue => switch (method) {
    AdultAuthMethod.passkey => 'PASSKEY',
    AdultAuthMethod.emailOtp => 'EMAIL_OTP',
  };
}

final class AdultAuthSessionResult {
  const AdultAuthSessionResult({
    required this.accountId,
    required this.sessionId,
    required this.authorizationVersion,
  });

  final String accountId;
  final String sessionId;
  final int authorizationVersion;
}

abstract interface class AdultAuthChallengeGateway {
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  );
}

final class AdultAuthCommandMetadata {
  const AdultAuthCommandMetadata({
    required this.correlationId,
    required this.idempotencyKey,
  });

  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

abstract interface class AdultAuthCommandMetadataFactory {
  AdultAuthCommandMetadata next();
}
