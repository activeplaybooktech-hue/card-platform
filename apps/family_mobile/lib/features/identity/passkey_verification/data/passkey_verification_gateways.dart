import 'package:ap_auth/ap_auth.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';

final class UnavailablePasskeyCredentialGateway
    implements PasskeyCredentialPort {
  const UnavailablePasskeyCredentialGateway();

  @override
  Future<ApPasskeyCeremonyResult> request({
    required String challengeId,
    required ApPasskeyIntent intent,
  }) async => const ApPasskeyCeremonyNotSupported();
}

/// Deterministic development seam. It never opens a provider surface and its
/// opaque proof is accepted only by the matching local verification gateway.
final class SyntheticPasskeyCredentialGateway implements PasskeyCredentialPort {
  const SyntheticPasskeyCredentialGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<ApPasskeyCeremonyResult> request({
    required String challengeId,
    required ApPasskeyIntent intent,
  }) async {
    await Future<void>.delayed(latency);
    return const ApPasskeyCeremonyCompleted(
      ApPasskeyProof('synthetic-local-passkey-proof'),
    );
  }
}

final class UnavailableAdultAuthVerificationGateway
    implements AdultAuthVerificationGateway {
  const UnavailableAdultAuthVerificationGateway();

  @override
  Future<ApResult<AdultAuthSessionResult>> verify(
    AdultAuthChallengeVerification verification,
  ) async => ApFailed<AdultAuthSessionResult>(
    ApFailure(
      code: ApErrorCode.unavailable,
      message: 'adult-auth-verification-adapter-unavailable',
      retryable: false,
      correlationId: verification.correlationId,
    ),
  );
}

/// Local-only Core API seam. No identifier or proof is retained.
final class SyntheticAdultAuthVerificationGateway
    implements AdultAuthVerificationGateway {
  const SyntheticAdultAuthVerificationGateway({
    this.latency = const Duration(milliseconds: 140),
  });

  final Duration latency;

  @override
  Future<ApResult<AdultAuthSessionResult>> verify(
    AdultAuthChallengeVerification verification,
  ) async {
    await Future<void>.delayed(latency);
    return const ApSuccess<AdultAuthSessionResult>(
      AdultAuthSessionResult(
        accountId: '00000000-0000-4000-8000-000000000104',
        sessionId: '00000000-0000-4000-8000-000000000204',
        authorizationVersion: 1,
      ),
    );
  }
}
