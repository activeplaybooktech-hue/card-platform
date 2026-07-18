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
