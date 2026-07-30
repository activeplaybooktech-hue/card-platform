import 'package:ap_auth/ap_auth.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';

sealed class PasskeyVerificationContent {
  const PasskeyVerificationContent();
}

final class PasskeyVerificationSucceeded extends PasskeyVerificationContent {
  const PasskeyVerificationSucceeded(this.session);

  final AdultAuthSessionResult session;
}

final class PasskeyVerificationConfirmation extends PasskeyVerificationContent {
  const PasskeyVerificationConfirmation();
}

final class AdultAuthChallengeVerification {
  const AdultAuthChallengeVerification({
    required this.challenge,
    required this.proof,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final AdultAuthChallengeAcknowledgement challenge;
  final ApPasskeyProof proof;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

abstract interface class AdultAuthVerificationGateway {
  Future<ApResult<AdultAuthSessionResult>> verify(
    AdultAuthChallengeVerification verification,
  );
}
