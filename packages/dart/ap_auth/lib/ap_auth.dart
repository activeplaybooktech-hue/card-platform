import 'package:ap_foundation/ap_foundation.dart';

final class ApSessionSnapshot {
  const ApSessionSnapshot({
    required this.sessionId,
    required this.expiresAtUtc,
  });

  final String sessionId;
  final DateTime expiresAtUtc;
}

abstract interface class SessionRepository {
  Future<ApSessionSnapshot?> current();
  Future<void> clear();
}

abstract interface class RecentAuthPolicy {
  bool isRecent({
    required DateTime authenticatedAtUtc,
    required DateTime nowUtc,
  });
}

abstract interface class DeviceRegistration {
  Future<ApResult<void>> registerSyntheticDevice({
    required ApCorrelationId correlationId,
  });
}

abstract interface class ParentGate {
  Future<ApResult<void>> requestParentAccess({
    required ApCorrelationId correlationId,
  });
}

enum ApPasskeyIntent { authenticate, createCredential }

/// Opaque proof returned by the platform credential surface.
///
/// The raw value is only handed to the Core API verification adapter. Its
/// string representation is deliberately redacted so it cannot be logged by
/// accident.
final class ApPasskeyProof {
  const ApPasskeyProof(this.value)
    : assert(value.length > 0, 'A passkey proof cannot be empty.');

  final String value;

  @override
  String toString() => '[REDACTED]';
}

sealed class ApPasskeyCeremonyResult {
  const ApPasskeyCeremonyResult();
}

final class ApPasskeyCeremonyCompleted extends ApPasskeyCeremonyResult {
  const ApPasskeyCeremonyCompleted(this.proof);

  final ApPasskeyProof proof;
}

final class ApPasskeyCeremonyCancelled extends ApPasskeyCeremonyResult {
  const ApPasskeyCeremonyCancelled();
}

final class ApPasskeyCeremonyNotSupported extends ApPasskeyCeremonyResult {
  const ApPasskeyCeremonyNotSupported();
}

final class ApPasskeyCeremonyPermissionDenied extends ApPasskeyCeremonyResult {
  const ApPasskeyCeremonyPermissionDenied();
}

final class ApPasskeyCeremonyFailed extends ApPasskeyCeremonyResult {
  const ApPasskeyCeremonyFailed(this.failure);

  final ApFailure failure;
}

/// Provider-neutral boundary for the operating-system credential surface.
///
/// Implementations may open the platform passkey sheet, but must never call an
/// authentication provider or the Core API directly.
abstract interface class PasskeyCredentialPort {
  Future<ApPasskeyCeremonyResult> request({
    required String challengeId,
    required ApPasskeyIntent intent,
  });
}
